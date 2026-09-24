import 'package:aonw_engine_client/src/protocol_activity_values.dart';
import 'package:aonw_engine_client/src/protocol_event.dart';
import 'package:test/test.dart';

void main() {
  test('keeps the recorded identity and name after removal from the map', () {
    final record = AonwActivityRecord.fromJson(_record());
    expect(record.sequence, 17);
    expect(record.revision, 90);
    expect(record.turn, 8);
    expect(record.category, AonwActivityCategory.combat);
    expect(record.subjects.units.single.name, 'Recorded warrior');
    expect(record.subjects.units.single.coordinate.col, 2);
    expect(record.event, isA<AonwUnitKilledEvent>());
    expect(() => record.subjects.units.clear(), throwsUnsupportedError);
  });

  test(
    'strict context rejects unknown, duplicate, excessive or malformed values',
    () {
      final invalid = <Map<String, Object?>>[
        {..._record(), 'sequence': 0},
        {..._record(), 'turn': -1},
        {..._record(), 'category': 'private'},
        {..._record(), 'extra': true},
        {
          ..._record(),
          'subjects': {
            'units': [_unit(), _unit()],
            'cities': <Object?>[],
          },
        },
        {
          ..._record(),
          'subjects': {
            'units': List.generate(4, (i) => {..._unit(), 'id': 'unit-$i'}),
            'cities': <Object?>[],
          },
        },
        {
          ..._record(),
          'subjects': {
            'units': [
              {..._unit(), 'ownerPlayerId': ''},
            ],
            'cities': <Object?>[],
          },
        },
        {
          ..._record(),
          'subjects': {
            'units': [
              {
                ..._unit(),
                'coordinate': {'col': -1, 'row': 0},
              },
            ],
            'cities': <Object?>[],
          },
        },
        {
          ..._record(),
          'subjects': {
            'units': [
              {..._unit(), 'orders': <Object?>[]},
            ],
            'cities': <Object?>[],
          },
        },
      ];
      for (final value in invalid) {
        expect(() => AonwActivityRecord.fromJson(value), throwsFormatException);
      }
    },
  );
}

Map<String, Object?> _record() => {
  'sequence': 17,
  'revision': 90,
  'turn': 8,
  'category': 'combat',
  'subjects': {
    'units': [_unit()],
    'cities': <Object?>[],
  },
  'event': {
    'type': 'unitKilled',
    'attackerUnitId': 'attacker',
    'target': {'type': 'unit', 'unitId': 'removed'},
    'subjectUnitId': 'removed',
  },
};

Map<String, Object?> _unit() => {
  'id': 'removed',
  'ownerPlayerId': 'player-1',
  'kind': 'warrior',
  'name': 'Recorded warrior',
  'coordinate': {'col': 2, 'row': 3},
};
