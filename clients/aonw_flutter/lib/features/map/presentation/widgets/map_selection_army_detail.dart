part of 'map_selection_overlay.dart';

enum _UnitPanelView { summary, army }

extension _MapSelectionArmyDetail on _MapSelectionOverlayState {
  bool get _armyDetailOpen => _unitPanelView == _UnitPanelView.army;

  void _toggleArmyDetail() {
    if (!mounted || !ArmyDetailPanel.supportsInspection(_selectedUnit)) {
      return;
    }
    if (_armyDetailOpen) {
      _closeArmyDetail();
      return;
    }
    _transitionUnitPanel(_UnitPanelView.army, expand: true);
  }

  void _closeArmyDetail() {
    if (!mounted || !_armyDetailOpen) {
      return;
    }
    final scope = _armyDetachScope;
    _transitionUnitPanel(_UnitPanelView.summary);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Finish the panel navigation owner's normal map-focus fallback first.
      Future<void>.delayed(Duration.zero, () => _restoreArmyFocus(scope));
    });
  }

  void _restoreArmyFocus(Object scope) {
    if (mounted &&
        !_armyDetailOpen &&
        _armyDetachScope == scope &&
        _armyActionFocus.context != null &&
        _attackFocusPresentationAvailable) {
      _armyActionFocus.requestFocus();
    }
  }

  KeyEventResult _onArmyKeyEvent(FocusNode node, KeyEvent event) {
    if (_armyDetailOpen &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _closeArmyDetail();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Object get _armyDetachScope => (
    _identity(widget),
    _focusSelectionScope(widget),
    interaction.unitLogistics?.queryCorrelationId,
    _detailRevision,
  );

  bool get _armyInputBlocked =>
      controller.readOnly ||
      [
        interaction.movementPending,
        interaction.actionDeck?.loading,
        interaction.actionDeck?.commandPending,
        interaction.unitLogistics?.commandPending,
        interaction.worker?.commandPending,
        interaction.combat?.commandPending,
        interaction.city?.commandPending,
        interaction.production?.commandPending,
        interaction.artifact?.commandPending,
      ].contains(true);

  ValueChanged<UnitLogisticsActionView>? get _armyDetachCallback {
    if (controller.readOnly) {
      return null;
    }
    final scope = _armyDetachScope;
    return (action) {
      if (!mounted ||
          !_armyDetailOpen ||
          _armyDetachScope != scope ||
          _armyInputBlocked ||
          interaction.selectedUnitId != action.unitId ||
          !unitLogisticsOptionsAreCurrent(
            interaction.unitLogistics,
            scene.player,
            action.unitId,
          )) {
        return;
      }
      controller.executeUnitLogistics(action);
    };
  }
}
