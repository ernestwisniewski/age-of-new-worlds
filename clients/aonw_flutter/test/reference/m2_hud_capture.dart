import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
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
  testWidgets('native turn-one HUD on packaged maps', (tester) async {
    expect(_output, isNotEmpty);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final screen in HudViewport.requested) {
      final size = screen.size;
      tester.view.physicalSize = size;
      for (final entry in LocalGameCatalog.entries) {
        final name = entry.mapId == 'aonw2_starter' ? 'starter' : entry.mapId;
        if (!hudMaps.contains(name)) continue;
        final id = screen.id(name);
        debugPrint('Capturing $id');
        final probe = NativeTurnAutomationProbe(
          tester,
          guideStore: _GuideStore(),
          // Freeze the first idle frame before the native session loads.
          initialSettings: ClientSettings.defaults.copyWith(
            reducedMotion: true,
          ),
        );
        try {
          await openPackagedMap(probe, entry);
          await probe.tap(const ValueKey('skip-first-turn-guide'));
          probe.controller.setMapViewMode(MapViewMode.tile);
          await probe.idle();
          final viewport = find.byType(FlameMapViewport);
          final game = tester.widget<FlameMapViewport>(viewport).game;
          game.pauseEngine();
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
          expect(probe.ready.recipient.turn, 1);
          expect(probe.ready.interaction.selectedUnitId, 'player-1-warrior');
          expect(probe.ready.interaction.viewMode, MapViewMode.tile);
          expect(probe.count('endTurn'), 0);
          expect(tester.takeException(), isNull);
          expect(tester.getRect(viewport), Offset.zero & size);
          expect(game.world.debugScene!.hiddenMapResources, {
            MapResource.horses,
            MapResource.coal,
            MapResource.oil,
            MapResource.aluminium,
            MapResource.uranium,
          });
          final state = _snapshot(probe, game, name, size);
          final options = probe.ready.interaction.actionDeck!.options!;
          expect(options.unitId, state['selected']);
          expect((options.hitPoints, options.maximumHitPoints), (10, 10));
          expect(find.text('Move 3/3 • HP 10/10'), findsOneWidget);
          for (final (key, left) in const [
            (ValueKey('unit-move-targeting'), -114.0),
            (ValueKey('unit-attack-targeting'), -52.0),
            (ValueKey(('unit-action', 'skip')), 10.0),
            (ValueKey(('unit-action', 'fortify')), 66.0),
          ]) {
            expect(
              tester.getRect(find.byKey(key)),
              Rect.fromLTWH(left + size.width / 2, size.height - 180, 48, 48),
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
            expect(rect.left, greaterThanOrEqualTo(84));
            expect(rect.right, lessThanOrEqualTo(size.width - 14));
          }
          for (final (key, badge, y) in [
            ('open-map-hints', '2', screen.hintsTop),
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
          if (screen == HudViewport.phone) {
            await _checkQuickOptions(tester, probe, name);
          }
          expect(tester.takeException(), isNull);
        } finally {
          await probe.close();
        }
      }
    }
  });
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

Map<String, int> _hex(MapHexCoordinate point) => {
  'col': point.col,
  'row': point.row,
};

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

Map<String, Object?> _snapshot(
  NativeTurnAutomationProbe probe,
  AonwFlameGame game,
  String map,
  Size size,
) {
  final state = probe.ready;
  final view = state.recipient;
  final options = state.interaction.actionDeck!.options!;
  final actor = view.participants.singleWhere(
    (p) => p.id == view.actorPlayerId,
  );
  final center = game.mapCamera.worldAtScreen((
    x: size.width / 2,
    y: size.height / 2,
  ))!;
  return {
    'map': map,
    'width': size.width.toInt(),
    'height': size.height.toInt(),
    'turn': view.turn,
    'player': actor.id,
    'playerName': actor.name,
    'color': actor.colorValue,
    'gold': view.economy.gold,
    'goldPerTurn': view.economy.forecast.netPerTurn,
    'stability': view.economy.forecast.stability.effectiveNet,
    'availableResources':
        view.economy.strategicResourceInventory.availableTypeCount,
    'totalResources': view.economy.strategicResourceInventory.balances.length,
    'storedArtifacts': view.victory.ownCultural.uniqueStoredArtifacts,
    'requiredArtifacts': view.victory.culturalRequiredArtifacts,
    'controlThreshold': view.victory.dominationRequiredControlPercent,
    'holdTurns': view.victory.dominationRequiredHoldTurns,
    'turnLimit': view.victory.turnLimit,
    'victoryLabel': victoryStatusLabel(
      view.victory.status,
      view.victory,
      probe.tester.element(find.byType(FlameMapViewport)).aonwL10n,
      compact: true,
    ),
    'participants': [
      for (final p in view.participants)
        {
          'id': p.id,
          'name': p.name,
          'color': p.colorValue,
          'country': p.country.name,
          'kind': p.kind.name,
        },
    ],
    'science': view.research.sciencePerTurn,
    'selected': state.interaction.selectedUnitId,
    'moveTargeting': state.interaction.moveTargeting,
    'zoom': game.mapCamera.zoom,
    'cameraX': center.x,
    'cameraY': center.y,
    'visible': view.fog.visibleHexes.map(_hex).toList(),
    'explored': view.fog.discoveredHexes.map(_hex).toList(),
    'deposits': [
      for (final entry in view.fog.discoveredResources.entries)
        {..._hex(entry.key), 'resource': entry.value.name},
    ],
    'units': [
      for (final unit in view.units)
        {
          'id': unit.id,
          'owner': unit.ownerPlayerId,
          'type': unit.kind.name,
          'name': unit.name,
          ..._hex(unit.coordinate),
          'movement': unit.movementUnits,
          'hp': unit.id == options.unitId ? options.hitPoints : unit.hitPoints,
          'maxHp': unit.id == options.unitId
              ? options.maximumHitPoints
              : unit.maximumHitPoints,
        },
    ],
    'artifacts': [
      for (final item in view.artifacts)
        if (item.location case MapArtifactLocationView(:final coordinate))
          {'id': item.id, 'type': item.kind.name, ..._hex(coordinate)},
    ],
  };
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
