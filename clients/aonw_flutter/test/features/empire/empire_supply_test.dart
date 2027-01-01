import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';

final _priority = find.byKey(const ValueKey(('empire-priority', 'supply')));
final _filter = find.byKey(const ValueKey(('empire-filter', 'supply')));

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final kind in [VisibleUnitKind.worker, VisibleUnitKind.warrior])
        MapSpriteCatalog.idleUnitSequence(kind).frame(0),
    ]);
  });

  for (final (size, locale, scale) in [
    (const Size(1024, 800), 'en', 1.0),
    (const Size(360, 720), 'pl', 2.0),
  ]) {
    testWidgets('supply report focuses each affected unit once at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final selected = <String>[];
      await tester.pumpWidget(
        _app(_player(), selected.add, locale: locale, scale: scale),
      );
      await tester.pumpAndSettle();
      final l10n = tester.element(_priority).aonwL10n;
      expect(find.text('${l10n.supplyDisruptions} · 3'), findsOneWidget);
      await _tap(tester, _priority);
      expect(selected, isEmpty);
      expect(_filter, findsOneWidget);
      expect(find.text('Enemy'), findsNothing);
      expect(find.text('Hidden'), findsNothing);
      expect(find.text('Available'), findsNothing);
      for (final (id, message) in [
        ('crew', l10n.workerBypassStopReason('anchorLost')),
        ('halted', l10n.supplyReturnReason('enemyRange')),
        ('hungry', l10n.supplyMapDestination('none')),
      ]) {
        final row = find.byKey(ValueKey(('empire-unit', id)));
        if (row.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            row,
            140,
            scrollable: find.byType(Scrollable).first,
          );
        }
        expect(
          find.descendant(of: row, matching: find.textContaining(message)),
          findsOneWidget,
        );
        if (id == 'crew') {
          expect(
            find.textContaining(l10n.workerBypassStoppedAt(2, 1)),
            findsOneWidget,
          );
        }
        await _tap(tester, row);
      }
      expect(selected, ['crew', 'halted', 'hungry']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the last resolved supply issue closes the filter', (
    tester,
  ) async {
    final selected = <String>[];
    await tester.pumpWidget(_app(_player(), selected.add));
    await tester.pumpAndSettle();
    await _tap(tester, _priority);
    await tester.pumpWidget(
      _app(testMapScene(units: const []).player, selected.add),
    );
    await tester.pumpAndSettle();
    expect(_filter, findsNothing);
    expect(_priority, findsNothing);
    expect(find.byKey(const ValueKey('empire-priorities')), findsOneWidget);
    expect(selected, isEmpty);
  });

  test('a stop is visible only on the current idle worker in sight', () {
    final player = _player();
    final own = player.controlledUnitById('crew')!;
    expect(player.visibleBypassStop(own), isNotNull);
    for (final id in ['enemy', 'hidden', 'assigned']) {
      expect(player.visibleBypassStop(player.visibleUnitById(id)!), isNull);
    }
    expect(_player().visibleBypassStop(own), isNull);
    expect(
      targetFeedbackPlayer(
        player,
        actorPlayerId: 'other',
      ).visibleBypassStop(own),
      isNull,
    );
  });
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Widget _app(
  PlayerMapView player,
  ValueChanged<String> onUnit, {
  String locale = 'en',
  double scale = 1,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: Locale(locale),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: EmpireOverviewPanel(
          player: player,
          state: EmpireOverviewReady(testEmpireOverview(player)),
          onUnit: onUnit,
          onCity: (_) => fail('Unexpected city selection'),
          onClose: () => fail('Unexpected close'),
          onRetry: () => fail('Unexpected retry'),
        ),
      ),
    ),
  ),
);

PlayerMapView _player() {
  const stop = BypassStopView(
    reason: BypassStopReasonView.anchorLost,
    endpoint: (col: 2, row: 1),
  );
  VisibleUnitView crew(
    String id,
    String name, {
    bool hidden = false,
    bool foreign = false,
    bool assigned = false,
  }) => testVisibleUnit(
    id: id,
    name: name,
    ownerPlayerId: foreign ? 'other' : 'preview-player',
    kind: VisibleUnitKind.worker,
    bypassStop: stop,
    coordinate: (col: hidden ? 1 : 0, row: 0),
    workerAssignment: assigned ? (col: 0, row: 0) : null,
  );
  return targetFeedbackPlayer(
    testMapScene(
      units: [
        testVisibleUnit(
          id: 'hungry',
          name: 'Hungry',
          kind: VisibleUnitKind.warrior,
          needsArmySupply: true,
        ),
        crew('crew', 'Crew'),
        testVisibleUnit(
          id: 'halted',
          name: 'Halted',
          kind: VisibleUnitKind.warrior,
          needsArmySupply: true,
          supplyReturnStop: SupplyReturnStopView.enemyRange,
        ),
        testVisibleUnit(
          id: 'available',
          name: 'Available',
          kind: VisibleUnitKind.warrior,
        ),
        crew('enemy', 'Enemy', foreign: true),
        crew('hidden', 'Hidden', hidden: true),
        crew('assigned', 'Assigned', assigned: true),
      ],
    ).player,
    fog: MapFogView(
      enabled: true,
      visibleHexes: const [(col: 0, row: 0)],
      discoveredHexes: const [(col: 0, row: 0), (col: 2, row: 1)],
    ),
  );
}
