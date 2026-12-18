import 'dart:io';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/map/presentation/widgets/starter_map_golden_support.dart';
import '../support/m2_board_fixture.dart';
import '../support/map_test_fixture.dart';

PlayerMapView _player(String hash, bool fog) {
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
    stamp: preview.stamp,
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
  testWidgets('Starter board with all tiles visible and behind fog', (
    tester,
  ) async {
    final loaded = await loadStarterMapGoldenFixture(tester);
    final game = AonwFlameGame()..setReducedMotion(true);
    for (final fog in [false, true]) {
      final name = fog ? 'fog' : 'visible';
      final player = _player(loaded.map.contentHash, fog);
      game.replaceScene(
        MapRenderSnapshot(
          map: loaded.map,
          interaction: const MapInteractionState(viewMode: MapViewMode.tile),
          reference: loaded.reference,
          player: player,
        ),
      );
      if (!fog) {
        await tester.runAsync(() async {
          final frames = SpriteFrames.createScope();
          addTearDown(frames.dispose);
          await frames.preload([
            MapSpriteCatalog.city(player.cities.single),
            ...MapSpriteCatalog.idleUnitFrames(VisibleUnitKind.warrior),
          ]);
          await game.world.tileDetailsLayer.debugPreloadVisibleFrames();
        });
        await BoardFixture.mount(tester, game);
        await tester.runAsync(
          () => game.world.unitLayer
              .componentForUnit('warrior')!
              .debugLoadSprite(),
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
      final image = await BoardFixture.capture(
        tester,
        game,
        'board_${name}_current',
        fog: fog,
      );
      if (BoardFixture.output.isNotEmpty) {
        await tester.runAsync(() => _compare(image, name));
      }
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
    for (var i = 0; i < a.length; i += 4) {
      var delta = 0;
      for (var c = i; c < i + 4; c++) {
        delta += (a[c] - b[c]).abs();
      }
      if (delta > 0) changed++;
      total += delta;
    }
    final pixels = current.width * current.height;
    debugPrint(
      'Starter $name: $changed/$pixels different pixels, '
      'RGBA MAE ${(total / a.length).toStringAsFixed(4)} / 255',
    );
  } finally {
    archived.dispose();
  }
}
