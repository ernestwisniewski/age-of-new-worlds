import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_worked_tiles.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'city_economy_fixture.dart';

void main() {
  const change = CityWorkedChange(
    pinned: true,
    food: 3,
    production: -2,
    gold: 0,
    science: 1,
    defense: -1,
  );
  testWidgets(
    'confirmed assignment announces signed changes separately from the current balance',
    (tester) async {
      await tester.pumpWidget(_app(change));
      expect(find.text('Przypięto pole'), findsOneWidget);
      expect(find.text('Żywność +3'), findsOneWidget);
      expect(find.text('Produkcja -2'), findsOneWidget);
      expect(find.text('Nauka +1'), findsOneWidget);
      expect(find.text('Obrona -1'), findsOneWidget);
      expect(find.text('Złoto 0'), findsNothing);
      expect(find.textContaining('Liczby na polach'), findsOneWidget);
      expect(find.byKey(const ValueKey('city-turn-income')), findsOneWidget);
      final announcement = find.byKey(const ValueKey('worked-tile-change'));
      expect(
        tester.widget<Semantics>(announcement).properties.liveRegion,
        isTrue,
      );
      await tester.pumpWidget(_app(null));
      expect(announcement, findsNothing);
    },
  );
  testWidgets(
    'unpinning can leave income unchanged when automatic assignment takes over',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const CityWorkedChange(
            pinned: false,
            food: 0,
            production: 0,
            gold: 0,
            science: 0,
            defense: 0,
          ),
        ),
      );
      expect(find.text('Odpięto pole'), findsOneWidget);
      expect(find.text('Bilans miasta bez zmian'), findsOneWidget);
    },
  );
  testWidgets('large text wraps the change summary without hiding the signs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final locale in ['pl', 'en', 'nl', 'fr', 'de', 'es']) {
      await tester.pumpWidget(_app(change, locale: locale, scale: 2));
      expect(find.textContaining('-2'), findsOneWidget);
      expect(find.textContaining('+3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

Widget _app(
  CityWorkedChange? change, {
  String locale = 'pl',
  double scale = 1,
}) {
  final city = testCityInspectionView();
  final worked = city.workedHexes;
  final inspection = CityInspectionView(
    economy: city.economy,
    expansion: city.expansion,
    workedHexes: CityWorkedHexOptionsView(
      stamp: worked.stamp,
      cityId: worked.cityId,
      center: worked.center,
      controlledHexes: worked.controlledHexes,
      availableHexes: worked.availableHexes,
      effectiveHexes: worked.effectiveHexes,
      selectedHexes: change?.pinned == true ? worked.effectiveHexes : const [],
      limit: worked.limit,
    ),
    cityYield: CityYieldView(
      stamp: worked.stamp,
      cityId: worked.cityId,
      total: city.cityYield.total,
      contributions: [
        CityYieldContributionView(
          kind: CityYieldContributionKindView.population,
          coordinate: worked.effectiveHexes.first,
          value: city.cityYield.total,
        ),
      ],
    ),
  );
  return economyTestApp(
    locale: locale,
    scale: scale,
    child: SingleChildScrollView(
      child: CityWorkedTiles(inspection: inspection, change: change),
    ),
  );
}
