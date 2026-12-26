import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/presentation/production_building_comparison.dart';
import 'package:aonw_flutter/features/production/read_model/production_details_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'production_catalog_fixture.dart';
import 'production_details_effects_fixture.dart';

void main() {
  testWidgets(
    'compares net changes, aligning matching rows despite a blocker',
    (tester) async {
      await tester.pumpWidget(
        _app(_building('granary'), _building('port', completed: _port)),
      );

      expect(find.text('Pinned'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);
      expect(find.text('18 prod.'), findsNWidgets(2));
      expect(find.text('About 6 turns'), findsNWidgets(2));
      expect(find.text('This building is unavailable.'), findsOneWidget);
      expect(find.bySemanticsLabel('Granary, Production, +2'), findsOneWidget);
      expect(find.bySemanticsLabel('Port, Production, -1'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Granary, Food deposited per turn, 0'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Port, Food deposited per turn, +3'),
        findsOneWidget,
      );
      expect(find.text('Controlled tile limit'), findsNothing);
      expect(
        tester.getTopLeft(find.text('+2')).dy,
        tester.getTopLeft(find.text('-1')).dy,
      );
      expect(
        tester.getTopLeft(find.text('Granary')).dx,
        lessThan(tester.getTopLeft(find.text('Port')).dx),
      );
    },
  );

  testWidgets('identical bonuses still appear for each building', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_building('granary'), _building('workshop')));
    expect(find.text('+2'), findsNWidgets(2));
    expect(find.text('requires Craftsmanship'), findsOneWidget);
    expect(find.text('This building is unavailable.'), findsNothing);
  });

  testWidgets('no change is shown once and completed buildings have no ETA', (
    tester,
  ) async {
    final current =
        (_building('granary').effects as BuildingProductionDetailsView).current;
    await tester.pumpWidget(
      _app(
        _building('granary', completed: current),
        _building('housing', completed: current),
      ),
    );
    expect(find.text('No resource change'), findsOneWidget);
    expect(find.text('Completed in this city'), findsOneWidget);
    expect(find.text('About 6 turns'), findsOneWidget);
    expect(find.text('This building is unavailable.'), findsNothing);
    expect(find.text('Production'), findsNothing);
  });

  testWidgets('only compares distinct buildings from a single city snapshot', (
    tester,
  ) async {
    final granary = _building('granary');
    final stamp = granary.stamp;
    for (final other in [
      _building('granary'),
      _building('port', cityId: 'other-city'),
      _building(
        'port',
        stamp: SessionStampView(
          revision: stamp.revision,
          mapHash: stamp.mapHash,
          rulesetHash: stamp.rulesetHash,
          stateDigest: 'different',
        ),
      ),
    ]) {
      await tester.pumpWidget(_app(granary, other));
      expect(find.text('Pinned'), findsNothing);
      expect(find.text('Granary'), findsNothing);
    }
  });

  testWidgets('stacks localized choices at 320px with 200% text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final locale in AonwLocalizations.supportedLocales) {
      await tester.pumpWidget(
        _app(
          _building('granary'),
          _building('workshop', completed: _port),
          locale: locale,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      final copy = tester
          .element(find.byType(ProductionBuildingComparison))
          .aonwL10n;
      expect(copy.localeName, locale.languageCode);
      expect(find.text(copy.cityContentName('granary')), findsOneWidget);
      expect(find.text(copy.cityContentName('workshop')), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(copy.productionComparisonCandidate)).dy,
        greaterThan(tester.getBottomLeft(find.text('+2')).dy),
      );
      expect(find.text('-1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

Widget _app(
  ProductionDetailsView a,
  ProductionDetailsView b, {
  Locale locale = const Locale('en'),
  double scale = 1,
}) => LocalizedTestApp(
  locale: locale,
  theme: AonwTheme.dark,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ProductionBuildingComparison(reference: a, candidate: b),
      ),
    ),
  ),
);

// Gross food and production deliberately differ from the final city outputs.
const _port = ProductionCityOutputView(
  grossYield: YieldValueView(food: 11, production: 8, gold: 2, defense: 0),
  foodDeposit: 7,
  production: 2,
  gold: 2,
  science: 1,
  maxControlledHexes: 4,
);

ProductionDetailsView _building(
  String id, {
  ProductionCityOutputView? completed,
  String? cityId,
  SessionStampView? stamp,
}) {
  final data = detailFixture(
    catalogOptions(),
    BuildingProductionTargetView(id),
  );
  final effects = data.effects as BuildingProductionDetailsView;
  return ProductionDetailsView(
    stamp: stamp ?? data.stamp,
    cityId: cityId ?? data.cityId,
    option: data.option,
    effects: BuildingProductionDetailsView(
      requirements: [],
      flatYield: effects.flatYield,
      riverYieldPerHex: effects.riverYieldPerHex,
      maxRiverApplications: 0,
      riverApplications: 0,
      sciencePerTurn: 0,
      maxControlledHexesDelta: 0,
      foodDepositBasisPoints: 10000,
      current: effects.current,
      completed: completed ?? effects.completed,
    ),
  );
}
