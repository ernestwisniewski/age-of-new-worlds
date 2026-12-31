import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/presentation/map_route_review.dart';
import 'package:aonw_flutter/features/map/presentation/map_supply.dart';
import 'package:aonw_flutter/features/map/read_model/map_reference_bundle.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_supply_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';

part 'map_supply_disruption_cases.dart';

const _id = 'warrior';
const _city = (col: 1, row: 1);
const _link = (col: 2, row: 1);
const _delivery = (col: 3, row: 1);
const _unit = (col: 4, row: 1);
const _direct = (col: 1, row: 2);
const _road = (col: 4, row: 2);
const _outside = (col: 4, row: 3);
const _far = (col: 22, row: 1);
const _path = [_city, _link, _delivery, _unit];

void main() {
  _rendering();
  _visibility();
  _disruptions();
  test('changing targets reuses coverage and respects unexplored terrain', () {
    final scene = _scene;
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        visibleHexes: _path,
        discoveredHexes: const [_road, _outside],
      ),
    );
    final selected = _selection();
    final supply = selectedSupplyMap(selected, player)!;
    final cache = MapStaticRenderCache.build(scene.map);
    final layer = MapSupplyLayer();
    for (final (target, expected) in [
      (_link, SupplyCoverage.city),
      (_road, SupplyCoverage.road),
      (_outside, SupplyCoverage.none),
      (_direct, SupplyCoverage.unknown),
    ]) {
      final next = _move(selected, target);
      layer.applySnapshot(cache, _snapshot(next, player: player));
      expect(supplyAt(supply, player, target), expected);
      expect(layer.debugDestination, expected);
      expect(layer.debugGeometryBuildCount, 1);
    }
    layer.applySnapshot(cache, _snapshot(selected, player: player));
    expect(layer.debugDestination, isNull);
    expect(layer.debugGeometryBuildCount, 1);
  });

  test(
    'panning culls offscreen paths and symbols without rebuilding terrain',
    () {
      final snapshot = _snapshot(_selection());
      final cache = MapStaticRenderCache.build(snapshot.map);
      final layer = MapSupplyLayer()..applySnapshot(cache, snapshot);
      void draw(double x) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)
          ..clipRect(const ui.Rect.fromLTWH(0, 0, 500, 300))
          ..translate(-x, 0);
        layer.render(canvas);
        layer.markers.render(canvas);
        recorder.endRecording().dispose();
      }

      draw(0);
      expect(
        layer.debugVisiblePathCount,
        inExclusiveRange(0, layer.debugPathCount),
      );
      expect(layer.debugRenderedSymbols, greaterThan(0));
      draw(5);
      expect(layer.debugBatchBuildCount, 1);
      draw(1028);
      expect(layer.debugVisiblePathCount, 0);
      expect(layer.debugRenderedSymbols, 0);
      draw(1800);
      expect(layer.debugVisiblePathCount, greaterThan(0));
      expect(layer.debugRenderedSymbols, 1);
      expect(layer.debugGeometryBuildCount, 1);
    },
  );
}

