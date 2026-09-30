import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/application/map_interaction_state.dart';
import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_target_feedback.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import 'map_interaction_geometry.dart';
import 'map_target_feedback_painter.dart';
import 'static_map_layers.dart';

export '../../features/map/presentation/map_target_feedback.dart'
    show MapTargetFeedbackKind, MapTargetFeedbackStatus;

final class MapSelectionLayerComponent extends Component with HasVisibility {
  MapSelectionLayerComponent() : super(priority: 60) {
    isVisible = false;
  }

  static const _selectionDashLength = 6.0;
  static const _selectionGapLength = 4.0;
  static final _selectionGlowPaint = ui.Paint()
    ..color = MapPalette.selectionGlow
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 8
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3.4);
  static final _selectionBackingPaint = ui.Paint()
    ..color = MapPalette.selectionBacking
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 6
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round;
  static final _selectionHighlightPaint = ui.Paint()
    ..color = MapPalette.selection
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3.8
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round;
  MapView? _map;
  MapInteractionState? _interaction;
  PlayerMapView? _player;
  MapHexCoordinate? _cursor;
  MapHexCoordinate? _inspectionCoordinate;
  MapStaticRenderCache? _cache;
  List<ui.Offset>? _selectionCorners;
  ui.Path? _selectionPath;
  ui.Path? _hoverPath;
  ui.Offset? _hoverCenter;
  MapTargetFeedbackView? _feedback;
  final _attackTargets =
      <({ui.Path path, ui.Offset center, MapTargetFeedbackView feedback})>[];
  var _updateCount = 0;
  var _cursorUpdateCount = 0;

  @visibleForTesting
  int get debugUpdateCount => _updateCount;

  @visibleForTesting
  int get debugCursorUpdateCount => _cursorUpdateCount;

  @visibleForTesting
  MapTargetFeedbackKind? get debugHoverIntent => _feedback?.kind;

  @visibleForTesting
  MapTargetFeedbackView? get debugTargetFeedback => _feedback;

  @visibleForTesting
  ui.Rect? get debugSelectionBounds => _selectionPath?.getBounds();

  @visibleForTesting
  List<MapHexCoordinate> get debugAttackTargets => List.unmodifiable(
    _attackTargets.map((target) => target.feedback.coordinate),
  );

  void applySelection(
    MapStaticRenderCache cache,
    MapInteractionState interaction,
    PlayerMapView player, {
    required MapView map,
  }) {
    if (identical(_interaction, interaction) &&
        identical(_player, player) &&
        identical(_cache, cache)) {
      return;
    }
    _map = map;
    _interaction = interaction;
    _player = player;
    _cache = cache;
    final selected = _disclosedSelection(interaction.selected, map, player);
    _selectionCorners = selected == null
        ? null
        : mapProjectedTopFaceCorners(cache, selected);
    _selectionPath = selected == null
        ? null
        : mapProjectedTopFacePath(cache, selected);
    _syncAttackTargets(cache, interaction, player, map);
    _syncHover();
    _updateCount += 1;
    _refreshVisibility();
  }

  void applyCursor(MapStaticRenderCache cache, MapHexCoordinate? coordinate) {
    if (_cursor == coordinate && identical(_cache, cache)) return;
    _cursor = coordinate;
    _cache = cache;
    _syncHover();
    _cursorUpdateCount += 1;
    _refreshVisibility();
  }

  void applyInspection(MapHexCoordinate? coordinate) {
    if (_inspectionCoordinate == coordinate) return;
    _inspectionCoordinate = coordinate;
    _syncHover();
    _refreshVisibility();
  }

  void clearLayer() {
    _interaction = null;
    _map = null;
    _player = null;
    _cursor = null;
    _inspectionCoordinate = null;
    _cache = null;
    _selectionCorners = null;
    _selectionPath = null;
    _hoverPath = null;
    _hoverCenter = null;
    _feedback = null;
    _attackTargets.clear();
    isVisible = false;
  }

  void _syncHover() {
    final cache = _cache;
    final map = _map;
    final interaction = _interaction;
    final player = _player;
    if (cache == null || map == null || interaction == null || player == null) {
      _clearHover();
      return;
    }
    final feedback = projectMapTargetFeedback(
      map: map,
      player: player,
      interaction: interaction,
      cursor: _cursor,
      inspectionCoordinate: _inspectionCoordinate,
    );
    if (feedback == null) {
      _clearHover();
      return;
    }
    _feedback = feedback;
    _hoverPath = mapProjectedTopFacePath(
      cache,
      feedback.coordinate,
      scale: 0.9,
    );
    _hoverCenter = mapProjectedTopFaceCenter(cache, feedback.coordinate);
  }

  void _clearHover() {
    _hoverPath = null;
    _hoverCenter = null;
    _feedback = null;
  }

  void _refreshVisibility() {
    isVisible =
        _selectionPath != null ||
        _hoverPath != null ||
        _attackTargets.isNotEmpty;
  }

  @override
  void render(ui.Canvas canvas) {
    for (final target in _attackTargets) {
      paintMapTargetFeedback(
        canvas,
        target.path,
        target.center,
        target.feedback,
      );
    }
    final selection = _selectionPath;
    final corners = _selectionCorners;
    if (selection != null && corners != null) {
      _paintDashedPolygon(canvas, corners, _selectionGlowPaint);
      _paintDashedPolygon(canvas, corners, _selectionBackingPaint);
      _paintDashedPolygon(canvas, corners, _selectionHighlightPaint);
    }
    final hover = _hoverPath;
    final center = _hoverCenter;
    final feedback = _feedback;
    if (hover == null || center == null || feedback == null) return;
    paintMapTargetFeedback(canvas, hover, center, feedback);
  }

  void _syncAttackTargets(
    MapStaticRenderCache cache,
    MapInteractionState interaction,
    PlayerMapView player,
    MapView map,
  ) {
    _attackTargets.clear();
    for (final coordinate in projectAttackTargetCoordinates(
      map: map,
      player: player,
      interaction: interaction,
    )) {
      _attackTargets.add((
        path: mapProjectedTopFacePath(cache, coordinate, scale: 0.9),
        center: mapProjectedTopFaceCenter(cache, coordinate),
        feedback: MapTargetFeedbackView(
          coordinate: coordinate,
          kind: MapTargetFeedbackKind.attack,
          status: MapTargetFeedbackStatus.available,
        ),
      ));
    }
  }
}

