import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  const details = {
    'population': 2,
    'storedFood': 0,
    'maxHexes': 5,
    'territoryRadius': 1,
    'workedHexes': <Object?>[],
    'buildings': <Object?>[],
    'wonders': <Object?>[],
    'productionQueue': null,
    'productionOverflow': 0,
    'specialization': null,
    'preferredExpansionHex': null,
  };

  test('road connection is optional and carries authoritative amounts', () {
    expect(AonwOwnedCityDetails.fromJson(details).roadConnection, isNull);
    final city = AonwOwnedCityDetails.fromJson({
      ...details,
      'roadConnection': {'gold': 3, 'supply': 2},
    });
    expect(city.roadConnection, (gold: 3, supply: 2));
  });

  test('rejects malformed or incomplete road details', () {
    for (final invalid in [
      null,
      {'gold': 1},
      {'gold': 1, 'supply': -1},
      {'gold': '1', 'supply': 1},
      {'gold': 1, 'supply': 1, 'cities': <Object?>[]},
    ]) {
      expect(
        () => AonwOwnedCityDetails.fromJson({
          ...details,
          'roadConnection': invalid,
        }),
        throwsFormatException,
      );
    }
  });
}