void _rendering() {
  for (final (mode, width, zoom) in [
    (MapViewMode.graphic, 320, .5),
    (MapViewMode.tile, 1024, 1.0),
  ]) {
    test('city and road areas have distinct visible ink in $mode', () async {
      final snapshot = _snapshot(_selection().copyWith(viewMode: mode));
      expect(snapshot.effectiveViewMode, mode);
      final cache = MapStaticRenderCache.build(snapshot.map);
      final layer = MapSupplyLayer()..applySnapshot(cache, snapshot);
      expect(layer.debugSymbols, containsAll(['city', 'heal', 'threat']));
      final pixels = await _render(layer, width, zoom);
      final city = pixels(mapProjectedTopFaceCenter(cache, _direct));
      final road = pixels(mapProjectedTopFaceCenter(cache, _road));
      expect(city.green, greaterThan(city.blue));
      expect(road.blue, greaterThan(road.green));
      expect(pixels(mapProjectedTopFaceCenter(cache, _outside)).alpha, 0);
      expect(layer.debugRenderedSymbols, 3);
    });
  }

  test('cut delivery replaces the unbroken route and healing marker', () async {
    final snapshot = _snapshot(_selection());
    final cache = MapStaticRenderCache.build(snapshot.map);
    final layer = MapSupplyLayer()..applySnapshot(cache, snapshot);
    final start = mapProjectedTopFaceCenter(cache, _link);
    final end = mapProjectedTopFaceCenter(cache, _delivery);
    final midpoint = (start + end) / 2;
    final supplied = await _render(layer, 640, 1);
    expect(supplied(midpoint).alpha, 255);
    layer.applySnapshot(cache, _snapshot(_selection(cut: true)));
    expect(layer.debugSymbols, containsAll(['city', 'blockade']));
    expect(layer.debugSymbols, isNot(contains('heal')));
    final broken = await _render(layer, 640, 1);
    expect(broken(midpoint).alpha, lessThan(128));
    final dash = broken(ui.Offset.lerp(start, end, .125)!);
    expect(dash.red, greaterThan(dash.green));
    expect(layer.debugGeometryBuildCount, 2);
  });
}

void _visibility() {
  test('only an opted-in, fresh, owned selection may draw supply', () {
    final selected = _selection();
    final snapshot = _snapshot(selected);
    final cache = MapStaticRenderCache.build(snapshot.map);
    final layer = MapSupplyLayer();
    final deck = selected.actionDeck!;
    final pending = selected.copyWith(
      combat: const CombatState(
        commandPending: true,
        attackerUnitId: _id,
        defenderCoordinate: _road,
      ),
    );
    for (final next in [
      _snapshot(selected, show: false),
      _snapshot(selected, review: true),
      _snapshot(
        selected,
        player: targetFeedbackPlayer(snapshot.player, actorPlayerId: 'other'),
      ),
      _snapshot(
        selected,
        player: targetFeedbackPlayer(
          snapshot.player,
          stamp: testSessionStamp(stateDigest: 'f' * 64),
        ),
      ),
      _snapshot(_selection(legacy: true)),
      _snapshot(selected.copyWith(selectedUnitId: 'other')),
      _snapshot(selected.copyWith(clearSelectedUnit: true)),
      _snapshot(selected.copyWith(actionDeck: deck.copyWith(loading: true))),
      _snapshot(selected.copyWith(movementPending: true)),
      _snapshot(selected.copyWith(researchFocused: true)),
      _snapshot(_move(selected, _road).copyWith(moveTargeting: false)),
      _snapshot(pending),
      _snapshot(
        selected.copyWith(
          attackTargeting: AttackSelectionIntent(
            unitId: _id,
            stamp: snapshot.player.stamp,
          ),
        ),
      ),
    ]) {
      layer.applySnapshot(cache, snapshot);
      expect(layer.isVisible, isTrue);
      layer.applySnapshot(cache, next);
      expect(layer.isVisible, isFalse);
      expect(layer.debugSymbols, isEmpty);
      expect(layer.debugPathCount, 0);
      expect(layer.debugDestination, isNull);
    }
  });

  test('a broken or undisclosed path never draws speculative delivery', () {
    final snapshot = _snapshot(_selection());
    final cache = MapStaticRenderCache.build(snapshot.map);
    final layer = MapSupplyLayer();
    for (final path in [
      [_city, _unit],
      [_link, _delivery, _unit],
      [_city, _link],
    ]) {
      layer.applySnapshot(cache, _snapshot(_selection(path: path)));
      expect(layer.debugSymbols, isNot(contains('city')));
      expect(layer.debugSymbols, isNot(contains('heal')));
    }
    final fog = MapFogView(
      enabled: true,
      visibleHexes: const [_city, _unit],
      discoveredHexes: const [_link],
    );
    final player = targetFeedbackPlayer(snapshot.player, fog: fog);
    layer.applySnapshot(
      cache,
      _snapshot(_selection(cut: true), player: player),
    );
    expect(layer.debugSymbols, isEmpty);
    expect(layer.debugPathCount, 0);
    expect(layer.isVisible, isFalse);
  });
}

