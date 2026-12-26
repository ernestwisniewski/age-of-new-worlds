import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_groups.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';

final _ready = find.byKey(const ValueKey(('empire-filter', 'readyUnits')));
final _idle = find.byKey(const ValueKey(('empire-filter', 'idleCities')));
final _sort = find.byKey(const ValueKey('empire-city-sort'));
final _unit = find.byKey(const ValueKey(('empire-unit', 'ready-id')));
final _comparison = find.byType(EmpireCityComparison);
final _group = find.byKey(
  const ValueKey(('empire-unit-group', VisibleUnitKind.commander)),
);

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.commander).frame(0),
      for (final city in _player.cities) MapSpriteCatalog.city(city),
    ]);
  });

  testWidgets('queued orders name a visible city and give a direction in fog', (
    tester,
  ) async {
    const target = (col: 2, row: 1);
    final unit = VisibleUnitView(
      id: 'moving',
      ownerPlayerId: 'preview-player',
      kind: VisibleUnitKind.scout,
      name: 'Scout',
      coordinate: (col: 0, row: 0),
      movementUnits: 1,
      posture: VisibleUnitPosture.active,
      queuedTarget: target,
    );
    final player = testMapScene(
      units: [unit],
      cities: [testCityView(center: target, name: 'Asti', owned: false)],
    ).player;
    Widget row(PlayerMapView view) => LocalizedTestApp(
      home: Scaffold(
        body: EmpireUnitRow(
          player: view,
          movementUnitsPerPoint: 1,
          summary: EmpireUnitSummaryView(
            unitId: unit.id,
            kind: unit.kind,
            work: UnitWorkStateView.ordered,
          ),
          onUnit: (_) => fail('Unexpected unit selection'),
        ),
      ),
    );
    await tester.pumpWidget(row(player));
    expect(find.textContaining('En route → Asti'), findsOneWidget);
    final fog = MapFogView(
      enabled: true,
      visibleHexes: [unit.coordinate],
      discoveredHexes: [unit.coordinate],
    );
    await tester.pumpWidget(row(targetFeedbackPlayer(player, fog: fog)));
    expect(find.textContaining('En route → Southeast'), findsOneWidget);
    expect(find.textContaining('Asti'), findsNothing);
    expect(find.textContaining('2, 1'), findsNothing);
  });

  testWidgets(
    'shortcuts use reported work and production and route exact IDs',
    (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(onSelect: selected.add));
      await _tap(tester, _ready);
      expect(find.byType(EmpireUnitRow), findsOneWidget);
      expect(find.text('Julian'), findsOneWidget);
      expect(find.textContaining('Move 2.5'), findsOneWidget);
      expect(find.textContaining('HP 7/10'), findsOneWidget);
      expect(find.byType(EmpireCityRow), findsNothing);
      expect(selected, isEmpty);
      await _tap(tester, _unit);
      await _tap(tester, _idle);
      expect(find.byType(EmpireUnitRow), findsNothing);
      expect(find.byType(EmpireCityRow), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey(('empire-city', 'city-0'))),
        findsNothing,
      );
      await _tap(tester, find.byKey(const ValueKey(('empire-city', 'city-1'))));
      await _tap(tester, _idle);
      expect(_ready, findsOneWidget);
      expect(find.text('EMPIRE STATUS'), findsOneWidget);
      expect(selected, ['ready-id', 'city-1']);
    },
  );

  testWidgets(
    'comparison ranks every city before taking six, preserving ties',
    (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(onSelect: selected.add));
      await _reveal(tester, _sort);
      List<String> rows() => tester
          .widgetList<TextButton>(
            find.descendant(
              of: _comparison,
              matching: find.bySubtype<TextButton>(),
            ),
          )
          .map((button) => (button.key! as ValueKey<(String, String)>).value.$2)
          .toList();
      expect(rows(), [for (var i = 0; i < 6; i++) 'city-$i']);
      for (final (label, first) in [
        ('Production', 'city-4'),
        ('Science', 'city-6'),
        ('Population', 'city-0'),
        ('Gold', 'city-1'),
      ]) {
        await _tap(tester, _sort);
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(rows(), hasLength(6));
        expect(rows().first, first);
      }
      expect(rows().take(3), ['city-1', 'city-5', 'city-0']);
      expect(selected, isEmpty);
      await _tap(
        tester,
        find.byKey(const ValueKey(('empire-compare', 'city-1'))),
      );
      expect(selected, ['city-1']);
      await _reveal(tester, _group);
      expect(
        tester
            .widgetList<EmpireCityRow>(find.byType(EmpireCityRow))
            .first
            .summary
            .cityId,
        'city-1',
      );
    },
  );

  testWidgets(
    'owned rows show a group count, orders, production and stored artifacts',
    (tester) async {
      await tester.pumpWidget(_app(factor: null));
      await _reveal(tester, _group);
      final l10n = tester.element(_group).aonwL10n;
      expect(find.text('Ready: 1'), findsOneWidget);
      await _tap(tester, _group);
      expect(find.textContaining(l10n.empireText('fortified')), findsOneWidget);
      expect(find.textContaining('Move '), findsNothing);
      expect(find.textContaining('HP 7/10'), findsOneWidget);
      final city = find.byKey(const ValueKey(('empire-city', 'city-0')));
      await _tap(tester, city);
      expect(
        find.textContaining(l10n.presentationName('archer')),
        findsOneWidget,
      );
      expect(find.text(l10n.artifactName('heroSword')), findsOneWidget);
      expect(find.text(l10n.artifactName('queensMirror')), findsNothing);
      expect(find.textContaining('private-'), findsNothing);
    },
  );

  for (final lang in ['de', 'en', 'es', 'fr', 'nl', 'pl']) {
    testWidgets('shortcuts and sorted city rows fit $lang at 200%', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(lang: lang, scale: 2));
      await _tap(tester, _ready);
      await tester.ensureVisible(_unit);
      await tester.pumpAndSettle();
      expect(_unit.hitTestable(), findsOneWidget);
      await _tap(tester, _idle);
      await _tap(tester, _sort);
      final l10n = tester.element(_sort).aonwL10n;
      await tester.tap(find.text(l10n.empireText('science')).last);
      await tester.pumpAndSettle();
      expect(find.byType(EmpireCityRow), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder target) async {
  final scroll = find.byKey(const ValueKey('empire-overview-scroll'));
  await tester.scrollUntilVisible(
    target,
    220,
    scrollable: find
        .descendant(of: scroll, matching: find.byType(Scrollable))
        .first,
  );
  await tester.pumpAndSettle();
}

Widget _app({
  ValueChanged<String>? onSelect,
  String lang = 'en',
  double scale = 1,
  int? factor = 4,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: Locale(lang),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: EmpireOverviewPanel(
          player: _player,
          state: EmpireOverviewReady(_view(factor)),
          onUnit: onSelect ?? (_) => fail('Unexpected unit selection'),
          onCity: onSelect ?? (_) => fail('Unexpected city selection'),
          onRetry: () => fail('Unexpected retry'),
          onClose: () => fail('Unexpected close'),
        ),
      ),
    ),
  ),
);

