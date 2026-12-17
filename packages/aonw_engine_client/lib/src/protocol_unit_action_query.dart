part of 'protocol_query.dart';

/// Authoritative commands and movement scale for the currently selected unit.
final class AonwUnitActionOptionsResult extends AonwQueryResult {
  const AonwUnitActionOptionsResult({
    required this.stamp,
    required this.unitId,
    required this.canFortify,
    required this.canSkip,
    required this.canCancel,
    required this.canHeal,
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
  });

  factory AonwUnitActionOptionsResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, _unitActionOptionFields, 'unit action options');
    final scale = readUnsigned(
      value['movementUnitsPerPoint'],
      'movement scale',
    );
    if (scale == 0) {
      throw const FormatException('AoNW movement scale must be positive.');
    }
    final result = AonwUnitActionOptionsResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: readString(value['unitId'], 'unit action options unit id'),
      canFortify: readBool(value['canFortify'], 'fortification availability'),
      canSkip: readBool(value['canSkip'], 'skip availability'),
      canCancel: readBool(value['canCancel'], 'cancellation availability'),
      canHeal: readBool(value['canHeal'], 'unit healing capability'),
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
  final bool canSkip;
  final bool canCancel;
  final bool canHeal;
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
  'canSkip',
  'canCancel',
  'canHeal',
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