void _paintDashedPolygon(
  ui.Canvas canvas,
  List<ui.Offset> corners,
  ui.Paint paint,
) {
  for (var index = 0; index < corners.length; index += 1) {
    _paintDashedLine(
      canvas,
      corners[index],
      corners[(index + 1) % corners.length],
      paint,
    );
  }
}

void _paintDashedLine(
  ui.Canvas canvas,
  ui.Offset from,
  ui.Offset to,
  ui.Paint paint,
) {
  final delta = to - from;
  final length = delta.distance;
  if (length <= 0) return;
  final direction = delta / length;
  var distance = 0.0;
  var drawing = true;
  while (distance < length) {
    final segment = drawing
        ? MapSelectionLayerComponent._selectionDashLength
        : MapSelectionLayerComponent._selectionGapLength;
    final end = math.min(distance + segment, length);
    if (drawing) {
      canvas.drawLine(
        from + direction * distance,
        from + direction * end,
        paint,
      );
    }
    distance = end;
    drawing = !drawing;
  }
}

MapHexCoordinate? _disclosedSelection(
  MapHexCoordinate? coordinate,
  MapView map,
  PlayerMapView player,
) {
  if (coordinate == null || !map.contains(coordinate)) return null;
  return player.fog.visibilityAt(coordinate) == MapFogVisibilityView.hidden
      ? null
      : coordinate;
}
