import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_hints.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/resources/presentation/victory_status_copy.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/native_ai_settings_probe.dart';
import '../../integration_test/support/native_turn_automation_probe.dart';
import '../../integration_test/support/packaged_opening.dart';
import '../support/m2_board_fixture.dart';
import '../support/m2_hud_fixture.dart';
import 'm2_native_turns.dart';

part 'm2_hud_state.dart';

const _output = String.fromEnvironment('AONW_HUD_OUTPUT');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Retain the same decoded assets across all five independent sessions.
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await BoardFixture.fonts();
    await BoardFixture.hudSymbols();
    await frames.preload([
      ...MapSpriteCatalog.idleUnitFrames(VisibleUnitKind.warrior),
      ...MapSpriteCatalog.idleUnitFrames(VisibleUnitKind.settler),
      ...MapResource.values.map(MapSpriteCatalog.resourceFrame),
    ]);
  });
  testWidgets('native HUD on packaged maps', (tester) async {
    expect(_output, isNotEmpty);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final entry in LocalGameCatalog.entries) {
      final name = entry.mapId == 'aonw2_starter' ? 'starter' : entry.mapId;
      if (!hudMaps.contains(name)) continue;
      final turns = hudTurns(name).toList();
      if (turns.contains(1)) {
        for (final screen in HudViewport.requested) {
          await _session(tester, entry, name, [screen], const [1]);
        }
      }
      if (turns.contains(laterTurns.first)) {
        // Resize one paused scene across all viewports before advancing.
        await _session(
          tester,
          entry,
          name,
          HudViewport.requested.toList(),
          laterTurns,
        );
      }
    }
  });
}

Future<void> _session(
  WidgetTester tester,
  LocalGameCatalogEntryView entry,
  String name,
  List<HudViewport> screens,
  List<int> turns,
) async {
  tester.view.physicalSize = screens.first.size;
  final later = turns.first > 1;
  final probe = NativeTurnAutomationProbe(
    tester,
    guideStore: _GuideStore(),
    initialSettings: ClientSettings.defaults.copyWith(
      reducedMotion: true,
      showResearchDiscoveries: later
          ? false
          : ClientSettings.defaults.showResearchDiscoveries,
    ),
  );
  try {
    if (later) {
      await openHudMatch(probe, entry);
    } else {
      await openPackagedMap(probe, entry);
    }
    expect(find.byKey(const ValueKey('skip-first-turn-guide')), findsNothing);
    probe.controller.setMapViewMode(MapViewMode.tile);
    await probe.idle();
    for (final turn in turns) {
      if (later) await advanceToHudTurn(probe, turn);
      final digest = probe.ready.recipient.stamp.stateDigest;
      if (later) {
        await tester.runAsync(() async {
          final save = await probe.gateway.saveSession.exportSaveDocument();
          await File(
            '$_output/hud_${name}_t${turn}_save.json',
          ).writeAsString(save);
        });
      }
      for (final screen in screens) {
        await _frame(tester, probe, name, turn, screen);
        expect(probe.ready.recipient.stamp.stateDigest, digest);
      }
      if (later) {
        tester
            .widget<FlameMapViewport>(find.byType(FlameMapViewport))
            .game
            .resumeEngine();
      } else if (screens.single == HudViewport.phone) {
        await _checkQuickOptions(tester, probe, name);
      }
      expect(tester.takeException(), isNull);
    }
  } finally {
    await probe.close();
  }
}

