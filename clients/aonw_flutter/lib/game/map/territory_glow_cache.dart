import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../../features/map/presentation/camera/map_viewport_projection.dart';
import 'city_territory_style.dart';

/// Retains the fixed, diffuse strategic borders while sharp strokes stay vector.
final class MapTerritoryGlowCache {
  static const _pixelBudget = 2 * 1024 * 1024;
  static const _padding = 12.0;
  final _images = <(ui.Path, int), ({ui.Image image, ui.Rect bounds})>{};
  final _coverage = territoryStroke(
    const ui.Color(0xffffffff),
    alpha: 255,
    width: 5,
  )..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3);
  final _paint = ui.Paint()..filterQuality = ui.FilterQuality.low;
  var _pixelCount = 0;
  var _buildCount = 0;
  var _density = 1;

  // Resizing a pre-blurred mask changes the thickness of the glow. Retain
  // only the two native sizes and stroke the projected path at other scales.
  bool setZoom(double value) {
    final density = value == 1 || value == 2 ? value.toInt() : 0;
    if (_density == density) return false;
    _density = density;
    return true;
  }

  @visibleForTesting
  int get debugBuildCount => _buildCount;

  @visibleForTesting
  int get debugPixelCount => _pixelCount;

  @visibleForTesting
  int get debugImageCount => _images.length;

  void draw(ui.Canvas canvas, ui.Path path, ui.Paint glow) {
    if (_density == 0) {
      canvas.drawPath(path, glow);
      return;
    }
    final key = (path, _density);
    var entry = _images.remove(key);
    if (entry == null) {
      // Project the contour before applying blur, as in the direct painter.
      // Align both axes with texel boundaries to avoid a second soft edge.
      final sx = _density.toDouble();
      final sy = sx * MapViewportProjection.perspectiveY;
      final bounds = path.getBounds().inflate(_padding);
      final left = (bounds.left * sx).floorToDouble();
      final top = (bounds.top * sy).floorToDouble();
      final width = (bounds.right * sx - left).ceil();
      final height = (bounds.bottom * sy - top).ceil();
      final pixels = width * height;
      if (pixels > _pixelBudget) {
        canvas.drawPath(path, glow);
        return;
      }
      _makeRoom(pixels);
      _buildCount++;
      final recorder = ui.PictureRecorder();
      final local = ui.Canvas(recorder)
        ..translate(-left, -top)
        ..scale(sx, sy);
      // Cache coverage only. Premultiplying the player's color into the
      // image would round the glow twice at partially covered pixels.
      local.drawPath(path, _coverage);
      final picture = recorder.endRecording();
      entry = (
        image: picture.toImageSync(width, height),
        bounds: ui.Rect.fromLTWH(left / sx, top / sy, width / sx, height / sy),
      );
      picture.dispose();
      _pixelCount += pixels;
    }
    _images[key] = entry;
    canvas.drawImageRect(
      entry.image,
      ui.Rect.fromLTWH(
        0,
        0,
        entry.image.width.toDouble(),
        entry.image.height.toDouble(),
      ),
      entry.bounds,
      _paint..colorFilter = ui.ColorFilter.mode(glow.color, ui.BlendMode.srcIn),
    );
  }

  void clear() {
    for (final entry in _images.values) {
      entry.image.dispose();
    }
    _images.clear();
    _pixelCount = 0;
  }

  void _makeRoom(int pixels) {
    while (_pixelCount + pixels > _pixelBudget) {
      final entry = _images.remove(_images.keys.first)!;
      _pixelCount -= entry.image.width * entry.image.height;
      entry.image.dispose();
    }
  }
}
