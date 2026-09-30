part of 'protocol_query.dart';

/// Engine-owned eligibility and recipient-visible targets for attack selection.
final class AonwUnitAttackOptions {
  const AonwUnitAttackOptions({
    required this.supportsAttack,
    required this.canStartTargeting,
    required this.rejectionCode,
    required this.targets,
  });

  factory AonwUnitAttackOptions.fromJson(Object? source) {
    final value = readObject(source, 'unit attack options');
    requireKeys(value, const {
      'supportsAttack',
      'canStartTargeting',
      'rejectionCode',
      'targets',
    }, 'unit attack options');
    final supported = readBool(value['supportsAttack'], 'attack capability');
    final available = readBool(
      value['canStartTargeting'],
      'attack eligibility',
    );
    final raw = value['rejectionCode'];
    final rejection = raw == null
        ? null
        : AonwCommandRejectionCode.fromWire(readString(raw, 'attack blocker'));
    final targets = readList(
      value['targets'],
      'attack targets',
      (item, _) => AonwUnitAttackTarget.fromJson(item),
    );
    if (available != (rejection == null) ||
        (available && !supported) ||
        !_unitAttackBlockers.contains(rejection) ||
        (!available && targets.isNotEmpty)) {
      throw const FormatException('Inconsistent AoNW attack eligibility.');
    }
    final coordinates = <(int, int)>{};
    for (final target in targets) {
      if (!coordinates.add((target.coordinate.col, target.coordinate.row))) {
        throw const FormatException('Duplicate AoNW attack coordinate.');
      }
    }
    return AonwUnitAttackOptions(
      supportsAttack: supported,
      canStartTargeting: available,
      rejectionCode: rejection,
      targets: targets,
    );
  }

  final bool supportsAttack;
  final bool canStartTargeting;
  final AonwCommandRejectionCode? rejectionCode;
  final List<AonwUnitAttackTarget> targets;
}

final class AonwUnitAttackTarget {
  const AonwUnitAttackTarget({required this.coordinate, required this.target});

  factory AonwUnitAttackTarget.fromJson(Object? source) {
    final value = readObject(source, 'unit attack target');
    requireKeys(value, const {'coordinate', 'target'}, 'unit attack target');
    return AonwUnitAttackTarget(
      coordinate: AonwCoordinate.fromJson(value['coordinate']),
      target: AonwCombatTarget.fromJson(value['target']),
    );
  }

  final AonwCoordinate coordinate;
  final AonwCombatTarget target;
}

const _unitAttackBlockers = <AonwCommandRejectionCode?>{
  null,
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.stateRevisionOverflow,
  AonwCommandRejectionCode.attackerNotControlled,
  AonwCommandRejectionCode.attackerUnavailable,
  AonwCommandRejectionCode.attackerExhausted,
  AonwCommandRejectionCode.attackerOutOfBounds,
  AonwCommandRejectionCode.attackerCannotAttack,
  AonwCommandRejectionCode.unitDefinitionMissing,
};