Future<void> _frame(
  WidgetTester tester,
  NativeTurnAutomationProbe probe,
  String name,
  int turn,
  HudViewport screen,
) async {
  final size = screen.size;
  final id = screen.id(name, turn);
  debugPrint('Capturing $id');
  final viewport = find.byType(FlameMapViewport);
  final game = tester.widget<FlameMapViewport>(viewport).game;
  game.pauseEngine();
  if (tester.view.physicalSize != size) {
    tester.view.physicalSize = size;
    await tester.pump();
    game.stepEngine(stepTime: 0);
  }
  final before = probe.ready.recipient.stamp;

  await BoardFixture.settle(tester, game);
  for (final unit in probe.ready.recipient.units) {
    final component = game.world.unitLayer.componentForUnit(unit.id)!;
    expect(
      component.debugSpriteFrame?.id.value,
      endsWith('.idle.0'),
      reason: unit.id,
    );
  }
  await tester.pump();
  expect(probe.ready.recipient.turn, turn);
  expect(probe.ready.interaction.selectedUnitId, 'player-1-warrior');
  expect(probe.ready.interaction.viewMode, MapViewMode.tile);
  expect(probe.count('endTurn'), turn - 1);
  expect(tester.takeException(), isNull);
  expect(tester.getRect(viewport), Offset.zero & size);
  if (turn == 1) {
    expect(game.world.debugScene!.hiddenMapResources, {
      MapResource.horses,
      MapResource.coal,
      MapResource.oil,
      MapResource.aluminium,
      MapResource.uranium,
    });
  }
  final state = _snapshot(probe, game, name, size);
  final options = probe.ready.interaction.actionDeck!.options!;
  expect(options.unitId, state['selected']);
  expect(options.maximumHitPoints, 10);
  expect(options.hitPoints, turn == 1 ? equals(10) : inInclusiveRange(1, 10));
  expect(find.text('Move 3/3 • HP ${options.hitPoints}/10'), findsOneWidget);
  expect(find.byKey(const ValueKey('map-selection-scroll')), findsNothing);
  _checkOrders(tester, size);
  _checkResourceBar(tester, screen);
  _checkRail(tester, turn, state);
  final base = '$_output/hud_$id';
  await _capture(tester, '${base}_current.png', size);
  await tester.runAsync(
    () => File('${base}_state.json').writeAsString(jsonEncode(state)),
  );
  await _checkRoster(tester, probe, screen);
  if (screen == HudViewport.phone && turn == 15) {
    await _checkPhoneMenu(tester);
  }
  expect(probe.ready.recipient.stamp.revision, before.revision);
  expect(tester.takeException(), isNull);
}

Future<void> _checkPhoneMenu(WidgetTester tester) async {
  final menu = tester.getRect(find.byKey(const ValueKey('open-settings')));
  final gold = find.byKey(const ValueKey('resource-gold'));
  final initial = tester.getRect(gold);
  await tester.tapAt(menu.centerRight - const Offset(3, 0));
  await tester.pumpAndSettle();
  final leave = find.byKey(const ValueKey('map-menu'));
  expect(leave.hitTestable(), findsOneWidget);
  await tester.tap(leave);
  await tester.pumpAndSettle();
  final cancel = find.byKey(const ValueKey('map-exit-cancel'));
  expect(cancel, findsOneWidget);
  await tester.tap(cancel);
  await tester.pumpAndSettle();
  expect(cancel, findsNothing);

  // The treasury scrim must intercept the same tap while the panel is open.
  await tester.tap(gold);
  await tester.pumpAndSettle();
  final dismiss = find.byKey(const ValueKey('resource-dismiss'));
  expect(dismiss, findsOneWidget);
  await tester.tapAt(menu.centerRight - const Offset(3, 0));
  await tester.pumpAndSettle();
  expect(dismiss, findsNothing);
  expect(cancel, findsNothing);
  expect(find.byKey(const ValueKey('map-options-panel')), findsNothing);
  expect(tester.getRect(gold), initial);
  await tester.tap(find.byKey(const ValueKey('resource-turn')));
  await tester.pumpAndSettle();
  for (final key in ['resource-resources', 'resource-victory']) {
    final link = find.byKey(ValueKey(key));
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    expect(link.hitTestable(), findsOneWidget);
  }
  await tester.tap(find.byKey(const ValueKey('close-resource-details')));
  await tester.pumpAndSettle();
  expect(dismiss, findsNothing);
}

