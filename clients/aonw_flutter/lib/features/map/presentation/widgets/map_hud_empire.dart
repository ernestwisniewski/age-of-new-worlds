part of 'map_hud_panels.dart';

extension _MapHudEmpire on _MapHudPanelsState {
  Widget _empire(_MapHudPanel? effectivePanel, bool locked) {
    final state = widget.controller.state;
    final overview = state is GameSessionReady ? state.empireOverview : null;
    final advice = _currentAdvice(state);
    return EmpireOverviewOverlay(
      memory: _empireNavigation._memory,
      onReturn: _productionOpen ? null : _empireReturn,
      open: effectivePanel == _MapHudPanel.empire,
      state: overview,
      player: widget.scene.player,
      onOpenChanged: locked ? null : _setEmpireOpen,
      onRetry: widget.controller.inspectEmpire,
      onUnit: (id) => _visitEmpireUnit(state, id),
      onCity: (id) => _visitEmpireCity(state, id),
      onRoad: locked ? null : (hex) => _visitRoad(state, hex),
      onPlanRepairs: _repairAction(locked, fromEmpire: true),
      stabilityActions: advice == null ? null : _stabilityActions(advice),
      onContact: advice == null ? null : (id) => _visitContact(advice, id),
      onResearch: advice != null && _researchSelectionRequired
          ? () => _visitRequiredResearch(advice)
          : null,
      onProduction: _productionAction(state, locked),
    );
  }

  ValueChanged<String>? _productionAction(GameSessionState state, bool locked) {
    if (locked || state is! GameSessionReady || !_canChooseProduction(state)) {
      return null;
    }
    return (id) => _visitEmpireCity(state, id, production: true);
  }

  GameSessionReady? _currentAdvice(GameSessionState source) {
    final current = _currentEmpire(source);
    if (current == null ||
        !identical(current.recipient, widget.scene.player) ||
        !widget.controller.canFollowEmpireAdvice) {
      return null;
    }
    return current;
  }

  void _visitContact(GameSessionReady source, String id) {
    final current = _currentAdvice(source);
    if (current == null ||
        current.recipient.actorPlayerId == id ||
        current.recipient.diplomacy.relationWith(id) == null) {
      return;
    }
    _rememberEmpire(current, panel: _MapHudPanel.diplomacy);
    _openPlayerDiplomacy(id);
  }

  void _visitRequiredResearch(GameSessionReady source) {
    final current = _currentAdvice(source);
    if (current?.recipient.pendingAction is! PendingResearchSelectionView) {
      return;
    }
    _rememberEmpire(source, panel: _MapHudPanel.research);
    _initialTechnology = null;
    _setOpen(_MapHudPanel.research, true);
  }

  bool _canChooseProduction(GameSessionReady state) {
    final turn = state.recipient.turnView;
    return widget.onSelectTurnAction != null &&
        !widget.controller.readOnly &&
        !state.turnAction.inFlight &&
        !turn.ownSubmitted &&
        turn.ownState == RecipientTurnStateView.active &&
        (state.turnAction.pendingWork.view?.canActivate ?? true);
  }

  GameSessionReady? _currentEmpire(GameSessionState source) {
    if (!mounted || _panelsLocked || _effectivePanel != _MapHudPanel.empire) {
      return null;
    }
    final current = widget.controller.state;
    if (source is! GameSessionReady ||
        current is! GameSessionReady ||
        !identical(source.empireOverview, current.empireOverview) ||
        current.localHandoff.blocksGameplay ||
        !identical(source.recipient, current.recipient)) {
      return null;
    }
    return current;
  }

  void _visitRoad(GameSessionState source, MapHexCoordinate hex) {
    final current = _currentEmpire(source);
    if (current == null || !identical(current.recipient, widget.scene.player)) {
      return;
    }
    final player = current.recipient;
    final blockade =
        player.fog.visibilityAt(hex) == MapFogVisibilityView.visible &&
        player.roadAt(hex)?.network == RoadNetworkStatusView.blockaded;
    if (!blockade &&
        !player.damagedRoads.contains(hex) &&
        !player.damagedImprovements.containsKey(hex)) {
      return;
    }
    _setEmpireOpen(false);
    widget.onFocus(hex);
  }

