import 'dart:ffi' show Abi;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/artifact_map_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:aonw_flutter/game/presentation/flame_scene_patch.dart';
import 'package:crypto/crypto.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

const _tile = (col: 1, row: 0);
const _id = 'relic';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stationary artifacts react to selection, occupancy and zoom', () async {
    final layer = MapArtifactLayerComponent();
    final initial = _snapshot();
    final cache = MapStaticRenderCache.build(initial.map);
    final center = cache.projection.hexTopFaceCenter(_tile);
    layer.applyPatch(FlameScenePatch.between(null, initial), cache);
    final marker = layer.debugComponentForArtifact(_id)!;
    expect(marker.size.toOffset(), const ui.Offset(34, 36));
    expect(marker.position.x, closeTo(center.x, 0.001));
    expect(marker.position.y, closeTo(center.y - 7, 0.001));
    expect(marker.debugSelected, isFalse);
    final unselected = await _render(marker);
    final selected = _snapshot(selected: true, occupied: true);
    final patch = FlameScenePatch.between(initial, selected);
    expect(patch.artifactUpserts, isEmpty);
    layer.applyPatch(patch, cache);
    expect(layer.debugComponentForArtifact(_id), same(marker));
    expect(marker.position.x, closeTo(center.x - 24, 0.001));
    expect(marker.position.y, closeTo(center.y - 31, 0.001));
    expect(marker.debugSelected, isTrue);
    expect(await _render(marker), isNot(equals(unselected)));
    layer.setMarkerZoom(0.25);
    expect(marker.scale.x, closeTo(2.2, 0.001));
    layer.setMarkerZoom(0.1);
    expect(marker.scale.y, closeTo(2.4, 0.001));
    layer.setMarkerZoom(1);
    layer.applyPatch(FlameScenePatch.between(selected, initial), cache);
    expect(marker.scale.x, 1);
    expect(marker.debugSelected, isFalse);
    expect(marker.position.x, closeTo(center.x, 0.001));
    expect(marker.position.y, closeTo(center.y - 7, 0.001));
    expect(await _render(marker), unselected);
    expect(layer.debugUpdatedCount, 0);
  });

  test('remembered and hidden hexes cannot disclose a dynamic marker', () {
    final layer = MapArtifactLayerComponent();
    final initial = _snapshot();
    final cache = MapStaticRenderCache.build(initial.map);
    layer.applyPatch(FlameScenePatch.between(null, initial), cache);
    for (final discovered in [true, false]) {
      final previous = layer.debugComponentForArtifact(_id)!;
      final obscured = _snapshot(
        fog: MapFogView(
          enabled: true,
          discoveredHexes: discovered ? [_tile] : [],
          visibleHexes: const [],
        ),
      );
      layer.applyPatch(FlameScenePatch.between(initial, obscured), cache);
      expect(previous.isVisible, isFalse);
      expect(layer.debugArtifactCount, 0);
      expect(layer.hasVisibleMarkers(ui.Rect.largest), isFalse);
      layer.applyPatch(FlameScenePatch.between(obscured, initial), cache);
      expect(layer.debugArtifactCount, 1);
    }
  });

  test(
    'the halo is clipped conservatively and stops in reduced motion',
    () async {
      final layer = MapArtifactLayerComponent();
      final scene = _snapshot();
      layer.applyPatch(
        FlameScenePatch.between(null, scene),
        MapStaticRenderCache.build(scene.map),
      );
      final marker = layer.debugComponentForArtifact(_id)!;
      final origin = marker.position.toOffset();
      final edge = const ui.Rect.fromLTWH(38, -5, 5, 10).shift(origin);
      final far = const ui.Rect.fromLTWH(500, 500, 5, 5).shift(origin);
      expect(layer.hasVisibleMarkers(edge), isTrue);
      expect(layer.hasVisibleMarkers(far), isFalse);
      final recorder = ui.PictureRecorder();
      marker.render(ui.Canvas(recorder)..clipRect(far));
      recorder.endRecording().dispose();
      expect(marker.debugPaintCount, 0);
      expect(marker.debugPulse, 0.5);
      final initial = await _render(marker);
      layer.advancePulse(0.3125);
      expect(marker.debugPulse, 1);
      final peak = await _render(marker);
      expect(peak[4 * (72 * 160 + 118) + 3], greaterThan(0));
      for (final invalid in [double.nan, -1.0, 0.0, double.infinity]) {
        layer.advancePulse(invalid);
        expect(marker.debugPulse, 1);
      }
      layer.advancePulse(0.625);
      expect(marker.debugPulse, 0);
      layer.advancePulse(0.3125);
      expect(await _render(marker), initial);
      layer.advancePulse(0.1);
      layer.setReducedMotion(true);
      layer.advancePulse(0.3125);
      expect(await _render(marker), initial);
      expect(layer.hasVisibleMarkers(edge), isFalse);
      layer.setReducedMotion(false);
      expect(layer.hasVisibleMarkers(edge), isTrue);
      layer.clearLayer();
      expect(layer.hasVisibleMarkers(edge), isFalse);
    },
  );

  test(
    'all eight artifact markers match the archive throughout the pulse',
    () async {
      // aonw c6473641, Flutter 3.44.2, Linux x64 and macOS ARM64. The reference renders
      // ArtifactMarker at (80, 72) on 160 x 144 transparent raw RGBA frames,
      // in enum order, unselected then selected, sampling each quarter period.
      final frames = BytesBuilder(copy: false);
      for (final selected in [false, true]) {
        for (final kind in WorldArtifactKindView.values) {
          final scene = _snapshot(kind: kind, selected: selected);
          final layer = MapArtifactLayerComponent();
          layer.applyPatch(
            FlameScenePatch.between(null, scene),
            MapStaticRenderCache.build(scene.map),
          );
          final marker = layer.debugComponentForArtifact(_id)!;
          for (var index = 0; index < 4; index++) {
            frames.add(await _render(marker));
            layer.advancePulse(0.3125);
          }
        }
      }
      final bytes = frames.takeBytes();
      expect(
        sha256.convert(bytes).toString(),
        'c42f0814d997441e1a875f3bb0cf9fe43fd006cb74baa556fb76898699c3a23f',
      );
    },
    skip: !{Abi.linuxX64, Abi.macosArm64}.contains(Abi.current()),
  );
}

