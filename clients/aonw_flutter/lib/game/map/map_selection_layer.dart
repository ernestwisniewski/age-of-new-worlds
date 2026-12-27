import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/application/map_interaction_state.dart';
import '../../features/map/presentation/camera/map_viewport_projection.dart';
import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_target_feedback.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import 'map_interaction_geometry.dart';
import 'map_target_feedback_painter.dart';
import 'static_map_layers.dart';

export '../../features/map/presentation/map_target_feedback.dart'
    show MapTargetFeedbackKind, MapTargetFeedbackStatus;

part 'map_selection_move_markers.dart';

final class MapSelectionLayerComponent extends Component with HasVisibility {
  MapSelectionLayerComponent() : super(priority: 60) {
    isVisible = false;
  }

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
  ui.Path? _selectionPath;
  ui.Path? _hoverPath;
  ui.Offset? _hoverCenter;
  MapTargetFeedbackView? _feedback;
  final _attackTargets = <MapHexCoordinate, ui.Path>{};
  List<MapHexCoordinate> _moveTargets = const [];
  Set<MapHexCoordinate> _withdrawalTargets = const {};
  ui.Path? _moveTicks;
  ui.Path? _withdrawalMarks;
  ui.Color? _actorColor;
  var _updateCount = 0;
  var _cursorUpdateCount = 0;
  bool _reducedMotion = false;
  double _inspectionTime = 0;

  void setReducedMotion(bool enabled) {
    if (_reducedMotion == enabled) return;
    _reducedMotion = enabled;
    _inspectionTime = 0;
  }

  bool get _hasMagnifier =>
      !_reducedMotion &&
      _hoverCenter != null &&
      _feedback?.kind == MapTargetFeedbackKind.inspect;

  bool hasVisibleMagnifier(ui.Rect viewport) {
    if (!_hasMagnifier) return false;
    final center = _hoverCenter!;
    // Include the outer glow around the 26 px badge.
    return viewport
        .inflate(28)
        .contains(ui.Offset(center.dx, center.dy * _perspective));
  }

  void advanceInspection(double dt) {
    if (_hasMagnifier && dt.isFinite && dt > 0) _inspectionTime += dt;
  }

  double get _inspectionPulse =>
      _hasMagnifier ? (math.sin(_inspectionTime * 4.2) + 1) / 2 : 0;

  @visibleForTesting
  double get debugInspectionPulse => _inspectionPulse;

  @visibleForTesting
  int get debugUpdateCount => _updateCount;

  @visibleForTesting
  int get debugCursorUpdateCount => _cursorUpdateCount;

  @visibleForTesting
  MapTargetFeedbackKind? get debugHoverIntent => _feedback?.kind;

  @visibleForTesting
  MapTargetFeedbackView? get debugTargetFeedback => _feedback;

  @visibleForTesting
  ui.Rect? get debugSelectionBounds {
    final bounds = _selectionPath?.getBounds();
    if (bounds == null) return null;
    return ui.Rect.fromLTRB(
      bounds.left,
      bounds.top * _perspective,
      bounds.right,
      bounds.bottom * _perspective,
    );
  }

  @visibleForTesting
  List<MapHexCoordinate> get debugAttackTargets =>
      List.unmodifiable(_attackTargets.keys);

  @visibleForTesting
  List<MapHexCoordinate> get debugMoveTargets => _moveTargets;

