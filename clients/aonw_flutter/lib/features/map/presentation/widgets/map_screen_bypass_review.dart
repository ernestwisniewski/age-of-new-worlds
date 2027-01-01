part of 'map_screen.dart';

extension _MapScreenBypassReview on _MapScreenState {
  bool _reviewStillCurrent(GameSessionReady expected, Object session) {
    final current = widget.controller.state;
    return current is GameSessionReady &&
        identical(session, _turnSession) &&
        identical(expected.recipient, current.recipient) &&
        _canInspectRoutes(current) &&
        _canReview(current);
  }

  Future<void> _resolveBypass(
    _RouteReview review,
    BypassAlert alert, {
    required bool cancel,
  }) async {
    if (!_activeRouteReview(review) || !review.bypasses.contains(alert)) return;
    final check = alert.review;
    if (check == null && alert.stop == null) return;
    final controller = widget.controller;
    final expected = controller.state as GameSessionReady;
    _showTurnReview(null);
    _restoreReviewFocus();
    bool active() => _canActOnBypass(controller, review);
    if (!active()) return;
    _flameGame.mapCamera.centerOnHex(alert.worker.coordinate);
    final handled = await controller.resolveBypass(
      expected,
      alert.worker.id,
      check,
      cancel: cancel,
      alternative: cancel ? null : alert.alternative,
      active: active,
    );
    if (!mounted || !identical(controller, widget.controller)) return;
    _afterBypassSelection(review, alert, handled, active);
  }

  void _afterBypassSelection(
    _RouteReview review,
    BypassAlert alert,
    bool handled,
    bool Function() active,
  ) {
    if (handled && review.count > 1) {
      _pendingBypass = (review: review, id: alert.worker.id);
      _checkBypassDecision(widget.controller.state);
    } else if (!handled && active()) {
      _reportChangedBypass(review, alert);
    }
  }

  bool _canActOnBypass(
    MapPresentationController controller,
    _RouteReview review,
  ) =>
      mounted &&
      identical(controller, widget.controller) &&
      identical(review.session, _turnSession) &&
      _turnReview == null &&
      _turnPresentationAvailable;

  // A preview can stay open for many frames. Resume the other warnings
  // only after the new order or cancellation has reached the next revision.
  void _checkBypassDecision(GameSessionState state) {
    final pending = _pendingBypass;
    if (pending == null) return;
    _pendingBypass = null;
    if (state is! GameSessionReady ||
        !identical(pending.review.session, _turnSession)) {
      return;
    }
    final worker = state.interaction.worker;
    if (worker == null ||
        worker.unitId != pending.id ||
        worker.failure != null) {
      return;
    }
    final previous = pending.review.player;
    if (state.recipient.stamp.revision > previous.stamp.revision) {
      _resumeOtherAlerts(pending.review, pending.id);
    } else if (worker.inFlightAction != null || worker.previewedRoad != null) {
      _pendingBypass = pending;
    }
  }

  void _reportChangedBypass(_RouteReview review, BypassAlert alert) {
    final current = widget.controller.state;
    if (current is GameSessionReady &&
        identical(current.recipient, review.player) &&
        current.interaction.selectedUnitId == alert.worker.id) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.aonwL10n.supplyBypassChanged)),
      );
    }
  }
}
