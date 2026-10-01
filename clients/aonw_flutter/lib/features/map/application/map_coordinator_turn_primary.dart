part of 'map_coordinator.dart';

extension MapCoordinatorTurnPrimary on MapCoordinator {
  bool get hasPrimaryManualDecision {
    final current = _state;
    return !_disposed &&
        !readOnly &&
        current is GameSessionReady &&
        _primaryManualDecision(current).active;
  }

  Future<bool> _focusPrimaryTurnDecision(
    void Function(PendingTurnActionView)? onFocused,
  ) async {
    final current = _turnNavigationState();
    if (current == null) return true;
    if (current.interaction.city?.managementMode ==
        CityManagementMode.expansion) {
      cancelCityManagement();
      return false;
    }
    final decision = _primaryManualDecision(current);
    if (decision.active) {
      if (decision.target case final target?) onFocused?.call(target);
      return true;
    }
    return _restorePrimaryProduction(current, onFocused);
  }

  Future<bool> _restorePrimaryProduction(
    GameSessionReady current,
    void Function(PendingTurnActionView)? onFocused,
  ) async {
    if (current.interaction.researchFocused) return false;
    final pending = current.turnAction.pendingWork;
    final work = pending.view;
    final cityId = current.interaction.city?.cityId;
    if (pending.loading || work == null || cityId == null) return false;
    if (!_primaryWorkIsCurrent(current, work)) return false;
    if (current.interaction.production?.overlayOpen == true &&
        work.actions.length > 1) {
      return false;
    }
    final target = work.actions
        .whereType<PendingCityProductionTurnActionView>()
        .where((action) => action.cityId == cityId)
        .firstOrNull;
    if (target == null) return false;
    if (await _focusTurnAction(target)) onFocused?.call(target);
    return true;
  }
}

typedef _PrimaryTurnDecision = ({bool active, PendingTurnActionView? target});

_PrimaryTurnDecision _primaryManualDecision(GameSessionReady current) {
  for (final resolve in [
    _primaryFoundingDecision,
    _primaryMoveDecision,
    _primaryProjectedDecision,
    _primaryLocalDecision,
  ]) {
    final decision = resolve(current);
    if (decision.active) return decision;
  }
  return (active: false, target: null);
}

_PrimaryTurnDecision _primaryFoundingDecision(GameSessionReady current) {
  final founding = current.recipient.cityFoundingDraft;
  if (founding != null) {
    return (
      active: true,
      target: PendingUnitTurnActionView(
        unitId: founding.founderUnitId,
        coordinate: founding.center,
      ),
    );
  }
  if (current.interaction.city?.founderUnitId case final founder?) {
    return _primaryUnitDecision(current, founder);
  }
  return (active: false, target: null);
}

_PrimaryTurnDecision _primaryMoveDecision(GameSessionReady current) {
  if (current.interaction.route case final route?) {
    return _primaryUnitDecision(current, route.unitId);
  }
  return (active: false, target: null);
}

_PrimaryTurnDecision _primaryLocalDecision(GameSessionReady current) {
  final interaction = current.interaction;
  if (interaction.unitLogistics?.merchantSelection case final merchant?) {
    return _primaryUnitDecision(current, merchant.unitId);
  }
  if (interaction.attackTargeting case final attack?) {
    return _primaryUnitDecision(current, attack.unitId);
  }
  final combat = interaction.combat;
  if (combat != null && combat.lastExecution == null) {
    return _primaryUnitDecision(current, combat.attackerUnitId);
  }
  final worker = interaction.worker;
  if (worker != null &&
      (worker.actionsOpen || worker.previewedImprovement != null)) {
    return _primaryUnitDecision(current, worker.unitId);
  }
  final city = interaction.city;
  if (city?.managementMode != null && city?.cityId != null) {
    return _primaryCityDecision(current, city!.cityId!);
  }
  return (active: false, target: null);
}

_PrimaryTurnDecision _primaryProjectedDecision(GameSessionReady current) {
  final pending = current.recipient.pendingAction;
  if (_primaryPendingUnitId(pending) case final unitId?) {
    return _primaryUnitDecision(current, unitId);
  }
  if (_primaryPendingCityId(pending) case final cityId?) {
    return _primaryCityDecision(current, cityId);
  }
  return (active: false, target: null);
}

String? _primaryPendingUnitId(PendingActionView? pending) => switch (pending) {
  PendingAttackTargetingView(:final unitId) ||
  PendingWorkerActionSelectionView(:final unitId) ||
  PendingMerchantTradeRouteSelectionView(:final unitId) ||
  PendingMerchantMoveToCitySelectionView(:final unitId) ||
  PendingCommanderMergeSelectionView(:final unitId) => unitId,
  _ => null,
};

String? _primaryPendingCityId(PendingActionView? pending) => switch (pending) {
  PendingCityWorkedHexSelectionView(:final cityId) ||
  PendingCityExpansionSelectionView(:final cityId) => cityId,
  _ => null,
};

_PrimaryTurnDecision _primaryUnitDecision(
  GameSessionReady current,
  String unitId,
) {
  final unit = current.recipient.controlledUnitById(unitId);
  return (
    active: true,
    target: unit == null
        ? null
        : PendingUnitTurnActionView(
            unitId: unitId,
            coordinate: unit.coordinate,
          ),
  );
}

_PrimaryTurnDecision _primaryCityDecision(
  GameSessionReady current,
  String cityId,
) {
  final city = current.recipient.controlledCityById(cityId);
  return (
    active: true,
    target: city == null
        ? null
        : PendingCityProductionTurnActionView(
            cityId: cityId,
            coordinate: city.center,
          ),
  );
}

bool _primaryWorkIsCurrent(
  GameSessionReady current,
  PendingTurnActionsView work,
) =>
    work.canActivate &&
    work.actorPlayerId == current.recipient.actorPlayerId &&
    (
          work.stamp.revision,
          work.stamp.stateDigest,
          work.stamp.mapHash,
          work.stamp.rulesetHash,
        ) ==
        (
          current.recipient.stamp.revision,
          current.recipient.stamp.stateDigest,
          current.recipient.stamp.mapHash,
          current.recipient.stamp.rulesetHash,
        );
