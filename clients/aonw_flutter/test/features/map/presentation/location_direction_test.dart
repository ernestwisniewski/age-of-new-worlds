import 'package:aonw_flutter/features/map/presentation/location_direction.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('directions follow the eight compass points on the hex map', () {
    final l10n = lookupAonwLocalizations(const Locale('en'));
    const origin = (col: 2, row: 2);
    const directions = <MapHexCoordinate, String>{
      origin: 'Here',
      (col: 2, row: 1): 'North',
      (col: 3, row: 1): 'Northeast',
      (col: 4, row: 2): 'East',
      (col: 3, row: 2): 'Southeast',
      (col: 2, row: 3): 'South',
      (col: 1, row: 2): 'Southwest',
      (col: 0, row: 2): 'West',
      (col: 1, row: 1): 'Northwest',
    };
    for (final entry in directions.entries) {
      expect(locationDirection(l10n, origin, entry.key), entry.value);
    }
  });

  test('an odd column shifts the adjacent row north in map space', () {
    final l10n = lookupAonwLocalizations(const Locale('pl'));
    const origin = (col: 3, row: 2);
    expect(
      locationDirection(l10n, origin, (col: 4, row: 2)),
      'Północny wschód',
    );
    expect(
      locationDirection(l10n, origin, (col: 2, row: 3)),
      'Południowy zachód',
    );
  });
}