  void _visitEmpireUnit(GameSessionState source, String id) {
    final current = _currentEmpire(source);
    if (current == null) return;
    final unit = current.recipient.controlledUnitById(id);
    if (unit == null ||
        current.recipient.fog.visibilityAt(unit.coordinate) !=
            MapFogVisibilityView.visible) {
      return;
    }

    _rememberEmpire(current, unitId: id);
    _setEmpireOpen(false);
    if (current.interaction.selectedUnitId != id) {
      widget.controller.selectUnit(id, expectedCoordinate: unit.coordinate);
    } else if (widget.onFocusUnit case final focus?) {
      // Recenter without reloading available actions or resetting a preview.
      focus(unit);
    } else {
      widget.onFocus(unit.coordinate);
    }
  }

  void _visitEmpireCity(
    GameSessionState source,
    String id, {
    bool production = false,
  }) {
    final current = _currentEmpire(source);
    if (current == null) return;
    final city = current.recipient.controlledCityById(id);
    if (city == null || (production && !_canChooseProduction(current))) return;
    _rememberEmpire(current, cityId: id, awaitingCatalog: production);
    _setEmpireOpen(false);
    if (production) {
      _afterEmpireClosed(current, (ready) async {
        if (_canChooseProduction(ready)) {
          await widget.onSelectTurnAction?.call(
            PendingCityProductionTurnActionView(
              cityId: id,
              coordinate: city.center,
            ),
          );
        }
      });
      return;
    }

    // Flame follows a changed selection. Selecting the same city again after
    // panning has no selection change to follow, so explicitly recenter it.
    if (current.interaction.city?.cityId == id &&
        current.interaction.selectedUnitId == null) {
      widget.onFocus(city.center);
    } else {
      widget.controller.selectCity(id);
    }
  }

  void _afterEmpireClosed(
    GameSessionReady source,
    Future<void> Function(GameSessionReady) open,
  ) {
    final controller = widget.controller;
    final visit = _empireNavigation._visit;
    // Wait for the Empire panel to release its gamepad and keyboard scope.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !identical(visit, _empireNavigation._visit)) return;
      final current = controller.state;
      if (!_panelsLocked &&
          _openPanel == null &&
          current is GameSessionReady &&
          identical(current.recipient, source.recipient) &&
          identical(current.interaction, source.interaction)) {
        await open(current);
      }
      // A stale pending action may never open a catalog. Do not revive the
      // shortcut if the player manually selects the same city later.
      _empireNavigation._finishCatalog(visit, controller.state);
    });
  }

  void _setEmpireOpen(bool open, {bool restore = false}) {
    if (_panelsLocked) return;
    if (open && !restore) {
      _empireNavigation._begin(widget.controller, widget.scene);
    }
    if (!open && _empireNavigation._visit == null) _empireNavigation._reset();
    _leaveDiplomacyInspections();
    _leaveActivity();
    _changeOpenPanel(open ? _MapHudPanel.empire : null);
    if (open) {
      widget.controller.inspectEmpire();
    } else {
      widget.controller.closeEmpireOverview();
    }
    context.playGameSound(
      open ? GameSoundCue.uiPanelOpen : GameSoundCue.uiPanelClose,
    );
  }

  void _leaveEmpire() {
    if (_openPanel == _MapHudPanel.empire) {
      if (_empireNavigation._visit == null) _empireNavigation._reset();
      widget.controller.closeEmpireOverview();
    }
  }

  void _clearHiddenEmpire() {
    if (_openPanel != _MapHudPanel.empire) return;
    final controller = widget.controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(controller, widget.controller) &&
          _openPanel != _MapHudPanel.empire) {
        controller.closeEmpireOverview();
      }
    });
  }

  void _refreshEmpireAfter(MapHudPanels oldWidget, bool sceneChanged) {
    if (_openPanel == _MapHudPanel.empire &&
        !sceneChanged &&
        !widget.blocked &&
        _stamp(oldWidget.scene.player.stamp) !=
            _stamp(widget.scene.player.stamp)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _effectivePanel == _MapHudPanel.empire) {
          widget.controller.inspectEmpire();
        }
      });
    }
  }
}

(int, String, String, String) _stamp(SessionStampView value) =>
    (value.revision, value.stateDigest, value.mapHash, value.rulesetHash);
