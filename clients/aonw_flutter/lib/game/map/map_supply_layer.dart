import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_render_snapshot.dart';
import '../../features/map/presentation/map_supply.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/odd_q_neighbors.dart';
import '../../features/map/read_model/player_map_view.dart';
import '../../features/unit_actions/read_model/unit_action_options_view.dart';
import 'map_canvas_clip.dart';
import 'map_interaction_geometry.dart';
import 'map_path_regions.dart';
import 'static_map_layers.dart';

part 'map_supply_geometry.dart';
part 'map_supply_markers.dart';

enum _Ink {
  city,
  road,
  hatch,
  cityEdge,
  roadEdge,
  disconnected,
  threatened,
  delivery,
  cut,
  recovery,
}

/// Terrain and delivery are drawn below the order preview and units. Small
/// status symbols stay above the artwork without receiving pointer events.
final class MapSupplyLayer extends Component with HasVisibility {
  MapSupplyLayer() : super(priority: 37) {
    isVisible = false;
  }

  final _markers = _SupplyMarkers();
  Component get markers => _markers;
  MapPathRegions<_Ink> _paths = MapPathRegions.empty();
  (
    MapStaticRenderCache,
    PlayerMapView,
    UnitActionOptionsView,
    ArmySupplyRecoveryView?,
  )?
  _key;
  final _edgeBackdrop = _line(MapPalette.selectionBacking.withAlpha(125));
  final _cityEdge = _line(MapPalette.unitSuccess);
  final _roadEdge = _line(MapPalette.routeSecondary);
  final _hatch = _line(MapPalette.routeSecondary.withAlpha(154));
  final _disconnected = _line(MapPalette.roadBlockade);
  final _threatened = _line(MapPalette.unitWarning);
  final _shadow = _line(MapPalette.selectionBacking);
  final _delivery = _line(MapPalette.objectiveComplete);
  final _cut = _line(MapPalette.roadBlockade)..strokeCap = ui.StrokeCap.butt;
  final _cutShadow = _line(MapPalette.selectionBacking)
    ..strokeCap = ui.StrokeCap.butt;
  late final _passes = [
    (_Ink.city, ui.Paint()..color = MapPalette.unitSuccess.withAlpha(37)),
    (_Ink.road, ui.Paint()..color = MapPalette.routeSecondary.withAlpha(31)),
    (_Ink.hatch, _hatch),
    (_Ink.cityEdge, _edgeBackdrop),
    (_Ink.roadEdge, _edgeBackdrop),
    (_Ink.cityEdge, _cityEdge),
    (_Ink.roadEdge, _roadEdge),
    (
      _Ink.disconnected,
      ui.Paint()..color = MapPalette.roadBlockade.withAlpha(38),
    ),
    (_Ink.disconnected, _edgeBackdrop),
    (_Ink.threatened, _edgeBackdrop),
    (_Ink.disconnected, _disconnected),
    (_Ink.threatened, _threatened),
    (_Ink.delivery, _shadow),
    (_Ink.cut, _cutShadow),
    (_Ink.delivery, _delivery),
    (_Ink.cut, _cut),
    (_Ink.recovery, _edgeBackdrop),
    (_Ink.recovery, ui.Paint()..color = MapPalette.withdrawalTarget),
  ];

  static ui.Paint _line(ui.Color color) => ui.Paint()
    ..color = color
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..style = ui.PaintingStyle.stroke;

  var _builds = 0;
  @visibleForTesting
  int get debugGeometryBuildCount => _builds;
  @visibleForTesting
  int get debugBatchBuildCount => _paths.batchBuildCount;
  @visibleForTesting
  int get debugVisiblePathCount => _paths.selectedPathCount;
  @visibleForTesting
  int get debugPathCount => _paths.totalPathCount;
  @visibleForTesting
  SupplyCoverage? get debugDestination => _markers.destination?.coverage;
  @visibleForTesting
  List<String> get debugSymbols => [
    for (final badge in _markers.fixed) badge.icon.name,
  ];
  @visibleForTesting
  int get debugRenderedSymbols => _markers.rendered;

  void applySnapshot(MapStaticRenderCache cache, MapRenderSnapshot snapshot) {
    final player = snapshot.player;
    final interaction = snapshot.interaction;
    final supply = snapshot.showSupply && snapshot.routeReview == null
        ? selectedSupplyMap(interaction, player)
        : null;
    if (supply == null) {
      clearLayer();
      return;
    }
    final options = interaction.actionDeck!.options!;
    final recovery = suggestedSupplyRoute(interaction, player);
    final key = (cache, player, options, recovery);
    if (_key != key) {
      final geometry = _SupplyGeometry(cache, player, supply);
      geometry.build(options);
      if (recovery != null) geometry.addRecovery(recovery);
      _paths = geometry.paths.build();
      _markers.fixed = geometry.badges;
      _key = key;
      _builds++;
    }
    // Changing the destination never rebuilds the network.
    final target = interaction.currentRouteFor(player)?.destination;
    _markers.destination =
        target == null || !cache.tilePaths.containsKey(target)
        ? null
        : (
            center: mapProjectedTopFaceCenter(cache, target),
            coverage: supplyAt(supply, player, target),
          );
    _markers.isVisible =
        _markers.fixed.isNotEmpty || _markers.destination != null;
    isVisible = _paths.totalPathCount != 0 || _markers.isVisible;
  }

  @override
  void render(ui.Canvas canvas) {
    if (!isVisible) return;
    final zoom = canvas.getTransform()[0].abs();
    _hatch.strokeWidth = (1.2 / zoom).clamp(.35, 3);
    _cityEdge.strokeWidth = _roadEdge.strokeWidth = (1.7 / zoom).clamp(.65, 6);
    _disconnected.strokeWidth = _threatened.strokeWidth = _cityEdge.strokeWidth;
    _edgeBackdrop.strokeWidth = _cityEdge.strokeWidth * 1.9;
    _delivery.strokeWidth = _cut.strokeWidth = (3.0 / zoom).clamp(.8, 8);
    _shadow.strokeWidth = _cutShadow.strokeWidth = _delivery.strokeWidth * 1.9;
    renderMapPathRegions(canvas, _paths, _passes);
  }

  void clearLayer() {
    if (_key == null) return;
    _key = null;
    _paths = MapPathRegions.empty();
    _markers.clear();
    isVisible = false;
  }
}