MapRenderSnapshot _snapshot({
  bool selected = false,
  bool occupied = false,
  MapFogView? fog,
  WorldArtifactKindView kind = WorldArtifactKindView.ancientImperialCrown,
}) {
  final scene = testMapScene(
    units: [if (occupied) testVisibleUnit(coordinate: _tile)],
    artifacts: [
      WorldArtifactView(
        id: _id,
        kind: kind,
        location: const MapArtifactLocationView(_tile),
      ),
    ],
  );
  final base = scene.player;
  return MapRenderSnapshot(
    map: scene.map,
    reference: scene.reference,
    interaction: MapInteractionState(selected: selected ? _tile : null),
    player: PlayerMapView(
      actorPlayerId: base.actorPlayerId,
      stamp: base.stamp,
      turnMode: base.turnMode,
      participants: base.participants,
      fog: fog ?? base.fog,
      economy: base.economy,
      research: base.research,
      victory: base.victory,
      turnView: base.turnView,
      diplomacy: base.diplomacy,
      units: base.units,
      artifacts: base.artifacts,
    ),
  );
}

Future<Uint8List> _render(MapArtifactComponent marker) async {
  final recorder = ui.PictureRecorder();
  marker.render(ui.Canvas(recorder)..translate(63, 54));
  final picture = recorder.endRecording();
  final image = await picture.toImage(160, 144);
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return data.buffer.asUint8List();
}
