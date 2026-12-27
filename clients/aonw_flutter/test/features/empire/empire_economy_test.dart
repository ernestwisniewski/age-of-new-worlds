import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';
import '../resources/presentation/resource_test_fixture.dart';
import 'empire_stability_fixture.dart';

part 'empire_priority_cases.dart';

final _economy = find.byKey(const ValueKey(('empire-filter', 'economy')));
final _sources = find.byKey(const ValueKey('empire-gold-sources'));
final _review = find.byKey(const ValueKey('empire-review-count'));
final _scroll = find
    .descendant(
      of: find.byKey(const ValueKey('empire-overview-scroll')),
      matching: find.byType(Scrollable),
    )
    .first;
final _cards = find.byType(EmpireCityRow);

void main() {
  _priorityCases();
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final city in _cities) MapSpriteCatalog.city(city),
      MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.warrior).frame(0),
    ]);
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final (name, size) in [
    ('phone', const Size(366, 692)),
    ('desktop', const Size(860, 738)),
  ]) {
    testWidgets('empire golden economy $name', (tester) async {
      _resize(tester, size);
      await _open(tester, _player(), locale: 'pl');
      await expectLater(
        find.byKey(const ValueKey('empire-economy-golden')),
        matchesGoldenFile('goldens/empire_economy_$name.png'),
      );
    });
  }

  testWidgets('gold is reported once, including Wealth and actual unit costs', (
    tester,
  ) async {
    final selected = <String>[];
    await _open(tester, _player(), onCity: selected.add);
    _expectGold(tester, 'treasury', '18');
    _expectGold(tester, 'income', '+25');
    _expectGold(tester, 'upkeep', '-32');
    _expectGold(tester, 'net', '-7');
    final l10n = tester.element(_economy).aonwL10n;
    expect(
      find.text(l10n.resourceText('deficitWithinThreeTurns')),
      findsOneWidget,
    );
    expect(find.textContaining(l10n.resourceText('shortage')), findsOneWidget);
    expect(find.textContaining(l10n.presentationName('oil')), findsOneWidget);
    expect(
      find.textContaining(l10n.resourceText('scienceRate')),
      findsOneWidget,
    );
    await tester.tap(_sources);
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
    expect(find.text('+12'), findsOneWidget);
    expect(find.text('+8'), findsOneWidget);
    final project = find.byKey(const ValueKey(('empire-gold-project', 'port')));
    await tester.ensureVisible(project);
    await tester.pumpAndSettle();
    await tester.tap(project);
    expect(selected, ['port']);
  });

  testWidgets(
    'one review card per city, with idle orders first and every reason visible',
    (tester) async {
      _resize(tester, const Size(860, 1100));
      await _open(tester, _player());
      final l10n = tester.element(_review).aonwL10n;
      expect(tester.widget<Text>(_review).data, endsWith('3'));
      expect(
        tester.widgetList<EmpireCityRow>(_cards).map((w) => w.summary.cityId),
        ['idle', 'order', 'food'],
      );
      expect(find.text(l10n.empireNoFoodDeposit), findsNWidgets(2));
      expect(find.text(l10n.empireNoProductionOutput), findsOneWidget);
      expect(find.text(l10n.empireChooseProduction), findsOneWidget);
      expect(find.text(l10n.cityEconomyText('growthHalted')), findsNothing);
      expect(find.text('Nowy Port'), findsNothing);
      await tester.tap(_economy);
      await tester.pumpAndSettle();
      expect(_review, findsNothing);
      expect(find.text('EMPIRE STATUS'), findsOneWidget);
    },
  );

  testWidgets(
    'an empty empire can still review its treasury without phantom warnings',
    (tester) async {
      final player = testMapScene(units: const [], cities: const []).player;
      await _open(tester, player);
      final l10n = tester.element(_review).aonwL10n;
      for (final key in ['treasury', 'income', 'upkeep', 'net']) {
        _expectGold(tester, key, '0');
      }
      expect(_sources, findsNothing);
      expect(find.text(l10n.empireCitiesEmptyBody), findsOneWidget);
      expect(
        find.text(l10n.resourceText('deficitWithinThreeTurns')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'reaching exactly zero in three turns is safe and a positive flow has a plus sign',
    (tester) async {
      await _open(tester, _player(treasury: 21), healthy: true);
      final l10n = tester.element(_review).aonwL10n;
      expect(
        find.text(l10n.resourceText('deficitWithinThreeTurns')),
        findsNothing,
      );
      expect(find.text(l10n.empireNoCityIssues), findsOneWidget);
      expect(_cards, findsNothing);
      await tester.pumpWidget(_app(_player(cost: 10), healthy: true));
      await tester.pumpAndSettle();
      _expectGold(tester, 'net', '+15');
      _expectGold(tester, 'upkeep', '-10');
    },
  );

  testWidgets('a negative treasury stays flagged while income recovers', (
    tester,
  ) async {
    await _open(tester, _player(treasury: -4, cost: 10));
    final l10n = tester.element(_economy).aonwL10n;
    _expectGold(tester, 'treasury', '-4');
    _expectGold(tester, 'net', '+15');
    expect(find.text(l10n.resourceText('negativeBalance')), findsOneWidget);
    expect(
      find.text(l10n.resourceText('deficitWithinThreeTurns')),
      findsNothing,
    );
  });

  testWidgets('expanded income survives scrolling past the breakdown', (
    tester,
  ) async {
    _resize(tester, const Size(320, 540));
    await _open(tester, _player(), scale: 2);
    await tester.scrollUntilVisible(_sources, 150, scrollable: _scroll);
    await tester.pumpAndSettle();
    await tester.tap(_sources);
    await tester.pumpAndSettle();
    final project = find.byKey(const ValueKey(('empire-gold-project', 'port')));
    expect(project, findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(('empire-review', 'food'))),
      200,
      scrollable: _scroll,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile, skipOffstage: false), findsNothing);
    await tester.scrollUntilVisible(_sources, -150, scrollable: _scroll);
    await tester.pumpAndSettle();
    expect(project, findsOneWidget);
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    final language = locale.languageCode;
    testWidgets(
      'economy remains reachable on a narrow phone at 200% in $language',
      (tester) async {
        _resize(tester, const Size(320, 680));
        await _open(
          tester,
          _player(treasury: 1234567),
          locale: language,
          scale: 2,
        );
        await tester.scrollUntilVisible(_review, 185, scrollable: _scroll);
        await tester.pumpAndSettle();
        expect(_review.hitTestable(), findsOneWidget);
        final button = find.byKey(
          const ValueKey(('empire-production', 'idle')),
        );
        await tester.scrollUntilVisible(button, 185, scrollable: _scroll);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void _resize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void _expectGold(WidgetTester tester, String key, String amount) {
  final text = tester.widget<Text>(find.byKey(ValueKey('empire-gold-$key')));
  expect(text.data, amount);
}

Future<void> _open(
  WidgetTester tester,
  PlayerMapView player, {
  String locale = 'en',
  double scale = 1,
  bool healthy = false,
  ValueChanged<String>? onCity,
}) async {
  await tester.pumpWidget(
    _app(
      player,
      locale: locale,
      scale: scale,
      healthy: healthy,
      onCity: onCity,
    ),
  );
  if (_economy.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(_economy);
    await tester.pumpAndSettle();
  }
  await tester.tap(_economy);
  await tester.pumpAndSettle();
}

Widget _app(
  PlayerMapView player, {
  String locale = 'en',
  double scale = 1,
  bool healthy = false,
  ValueChanged<String>? onCity,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: Locale(locale),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(
          key: const ValueKey('empire-economy-golden'),
          child: EmpireOverviewPanel(
            player: player,
            state: EmpireOverviewReady(_view(player, healthy)),
            onProduction: (_) => fail('Unexpected production'),
            onCity: onCity ?? (_) => fail('Unexpected city selection'),
            onUnit: (_) => fail('Unexpected unit selection'),
            onRetry: () => fail('Unexpected retry'),
            onClose: () => fail('Unexpected close'),
          ),
        ),
      ),
    ),
  ),
);

final _cities = [
  for (final (index, (id, name)) in [
    ('port', 'Nowy Port'),
    ('food', 'Kraków'),
    ('order', 'Lublin'),
    ('idle', 'Gniezno'),
  ].indexed)
    testCityView(
      id: id,
      name: name,
      center: (col: index, row: 1),
      population: 9 - index,
      productionQueue: id == 'idle'
          ? null
          : CityProductionQueueView(
              targetKind: id == 'port' ? 'project' : 'unit',
              target: id == 'port' ? 'wealth' : 'archer',
              investedProduction: 6,
              resourceAllocation: const {},
            ),
    ),
];

EmpireOverviewView _view(PlayerMapView player, bool healthy) {
  final base = testEmpireOverview(player);
  return EmpireOverviewView(
    stamp: base.stamp,
    units: base.units,
    statistics: EmpireStatisticsView(
      units: base.statistics.units,
      readyUnits: base.statistics.readyUnits,
      orderedUnits: 0,
      waitingUnits: 0,
      cities: player.cities.length,
      population: player.cities.fold(
        0,
        (total, city) => total + city.ownedDetails!.population,
      ),
      buildings: player.cities.length * 2,
      territoryHexes: player.cities.length * 4,
      producingCities: player.cities
          .where((city) => healthy || city.id != 'idle')
          .length,
      storedArtifacts: 0,
    ),
    cities: [
      for (final city in player.cities)
        EmpireCitySummaryView(
          cityId: city.id,
          population: city.ownedDetails!.population,
          buildings: 2,
          territoryHexes: 4,
          storedArtifacts: 0,
          producing: healthy || city.id != 'idle',
          food: healthy || city.id == 'port' || city.id == 'order' ? 3 : 0,
          production: !healthy && city.id == 'order' ? 0 : 5,
          gold: city.id == 'port'
              ? 20
              : city.id == 'food'
              ? 5
              : 0,
          defense: 1,
          science: 2,
        ),
    ],
  );
}

PlayerMapView _player({int treasury = 18, int cost = 32, bool crisis = false}) {
  final base = resourcePlayerFixture(cities: _cities);
  final war = crisis ? stabilityPlayer(cities: _cities) : null;
  return PlayerMapView(
    actorPlayerId: base.actorPlayerId,
    stamp: base.stamp,
    turnMode: base.turnMode,
    participants: base.participants,
    fog: base.fog,
    research: base.research,
    victory: base.victory,
    turnView: base.turnView,
    diplomacy: war?.diplomacy ?? base.diplomacy,
    cities: _cities,
    units: [
      if (crisis)
        testVisibleUnit(
          id: 'foreign',
          ownerPlayerId: 'other',
          name: 'Enemy',
          coordinate: (col: 2, row: 0),
          threatenedHexes: const [(col: 2, row: 1), (col: 1, row: 2)],
        ),
      for (var i = 0; i < 6; i++)
        testVisibleUnit(
          id: 'warrior-$i',
          name: 'Warrior',
          kind: VisibleUnitKind.warrior,
          coordinate: (col: i, row: 2),
        ),
    ],
    economy: PlayerEconomyView(
      strategicResourceInventory: base.economy.strategicResourceInventory,
      gold: treasury,
      warWeariness: war?.economy.warWeariness ?? 0,
      stabilityNet: war?.economy.stabilityNet ?? 0,
      strategicResourceShortages: const [MapResource.oil],
      strategicResourceStockpile: const [],
      strategicResourceOutput: const [],
      strategicResourceSources: const [],
      forecast: PlayerEconomyForecastView(
        treasury: treasury,
        cityIncome: 17,
        projectIncome: 8,
        grossIncome: 25,
        netPerTurn: 25 - cost,
        citySources: const [
          PlayerGoldIncomeSourceView(cityId: 'food', amount: 5),
          PlayerGoldIncomeSourceView(cityId: 'port', amount: 12),
        ],
        projectSources: const [
          PlayerGoldIncomeSourceView(cityId: 'port', amount: 8),
        ],
        upkeep: PlayerUnitUpkeepView(
          upkeepBearingUnitCount: 6,
          freeUnitCount: 2,
          paidUnitCount: 4,
          total: cost,
          nextWorkerUpkeep: 1,
          sources: [
            PlayerUnitUpkeepSourceView(
              kind: PlayerEconomyUnitKindView.warrior,
              paidUnitCount: 4,
              amount: cost,
            ),
          ],
        ),
        stability:
            war?.economy.forecast.stability ?? base.economy.forecast.stability,
      ),
    ),
  );
}
