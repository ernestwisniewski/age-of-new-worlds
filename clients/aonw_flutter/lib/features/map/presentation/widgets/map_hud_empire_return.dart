part of 'map_hud_panels.dart';

/// One local return path shared by the HUD and its sibling production modal.
/// Never keep a session snapshot or a previous player's search across turns.
final class MapEmpireNavigation {
  EmpireBrowserMemory? _memory;
  _EmpireVisit? _visit;
  Object? _scope;

  void _reset() {
    _scope = null;
    _visit = null;
    _memory = null;
  }

  void _begin(MapPresentationController controller, MapScene scene) {
    _scope = _identity(controller, scene);
    _memory = EmpireBrowserMemory();
    _visit = null;
  }

  // A command within this turn can advance the revision. Re-read the report
  // on return and let the browser reconcile its filters with the new rows.
  Object _identity(MapPresentationController controller, MapScene scene) => (
    controller,
    controller.clientSessionIdentity?.instance,
    scene.map.mapId,
    scene.map.contentHash,
    scene.player.stamp.mapHash,
    scene.player.stamp.rulesetHash,
    scene.player.actorPlayerId,
    scene.player.turn,
  );

  void _synchronize(MapHudPanels widget) {
    if (_memory == null) return;
    final state = widget.controller.state;
    if (widget.blocked ||
        state is! GameSessionReady ||
        state.localHandoff.blocksGameplay ||
        (!widget.controller.readOnly &&
            state.recipient.turnView.outcome.isTerminal) ||
        _scope != _identity(widget.controller, widget.scene)) {
      _reset();
      return;
    }
    _synchronizeSelection(state);
  }

  void _synchronizeSelection(GameSessionReady state) {
    final visit = _visit;
    if (visit == null || visit.matches(state)) return;
    if (visit.awaitingCatalog && visit.origin == _selection(state)) return;
    _reset();
  }

  void _finishCatalog(_EmpireVisit? visit, GameSessionState state) {
    if (visit == null || !identical(_visit, visit) || !visit.awaitingCatalog) {
      return;
    }
    if (state is GameSessionReady &&
        visit.matches(state) &&
        state.interaction.production?.catalogOpen == true) {
      visit.awaitingCatalog = false;
    } else {
      _reset();
    }
  }

  bool _available(
    MapPresentationController controller,
    GameSessionReady state,
  ) =>
      _visit?.canReturn(state) == true &&
      _scope == _identity(controller, state.scene) &&
      !controller.networkConnection.blocksGameplay &&
      !state.localAiTurn.blocksGameplay &&
      !state.localHandoff.blocksGameplay &&
      (controller.readOnly || !state.recipient.turnView.outcome.isTerminal) &&
      !_busy(state);

  bool _busy(GameSessionReady state) =>
      state.localSave.inFlight ||
      state.research.commandPending ||
      state.diplomacy.commandPending ||
      state.turnAction.inFlight ||
      state.interaction.selectionCommandPending;

  Widget? productionReturn(MapPresentationController controller) {
    final current = controller.state;
    if (current is! GameSessionReady || !_available(controller, current)) {
      return null;
    }
    final production = current.interaction.production;
    if (production == null ||
        !production.catalogOpen ||
        production.cityId != _visit?.cityId) {
      return null;
    }
    return _EmpireReturnButton(onPressed: _visit!.resume);
  }
}

Object _selection(GameSessionReady state) => (
  state.interaction.selected,
  state.interaction.selectedUnitId,
  state.interaction.city?.cityId,
);

final class _EmpireVisit {
  _EmpireVisit({
    required this.origin,
    required this.resume,
    required this.awaitingCatalog,
    this.cityId,
    this.unitId,
    this.panel,
  });

  final Object origin;
  final VoidCallback resume;
  final String? cityId;
  final String? unitId;
  final _MapHudPanel? panel;
  // Turn navigation may still be fetching pending work when Empire closes.
  bool awaitingCatalog;

  bool canReturn(GameSessionReady state) =>
      (!awaitingCatalog || state.interaction.production?.catalogOpen == true) &&
      matches(state);

  bool matches(GameSessionReady state) {
    final selection = state.interaction;
    if (cityId case final city?) {
      return selection.city?.cityId == city &&
          selection.selectedUnitId == null &&
          state.recipient.controlledCityById(city) != null;
    }
    if (unitId case final unit?) {
      return selection.selectedUnitId == unit &&
          state.recipient.controlledUnitById(unit) != null;
    }
    return origin == _selection(state);
  }
}

extension _MapHudEmpireReturn on _MapHudPanelsState {
  void _rememberEmpire(
    GameSessionReady source, {
    String? cityId,
    String? unitId,
    _MapHudPanel? panel,
    bool awaitingCatalog = false,
  }) {
    late final _EmpireVisit visit;
    visit = _EmpireVisit(
      origin: _selection(source),
      awaitingCatalog: awaitingCatalog,
      cityId: cityId,
      unitId: unitId,
      panel: panel,
      resume: () => _resumeEmpire(visit),
    );
    _empireNavigation._visit = visit;
  }

  VoidCallback? get _empireReturn {
    final state = widget.controller.state;
    if (_panelsLocked ||
        state is! GameSessionReady ||
        !_empireNavigation._available(widget.controller, state)) {
      return null;
    }
    return _empireNavigation._visit?.resume;
  }

  Widget? _panelReturn(_MapHudPanel panel) {
    if (_effectivePanel != panel || _empireNavigation._visit?.panel != panel) {
      return null;
    }
    final resume = _empireReturn;
    return resume == null ? null : _EmpireReturnButton(onPressed: resume);
  }

  void _resumeEmpire(_EmpireVisit visit) {
    if (!mounted ||
        !identical(visit, _empireNavigation._visit) ||
        _empireReturn == null) {
      return;
    }
    if (_productionOpen) {
      if (visit.cityId == null) return;
      widget.controller.setProductionCatalogOpen(false);
      if (_productionOpen) return;
    }
    _empireNavigation._visit = null;
    if (_researchFocused) widget.controller.closeTurnResearch();
    _setEmpireOpen(true, restore: true);
  }
}

final class _EmpireReturnButton extends StatelessWidget {
  const _EmpireReturnButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const ValueKey('return-to-empire'),
    tooltip: context.aonwL10n.empireReturn,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AonwSizes.minimumInteractive),
      foregroundColor: AonwColorTokens.brandLight,
      backgroundColor: AonwColorTokens.brand.withAlpha(20),
      side: BorderSide(color: AonwColorTokens.brand.withAlpha(96)),
    ),
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.back,
      size: 20,
      color: AonwColorTokens.brandLight,
    ),
  );
}
