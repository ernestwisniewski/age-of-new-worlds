import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('requires every current merchant metadata field', () {
    for (final field in [
      'movementUnitsPerPoint',
      'merchantRouteAvailability',
      'merchantTravelAvailability',
    ]) {
      expect(
        () => AonwQueryResult.fromJson(_options()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
  });

  test('rejects unknown availability and invalid movement scale', () {
    for (final field in [
      'merchantRouteAvailability',
      'merchantTravelAvailability',
    ]) {
      for (final value in [null, 1, 'locallyGuessed']) {
        expect(
          () => AonwQueryResult.fromJson(_options()..[field] = value),
          throwsFormatException,
        );
      }
    }
    for (final scale in [null, 0, -1, 1.5, '2', 0x100000000]) {
      expect(
        () => AonwQueryResult.fromJson(
          _options()..['movementUnitsPerPoint'] = scale,
        ),
        throwsFormatException,
      );
    }
  });

  test('requires positive native ETA without estimating client timing', () {
    for (final turns in [null, 0, -1, 1.5, '2', 0x100000000]) {
      expect(
        () => AonwMerchantDestinationOption.fromJson({
          'cityId': 'city-b',
          'totalCostUnits': 9,
          'estimatedTurns': turns,
        }),
        throwsFormatException,
      );
    }
    expect(
      () => AonwMerchantDestinationOption.fromJson({
        'cityId': 'city-b',
        'totalCostUnits': 9,
      }),
      throwsFormatException,
    );
    final candidate = AonwMerchantDestinationOption.fromJson({
      'cityId': 'city-b',
      'totalCostUnits': 9,
      'estimatedTurns': 7,
    });
    expect(candidate.estimatedTurns, 7);
  });

  test('parses every blocked reason and preserves read-only candidates', () {
    for (final availability in AonwMerchantActionAvailability.values) {
      final result =
          AonwQueryResult.fromJson(
                _options()
                  ..['merchantRouteAvailability'] = availability.name
                  ..['merchantTravelAvailability'] = availability.name,
              )
              as AonwUnitLogisticsOptionsResult;
      expect(result.merchantRouteAvailability, availability);
      expect(result.merchantTravelAvailability, availability);
      expect(result.merchantRouteDestinations.single.estimatedTurns, 3);
      expect(
        () => result.merchantRouteDestinations.clear(),
        throwsUnsupportedError,
      );
    }
  });
}

Map<String, Object?> _options() => {
  'type': 'unitLogisticsOptions',
  'stamp': {
    'revision': 9,
    'stateDigest': 'a' * 64,
    'mapHash': 'b' * 64,
    'rulesetHash': 'c' * 64,
  },
  'unitId': 'merchant-1',
  'movementUnitsPerPoint': 2,
  'merchantRouteAvailability': 'available',
  'merchantTravelAvailability': 'matchFinished',
  'autoExplore': null,
  'merchantRouteDestinations': [
    {'cityId': 'city-b', 'totalCostUnits': 9, 'estimatedTurns': 3},
  ],
  'merchantTravelDestinations': const <Object?>[],
  'detachments': const <Object?>[],
};
