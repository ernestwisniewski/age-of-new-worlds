import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/assets/sprite_animation_adjustments.dart';
import 'package:aonw_flutter/features/cities/presentation/city_development.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_copy.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_growth.dart';
import 'package:aonw_flutter/features/cities/presentation/city_growth_warning.dart';
import 'package:aonw_flutter/features/cities/presentation/city_turn_overview.dart';
import 'package:aonw_flutter/features/cities/presentation/city_worked_tiles.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../map/presentation/widgets/map_city_order_fixture.dart';
import '../../map/presentation/widgets/map_selection_toolbar_fixture.dart';
import 'city_economy_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await SpriteAnimationAdjustments.load();
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });

  testWidgets('stability and empty deposits give different advice', (
    tester,
  ) async {
    for (final issue in CityGrowthIssue.values) {
      final growth = _growth(halted: issue == CityGrowthIssue.stability);
      await tester.pumpWidget(_details(growth));
      final copy = CityEconomyCopy.of(
        tester.element(find.byType(CityEconomyGrowth)),
      );
      expect(find.text(copy.text(issue.hint)), findsOneWidget);
      expect(find.byType(CityGrowthWarning), findsOneWidget);
      expect(find.text(copy.text(CityEconomyText.estimateHint)), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('positive deposits without a forecast never imply a shortage', (
    tester,
  ) async {
    final growth = _growth(deposit: 1);
    await tester.pumpWidget(_details(growth));
    expect(find.text('Growth estimate unavailable'), findsOneWidget);
    expect(find.byType(CityGrowthWarning), findsNothing);
    expect(find.text('No growth at the current rate'), findsNothing);
    expect(find.textContaining('The estimate assumes'), findsNothing);
  });

  testWidgets('a supplied estimate wins when existing stores cover growth', (
    tester,
  ) async {
    for (final growth in [
      _growth(stored: 19, turns: 1),
      _growth(stored: 19, turns: 1, halted: true),
      _growth(deposit: 8, turns: 2),
    ]) {
      await tester.pumpWidget(_details(growth));
      final copy = CityEconomyCopy.of(
        tester.element(find.byType(CityEconomyGrowth)),
      );
      expect(
        find.text(copy.l10n.cityEconomyGrowthTurns(growth.estimatedTurns!)),
        findsOneWidget,
      );
      expect(find.byType(CityGrowthWarning), findsNothing);
      expect(
        find.text(copy.text(CityEconomyText.estimateHint)),
        findsOneWidget,
      );
    }
  });

  testWidgets('growth colors agree across development and economy', (
    tester,
  ) async {
    for (final (growth, color) in [
      (_growth(halted: true), AonwColorTokens.warning),
      (_growth(), AonwColorTokens.warning),
      (_growth(deposit: 1), AonwColorTokens.textSecondary),
      (_growth(stored: 19, turns: 1, halted: true), AonwColorTokens.success),
    ]) {
      for (final widget in [
        CityEconomyGrowth(growth: growth),
        CityDevelopment(
          economy: detailedEconomy(growth: growth),
          options: null,
        ),
      ]) {
        await tester.pumpWidget(
          economyTestApp(child: SingleChildScrollView(child: widget)),
        );
        final bar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(bar.color, color);
      }
    }
  });

  testWidgets('compact warnings explain the remedy and clear on refresh', (
    tester,
  ) async {
    Widget overview(CityGrowthDetailsView? growth) => economyTestApp(
      child: CityTurnOverview(
        queue: null,
        current: null,
        economy: growth == null ? null : detailedEconomy(growth: growth),
      ),
    );
    for (final issue in CityGrowthIssue.values) {
      await tester.pumpWidget(
        overview(_growth(halted: issue == CityGrowthIssue.stability)),
      );
      final copy = CityEconomyCopy.of(
        tester.element(find.byType(CityGrowthWarning)),
      );
      expect(find.text(copy.text(issue.short)), findsOneWidget);
      final message = copy.text(issue.hint);
      expect(find.byTooltip(message), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(message))),
        findsOneWidget,
      );
    }
    for (final growth in [
      _growth(deposit: 1),
      _growth(stored: 19, turns: 1),
      null,
    ]) {
      await tester.pumpWidget(overview(growth));
      expect(find.byType(CityGrowthWarning), findsNothing);
    }
  });

  testWidgets('worked tiles only suggest assignments when residents can work', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final (issue, limit, visible) in [
      (CityGrowthIssue.food, 2, true),
      (CityGrowthIssue.food, 0, false),
      (CityGrowthIssue.stability, 0, true),
    ]) {
      final city = _city(
        _growth(halted: issue == CityGrowthIssue.stability),
        limit: limit,
      );
      await tester.pumpWidget(
        economyTestApp(
          locale: 'pl',
          scale: 2,
          child: SingleChildScrollView(
            child: CityWorkedTiles(inspection: city.cityInspection!),
          ),
        ),
      );
      final copy = CityEconomyCopy.of(
        tester.element(find.byType(CityWorkedTiles)),
      );
      final hint = find.text(copy.text(issue.hint));
      if (visible) {
        await tester.ensureVisible(hint);
        await tester.pumpAndSettle();
        expect(hint.hitTestable(), findsOneWidget);
      } else {
        expect(hint, findsNothing);
        expect(find.byType(CityGrowthWarning), findsNothing);
      }
      expect(tester.takeException(), isNull);
    }
  });

  for (final locale in ['pl', 'de', 'en', 'fr', 'es', 'nl']) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final issue in CityGrowthIssue.values) {
        testWidgets(
          '$locale at 320px × $scale shows both production and ${issue.name} warning',
          (tester) async {
            final fixture = _city(
              _growth(halted: issue == CityGrowthIssue.stability),
            );
            await fixture.pump(
              tester,
              hasMenu: true,
              size: const Size(320, 568),
              locale: Locale(locale),
              textScale: scale,
            );
            final overview = tester.getRect(_key('city-turn-overview'));
            final progress = tester.getRect(_key('city-production-progress'));
            expect(progress.top, greaterThanOrEqualTo(overview.top));
            expect(progress.bottom, lessThanOrEqualTo(overview.bottom));
            final warning = _key('city-growth-warning');
            expect(warning, findsOneWidget);
            expect(
              tester.getRect(warning).bottom,
              lessThanOrEqualTo(overview.bottom),
            );
            final label = CityEconomyCopy.of(
              tester.element(warning),
            ).text(issue.short);
            expect(find.text(label).hitTestable(), findsOneWidget);
            expect(_key('open-production').hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}

Finder _key(String value) => find.byKey(ValueKey(value));

SelectionToolbarFixture _city(CityGrowthDetailsView growth, {int limit = 2}) {
  final fixture = cityOrderFixture(limit: limit);
  final inspection = fixture.cityInspection!;
  return SelectionToolbarFixture(
    ToolbarSelectionSample.city,
    cityInspection: CityInspectionView(
      economy: detailedEconomy(
        cityId: inspection.economy.cityId,
        growth: growth,
      ),
      expansion: inspection.expansion,
      cityYield: inspection.cityYield,
      workedHexes: inspection.workedHexes,
    ),
    cityQueue: fixture.cityQueue,
    productionOverview: fixture.productionOverview,
  );
}

Widget _details(CityGrowthDetailsView growth) => economyTestApp(
  child: SingleChildScrollView(child: CityEconomyGrowth(growth: growth)),
);

CityGrowthDetailsView _growth({
  bool halted = false,
  int? turns,
  int stored = 3,
  int deposit = 0,
}) => CityGrowthDetailsView(
  storedFood: stored,
  growthCost: 19,
  populationUpkeep: 4,
  netFood: halted ? 5 : deposit,
  foodAfterBuildings: deposit,
  stabilityFoodBonus: 0,
  foodDeposit: deposit,
  growthHalted: halted,
  estimatedTurns: turns,
);
