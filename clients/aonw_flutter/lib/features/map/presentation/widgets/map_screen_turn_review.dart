part of 'map_screen.dart';

final class _TurnReview {
  const _TurnReview(this.player, this.risks);

  final PlayerMapView player;
  final List<EndTurnWithdrawal> risks;
}

extension _MapScreenTurnReview on _MapScreenState {
  void _requestManualEnd() => _reviewBeforeEnd(automatic: false);

  void _requestAutomaticEnd() => _reviewBeforeEnd(automatic: true);

  // Called only after navigation has validated an empty pending-work list.
  void _reviewBeforeEnd({required bool automatic}) {
    if (!mounted || !_turnPresentationAvailable) return;
    final controller = widget.controller;
    final state = controller.state;
    if (state is! GameSessionReady || !state.recipient.turnView.canEndTurn) {
      return;
    }
    final player = state.recipient;
    final risks = endTurnWithdrawals(player);
    if (risks.isEmpty) {
      controller.endTurn();
      return;
    }

    // Closing a modal or selecting a spent unit wakes automatic navigation.
    // Review once per turn while risk persists, but allow a manual retry.
    final scope = (
      controller,
      controller.clientSessionIdentity?.instance,
      player.actorPlayerId,
      player.turn,
    );
    if (automatic && scope == _reviewedTurn) return;
    _reviewedTurn = scope;
    _showTurnReview(_TurnReview(player, risks));
  }

  void _validateTurnReview(GameSessionState state) {
    final review = _turnReview;
    if (review == null) return;
    if (!_isCurrentReview(review, state)) {
      _turnReview = null;
      _restoreReviewFocus();
    }
  }

  bool _isCurrentReview(_TurnReview review, GameSessionState state) =>
      state is GameSessionReady &&
      identical(review.player, state.recipient) &&
      _canReview(state);

  bool _canReview(GameSessionReady state) =>
      widget.interactionEnabled &&
      !widget.controller.readOnly &&
      !widget.controller.networkConnection.blocksGameplay &&
      !state.localHandoff.blocksGameplay &&
      !state.localAiTurn.blocksGameplay &&
      !state.turnAction.inFlight &&
      state.recipient.turnView.canEndTurn &&
      _stillEmpty(state);

  bool _stillEmpty(GameSessionReady state) {
    final work = state.turnAction.pendingWork.view;
    return work != null &&
        work.canActivate &&
        work.actions.isEmpty &&
        work.actorPlayerId == state.recipient.actorPlayerId &&
        work.stamp.matches(state.recipient.stamp);
  }

  Widget? _reviewDialog() {
    final review = _turnReview;
    if (review == null) return null;
    return EndTurnWithdrawalDialog(
      turn: review.player.turn,
      risks: review.risks,
      onCancel: () => _resolveReview(review),
      onConfirm: () => _resolveReview(review, confirm: true),
      onUnit: (id) => _resolveReview(review, unitId: id),
    );
  }

  void _resolveReview(
    _TurnReview review, {
    String? unitId,
    bool confirm = false,
  }) {
    if (!mounted || !identical(review, _turnReview)) return;
    _showTurnReview(null);
    _restoreReviewFocus();
    if (!_turnPresentationAvailable) return;
    final controller = widget.controller;
    final state = controller.state;
    if (!_isCurrentReview(review, state)) return;
    if (confirm) {
      controller.endTurn();
    } else if (unitId != null && state is GameSessionReady) {
      _visitTurnUnit(state, unitId);
    }
  }

  void _restoreReviewFocus() {
    // When gamepad navigation is off, the modal still took keyboard focus.
    // Wait until ExcludeFocus has released the viewport.
    if (_gamepadSettings.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _turnPresentationAvailable &&
          !_gamepadNavigation.hasOpenPanel) {
        _flameFocusNode.requestFocus();
      }
    });
  }

  void _visitTurnUnit(GameSessionReady state, String unitId) {
    final unit = state.recipient.controlledUnitById(unitId);
    if (unit == null) return;
    if (state.interaction.selectedUnitId == unit.id) {
      _focusUnitMarker(_flameGame, widget.controller, unit);
    } else {
      widget.controller.selectUnit(
        unit.id,
        expectedCoordinate: unit.coordinate,
      );
    }
  }
}

// Returning to an already selected unit after Escape should restore its
// withdrawal choices without reloading the unit or replacing an open preview.
void _resumeWithdrawal(MapPresentationController controller, String id) {
  final state = controller.state;
  if (state is! GameSessionReady || controller.readOnly) return;
  final interaction = state.interaction;
  if (interaction.selectedUnitId != id ||
      interaction.moveTargeting ||
      interaction.route != null ||
      !controller.canToggleMoveTargeting ||
      state.recipient.diplomacy.messages.isEmpty) {
    return;
  }
  final targets = projectMoveTargets(
    map: state.scene.map,
    player: state.recipient,
    interaction: interaction.copyWith(moveTargeting: true),
  );
  if (targets.withdrawal != null) controller.toggleMoveTargeting();
}

void _focusUnitMarker(
  AonwFlameGame game,
  MapPresentationController controller,
  VisibleUnitView unit,
) {
  _resumeWithdrawal(controller, unit.id);
  // Stacked units can have distinct offsets from their city's center.
  final marker = game.world.unitLayer.componentForUnit(unit.id);
  if (marker == null) {
    game.mapCamera.centerOnHex(unit.coordinate);
    return;
  }
  final point = marker.visualCenter;
  game.mapCamera.smoothCenterOnWorld((x: point.dx, y: point.dy));
}