Future<void> _checkQuickOptions(
  WidgetTester tester,
  NativeTurnAutomationProbe probe,
  String name,
) async {
  final before = probe.ready;
  final preferred = probe.settings.settings.preferredMapViewMode;
  if (name == 'starter') {
    await probe.tap(const ValueKey('open-settings'));
    await tester.pumpAndSettle();
    final panel = find.byKey(const ValueKey('map-options-panel'));
    expect(tester.getRect(panel), const Rect.fromLTWH(12, 76, 366, 341));
    for (final key in [
      'save-game',
      'open-diplomacy',
      'map-layers',
      'open-all-settings',
      'map-menu',
    ]) {
      expect(
        find.byKey(ValueKey(key)).hitTestable(),
        findsOneWidget,
        reason: key,
      );
    }
    await _capture(
      tester,
      '$_output/options_current.png',
      HudViewport.phone.size,
    );
  } else if (name == 'dravonia') {
    await probe.tap(const ValueKey('open-settings'));
    await probe.tap(const ValueKey('map-layers'));
    await tester.tap(find.text('Graphic'));
    await probe.idle();
    expect(probe.ready.interaction.viewMode, MapViewMode.graphic);
    await tester.tap(find.text('Tiles'));
    await probe.idle();
    expect(probe.ready.interaction.viewMode, MapViewMode.tile);
  } else if (name == 'myranth') {
    await probe.toggleAiBatterySaver(true);
    await probe.toggleAiBatterySaver(false);
  }
  expect(probe.ready.recipient.stamp.revision, before.recipient.stamp.revision);
  expect(
    probe.ready.interaction.selectedUnitId,
    before.interaction.selectedUnitId,
  );
  expect(probe.settings.settings.preferredMapViewMode, preferred);
  expect(probe.count('endTurn'), 0);
}

void _checkOrders(WidgetTester tester, Size size) {
  final dock = tester.getRect(find.byKey(const ValueKey('map-bottom-dock')));
  final width = (size.width - 24).clamp(0, 440).toDouble();
  expect(dock.width, width);
  // The opening movement hint sits above the card and disappears on later turns.
  final card = tester.getRect(find.byKey(const ValueKey('map-order-card')));
  expect(dock.bottom - card.top, 169);
  expect(dock.center.dx, size.width / 2);
  expect(dock.bottom, size.height - 12);
  final title = tester.getRect(
    find.byKey(const ValueKey('map-selection-context')),
  );
  final next = tester.getRect(find.byKey(const ValueKey('end-turn')));
  final buttonWidth = (width - 20 - 3 * 4) / 4;
  for (final (index, key) in const [
    ValueKey('unit-move-targeting'),
    ValueKey('unit-attack-targeting'),
    ValueKey(('unit-action', 'fortify')),
    ValueKey(('unit-action', 'skip')),
  ].indexed) {
    final button = tester.getRect(find.byKey(key));
    expect(
      button.left,
      dock.left + 10 + index * (buttonWidth + 4),
      reason: '$key',
    );
    expect(button.size, Size(buttonWidth, 52));
    expect(button.top, title.bottom + 4);
    expect(button.bottom, lessThan(next.top));
  }
}

