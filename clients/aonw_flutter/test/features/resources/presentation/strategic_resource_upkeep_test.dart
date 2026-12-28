import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_details.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_pill.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:aonw_flutter/features/resources/presentation/strategic_resource_panel.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'resource_test_fixture.dart';

void main() {
  test(
    'summary keeps demand separate from the projected net and coverage',
    () async {
      final text = await AonwLocalizations.delegate.load(const Locale('en'));
      for (final (player, demand, net, coverage) in [
        (_player(demand: 3, free: 6, turns: 3), '-3', '-2', '3 turns'),
        (_player(demand: 1, free: 0, turns: null), '-1', '0', 'Stable'),
        (_player(demand: 3, free: 0, turns: 0, gap: 2), '-3', '-2', '0 turns'),
      ]) {
        final rows = resourceDetails(player, ResourcePopup.resources, text);
        final values = {for (final row in rows) row.label: row.value};
        expect(values['Oil · Tank fuel / turn'], demand);
        expect(values['Oil · Net / turn'], net);
        expect(values['Oil · Fuel coverage'], coverage);
        expect(
          values['Oil · Shortfall next turn'],
          coverage == '0 turns' ? '2' : null,
        );
        expect(values['Aluminium · Fuel coverage'], isNull);
      }
    },
  );

  testWidgets('fuel alone warns through the existing resource pill', (
    tester,
  ) async {
    final player = _player(demand: 3, free: 0, turns: 0, gap: 2);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: ResourceStrip(player: player, open: null, onOpen: (_) {}),
        ),
      ),
    );
    final warning = tester
        .widget<ResourcePill>(find.byKey(const ValueKey('resource-resources')))
        .warning;
    expect(warning, contains('Tank fuel shortfall next turn · 2 oil'));
    expect(player.economy.strategicResourceShortages, isEmpty);
  });

  testWidgets('current movement loss remains visible after supply recovers', (
    tester,
  ) async {
    const locale = Locale('en');
    await _panel(tester, locale, penaltyUnits: 2, recovered: true);
    final text = await AonwLocalizations.delegate.load(locale);
    for (final section in [
      'strategic-inventory-alerts',
      'strategic-resource-oil',
    ]) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey(section)),
          matching: find.textContaining(
            text.resourceInventoryText('fuelLimited'),
          ),
        ),
        findsOneWidget,
      );
    }
    expect(find.textContaining('Tank fuel shortfall'), findsNothing);
    expect(find.text('1 issue requires attention.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'production, current and projected shortages share one oil alert',
    (tester) async {
      await _panel(
        tester,
        const Locale('en'),
        production: true,
        penaltyUnits: 2,
      );
      final alerts = find.byKey(const ValueKey('strategic-inventory-alerts'));
      expect(find.text('1 issue requires attention.'), findsOneWidget);
      expect(
        find.descendant(
          of: alerts,
          matching: find.byIcon(Icons.warning_amber_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('No free Oil'), findsOneWidget);
      expect(find.textContaining('New production'), findsOneWidget);
      final text = await AonwLocalizations.delegate.load(const Locale('en'));
      expect(
        find.descendant(
          of: alerts,
          matching: find.textContaining(
            text.resourceInventoryText('fuelLimited'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(text.resourceInventoryText('fuelRecovery')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Tank fuel shortfall next turn · 2 oil'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('tank forecast fits narrow screens at 200% in $locale', (
      tester,
    ) async {
      await _panel(tester, locale);
      final text = await AonwLocalizations.delegate.load(locale);
      expect(find.text(text.resourceInventoryFuelGap(2)), findsOneWidget);
      expect(
        find.textContaining(text.resourceInventoryText('fuelAdvice')),
        findsOneWidget,
      );
      expect(
        find.textContaining(text.resourceInventoryText('fuelRecovery')),
        findsNothing,
      );
      expect(
        find.text(text.resourceInventoryText('stockWarningDetail')),
        findsNothing,
      );
      for (final name in ['inspectOil', 'importOil']) {
        final link = find.byKey(ValueKey('fuel-$name'));
        await tester.ensureVisible(link);
        await tester.pumpAndSettle();
        expect(find.text(text.resourceInventoryText(name)), findsOneWidget);
        expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      }
      final oil = find.byKey(const ValueKey('strategic-resource-oil'));
      final forecast = find.descendant(
        of: oil,
        matching: find.text(text.resourceInventoryText('fuelForecast')),
      );
      await tester.ensureVisible(forecast);
      await tester.pumpAndSettle();
      expect(forecast, findsOneWidget);
      expect(
        find.descendant(of: oil, matching: find.text(text.turnCountLabel(0))),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _panel(
  WidgetTester tester,
  Locale locale, {
  bool production = false,
  int penaltyUnits = 0,
  bool recovered = false,
}) async {
  const size = Size(360, 640);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      home: MediaQuery(
        data: const MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(2),
        ),
        child: Scaffold(
          body: StrategicResourcePanel(
            player: _player(
              demand: recovered ? 1 : 3,
              free: 0,
              turns: recovered ? null : 0,
              gap: recovered ? 0 : 2,
              production: production,
              penaltyUnits: penaltyUnits,
            ),
            fuelActions: (inspectDeposit: () {}, negotiateImport: () {}),
            onClose: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

PlayerMapView _player({
  required int demand,
  required int free,
  required int? turns,
  int gap = 0,
  int penaltyUnits = 0,
  bool production = false,
}) => resourcePlayerFixture(
  shortages: production ? const [MapResource.oil] : const [],
  inventory: PlayerStrategicResourceInventoryView(
    availableTypeCount: free == 0 ? 0 : 1,
    shortageTypeCount: production ? 1 : 0,
    attentionCount: penaltyUnits > 0 || gap > 0 || production ? 1 : 0,
    deposits: const [],
    allocations: const [],
    expiringTradeIds: const [],
    balances: [
      for (final row in PlayerStrategicResourceInventoryView.empty().balances)
        if (row.resource != MapResource.oil)
          row
        else
          PlayerStrategicResourceBalanceView(
            resource: MapResource.oil,
            stockpiled: true,
            controlledDeposits: 0,
            available: free,
            allocated: 0,
            storedTotal: free,
            domesticProduction: 0,
            imports: 1,
            exports: 0,
            netPerTurn: 1 - demand,
            sourceCount: 0,
            shortage: production,
            noFreeStock: false,
            unitUpkeep: StrategicResourceUpkeepView(
              perTurn: demand,
              shortfall: gap,
              turnsCovered: turns,
              movementPenaltyUnits: penaltyUnits,
            ),
          ),
    ],
  ),
);
