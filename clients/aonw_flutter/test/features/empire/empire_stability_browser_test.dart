import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_statistics.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';
import 'empire_stability_fixture.dart';

final _stability = find.byKey(const ValueKey(('empire-filter', 'stability')));
final _economy = find.byKey(const ValueKey(('empire-filter', 'economy')));
final _units = find.byKey(const ValueKey(('empire-filter', 'units')));
final _overview = find.byType(EmpireStatistics);
final _net = find.byKey(const ValueKey('empire-stability-net'));
final _advice = find.byKey(const ValueKey('empire-stability-advice'));
final _scroll = find
    .descendant(
      of: find.byKey(const ValueKey('empire-overview-scroll')),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  final player = stabilityPlayer();
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final city in player.cities) MapSpriteCatalog.city(city),
      for (final unit in player.units)
        MapSpriteCatalog.idleUnitSequence(unit.kind).frame(0),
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
    testWidgets('empire golden stability $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        _app(player, locale: const Locale('pl'), idle: true),
      );
      await _tap(tester, _stability);
      await expectLater(
        find.byKey(const ValueKey('empire-stability-golden')),
        matchesGoldenFile('goldens/empire_stability_$name.png'),
      );
    });
  }

  for (final (viewer, keyboard) in [(false, false), (true, true)]) {
    testWidgets(
      'idle advice keeps orders guarded, viewer=$viewer keyboard=$keyboard',
      (tester) async {
        await tester.pumpWidget(_app(player, idle: true, viewer: viewer));
        await _tap(tester, _stability);
        final button = find.byKey(const ValueKey('empire-stability-idle'));
        await tester.scrollUntilVisible(button, 150, scrollable: _scroll);
        await tester.pumpAndSettle();
        if (keyboard) {
          final label = find.descendant(
            of: button,
            matching: find.byType(Text),
          );
          Focus.of(tester.element(label)).requestFocus();
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
        } else {
          await _tap(tester, button);
        }
        expect(_net, findsNothing);
        expect(tester.state<ScrollableState>(_scroll).position.pixels, 0);
        final rows = tester.widgetList<EmpireCityRow>(
          find.byType(EmpireCityRow),
        );
        expect(rows.map((row) => row.summary.cityId), ['city-0']);
        final production = find.byKey(
          const ValueKey(('empire-production', 'city-0')),
        );
        if (viewer) {
          expect(production, findsNothing);
        } else {
          expect(production.hitTestable(), findsOneWidget);
        }
      },
    );
  }

  for (final empty in [true, false]) {
    testWidgets('a viewer can toggle stability, empty=$empty', (tester) async {
      await tester.pumpWidget(
        _app(empty ? testMapScene().player : player, viewer: true),
      );
      expect(_overview, findsOneWidget);
      expect(_net, findsNothing);
      await _tap(tester, _stability);
      expect(_net.hitTestable(), findsOneWidget);
      expect(_overview, findsNothing);
      await _tap(tester, _stability);
      expect(_overview, findsOneWidget);
      expect(_net, findsNothing);
    });
  }

  testWidgets('switching sections does not select objects or issue orders', (
    tester,
  ) async {
    final gold = find.byKey(const ValueKey('empire-gold-net'));
    await tester.pumpWidget(_app(player));
    await _tap(tester, _economy);
    expect(gold, findsOneWidget);
    await _tap(tester, _stability);
    expect(gold, findsNothing);
    expect(_net, findsOneWidget);
    await _tap(tester, _units);
    expect(_net, findsNothing);
    expect(find.byType(EmpireUnitRow), findsWidgets);
    await _tap(tester, _stability);
    expect(find.byType(EmpireUnitRow), findsNothing);
    expect(_net, findsOneWidget);
  });

  testWidgets('a new recipient starts in overview even at the same revision', (
    tester,
  ) async {
    await tester.pumpWidget(_app(player));
    await _tap(tester, _stability);
    expect(_net, findsOneWidget);
    final next = targetFeedbackPlayer(
      testMapScene().player,
      actorPlayerId: 'other-player',
      stamp: player.stamp,
    );
    await tester.pumpWidget(_app(next));
    await tester.pumpAndSettle();
    expect(_net, findsNothing);
    expect(_overview, findsOneWidget);
    await _tap(tester, _stability);
    expect(_net, findsOneWidget);
  });

  testWidgets(
    'an old overview cannot supply stability while the map refreshes',
    (tester) async {
      await tester.pumpWidget(_app(player));
      await _tap(tester, _stability);
      expect(_net, findsOneWidget);
      final next = targetFeedbackPlayer(
        player,
        stamp: testSessionStamp(revision: player.stamp.revision + 1),
      );
      await tester.pumpWidget(_app(next, overviewFor: player));
      expect(_stability, findsNothing);
      expect(_net, findsNothing);
      final l10n = tester.element(find.byType(EmpireOverviewPanel)).aonwL10n;
      expect(find.text(l10n.empireText('loading')), findsOneWidget);
      await tester.pumpWidget(_app(next));
      expect(_overview, findsOneWidget);
      await _tap(tester, _stability);
      expect(_net, findsOneWidget);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('stability scrolls to the end at 320px and 200% in $locale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(player, locale: locale, scale: 2));
      await _tap(tester, _stability);
      await tester.scrollUntilVisible(_net, 180, scrollable: _scroll);
      await tester.pumpAndSettle();
      expect(_net.hitTestable(), findsOneWidget);
      await tester.scrollUntilVisible(_advice, 180, scrollable: _scroll);
      await tester.pumpAndSettle();
      final position = tester.state<ScrollableState>(_scroll).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(position.extentBefore, greaterThan(0));
      expect(position.extentAfter, lessThan(1));
      final screen = tester.getRect(_scroll);
      expect(
        tester.getRect(_advice).bottom,
        inInclusiveRange(screen.top, screen.bottom),
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  if (target.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Widget _app(
  PlayerMapView player, {
  PlayerMapView? overviewFor,
  bool viewer = false,
  bool idle = false,
  Locale locale = const Locale('en'),
  double scale = 1,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: locale,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(
          key: const ValueKey('empire-stability-golden'),
          child: EmpireOverviewPanel(
            player: player,
            state: EmpireOverviewReady(_view(overviewFor ?? player, idle)),
            onProduction: viewer ? null : (_) => fail('Unexpected production'),
            onCity: (_) => fail('Unexpected city selection'),
            onUnit: (_) => fail('Unexpected unit selection'),
            onRetry: () => fail('Unexpected retry'),
            onClose: () => fail('Unexpected close'),
          ),
        ),
      ),
    ),
  ),
);

EmpireOverviewView _view(PlayerMapView player, bool idle) {
  final view = testEmpireOverview(player);
  if (!idle) return view;
  return EmpireOverviewView(
    stamp: view.stamp,
    units: view.units,
    statistics: view.statistics,
    cities: [
      const EmpireCitySummaryView(
        cityId: 'city-0',
        population: 8,
        buildings: 2,
        territoryHexes: 4,
        storedArtifacts: 0,
        producing: false,
        food: 1,
        production: 2,
        gold: 3,
        defense: 5,
        science: 2,
      ),
      ...view.cities.skip(1),
    ],
  );
}
