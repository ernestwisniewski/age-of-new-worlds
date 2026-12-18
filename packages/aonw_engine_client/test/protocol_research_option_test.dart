import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('option ETA requires an explicit nullable forecast', () {
    final source = _option();
    expect(AonwResearchOption.fromJson(source).turnsRemaining, isNull);
    expect(
      () => AonwResearchOption.fromJson(source..remove('turnsRemaining')),
      throwsFormatException,
    );
  });

  test('option ETA preserves the complete positive engine range', () {
    for (final turns in [1, 17, 0xffffffff]) {
      expect(
        AonwResearchOption.fromJson({
          ..._option(),
          'turnsRemaining': turns,
        }).turnsRemaining,
        turns,
      );
    }
  });

  test(
    'option ETA rejects malformed forecasts without relaxing other fields',
    () {
      for (final invalid in <Object>[0, -1, 0x100000000, 1.5, '2', false]) {
        expect(
          () => AonwResearchOption.fromJson({
            ..._option(),
            'turnsRemaining': invalid,
          }),
          throwsFormatException,
        );
      }
      for (final key in _option().keys) {
        final missing = _option()..remove(key);
        expect(
          () => AonwResearchOption.fromJson(missing),
          throwsFormatException,
        );
      }
      expect(
        () => AonwResearchOption.fromJson({..._option(), 'localEta': 2}),
        throwsFormatException,
      );
    },
  );
}

Map<String, Object?> _option() => {
  'technologyId': 'agriculture',
  'availability': 'available',
  'effectiveCost': 12,
  'progress': 3,
  'turnsRemaining': null,
  'era': 'foundation',
  'effects': <Object?>[],
  'boosts': <Object?>[],
  'boostDiscountBasisPoints': 0,
  'prerequisites': <Object?>[],
  'blockedBy': <Object?>[],
  'unlocks': <Object?>[],
};