  @visibleForTesting
  Set<MapHexCoordinate> get debugWithdrawalTargets => _withdrawalTargets;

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
    final selected = _selectedTile(interaction, map, player);
    _actorColor = null;
    for (final participant in player.participants) {
      if (participant.id == player.actorPlayerId) {
        _actorColor = ui.Color(participant.colorValue);
        break;
      }
    }
    _selectionPath = selected == null ? null : _boardPath(cache, selected);
    _syncAttackTargets(cache, interaction, player, map);
    final targets = projectMoveTargets(
      map: map,
      player: player,
      interaction: interaction,
    );
    _moveTargets = targets.coordinates;
    _withdrawalTargets = targets.withdrawal ?? const {};
    _moveTicks = _moveTargetTicks(cache, _moveTargets, _withdrawalTargets);
    _withdrawalMarks = _withdrawalMarkers(cache, _withdrawalTargets);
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
    _actorColor = null;
    _selectionPath = null;
    _hoverPath = null;
    _hoverCenter = null;
    _feedback = null;
    _attackTargets.clear();
    _moveTargets = const [];
    _withdrawalTargets = const {};
    _moveTicks = null;
    _withdrawalMarks = null;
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
    if (!_hasMagnifier || _feedback?.coordinate != feedback.coordinate) {
      _inspectionTime = 0;
    }
    _feedback = feedback;
    // Keep passive selection clear. Pointer hover and explicit inspection
    // show the magnifier without obscuring a newly focused unit at rest.
    if ((feedback.kind == MapTargetFeedbackKind.inspect ||
            feedback.kind == MapTargetFeedbackKind.workedHex) &&
        _cursor == null &&
        _inspectionCoordinate == null) {
      _hoverPath = null;
      _hoverCenter = null;
      return;
    }
    _hoverPath = _boardPath(cache, feedback.coordinate, scale: 0.9);
    _hoverCenter = _boardPoint(
      mapProjectedTopFaceCenter(cache, feedback.coordinate),
    );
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
        _moveTargets.isNotEmpty ||
        _attackTargets.isNotEmpty;
  }

  @override
  void render(ui.Canvas canvas) {
    // Match HexGrid's transform. Scaling just the corners would leave
    // borders, dots and glyphs taller than their original board markers.
    canvas
      ..save()
      ..scale(1, _perspective);
    _paintMoveMarkers(canvas, _moveTicks, _withdrawalMarks);
    for (final target in _attackTargets.values) {
      paintAttackTarget(canvas, target);
    }
    final selection = _selectionPath;
    if (selection != null) {
      canvas
        ..drawPath(selection, _selectionGlowPaint)
        ..drawPath(selection, _selectionBackingPaint)
        ..drawPath(selection, _selectionHighlightPaint);
    }
    final hover = _hoverPath;
    final center = _hoverCenter;
    final feedback = _feedback;
    if (hover != null && center != null && feedback != null) {
      if (feedback.kind == MapTargetFeedbackKind.move &&
          feedback.status == MapTargetFeedbackStatus.blocked) {
        _paintBlockedBacking(canvas, center);
      }
      paintMapTargetFeedback(
        canvas,
        hover,
        center,
        feedback,
        actorColor: _actorColor,
        inspectionPulse: _inspectionPulse,
      );
    }
    canvas.restore();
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
      _attackTargets[coordinate] = _boardPath(cache, coordinate);
    }
  }
}

MapHexCoordinate? _selectedTile(
  MapInteractionState interaction,
  MapView map,
  PlayerMapView player,
) {
  // The archived grid outlines tile selections only. A unit or city owns
  // its marker even when the same coordinate also anchors a command preview.
  if (interaction.selectedUnitId != null || interaction.city?.cityId != null) {
    return null;
  }
  final coordinate = interaction.selected;
  if (coordinate == null || !map.contains(coordinate)) return null;
  return player.fog.visibilityAt(coordinate) == MapFogVisibilityView.hidden
      ? null
      : coordinate;
}

const _perspective = MapViewportProjection.perspectiveY;

ui.Offset _boardPoint(ui.Offset point) =>
    ui.Offset(point.dx, point.dy / _perspective);

ui.Path _boardPath(
  MapStaticRenderCache cache,
  MapHexCoordinate coordinate, {
  double scale = 1,
}) {
  final corners = mapProjectedTopFaceCorners(cache, coordinate, scale: scale);
  return mapPathFromCorners(corners.map(_boardPoint).toList(growable: false));
}
