import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/game/map/objective_map_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';
import 'map_image_golden.dart';

final _sites = [
  for (final (col, type) in MapObjectiveType.values.indexed)
    MapObjectiveView(
      id: type.name,
      type: type,
      coordinate: (col: col, row: 0),
      requiredHoldTurns: 3,
      victoryPoints: 5,
      goldPerTurn: 1,
    ),
];
final _scene = testMapScene(
  cols: 4,
  objectives: _sites,
  actorColorValue: 0xff368dd7,
);
final _map = _scene.map;
final _cache = MapStaticRenderCache.build(_map);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'matches the archived four badges at rest, maximum and minimum glow',
    () async {
      final layer = MapObjectiveLayerComponent()
        ..applyMap(_map, _cache, _player());
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      for (var row = 0; row < 3; row++) {
        if (row > 0) layer.advancePulse(row == 1 ? .35 : .7);
        for (final (col, site) in _sites.indexed) {
          final marker = layer.debugComponentForObjective(site.id)!;
          canvas.save();
          canvas.translate(col * 112.0 + 37, row * 104.0 + 34);
          marker.render(canvas);
          canvas.restore();
        }
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(448, 312);
      addTearDown(picture.dispose);
      addTearDown(image.dispose);
      // Rendered by MapObjectiveMarker at c6473641, with identical player colors.
      await expectMapGolden(image, 'goldens/archived_objective_markers.png');
    },
  );

  test(
    'updates control, occupancy and visibility without changing the map',
    () async {
      final layer = MapObjectiveLayerComponent()
        ..applyMap(_map, _cache, _player(occupied: true));
      final site = _sites[2];
      final marker = layer.debugComponentForObjective(site.id)!;
      final center = _cache.projection.hexTopFaceCenter(site.coordinate);
      expect(marker.position.x, closeTo(center.x + 22, 0.001));
      expect(marker.position.y, closeTo(center.y - 49, 0.001));
      final held = await _render(marker);
      final memory = MapFogView(
        enabled: true,
        discoveredHexes: [site.coordinate],
        visibleHexes: const [],
      );
      layer.applyMap(_map, _cache, _player(fog: memory));
      expect(layer.debugObjectiveCount, 1);
      expect(layer.debugComponentForObjective(site.id), same(marker));
      expect(marker.position.x, closeTo(center.x, 0.001));
      expect(marker.position.y, closeTo(center.y - 31, 0.001));
      final remembered = await _render(marker);
      expect(remembered, isNot(orderedEquals(held)));
      layer.applyMap(_map, _cache, _scene.player);
      expect(await _render(marker), orderedEquals(remembered));
      layer.applyMap(
        _map,
        _cache,
        _player(
          fog: MapFogView(
            enabled: true,
            discoveredHexes: const [],
            visibleHexes: const [],
          ),
        ),
      );
      expect(layer.isVisible, isFalse);
      expect(marker.isVisible, isFalse);
      expect(layer.debugObjectiveCount, 0);
      layer.applyMap(_map, _cache, _player());
      expect(
        await _render(layer.debugComponentForObjective(site.id)!),
        orderedEquals(held),
      );
    },
  );

  test(
    'visible ruins retain a disclosed hold without a visible city center',
    () async {
      final layer = MapObjectiveLayerComponent();
      final ruins = _sites.singleWhere(
        (site) => site.type == MapObjectiveType.ruins,
      );
      final fog = MapFogView(
        enabled: true,
        discoveredHexes: [ruins.coordinate],
        visibleHexes: [ruins.coordinate],
      );
      layer.applyMap(_map, _cache, _player(fog: fog));
      final marker = layer.debugComponentForObjective(ruins.id)!;
      final neutral = await _render(marker);
      Future<List<int>> completed(int turns) async {
        final player = _player(fog: fog, ruinsHold: turns);
        expect(player.cities, isEmpty);
        expect(player.units, isEmpty);
        layer.applyMap(_map, _cache, player);
        expect(layer.debugComponentForObjective(ruins.id), same(marker));
        return _render(marker);
      }

      // Starter has six settled turns at turn 5 and 26 at turn 15. Both
      // must draw the same full rim even though the rival city is hidden.
      final full = await completed(6);
      expect(full, isNot(orderedEquals(neutral)));
      expect(await completed(26), orderedEquals(full));
      layer.applyMap(_map, _cache, _player(fog: fog));
      expect(await _render(marker), orderedEquals(neutral));
    },
  );

  test(
    'strategic zoom is capped and reduced motion restores the initial glow',
    () {
      final layer = MapObjectiveLayerComponent()
        ..setMarkerZoom(0.1)
        ..applyMap(_map, _cache, _player());
      final marker = layer.debugComponentForObjective(_sites.first.id)!;
      expect(marker.scale.x, closeTo(2.4, 0.00001));
      layer.setMarkerZoom(0.5);
      expect(marker.scale.y, closeTo(1.1, 0.00001));
      layer.setMarkerZoom(1);
      expect(marker.scale.x, 1);
      layer.advancePulse(.35);
      expect(marker.debugPulse, 1);
      layer.setReducedMotion(true);
      layer.advancePulse(.35);
      expect(marker.debugPulse, .5);
      layer.setReducedMotion(false);
      layer.advancePulse(double.nan);
      layer.advancePulse(1.05);
      expect(marker.debugPulse, closeTo(0, .001));
    },
  );
}

