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
  for (final (key, left) in const [
    (ValueKey('unit-move-targeting'), -178.0),
    (ValueKey('unit-attack-targeting'), -84.0),
    (ValueKey(('unit-action', 'skip')), 10.0),
    (ValueKey(('unit-action', 'fortify')), 98.0),
  ]) {
    expect(
      tester.getRect(find.byKey(key)),
      Rect.fromLTWH(left + size.width / 2, size.height - 196, 80, 64),
      reason: '$name $key',
    );
  }
  for (final kind in [
    'gold',
    'science',
    'stability',
    'resources',
    'turn',
    'victory',
  ]) {
    final pill = find.byKey(ValueKey('resource-$kind'));
    final rect = tester.getRect(pill);
    expect(rect.center.dy, 27, reason: '$name $kind');
    expect(rect.height, greaterThanOrEqualTo(44));
    if (turn == 1) expect(rect.left, greaterThanOrEqualTo(84));
    expect(pill.hitTestable(), findsOneWidget, reason: '$name $kind');
    expect(rect.right, lessThanOrEqualTo(size.width - 14));
  }
  final hints = AonwHudHints.of(
    tester.element(find.byKey(const ValueKey('open-map-hints'))),
  );
  if (turn == 1) expect(hints, isEmpty);
  // One movement instruction plus each minimized notification group.
  for (final (key, badge, y) in [
    ('open-map-hints', '${1 + hints.length}', screen.hintsTop),
    ('open-objectives', '3', screen.hintsTop + 48),
  ]) {
    final finder = find.byKey(ValueKey(key));
    final button = tester.widget<AonwHudIconButton>(finder);
    expect(button.badgeLabel, badge, reason: '$name $key');
    expect(tester.getTopLeft(finder), Offset(screen.railLeft, y));
    state[key] = button.badgeLabel;
  }
  _checkLiveControls(tester, probe, name, screen);
  final base = '$_output/hud_$id';
  await _capture(tester, '${base}_current.png', size);
  await tester.runAsync(
    () => File('${base}_state.json').writeAsString(jsonEncode(state)),
  );
  if (screen == HudViewport.phone && turn == 15) {
    await _checkPhoneMenu(tester);
  }
  expect(probe.ready.recipient.stamp.revision, before.revision);
  expect(tester.takeException(), isNull);
}

Future<void> _checkPhoneMenu(WidgetTester tester) async {
  final menu = tester.getRect(find.byKey(const ValueKey('map-menu')));
  final gold = find.byKey(const ValueKey('resource-gold'));
  final initial = tester.getRect(gold);
  await tester.tapAt(menu.centerRight - const Offset(3, 0));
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
  expect(tester.getRect(gold), initial);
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
    expect(tester.getRect(panel), const Rect.fromLTWH(60, 86, 286, 560));
    await _capture(
      tester,
      '$_output/options_current.png',
      HudViewport.phone.size,
    );
  } else if (name == 'dravonia') {
    await probe.tap(const ValueKey('open-settings'));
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

void _checkLiveControls(
  WidgetTester tester,
  NativeTurnAutomationProbe probe,
  String name,
  HudViewport screen,
) {
  expect(
    find
        .byKey(const ValueKey('map-menu'))
        .hitTestable(at: const Alignment(0.9, 0)),
    findsOneWidget,
    reason: '$name menu edge',
  );
  for (final (index, player) in probe.ready.recipient.participants.indexed) {
    expect(
      tester.getCenter(find.byKey(ValueKey('player-circle-${player.id}'))),
      Offset(
        screen.size.width - screen.railLeft - 24,
        screen.railTop + (index == 0 ? 24 : 87.0 + 42 * (index - 1)),
      ),
      reason: '$name portrait ${player.id}',
    );
  }
  for (final key in ['save-game', 'map-view-mode-toggle', 'open-diplomacy']) {
    expect(find.byKey(ValueKey(key)), findsNothing, reason: name);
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
