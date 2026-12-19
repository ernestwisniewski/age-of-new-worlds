import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_viewport_intent.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/presentation/research_discovery_overlay.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/map/presentation/widgets/starter_map_golden_support.dart';
import '../features/research/discovery_fixture.dart' show firstDiscovery;
import '../support/m2_board_fixture.dart';
import '../support/map_test_fixture.dart';

PlayerMapView _player(String hash, bool fog, {bool discovered = false}) {
  final preview = PlayerMapView.preview(
    actorPlayerId: BoardFixture.player,
    actorColorValue: BoardFixture.color,
    stamp: starterMapGoldenStamp(hash),
    turn: BoardFixture.turn,
    pendingAction: null,
    units: [
      testVisibleUnit(
        id: 'warrior',
        ownerPlayerId: BoardFixture.player,
        name: 'Warrior',
        kind: VisibleUnitKind.warrior,
        coordinate: BoardFixture.warrior,
        movementUnits: 4,
        hitPoints: 3,
        maximumHitPoints: 3,
      ),
    ],
    cities: [
      CityView(
        id: 'city',
        name: 'Warsaw',
        ownerPlayerId: BoardFixture.player,
        center: BoardFixture.city,
        visibleControlledHexes: BoardFixture.controlled,
        hitPoints: BoardFixture.cityHp,
        baseHitPoints: 16,
        isCapital: true,
        ownedDetails: OwnedCityDetailsView(
          population: BoardFixture.population,
          storedFood: 0,
          maxHexes: 4,
          territoryRadius: 2,
          workedHexes: const [],
          preferredExpansionHex: null,
        ),
      ),
    ],
  );
  return PlayerMapView(
    actorPlayerId: preview.actorPlayerId,
    stamp: discovered
        ? SessionStampView(
            revision: 1,
            stateDigest: 'a' * 64,
            mapHash: hash,
            rulesetHash: preview.stamp.rulesetHash,
          )
        : preview.stamp,
    recentDiscoveries: [if (discovered) firstDiscovery],
    turnMode: preview.turnMode,
    turnView: preview.turnView,
    participants: preview.participants,
    economy: preview.economy,
    research: preview.research,
    victory: preview.victory,
    diplomacy: preview.diplomacy,
    units: preview.units,
    cities: preview.cities,
    fog: MapFogView(
      enabled: true,
      discoveredHexes: BoardFixture.region(fog ? 1 : 0),
      visibleHexes: BoardFixture.region(fog ? 2 : 0),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(BoardFixture.fonts);
  testWidgets('Starter before and after fog and Mining discovery', (
    tester,
  ) async {
    final loaded = await loadStarterMapGoldenFixture(tester);
    final game = AonwFlameGame()..setReducedMotion(true);
    game.setMapPixelRatio(BoardFixture.pixelRatio);
    final event = ValueNotifier(false);
    addTearDown(event.dispose);
    Widget application(Widget board) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AonwTheme.dark,
      locale: const Locale('en'),
      localizationsDelegates: AonwLocalizations.localizationsDelegates,
      supportedLocales: AonwLocalizations.supportedLocales,
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            board,
            ValueListenableBuilder<bool>(
              valueListenable: event,
              builder: (_, discovered, _) => ResearchDiscoveryOverlay(
                player: _player(
                  loaded.map.contentHash,
                  false,
                  discovered: discovered,
                ),
                session: game,
              ),
            ),
          ],
        ),
      ),
    );
    for (final (:name, :fog, :discovery, :zoom) in BoardFixture.scenes) {
      final player = _player(loaded.map.contentHash, fog);
      game.replaceScene(
        MapRenderSnapshot(
          map: loaded.map,
          interaction: const MapInteractionState(viewMode: MapViewMode.tile),
          reference: loaded.reference,
          player: player,
        ),
      );
      if (name == 'visible') {
        await tester.runAsync(() async {
          final frames = SpriteFrames.createScope();
          addTearDown(frames.dispose);
          await frames.preload([
            const SpriteFrameId('technology.mining'),
            MapSpriteCatalog.city(player.cities.single),
            ...MapSpriteCatalog.idleUnitFrames(VisibleUnitKind.warrior),
          ]);
          await game.world.tileDetailsLayer.debugPreloadVisibleFrames();
        });
        await BoardFixture.mount(
          tester,
          game,
          shell: application,
          size: BoardFixture.viewport,
        );
        await tester.runAsync(
          () => game.world.unitLayer
              .componentForUnit('warrior')!
              .debugLoadSprite(),
        );
      }
      if (discovery) {
        tester.view.physicalSize =
            BoardFixture.desktop * BoardFixture.pixelRatio;
        await tester.pump();
      }
      if (game.mapCamera.zoom != zoom) {
        game.mapCamera.applyIntent(
          MapZoomIntent(
            focalPoint: game.mapCamera.viewportCenter!,
            factor: zoom / game.mapCamera.zoom,
          ),
        );
      }
      game.mapCamera.centerOnWorld(BoardFixture.center);
      await BoardFixture.settle(tester, game);
      expect(
        game.world.cityLayer.debugComponentForCity('city')!.debugSpriteFrame,
        isNotNull,
      );
      expect(
        game.world.unitLayer.componentForUnit('warrior')!.debugSpriteFrame,
        isNotNull,
      );
      if (discovery) event.value = true;
      await BoardFixture.capture(
        tester,
        game,
        'board_${name}_current',
        fog: fog,
        zoom: zoom,
        discovery: discovery,
        compare: BoardFixture.output.isEmpty
            ? null
            : (image) => _compare(image, name),
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

Future<void> _compare(ui.Image current, String name) async {
  final file = File('${BoardFixture.output}/board_${name}_archive.png');
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  final archived = (await codec.getNextFrame()).image;
  codec.dispose();
  try {
    expect(archived.width, current.width);
    expect(archived.height, current.height);
    final a = (await archived.toByteData())!.buffer.asUint8List();
    final b = (await current.toByteData())!.buffer.asUint8List();
    var changed = 0;
    var total = 0;
    var peak = 0;
    for (var i = 0; i < a.length; i += 4) {
      var delta = 0;
      for (var c = i; c < i + 4; c++) {
        final difference = (a[c] - b[c]).abs();
        if (difference > peak) peak = difference;
        delta += difference;
      }
      if (delta > 0) changed++;
      total += delta;
    }
    if (name == 'discovery') {
      // The face is opaque. Leave the rounded corners, dimmed shadow and
      // surrounding terrain to the full-frame comparison below.
      final panelChanges = _changedPanelPixels(a, b, current.width);
      expect(panelChanges, 0, reason: 'Archived opaque Mining panel');
      const pixels = 105000 * BoardFixture.dpr * BoardFixture.dpr;
      debugPrint('Mining panel: $panelChanges/$pixels different pixels');
    }
    final pixels = current.width * current.height;
    debugPrint(
      'Starter $name: $changed/$pixels different pixels, '
      'RGBA MAE ${(total / a.length).toStringAsFixed(4)} / 255, peak $peak',
    );
  } finally {
    archived.dispose();
  }
}

int _changedPanelPixels(Uint8List a, Uint8List b, int width) {
  final pixelsA = a.buffer.asUint32List(a.offsetInBytes);
  final pixelsB = b.buffer.asUint32List(b.offsetInBytes);
  var changed = 0;
  const dpr = BoardFixture.dpr;
  for (var y = 256 * dpr; y < 466 * dpr; y++) {
    for (var x = 390 * dpr; x < 890 * dpr; x++) {
      final index = y * width + x;
      if (pixelsA[index] != pixelsB[index]) changed++;
    }
  }
  return changed;
}