void _checkResourceBar(WidgetTester tester, HudViewport screen) {
  final width = screen == HudViewport.phone ? 366.0 : 488.0;
  final bar = tester.getRect(find.byKey(const ValueKey('map-resource-bar')));
  expect(bar, Rect.fromLTWH(12, 12, width, 48));
  final surface = find.byKey(const ValueKey('map-resource-surface'));
  expect(tester.getRect(surface), Rect.fromLTWH(12, 16, width, 40));
  final menu = find.byKey(const ValueKey('open-settings'));
  expect(tester.getRect(menu), const Rect.fromLTWH(12, 12, 48, 48));
  expect(menu.hitTestable(at: const Alignment(0.9, 0)), findsOneWidget);
  var right = tester.getRect(menu).right;
  for (final kind in ['gold', 'science', 'stability', 'turn']) {
    final counter = find.byKey(ValueKey('resource-$kind'));
    final rect = tester.getRect(counter);
    expect(rect.center.dy, bar.center.dy, reason: kind);
    expect(rect.shortestSide, greaterThanOrEqualTo(48));
    expect(rect.left, greaterThanOrEqualTo(right), reason: kind);
    expect(rect.right, lessThanOrEqualTo(bar.right + 0.01));
    expect(counter.hitTestable(), findsOneWidget, reason: kind);
    right = rect.right;
  }
  for (final key in [
    'resource-resources',
    'resource-victory',
    'map-menu',
    'save-game',
    'map-view-mode-toggle',
    'open-diplomacy',
  ]) {
    expect(find.byKey(ValueKey(key)), findsNothing, reason: key);
  }
}

void _checkRail(WidgetTester tester, int turn, Map<String, Object?> state) {
  final hints = AonwHudHints.of(
    tester.element(find.byKey(const ValueKey('open-map-hints'))),
  );
  if (turn == 1) expect(hints, isEmpty);
  expect(
    tester.getRect(find.byKey(const ValueKey('map-side-rail'))),
    const Rect.fromLTWH(12, 76, 48, 240),
  );
  const actions = [
    'open-objectives',
    'open-research',
    'open-empire',
    'open-activity',
    'open-map-hints',
  ];
  for (final (index, key) in actions.indexed) {
    final finder = find.byKey(ValueKey(key));
    expect(
      tester.getRect(finder),
      Rect.fromLTWH(12, 76 + 48.0 * index, 48, 48),
    );
    expect(finder.hitTestable(), findsOneWidget, reason: key);
    final button = tester.widget<AonwHudIconButton>(finder);
    if (key == 'open-map-hints' || key == 'open-objectives') {
      final badge = key == 'open-map-hints' && hints.isNotEmpty
          ? hints.length.toString()
          : null;
      expect(button.badgeLabel, badge, reason: key);
      state[key] = button.badgeLabel;
    }
  }
}

Future<void> _checkRoster(
  WidgetTester tester,
  NativeTurnAutomationProbe probe,
  HudViewport screen,
) async {
  final compact = screen == HudViewport.phone;
  final roster = find.byKey(const ValueKey('open-players'));
  final participants = probe.ready.recipient.participants;
  Finder circle(String id) => find.byKey(ValueKey('player-circle-$id'));
  if (compact) {
    expect(tester.getRect(roster), const Rect.fromLTWH(330, 76, 48, 48));
    expect(circle(participants.first.id), findsNothing);
    await tester.tap(roster);
    await tester.pumpAndSettle();
  } else {
    expect(roster, findsNothing);
  }
  final x = screen.size.width - (compact ? 36 : 34);
  final y = compact ? 124.0 : 74.0;
  for (final (index, player) in participants.indexed) {
    expect(
      tester.getCenter(circle(player.id)),
      Offset(x, y + (index == 0 ? 24 : 87.0 + 42 * (index - 1))),
      reason: player.id,
    );
    expect(
      find.byKey(ValueKey('player-avatar-${player.id}')).hitTestable(),
      findsOneWidget,
    );
  }
  if (compact) {
    await tester.tap(roster);
    await tester.pumpAndSettle();
    expect(circle(participants.first.id), findsNothing);
  }
}

Future<void> _capture(WidgetTester tester, String path, Size size) async {
  final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    try {
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      await File(path).writeAsBytes(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
}

// Start a new tutorial for each capture without writing user preferences.
final class _GuideStore implements FirstTurnGuideStore {
  @override
  Future<Map<String, FirstTurnGuideProgress>> load(String sessionKey) async =>
      const {};

  @override
  Future<void> save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  ) async {}
}
