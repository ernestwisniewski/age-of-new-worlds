import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_development.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_output_chart.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../../production/presentation/production_banner_fixture.dart';
import 'city_economy_fixture.dart';
import 'city_summary_fixture.dart';

final _toggle = find.byKey(const ValueKey('toggle-city-yield-charts'));

void main() {
  testWidgets(
    'a city comparison uses net totals and signed sources without issuing a command',
    (tester) async {
      await tester.pumpWidget(economyTestApp(child: _panel()));
      expect(find.text('Growth in 2 turns at this rate'), findsOneWidget);
      expect(find.text('Food 3 / 19'), findsOneWidget);
      expect(find.text('Stored food: 3/19'), findsNothing);
      expect(find.text('Workshop · About 11 turns'), findsOneWidget);
      expect(find.text('37 / 100 production'), findsOneWidget);
      expect(find.byType(CityOutputChart), findsNothing);
      final bars = tester.widgetList<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bars.map((bar) => bar.value), [3 / 19, .37]);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      final charts = tester.widgetList<CityOutputChart>(
        find.byType(CityOutputChart),
      );
      expect(charts.map((chart) => chart.total), [8, 12]);
      expect(find.text('Science cap adjustment'), findsOneWidget);
      expect(find.text('-3'), findsOneWidget);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(find.byType(CityOutputChart), findsNothing);
    },
  );

  testWidgets('foreign and different city snapshots cannot expose production', (
    tester,
  ) async {
    await tester.pumpWidget(economyTestApp(child: _panel()));
    final l10n = tester.element(find.byType(CityPanel)).aonwL10n;
    final worked = find.textContaining(l10n.cityText('workedHexes'));
    expect(worked, findsOneWidget);
    for (final panel in [
      _panel(owned: false),
      _panel(economyCityId: 'other'),
    ]) {
      await tester.pumpWidget(economyTestApp(child: panel));
      expect(find.byType(CityDevelopment), findsNothing);
      expect(worked, findsNothing);
      expect(find.text(l10n.cityText('cityYield')), findsNothing);
    }
    await tester.pumpWidget(
      economyTestApp(
        child: CityDevelopment(
          economy: detailedEconomy(cityId: 'other'),
          options: bannerOptions(),
        ),
      ),
    );
    expect(find.textContaining('Workshop'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('a continuous project has no completion progress bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      economyTestApp(child: _panel(options: bannerOptions(project: true))),
    );
    expect(find.textContaining('Continuous project'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      testWidgets(
        'charts and long inspection titles fit $language at 200% on $size',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          Widget app(Widget child) =>
              economyTestApp(locale: language, scale: 2, child: child);
          await tester.pumpWidget(app(_panel()));
          await tester.ensureVisible(_toggle);
          await tester.pumpAndSettle();
          await tester.tap(_toggle);
          await tester.pumpAndSettle();
          expect(find.byType(CityOutputChart), findsNWidgets(2));
          final deduction = find.text('-3');
          await tester.ensureVisible(deduction);
          await tester.pumpAndSettle();
          expect(deduction.hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);

          var closed = false;
          await tester.pumpWidget(
            app(
              CityEconomyPanel(
                cityName: 'Saint-Remy-en-Bouzemont-Saint-Genest-et-Isson',
                economy: detailedEconomy(),
                onClose: () => closed = true,
              ),
            ),
          );
          final l10n = tester.element(find.byType(CityEconomyPanel)).aonwL10n;
          final output = find.text(
            l10n.cityEconomyText('projectOutput'),
            skipOffstage: false,
          );
          await tester.ensureVisible(output);
          await tester.pumpAndSettle();
          expect(output.hitTestable(), findsOneWidget);
          final close = find.byKey(
            const ValueKey('close-city-economy'),
            skipOffstage: false,
          );
          await tester.ensureVisible(close);
          await tester.pumpAndSettle();
          await tester.tap(close);
          expect(closed, isTrue);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

CityPanel _panel({
  bool owned = true,
  String economyCityId = 'preview-city',
  ProductionOptionsView? options,
}) {
  final base = testCityInspectionView();
  void unexpected() => fail('Inspecting the city must not issue a command.');
  return CityPanel(
    city: summaryCity(owned: owned),
    owner: summaryOwner,
    productionOptions: options ?? bannerOptions(),
    state: CityState(
      cityId: 'preview-city',
      inspection: CityInspectionView(
        economy: detailedEconomy(cityId: economyCityId),
        cityYield: base.cityYield,
        workedHexes: base.workedHexes,
        expansion: base.expansion,
      ),
    ),
    showManagementActions: false,
    showInspectionActions: false,
    enabled: false,
    onToggleFoundingHex: (_) => unexpected(),
    onConfirmFounding: unexpected,
    onCancelFounding: unexpected,
    onStartManagement: (_) => unexpected(),
    onCancelManagement: unexpected,
  );
}
