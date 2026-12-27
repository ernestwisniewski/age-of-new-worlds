import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_gold_sources.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

final _toggle = find.byKey(const ValueKey('empire-gold-sources'));
final _city = find.byKey(const ValueKey(('empire-gold-city', 'private-a')));
final _project = find.byKey(
  const ValueKey(('empire-gold-project', 'private-b')),
);
final _workers = find.byKey(const ValueKey(('empire-gold-upkeep', 'worker')));

void main() {
  testWidgets(
    'only expands on demand and routes city and project rows by identity',
    (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(_player(), onCity: selected.add));
      expect(_city, findsNothing);
      expect(_project, findsNothing);
      expect(_workers, findsNothing);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      expect(find.text('City income'), findsOneWidget);
      expect(find.text('Project income'), findsOneWidget);
      expect(find.text('Unit upkeep'), findsOneWidget);
      expect(find.text('Treasury'), findsNothing);
      expect(find.text('Roma'), findsOneWidget);
      expect(find.text('Napoli · Wealth'), findsOneWidget);
      expect(
        tester.getTopRight(find.text('+29')).dx,
        tester.getTopRight(find.text('+13')).dx,
      );
      expect(tester.getSize(_city).height, greaterThanOrEqualTo(48));
      await tester.tap(_city);
      Focus.of(tester.element(find.text('+13'))).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, ['private-a', 'private-b']);
      await tester.tap(find.text('Income and expenses'));
      await tester.pumpAndSettle();
      expect(_city, findsNothing);
      expect(_project, findsNothing);
    },
  );

  testWidgets(
    'uses paid counts and projected group expenses, excluding free units',
    (tester) async {
      await tester.pumpWidget(_app(_player(), locale: const Locale('pl')));
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      final copy = tester.element(_toggle).aonwL10n;
      expect(
        find.text('${copy.presentationName('worker')} ×3'),
        findsOneWidget,
      );
      expect(
        find.text('${copy.presentationName('heavyInfantry')} ×4'),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _workers, matching: find.text('-6')),
        findsOneWidget,
      );
      expect(find.text('-52'), findsOneWidget);
      expect(
        find.textContaining(copy.presentationName('archer')),
        findsNothing,
      );
      expect(find.text('-58'), findsNothing);
      await tester.tap(_workers);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hides foreign, missing and unnamed sources and skips empty disclosures',
    (tester) async {
      await tester.pumpWidget(_app(_player()));
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(find.textContaining('private-'), findsNothing);
      expect(find.textContaining('Foreign City'), findsNothing);
      for (final amount in ['+77', '+88', '+99']) {
        expect(find.text(amount), findsNothing);
      }

      await tester.pumpWidget(_app(_player(invalidOnly: true)));
      expect(_toggle, findsNothing);
      await tester.pumpWidget(_app(testMapScene().player));
      expect(_toggle, findsNothing);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets(
      'gold sources wrap at 320px with 200% text in ${locale.languageCode}',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 568));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final selected = <String>[];
        await tester.pumpWidget(
          _app(
            _player(projectName: 'Nowe Miasto nad Pilicą i Dolina Słońca'),
            locale: locale,
            scale: 2,
            onCity: selected.add,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(_toggle);
        await tester.pumpAndSettle();
        final copy = tester.element(_toggle).aonwL10n;
        expect(find.text(copy.empireGoldSources), findsOneWidget);
        expect(find.text(copy.resourceText('upkeep')), findsOneWidget);
        expect(
          find.textContaining(copy.presentationName('heavyInfantry')),
          findsOneWidget,
        );
        await tester.ensureVisible(_project);
        await tester.pumpAndSettle();
        expect(_project.hitTestable(), findsOneWidget);
        await tester.tap(_project);
        expect(selected, ['private-b']);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Widget _app(
  PlayerMapView player, {
  ValueChanged<String>? onCity,
  Locale locale = const Locale('en'),
  double scale = 1,
}) => LocalizedTestApp(
  locale: locale,
  theme: AonwTheme.dark,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: EmpireGoldSources(
          player: player,
          onCity: onCity ?? (_) => fail('Unexpected navigation'),
        ),
      ),
    ),
  ),
);

PlayerMapView _player({
  String projectName = 'Napoli',
  bool invalidOnly = false,
}) {
  final base = testMapScene().player;
  final forecast = PlayerEconomyForecastView(
    treasury: 170,
    cityIncome: 29,
    projectIncome: 13,
    grossIncome: 42,
    netPerTurn: -16,
    citySources: [
      if (!invalidOnly)
        const PlayerGoldIncomeSourceView(cityId: 'private-a', amount: 29),
      const PlayerGoldIncomeSourceView(cityId: 'private-foreign', amount: 77),
      const PlayerGoldIncomeSourceView(cityId: 'private-empty', amount: 88),
    ],
    projectSources: [
      if (!invalidOnly)
        const PlayerGoldIncomeSourceView(cityId: 'private-b', amount: 13),
      const PlayerGoldIncomeSourceView(cityId: 'private-missing', amount: 99),
    ],
    upkeep: PlayerUnitUpkeepView(
      upkeepBearingUnitCount: 9,
      freeUnitCount: 2,
      paidUnitCount: 7,
      total: 58,
      nextWorkerUpkeep: 4,
      sources: [
        if (!invalidOnly) ...const [
          PlayerUnitUpkeepSourceView(
            kind: PlayerEconomyUnitKindView.worker,
            paidUnitCount: 3,
            amount: 6,
          ),
          PlayerUnitUpkeepSourceView(
            kind: PlayerEconomyUnitKindView.heavyInfantry,
            paidUnitCount: 4,
            amount: 52,
          ),
        ],
        const PlayerUnitUpkeepSourceView(
          kind: PlayerEconomyUnitKindView.archer,
          paidUnitCount: 0,
          amount: 0,
        ),
      ],
    ),
    stability: base.economy.forecast.stability,
  );
  return PlayerMapView(
    actorPlayerId: base.actorPlayerId,
    stamp: base.stamp,
    turnMode: base.turnMode,
    participants: base.participants,
    fog: base.fog,
    turnView: base.turnView,
    diplomacy: base.diplomacy,
    victory: base.victory,
    research: base.research,
    units: const [],
    cities: [
      testCityView(id: 'private-a', name: 'Roma'),
      testCityView(id: 'private-b', name: projectName),
      testCityView(
        id: 'private-foreign',
        name: 'Foreign City',
        ownerPlayerId: 'other',
      ),
      testCityView(id: 'private-empty', name: '   '),
    ],
    economy: PlayerEconomyView(
      strategicResourceInventory: base.economy.strategicResourceInventory,
      strategicResourceShortages: const [],
      gold: forecast.treasury,
      warWeariness: 0,
      stabilityNet: 0,
      strategicResourceStockpile: const [],
      strategicResourceOutput: const [],
      strategicResourceSources: const [],
      forecast: forecast,
    ),
  );
}
