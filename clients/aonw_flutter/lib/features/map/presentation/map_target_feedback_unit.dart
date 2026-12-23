part of 'map_target_feedback.dart';

// This marker only previews the engine's automation target. An explicit
// selection or a pointer over a tile always takes precedence.
MapTargetFeedbackView? _workerSuggestion(
  MapView map,
  PlayerMapView player,
  MapInteractionState interaction,
) {
  final automation = _currentAutomation(player, interaction);
  if (automation == null ||
      !_canSuggestWorkerTarget(interaction) ||
      !map.contains(automation.target) ||
      player.fog.visibilityAt(automation.target) !=
          MapFogVisibilityView.visible) {
    return null;
  }
  return MapTargetFeedbackView(
    coordinate: automation.target,
    kind: MapTargetFeedbackKind.worker,
    status: MapTargetFeedbackStatus.informational,
    costUnits: automation.movementCostUnits,
  );
}

WorkerAutomationOptionView? _currentAutomation(
  PlayerMapView player,
  MapInteractionState interaction,
) {
  final worker = interaction.worker;
  final options = worker?.options;
  if (worker == null ||
      options == null ||
      worker.loading ||
      worker.actionsOpen ||
      worker.failure != null ||
      worker.unitId != interaction.selectedUnitId ||
      !options.isCurrentFor(player, worker.unitId)) {
    return null;
  }
  return options.automation;
}

bool _canSuggestWorkerTarget(MapInteractionState interaction) =>
    interaction.selectionCommandsReady &&
    !interaction.hasExclusiveOrder &&
    interaction.route == null &&
    interaction.attackTargeting == null &&
    interaction.combat == null &&
    interaction.city?.founderUnitId == null &&
    interaction.city?.managementMode == null &&
    !interaction.researchFocused;

extension _UnitTargetFeedback on _TargetFeedbackContext {
  MapTargetFeedbackView? unitFeedback() {
    final unitId = interaction.selectedUnitId;
    if (unitId == null) return null;
    final unit = player.controlledUnitById(unitId);
    if (unit == null) return null;
    return _trade(unit.id) ??
        _worker(unit) ??
        _combat(unit.id) ??
        _movement(unit.id);
  }

  MapTargetFeedbackView? _combat(String unitId) {
    final combat = interaction.combat;
    if (combat?.defenderCoordinate == coordinate &&
        combat?.attackerUnitId == unitId) {
      return _attack(combat!);
    }
    return null;
  }

  MapTargetFeedbackView? _movement(String unitId) {
    if (interaction.moveTargeting &&
        player.controlledUnitAt(coordinate) == null) {
      return player.hasVisibleForeignTargetAt(coordinate)
          ? _attack(null)
          : _move(unitId);
    }
    final route = interaction.route;
    if (route?.target == coordinate && route?.unitId == unitId) {
      return _move(unitId);
    }
    return null;
  }

