import 'package:aonw_flutter/features/production/application/production_inspection_state.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_building_comparison.dart';
import 'package:aonw_flutter/features/production/presentation/production_comparison_controls.dart';
import 'package:aonw_flutter/features/production/read_model/production_details_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'production_banner_fixture.dart';
import 'production_catalog_fixture.dart';
import 'production_details_effects_fixture.dart';
import 'production_details_fixture.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: .5);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  test('comparison accepts only matching current unbuilt building details', () {
    final catalog = catalogOptions();
    const target = BuildingProductionTargetView('granary');
    final details = detailFixture(catalog, target);
    ProductionState inspected(
      ProductionDetailsView value, {
      ProductionTargetView focus = target,
    }) => ProductionState(
      cityId: catalog.cityId,
      options: catalog,
      catalogOpen: true,
      inspection: ProductionInspectionState(
        target: focus,
        correlationId: 5,
        loading: false,
        details: value,
      ),
    );
    expect(comparableBuilding(inspected(details)), same(details));
    expect(
      comparableBuilding(inspected(details).copyWith(catalogOpen: false)),
      isNull,
    );
    expect(
      comparableBuilding(inspected(details).copyWith(loading: true)),
      isNull,
    );
    expect(
      comparableBuilding(
        inspected(details, focus: const BuildingProductionTargetView('port')),
      ),
      isNull,
    );
    expect(
      comparableBuilding(
        inspected(
          ProductionDetailsView(
            stamp: testSessionStamp(stateDigest: 'another state'),
            cityId: catalog.cityId,
            option: details.option,
            effects: details.effects,
          ),
        ),
      ),
      isNull,
    );
    const built = BuildingProductionTargetView('housing');
    expect(
      comparableBuilding(
        inspected(detailFixture(catalog, built), focus: built),
      ),
      isNull,
    );
  });

  testWidgets(
    'comparison search uses translated names and leaves the catalog filter alone',
    (tester) async {
      final base = catalogOptions();
      final actions = <ProductionActionView>[];
      final options = ProductionOptionsView(
        stamp: base.stamp,
        cityId: base.cityId,
        currentTarget: null,
        investedProduction: 0,
        productionOverflow: 0,
        rushQuote: base.rushQuote,
        buildings: [
          ...base.buildings,
          for (final name in ['archive', 'market', 'barracks', 'library'])
            detailsOptions(BuildingProductionTargetView(name)).buildings.single,
        ],
        units: [],
        wonders: [],
        projects: [],
        specializations: [],
      );
      await tester.pumpWidget(
        bannerApp(
          options: options,
          modal: true,
          locale: 'pl',
          onAction: actions.add,
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(_key('production-search'), 'spich');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.help_outline).first);
      await _tap(tester, _key('compare-buildings'));
      final search = find.descendant(
        of: find.byType(ProductionComparisonControls),
        matching: find.byType(TextField),
      );
      await tester.enterText(search, 'workshop');
      await tester.pumpAndSettle();
      expect(_key('compare-building-workshop'), findsNothing);
      await tester.enterText(search, 'warsz');
      await tester.pumpAndSettle();
      expect(_key('compare-building-port'), findsNothing);
      await _tap(tester, _key('compare-building-workshop'));
      expect(find.byType(ProductionBuildingComparison), findsOneWidget);
      await _tap(tester, _key('close-production-details'));
      expect(
        tester.widget<TextField>(_key('production-search')).controller!.text,
        'spich',
      );
      expect(actions, isEmpty);
    },
  );

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(960, 720), 1.0),
  ]) {
    testWidgets(
      'compare and replace a candidate without placing an order at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final commands = <ProductionActionView>[];
        await tester.pumpWidget(
          bannerApp(
            options: catalogOptions(),
            modal: true,
            locale: 'pl',
            scale: scale,
            size: size,
            onAction: commands.add,
          ),
        );
        await tester.pumpAndSettle();
        await _tap(tester, find.byIcon(Icons.help_outline).first);
        await _tap(tester, _key('compare-buildings'));
        expect(_key('compare-building-housing'), findsNothing);
        expect(_key('compare-building-granary'), findsNothing);
        await _tap(tester, _key('compare-building-port'));
        final comparison = find.byType(ProductionBuildingComparison);
        expect(comparison, findsOneWidget);
        expect(find.text('PORÓWNANIE BUDYNKÓW'), findsOneWidget);
        await _tap(tester, _key('compare-buildings'));
        await _tap(tester, _key('compare-building-workshop'));
        final actual = tester.widget<ProductionBuildingComparison>(comparison);
        expect(
          (actual.reference.option.target as BuildingProductionTargetView)
              .building,
          'granary',
        );
        expect(
          (actual.candidate.option.target as BuildingProductionTargetView)
              .building,
          'workshop',
        );
        await _tap(tester, _key('end-building-comparison'));
        expect(comparison, findsNothing);
        await _tap(tester, _key('close-production-details'));
        expect(_key('production-modal'), findsOneWidget);
        expect(commands, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a fresh city catalog drops the pinned forecast', (tester) async {
    Widget app() => bannerApp(options: catalogOptions(), modal: true);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await _tap(tester, find.byIcon(Icons.help_outline).first);
    await _tap(tester, _key('compare-buildings'));
    await _tap(tester, _key('compare-building-port'));
    expect(find.byType(ProductionBuildingComparison), findsOneWidget);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(ProductionBuildingComparison), findsNothing);
    expect(_key('compare-buildings'), findsOneWidget);
  });
}
