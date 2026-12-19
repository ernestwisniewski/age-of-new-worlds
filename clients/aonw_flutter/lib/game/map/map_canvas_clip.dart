import 'dart:ui' as ui;

import 'package:flame/components.dart' show CameraComponent;
import 'package:flutter/rendering.dart' show Matrix4, MatrixUtils;

/// CanvasKit can report a 384x704 clip for a 402x714 viewport. Use the
/// camera for layers in world coordinates, before any layer-local transforms.
/// Standalone draws still use the canvas clip.
ui.Rect mapWorldClipBounds(ui.Canvas canvas) =>
    CameraComponent.currentCamera?.visibleWorldRect ??
    mapCanvasClipBounds(canvas);

/// Retains conservative layer culling when Canvas cannot invert perspective.
ui.Rect mapCanvasClipBounds(ui.Canvas canvas) {
  final local = canvas.getLocalClipBounds();
  if (local != ui.Rect.largest) return local;
  final destination = canvas.getDestinationClipBounds();
  if (destination == ui.Rect.largest) return local;
  final inverse = Matrix4.fromFloat64List(canvas.getTransform());
  if (inverse.invert() == 0) return local;
  // Match Canvas's outward pixel rounding before mapping into component space.
  final rounded = ui.Rect.fromLTRB(
    destination.left.floorToDouble(),
    destination.top.floorToDouble(),
    destination.right.ceilToDouble(),
    destination.bottom.ceilToDouble(),
  );
  final bounds = MatrixUtils.transformRect(inverse, rounded);
  return bounds.isFinite ? bounds : local;
}