  MapTargetFeedbackView _move(String unitId) {
    const kind = MapTargetFeedbackKind.move;
    final route = _currentRoute(unitId);
    if (route != null) {
      return feedback(
        kind,
        status: _routeStatus,
        costUnits: route.totalCostUnits,
        turns: route.estimatedTurns,
      );
    }
    if (interaction.movementPending && interaction.selected == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    final tile = _currentReachable(unitId)?.tileAt(coordinate);
    return feedback(
      kind,
      status: tile == null
          ? MapTargetFeedbackStatus.informational
          : MapTargetFeedbackStatus.available,
      costUnits: tile?.costUnits,
    );
  }

  RoutePlanView? _currentRoute(String unitId) {
    final route = interaction.route;
    if (route == null || route.unitId != unitId || route.target != coordinate) {
      return null;
    }
    return current(route.stamp) ? route : null;
  }

  ReachableView? _currentReachable(String unitId) {
    final reachable = interaction.reachable;
    if (reachable == null || reachable.unitId != unitId) return null;
    if (!current(reachable.stamp) || !reachable.canRetainTargeting(player)) {
      return null;
    }
    return reachable;
  }

  MapTargetFeedbackStatus get _routeStatus {
    if (interaction.movementPending) return MapTargetFeedbackStatus.pending;
    final rejection = interaction.movementError?.rejectionCode;
    if (interaction.selected == coordinate &&
        _blockedMoves.contains(rejection)) {
      return MapTargetFeedbackStatus.blocked;
    }
    if (interaction.movementError != null) {
      return MapTargetFeedbackStatus.informational;
    }
    return MapTargetFeedbackStatus.available;
  }

  MapTargetFeedbackView _attack(CombatState? combat) {
    const kind = MapTargetFeedbackKind.attack;
    if (!player.hasVisibleForeignTargetAt(coordinate)) {
      return feedback(MapTargetFeedbackKind.inspect);
    }
    if (combat == null) return feedback(kind);
    if (combat.loading || combat.commandPending) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (combat.failure != null || combat.lastExecution != null) {
      return feedback(kind);
    }
    if (!_currentCombatPreview(combat)) return feedback(kind);
    return feedback(kind, status: MapTargetFeedbackStatus.available);
  }

  bool _currentCombatPreview(CombatState combat) {
    final preview = combat.preview;
    if (preview == null || !current(preview.stamp)) return false;
    return preview.attackerUnitId == combat.attackerUnitId &&
        preview.defenderCoordinate == coordinate &&
        _disclosedCombatTarget(preview.target);
  }

  bool _disclosedCombatTarget(CombatTargetView target) => switch (target.kind) {
    CombatTargetKindView.city =>
      player.cityAt(coordinate)?.id == target.id &&
          player.cityAt(coordinate)?.ownerPlayerId != player.actorPlayerId,
    CombatTargetKindView.unit =>
      player
          .unitsAt(coordinate)
          .any(
            (unit) =>
                unit.id == target.id &&
                unit.ownerPlayerId != player.actorPlayerId,
          ),
  };

  MapTargetFeedbackView? _worker(VisibleUnitView unit) {
    final worker = interaction.worker;
    if (worker?.actionsOpen != true || worker?.unitId != unit.id) return null;
    if (coordinate != unit.coordinate) {
      return feedback(MapTargetFeedbackKind.inspect);
    }
    const kind = MapTargetFeedbackKind.worker;
    final options = worker!.options;
    if (options == null || !current(options.stamp)) return feedback(kind);
    if (options.unitId != unit.id || options.coordinate != coordinate) {
      return feedback(kind);
    }
    return _workerOptions(worker, options);
  }

  MapTargetFeedbackView _workerOptions(
    WorkerState worker,
    WorkerOptionsView options,
  ) {
    const kind = MapTargetFeedbackKind.worker;
    if (worker.commandPending) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (worker.failure != null) return feedback(kind);
    for (final option in options.improvements) {
      if (option.improvement == worker.previewedImprovement) {
        return feedback(
          kind,
          status: MapTargetFeedbackStatus.selected,
          turns: option.buildTurns,
        );
      }
    }
    final offered =
        options.improvements.isNotEmpty ||
        options.canAssign ||
        options.canBuildRoad;
    if (!offered && options.blockedImprovements.isNotEmpty) {
      return feedback(kind, status: MapTargetFeedbackStatus.blocked);
    }
    return feedback(
      kind,
      status: offered
          ? MapTargetFeedbackStatus.available
          : MapTargetFeedbackStatus.informational,
    );
  }
}

const _blockedMoves = {
  CommandRejectionCodeView.moveTargetIsForeignCityCenter,
  CommandRejectionCodeView.moveTargetOccupied,
  CommandRejectionCodeView.unitMovementCapacityInsufficient,
  CommandRejectionCodeView.movePathNotFound,
};