final _player = testMapScene(
  cols: 8,
  units: [
    testVisibleUnit(
      id: 'ready-id',
      name: 'Julian',
      movementUnits: 10,
      hitPoints: 7,
      maximumHitPoints: 10,
    ),
    testVisibleUnit(
      id: 'busy-id',
      name: 'Augustus',
      posture: VisibleUnitPosture.fortified,
    ),
  ],
  cities: [for (var i = 0; i < 7; i++) _city(i)],
  artifacts: const [
    WorldArtifactView(
      id: 'private-sword',
      kind: WorldArtifactKindView.heroSword,
      location: StoredArtifactLocationView('city-0'),
    ),
    WorldArtifactView(
      id: 'private-mirror',
      kind: WorldArtifactKindView.queensMirror,
      location: MapArtifactLocationView((col: 0, row: 1)),
    ),
  ],
).player;

CityView _city(int i) => CityView(
  id: 'city-$i',
  ownerPlayerId: 'preview-player',
  name: 'City $i',
  center: (col: i, row: 1),
  visibleControlledHexes: [(col: i, row: 1)],
  hitPoints: 10,
  ownedDetails: OwnedCityDetailsView(
    population: 7 - i,
    storedFood: 0,
    maxHexes: 4,
    territoryRadius: 2,
    workedHexes: const [],
    preferredExpansionHex: null,
    productionQueue: i == 1 || i == 6
        ? null
        : CityProductionQueueView(
            targetKind: 'unit',
            target: i == 0 ? 'archer' : 'settler',
            investedProduction: 10,
            resourceAllocation: const {},
          ),
  ),
);

EmpireOverviewView _view(int? factor) => EmpireOverviewView(
  stamp: _player.stamp,
  movementUnitsPerPoint: factor,
  statistics: const EmpireStatisticsView(
    units: 2,
    readyUnits: 1,
    orderedUnits: 1,
    waitingUnits: 0,
    cities: 7,
    population: 28,
    buildings: 0,
    territoryHexes: 7,
    producingCities: 5,
    storedArtifacts: 1,
  ),
  units: [
    for (final unit in _player.units)
      EmpireUnitSummaryView(
        unitId: unit.id,
        kind: unit.kind,
        work: unit.id == 'ready-id'
            ? UnitWorkStateView.ready
            : UnitWorkStateView.ordered,
      ),
  ],
  cities: [
    for (final (i, city) in _player.cities.indexed)
      EmpireCitySummaryView(
        cityId: city.id,
        population: city.ownedDetails!.population,
        buildings: 0,
        territoryHexes: 1,
        storedArtifacts: i == 0 ? 1 : 0,
        producing: city.ownedDetails!.productionQueue != null,
        food: 4,
        production: i == 4 ? 9 : 2,
        gold: i == 1 || i == 5 ? 10 : 4,
        defense: 2,
        science: i == 6 ? 7 : 2,
      ),
  ],
);
