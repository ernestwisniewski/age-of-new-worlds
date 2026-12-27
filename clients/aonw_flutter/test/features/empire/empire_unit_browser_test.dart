import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

final _units = find.byKey(const ValueKey(('empire-filter', 'units')));
final _ready = find.byKey(const ValueKey(('empire-filter', 'readyUnits')));
final _search = find.byKey(const ValueKey('empire-unit-search'));
final _status = find.byKey(const ValueKey('empire-unit-status'));
final _cards = find.byType(EmpireUnitRow);

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final unit in _player.units)
        MapSpriteCatalog.idleUnitSequence(unit.kind).frame(0),
      for (final city in _player.cities) MapSpriteCatalog.city(city),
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
    testWidgets('empire golden units $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(locale: 'pl'));
      await tester.tap(_units);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('empire-units-golden')),
        matchesGoldenFile('goldens/empire_units_$name.png'),
      );
    });
  }

  testWidgets('direct readiness and status filters use the reported work', (
    tester,
  ) async {
    final selection = <String>[];
    await tester.pumpWidget(_app(onUnit: selection.add));
    await _tap(tester, _ready);
    expect(_ids(tester), ['guard', 'captain']);
    await _filter(tester, 'ordered');
    expect(_ids(tester), ['auto', 'sentry']);
    await _filter(tester, 'waiting');
    expect(_ids(tester), ['spent']);
    expect(selection, isEmpty);
    await _tap(tester, find.byKey(const ValueKey(('empire-unit', 'spent'))));
    expect(selection, ['spent']);
    await _filter(tester, 'all');
    expect(_ids(tester), _player.units.map((unit) => unit.id));
    await _tap(tester, _units);
    expect(find.text('EMPIRE STATUS'), findsOneWidget);
    expect(_status, findsNothing);
  });

  testWidgets(
    'search matches visible names and localized types, never private ids',
    (tester) async {
      await tester.pumpWidget(_app(locale: 'pl'));
      await _tap(tester, _units);
      final l10n = tester.element(_search).aonwL10n;
      await _type(tester, '  wŁAdySŁAw ');
      expect(_ids(tester), ['captain']);
      await _type(tester, 'captain');
      expect(_cards, findsNothing);
      expect(find.text(l10n.empireNoMatchingUnits), findsOneWidget);
      await _type(tester, l10n.presentationName('warrior').toUpperCase());
      expect(_ids(tester), ['guard', 'sentry']);
      await _filter(tester, 'ordered');
      expect(_ids(tester), ['sentry']);
      await _filter(tester, 'waiting');
      expect(_cards, findsNothing);
      await _tap(tester, find.byKey(const ValueKey('empire-clear-search')));
      expect(_ids(tester), ['spent']);
      await _tap(tester, _units);
      await _tap(tester, _units);
      expect(_ids(tester), hasLength(5));
    },
  );

  testWidgets('the roster remains reachable without ready units', (
    tester,
  ) async {
    await tester.pumpWidget(_app(noReady: true));
    expect(_ready, findsNothing);
    await _tap(tester, _units);
    expect(_ids(tester), hasLength(5));
    await _filter(tester, 'waiting');
    expect(_ids(tester), ['guard', 'captain', 'spent']);
  });

  for (final locale in ['de', 'en', 'es', 'fr', 'nl', 'pl']) {
    testWidgets('status and search fit 200% in $locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(336, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(locale: locale, scale: 2));
      await _tap(tester, _units);
      await _filter(tester, 'ordered');
      await _type(tester, 'Artemis');
      expect(_ids(tester), ['auto']);
      await tester.ensureVisible(_cards);
      await tester.pumpAndSettle();
      expect(_cards.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

List<String> _ids(WidgetTester tester) => [
  for (final row in tester.widgetList<EmpireUnitRow>(_cards))
    row.summary.unitId,
];

Future<void> _type(WidgetTester tester, String value) async {
  await tester.enterText(_search, value);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _filter(WidgetTester tester, String key) async {
  await _tap(tester, _status);
  final option = find.byKey(ValueKey(('empire-status', key))).last;
  await _tap(tester, find.descendant(of: option, matching: find.byType(Text)));
}

final _player = testMapScene(
  cities: [testCityView()],
  units: [
    testVisibleUnit(
      id: 'guard',
      name: 'Warrior',
      kind: VisibleUnitKind.warrior,
      posture: VisibleUnitPosture.fortified,
      hitPoints: 8,
      maximumHitPoints: 10,
    ),
    testVisibleUnit(
      id: 'captain',
      name: 'Władysław',
      hitPoints: 10,
      maximumHitPoints: 10,
    ),
    testVisibleUnit(
      id: 'auto',
      name: 'Artemis',
      kind: VisibleUnitKind.scout,
      posture: VisibleUnitPosture.autoExploring,
      movementUnits: 6,
      hitPoints: 5,
      maximumHitPoints: 8,
    ),
    testVisibleUnit(
      id: 'sentry',
      name: 'Gwardia',
      kind: VisibleUnitKind.warrior,
      posture: VisibleUnitPosture.fortified,
      movementUnits: 0,
      hitPoints: 9,
      maximumHitPoints: 10,
    ),
    testVisibleUnit(
      id: 'spent',
      name: 'Archer',
      kind: VisibleUnitKind.archer,
      movementUnits: 0,
      hitPoints: 6,
      maximumHitPoints: 8,
    ),
  ],
).player;

EmpireOverviewView _view(bool noReady) {
  final base = testEmpireOverview(_player);
  return EmpireOverviewView(
    stamp: base.stamp,
    cities: base.cities,
    movementUnitsPerPoint: 4,
    statistics: EmpireStatisticsView(
      units: 5,
      readyUnits: noReady ? 0 : 2,
      orderedUnits: 2,
      waitingUnits: noReady ? 3 : 1,
      cities: 1,
      population: 11,
      buildings: 9,
      territoryHexes: 17,
      producingCities: 1,
      storedArtifacts: 2,
    ),
    units: [
      for (final unit in _player.units)
        EmpireUnitSummaryView(
          unitId: unit.id,
          kind: unit.kind,
          work: switch (unit.id) {
            'sentry' || 'auto' => UnitWorkStateView.ordered,
            'spent' => UnitWorkStateView.waiting,
            _ => noReady ? UnitWorkStateView.waiting : UnitWorkStateView.ready,
          },
        ),
    ],
  );
}

Widget _app({
  String locale = 'en',
  double scale = 1,
  ValueChanged<String>? onUnit,
  bool noReady = false,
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
          key: const ValueKey('empire-units-golden'),
          child: EmpireOverviewPanel(
            player: _player,
            state: EmpireOverviewReady(_view(noReady)),
            onUnit: onUnit ?? (_) => fail('Unexpected unit selection'),
            onCity: (_) => fail('Unexpected city selection'),
            onClose: () => fail('Unexpected close'),
            onRetry: () => fail('Unexpected retry'),
          ),
        ),
      ),
    ),
  ),
);
