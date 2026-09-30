import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('preserves engine target order and unit/city identities', () {
    final result = AonwUnitAttackOptions.fromJson(_options());
    expect(result.canStartTargeting, isTrue);
    expect(result.supportsAttack, isTrue);
    expect(result.rejectionCode, isNull);
    expect(result.targets.map((value) => value.coordinate.col), [2, 1]);
    expect((result.targets[0].target as AonwUnitCombatTarget).unitId, 'enemy');
    expect((result.targets[1].target as AonwCityCombatTarget).cityId, 'city');
    expect(() => result.targets.clear(), throwsUnsupportedError);
  });

  test('eligible attackers may have no visible legal targets', () {
    final result = AonwUnitAttackOptions.fromJson({
      ..._options(),
      'targets': <Object?>[],
    });
    expect(result.canStartTargeting, isTrue);
    expect(result.targets, isEmpty);
  });

  test(
    'static support stays separate from exhausted and inactive blockers',
    () {
      for (final supported in [false, true]) {
        for (final blocker in [
          'attacker_exhausted',
          'turn_player_not_active',
        ]) {
          final result = AonwUnitAttackOptions.fromJson({
            'supportsAttack': supported,
            'canStartTargeting': false,
            'rejectionCode': blocker,
            'targets': <Object?>[],
          });
          expect(result.supportsAttack, supported);
          expect(result.canStartTargeting, isFalse);
          expect(result.rejectionCode!.wireCode, blocker);
        }
      }
    },
  );

  test('explicit blockers fail closed without inventing available targets', () {
    for (final code in [
      'match_finished',
      'turn_player_not_active',
      'state_revision_overflow',
      'attacker_not_controlled',
      'attacker_unavailable',
      'attacker_exhausted',
      'attacker_out_of_bounds',
      'attacker_cannot_attack',
      'unit_definition_missing',
    ]) {
      final result = AonwUnitAttackOptions.fromJson({
        'supportsAttack': true,
        'canStartTargeting': false,
        'rejectionCode': code,
        'targets': <Object?>[],
      });
      expect(result.canStartTargeting, isFalse);
      expect(result.rejectionCode!.wireCode, code);
    }
  });

  test('every nested field is required and additional fields are rejected', () {
    for (final field in _options().keys) {
      expect(
        () => AonwUnitAttackOptions.fromJson(_options()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
    expect(
      () => AonwUnitAttackOptions.fromJson({..._options(), 'attack': 5}),
      throwsFormatException,
    );
    for (final field in _target().keys) {
      expect(
        () => AonwUnitAttackTarget.fromJson(_target()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
    expect(
      () => AonwUnitAttackTarget.fromJson({..._target(), 'distance': 1}),
      throwsFormatException,
    );
  });

  test('rejects bad scalar types and inconsistent attack eligibility', () {
    for (final values in [
      {'supportsAttack': 'true'},
      {'supportsAttack': null},
      {'supportsAttack': false},
      {'canStartTargeting': 'true'},
      {'canStartTargeting': false},
      {'rejectionCode': 'attacker_exhausted'},
      {'rejectionCode': 1},
      {'rejectionCode': 'future_blocker'},
      {'targets': null},
      {'targets': <String, Object?>{}},
      {'canStartTargeting': false, 'rejectionCode': 'attacker_exhausted'},
      {
        'canStartTargeting': false,
        'rejectionCode': 'move_path_not_found',
        'targets': <Object?>[],
      },
      {
        'canStartTargeting': false,
        'rejectionCode': 'attacker_not_found',
        'targets': <Object?>[],
      },
    ]) {
      expect(
        () => AonwUnitAttackOptions.fromJson({..._options(), ...values}),
        throwsFormatException,
        reason: '$values',
      );
    }
  });

  test('rejects duplicate coordinates and malformed target variants', () {
    for (final targets in [
      [_target(), _target()],
      [
        {
          ..._target(),
          'coordinate': {'col': 2, 'row': 0.5},
        },
      ],
      [
        {
          ..._target(),
          'target': {'type': 'army', 'unitId': 'enemy'},
        },
      ],
      [
        {
          ..._target(),
          'target': {'type': 'unit'},
        },
      ],
      [
        {
          ..._target(),
          'target': {'type': 'unit', 'unitId': 'enemy', 'owner': 'x'},
        },
      ],
    ]) {
      expect(
        () =>
            AonwUnitAttackOptions.fromJson({..._options(), 'targets': targets}),
        throwsFormatException,
      );
    }
  });
}

Map<String, Object?> _options() => {
  'supportsAttack': true,
  'canStartTargeting': true,
  'rejectionCode': null,
  'targets': [
    _target(),
    {
      'coordinate': {'col': 1, 'row': 3},
      'target': {'type': 'city', 'cityId': 'city'},
    },
  ],
};

Map<String, Object?> _target() => {
  'coordinate': {'col': 2, 'row': 3},
  'target': {'type': 'unit', 'unitId': 'enemy'},
};