typedef _Pixel = ({int red, int green, int blue, int alpha});

Future<_Pixel Function(ui.Offset)> _render(
  MapSupplyLayer layer,
  int width,
  double zoom,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..clipRect(ui.Rect.fromLTWH(0, 0, width.toDouble(), 300))
    ..scale(zoom);
  layer.render(canvas);
  layer.markers.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, 300);
  final pixels = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return (ui.Offset point) {
    final index =
        ((point.dy * zoom).floor() * width + (point.dx * zoom).floor()) * 4;
    return (
      red: pixels.getUint8(index),
      green: pixels.getUint8(index + 1),
      blue: pixels.getUint8(index + 2),
      alpha: pixels.getUint8(index + 3),
    );
  };
}

MapInteractionState _move(
  MapInteractionState selected,
  MapHexCoordinate target,
) => selected.copyWith(
  moveTargeting: true,
  selected: target,
  route: testRoutePlanView(unitId: _id, origin: _unit, target: target),
);

MapInteractionState _selection({
  bool cut = false,
  bool legacy = false,
  ArmySupplyMapView? supplyMap,
  List<MapHexCoordinate> path = _path,
}) => MapInteractionState(
  selected: _unit,
  selectedUnitId: _id,
  actionDeck: ActionDeckViewState(
    unitId: _id,
    options: UnitActionOptionsView(
      stamp: testSessionStamp(),
      unitId: _id,
      canFortify: true,
      canSkip: true,
      canCancel: false,
      canHeal: true,
      movementUnitsPerPoint: 2,
      supply: ArmySupplyView(
        status: cut ? ArmySupplyStatusView.cut : ArmySupplyStatusView.road,
        source: cut ? null : _delivery,
        distance: cut ? null : 1,
        range: cut ? null : 1,
        recoveryPerTurn: cut ? 1 : 2,
      ),
      supplyMap: legacy
          ? null
          : supplyMap ??
                ArmySupplyMapView(
                  city: cut ? const {} : const {_city, _link, _direct, _far},
                  road: cut ? const {} : const {_unit, _road},
                  path: path,
                  blockades: cut ? const {_link} : const {},
                  threatened: const {_delivery, _far},
                ),
    ),
  ),
);

final _scene = testMapScene(
  cols: 25,
  rows: 4,
  units: [
    testVisibleUnit(id: _id, coordinate: _unit, kind: VisibleUnitKind.warrior),
  ],
  cities: [testCityView(center: _city)],
);

MapRenderSnapshot _snapshot(
  MapInteractionState interaction, {
  bool show = true,
  bool review = false,
  PlayerMapView? player,
}) => MapRenderSnapshot(
  map: _scene.map,
  reference: _graphic,
  player: player ?? _scene.player,
  interaction: interaction,
  routeReview: review
      ? MapRouteReview(
          route: null,
          origin: _city,
          target: _unit,
          stops: const [],
          threats: const [],
          withdrawal: const [],
        )
      : null,
  showSupply: show,
);

final _graphic = MapReferenceBundle(
  mapId: _scene.map.mapId,
  mapContentHash: _scene.map.contentHash,
  worldWidth: _scene.reference.worldWidth,
  worldHeight: _scene.reference.worldHeight,
  pages: [
    MapReferencePage(
      file: 'page',
      bytes: Uint8List(0),
      pixelWidth: 1,
      pixelHeight: 1,
      destination: (x: 0, y: 0, width: 1, height: 1),
    ),
  ],
);