Future<List<int>> _render(MapObjectiveComponent marker) async {
  final recorder = ui.PictureRecorder();
  marker.render(ui.Canvas(recorder)..translate(37, 34));
  final picture = recorder.endRecording();
  final image = await picture.toImage(112, 104);
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

PlayerMapView _player({
  bool occupied = false,
  MapFogView? fog,
  int? ruinsHold,
}) {
  final source = _scene.player;
  final victory = source.victory;
  const states = [
    MapObjectiveStatusView.neutral,
    MapObjectiveStatusView.contested,
    MapObjectiveStatusView.holding,
    MapObjectiveStatusView.completed,
  ];
  return PlayerMapView(
    actorPlayerId: source.actorPlayerId,
    stamp: source.stamp,
    turnMode: source.turnMode,
    participants: [
      ...source.participants,
      if (ruinsHold != null)
        const MatchParticipantView(
          id: 'rival',
          name: 'Rival',
          colorValue: 0xffee6c4d,
          country: MatchParticipantCountryView.japan,
          kind: MatchParticipantKindView.ai,
        ),
    ],
    fog: fog ?? source.fog,
    economy: source.economy,
    research: source.research,
    turnView: source.turnView,
    diplomacy: source.diplomacy,
    units: [if (occupied) testVisibleUnit(coordinate: _sites[2].coordinate)],
    victory: PlayerVictoryView(
      guidance: victory.guidance,
      status: victory.status,
      conquestEnabled: false,
      dominationEnabled: false,
      dominationRequiredControlPercent: 60,
      dominationRequiredHoldTurns: 5,
      culturalEnabled: false,
      culturalRequiredArtifacts: 6,
      culturalRequiredHoldTurns: 5,
      scoreFallbackEnabled: false,
      turnLimit: null,
      remainingTurns: null,
      scoreByPlayerId: const {},
      domination: const [],
      ownCultural: victory.ownCultural,
      mapObjectives: [
        for (final (index, site) in _sites.indexed)
          if (site.type == MapObjectiveType.ruins && ruinsHold != null)
            MapObjectiveProgressView(
              objectiveId: site.id,
              status: MapObjectiveStatusView.completed,
              controllerPlayerId: 'rival',
              holdTurns: ruinsHold,
            )
          else
            MapObjectiveProgressView(
              objectiveId: site.id,
              status: states[index],
              controllerPlayerId: index >= 2 ? source.actorPlayerId : null,
              holdTurns: const [0, 0, 1, 3][index],
            ),
      ],
    ),
  );
}
