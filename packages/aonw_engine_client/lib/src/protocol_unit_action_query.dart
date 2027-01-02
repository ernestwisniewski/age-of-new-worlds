part of 'protocol_query.dart';

/// Authoritative actions, effective health and movement for a controlled unit.
final class AonwUnitActionOptionsResult extends AonwQueryResult {
  const AonwUnitActionOptionsResult({
    required this.stamp,
    required this.unitId,
    required this.canFortify,
    required this.canSkip,
    required this.canCancel,
    required this.canHeal,
    required this.hitPoints,
    required this.maximumHitPoints,
    required this.queuedMove,
    required this.fortifyRejectionCode,
    required this.skipRejectionCode,
    required this.cancelRejectionCode,
    required this.workerJobCancelRejectionCode,
    required this.workerAssignmentCancelRejectionCode,
    required this.isTurnSkipped,
    required this.hasCancelableOrder,
    required this.movementUnits,
    required this.maximumMovementUnits,
    required this.movementUnitsPerPoint,
    required this.attack,
    this.canPillageRoad = false,
    this.canRepairRoad = false,
    this.roadImpact,
    this.improvementImpact,
    this.supply,
    this.supplyMap,
  });

  factory AonwUnitActionOptionsResult.fromJson(Map<String, Object?> value) {
    final scale = _validateOptionsAndReadScale(value);
    final (current, maximum) = _selectedUnitHealth(value);
    final unitId = readString(value['unitId'], 'unit action options unit id');
    final (supply, supplyMap) = _selectedUnitSupply(value, unitId);
    final result = AonwUnitActionOptionsResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: unitId,
      canFortify: readBool(value['canFortify'], 'fortification availability'),
      canPillageRoad: readBool(value['canPillageRoad'], 'road pillage'),
      canRepairRoad: readBool(value['canRepairRoad'], 'road repair'),
      roadImpact: _readRoadImpact(value),
      improvementImpact: value.containsKey('improvementImpact')
          ? AonwImprovementImpact.fromJson(value['improvementImpact'])
          : null,
      canSkip: readBool(value['canSkip'], 'skip availability'),
      canCancel: readBool(value['canCancel'], 'cancellation availability'),
      canHeal: readBool(value['canHeal'], 'unit healing capability'),
      supply: supply,
      supplyMap: supplyMap,
      hitPoints: current,
      maximumHitPoints: maximum,
      queuedMove: value['queuedMove'] == null
          ? null
          : AonwQueuedUnitMove.fromJson(value['queuedMove']),
      fortifyRejectionCode: _routineActionRejection(value, 'fortify'),
      skipRejectionCode: _routineActionRejection(value, 'skip'),
      cancelRejectionCode: _routineActionRejection(value, 'cancel'),
      workerJobCancelRejectionCode: _workerCancellationRejection(
        value['workerJobCancelRejectionCode'],
        AonwCommandRejectionCode.workerJobNotActive,
      ),
      workerAssignmentCancelRejectionCode: _workerCancellationRejection(
        value['workerAssignmentCancelRejectionCode'],
        AonwCommandRejectionCode.workerAssignmentNotActive,
      ),
      isTurnSkipped: readBool(value['isTurnSkipped'], 'reversible skip'),
      hasCancelableOrder: readBool(
        value['hasCancelableOrder'],
        'cancelable order',
      ),
      movementUnits: readUnsigned(value['movementUnits'], 'movement units'),
      maximumMovementUnits: value['maximumMovementUnits'] == null
          ? null
          : readUnsigned(
              value['maximumMovementUnits'],
              'maximum movement units',
            ),
      movementUnitsPerPoint: scale,
      attack: AonwUnitAttackOptions.fromJson(value['attack']),
    );
    _validateUnitOrderFacts(result);
    return result;
  }

  final AonwSessionStamp stamp;
  final String unitId;
  final bool canFortify;
  final bool canPillageRoad;
  final bool canRepairRoad;

  /// Visible potential losses for pillage, exact gains for repair.
  final ({int cities, int units})? roadImpact;
  final AonwImprovementImpact? improvementImpact;
  bool get canPillageImprovement => improvementImpact?.repair == false;
  bool get canRepairImprovement => improvementImpact?.repair == true;
  final bool canSkip;
  final bool canCancel;
  final bool canHeal;
  final AonwArmySupply? supply;
  final AonwArmySupplyMap? supplyMap;
  final int? hitPoints;
  final int? maximumHitPoints;
  final AonwQueuedUnitMove? queuedMove;
  final AonwCommandRejectionCode? fortifyRejectionCode;
  final AonwCommandRejectionCode? skipRejectionCode;
  final AonwCommandRejectionCode? cancelRejectionCode;

  /// Each worker cancellation is available when its own blocker is null.
  final AonwCommandRejectionCode? workerJobCancelRejectionCode;
  final AonwCommandRejectionCode? workerAssignmentCancelRejectionCode;
  final bool isTurnSkipped;
  final bool hasCancelableOrder;
  final int movementUnits;
  final int? maximumMovementUnits;
  final int movementUnitsPerPoint;
  final AonwUnitAttackOptions attack;
}

