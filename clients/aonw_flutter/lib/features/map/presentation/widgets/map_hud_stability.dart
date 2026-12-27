part of 'map_hud_panels.dart';

extension _MapHudStability on _MapHudPanelsState {
  EmpireStabilityActions _stabilityActions(GameSessionReady source) {
    return EmpireStabilityActions(
      technologies: source.research.stabilityOptions(source.recipient),
      onTechnology: (technology) => _visitTechnology(source, technology),
      onBuildings: (id) => _visitBuildings(source, id),
      onTruce: (id) => _visitNegotiations(source, id),
    );
  }

  void _visitTechnology(GameSessionReady source, TechnologyIdView technology) {
    final current = _currentAdvice(source);
    if (current == null ||
        !current.research
            .stabilityOptions(current.recipient)
            .any((option) => option.technology == technology)) {
      return;
    }
    _rememberEmpire(current, panel: _MapHudPanel.research);
    _initialTechnology = technology;
    _setOpen(_MapHudPanel.research, true);
    // The panel consumes the target on mount. A subsequent ordinary opening
    // must use its own navigation, including when turn focus opens research.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialTechnology = null;
    });
  }

  void _visitBuildings(GameSessionReady source, String id) {
    final current = _currentAdvice(source);
    if (current == null ||
        current.recipient.controlledCityById(id)?.ownedDetails == null) {
      return;
    }
    _rememberEmpire(current, cityId: id, awaitingCatalog: true);
    _setEmpireOpen(false);
    // Inspect the current options even for cities with a running order.
    // The pending-work shortcut is reserved for cities with empty queues.
    _afterEmpireClosed(
      current,
      (_) async => widget.controller.inspectStabilityBuildings(id),
    );
  }

  void _visitNegotiations(GameSessionReady source, String id) {
    final current = _currentAdvice(source);
    if (current == null ||
        !EmpireStabilityActions.canDiscussTruce(current.recipient, id)) {
      return;
    }
    _rememberEmpire(current, panel: _MapHudPanel.diplomacy);
    _openPlayerDiplomacy(id, truce: true);
  }
}