int _validateOptionsAndReadScale(Map<String, Object?> value) {
  requireKeys(value, {
    ..._unitActionOptionFields,
    if (value['canPillageRoad'] == true || value['canRepairRoad'] == true)
      'roadImpact',
    if (value.containsKey('improvementImpact')) 'improvementImpact',
    if (value.containsKey('supply')) ...{'supply', 'supplyMap'},
  }, 'unit action options');
  final scale = readUnsigned(value['movementUnitsPerPoint'], 'movement scale');
  if (scale == 0) {
    throw const FormatException('AoNW movement scale must be positive.');
  }
  return scale;
}

({int cities, int units})? _readRoadImpact(Map<String, Object?> value) {
  if (!value.containsKey('roadImpact')) return null;
  final impact = readObject(value['roadImpact'], 'road impact');
  requireKeys(impact, const {'cities', 'units'}, 'road impact');
  final cities = readUnsigned(impact['cities'], 'road impact cities');
  final units = readUnsigned(impact['units'], 'road impact units');
  if (cities > 0xffffffff || units > 4096) {
    throw const FormatException('Road impact exceeds the supported range.');
  }
  return (cities: cities, units: units);
}

(AonwArmySupply?, AonwArmySupplyMap?) _selectedUnitSupply(
  Map<String, Object?> value,
  String unitId,
) {
  if (!value.containsKey('supply')) return (null, null);
  final supply = AonwArmySupply.fromJson(value['supply']);
  final map = AonwArmySupplyMap.fromJson(value['supplyMap'])
    ..validateSupply(supply, unitId: unitId);
  return (supply, map);
}

(int?, int?) _selectedUnitHealth(Map<String, Object?> value) {
  final current = value['hitPoints'];
  final maximum = value['maximumHitPoints'];
  if (current == null && maximum == null) return (null, null);
  final hp = readUnsigned(current, 'unit hit points');
  final limit = readUnsigned(maximum, 'unit maximum hit points');
  if (hp == 0 || hp > limit || limit > 0xffffffff) {
    throw const FormatException('Invalid AoNW selected unit health.');
  }
  return (hp, limit);
}

AonwCommandRejectionCode? _routineActionRejection(
  Map<String, Object?> value,
  String action,
) {
  final availableKey = 'can${action[0].toUpperCase()}${action.substring(1)}';
  final available = readBool(value[availableKey], '$action availability');
  final raw = value['${action}RejectionCode'];
  final rejection = raw == null
      ? null
      : AonwCommandRejectionCode.fromWire(readString(raw, '$action blocker'));
  if (available != (rejection == null)) {
    throw FormatException('Inconsistent AoNW $action availability.');
  }
  final allowed =
      _routineUnitActionBlockers.contains(rejection) ||
      (action == 'fortify' && rejection == AonwCommandRejectionCode.unitBusy) ||
      (action == 'cancel' &&
          rejection == AonwCommandRejectionCode.unitDefinitionMissing);
  if (!allowed) throw FormatException('Unrelated AoNW $action blocker.');
  return rejection;
}

const _unitActionOptionFields = {
  'type',
  'stamp',
  'unitId',
  'canFortify',
  'canPillageRoad',
  'canRepairRoad',
  'canSkip',
  'canCancel',
  'canHeal',
  'hitPoints',
  'maximumHitPoints',
  'queuedMove',
  'fortifyRejectionCode',
  'skipRejectionCode',
  'cancelRejectionCode',
  'workerJobCancelRejectionCode',
  'workerAssignmentCancelRejectionCode',
  'isTurnSkipped',
  'hasCancelableOrder',
  'movementUnits',
  'maximumMovementUnits',
  'movementUnitsPerPoint',
  'attack',
};

const _routineUnitActionBlockers = <AonwCommandRejectionCode?>{
  null,
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.unitNotControlled,
  AonwCommandRejectionCode.stateRevisionOverflow,
};
