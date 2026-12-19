import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Retain the three draw operations together. A flattened texture would
/// resample the blur and blend its translucent edges twice at fractional zoom.
final class MapSpriteShadowCache {
  final _pictures = <bool, ui.Picture>{};
  double _spriteScale = 1;
  ui.Offset _center = ui.Offset.zero;

  @visibleForTesting
  int get debugPictureCount => _pictures.length;

  void paintUnit(
    ui.Canvas canvas, {
    required ui.Offset center,
    required bool compact,
    required double spriteScale,
  }) {
    // Every unit layer paints around a shared local anchor. Keep the anchor in
    // the recorded geometry so a second translation cannot round its pixels.
    if (_spriteScale != spriteScale || _center != center) {
      clear();
      _spriteScale = spriteScale;
      _center = center;
    }
    canvas.drawPicture(_pictures.putIfAbsent(compact, () => _build(compact)));
  }

  void clear() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }

  ui.Picture _build(bool compact) {
    final recorder = ui.PictureRecorder();
    MapSpriteShadow.paintUnit(
      ui.Canvas(recorder),
      center: _center,
      compact: compact,
      spriteScale: _spriteScale,
    );
    return recorder.endRecording();
  }
}

/// The three shared shadow passes used by unit sprites and fallbacks.
abstract final class MapSpriteShadow {
  static final _castPaint = _paint(alpha: 34, blur: 7.4);
  static final _ambientPaint = _paint(alpha: 54, blur: 4.6);
  static final _contactPaint = _paint(alpha: 94, blur: 1.68);

  static void paintUnit(
    ui.Canvas canvas, {
    required ui.Offset center,
    required bool compact,
    required double spriteScale,
  }) {
    // Strategic zoom scales the footprint about its own center. Keep the
    // contact offset and blur radii in world units.
    final rect = ui.Rect.fromCenter(
      center: center.translate(0, compact ? 7 : 9),
      width: (compact ? 18 : 24) * spriteScale,
      height: (compact ? 6 : 8) * spriteScale,
    );
    _paintDiffuse(canvas, rect);
    _paintContact(canvas, rect);
  }

  static void _paintDiffuse(ui.Canvas canvas, ui.Rect rect) {
    canvas
      ..drawOval(
        ui.Rect.fromCenter(
          center: rect.center.translate(rect.width * 0.16, rect.height * 0.22),
          width: rect.width * 1.42,
          height: rect.height * 1.28,
        ),
        _castPaint,
      )
      ..drawOval(rect.inflate(rect.height * 0.16), _ambientPaint);
  }

  static void _paintContact(ui.Canvas canvas, ui.Rect rect) {
    canvas.drawOval(
      ui.Rect.fromCenter(
        center: rect.center.translate(0, rect.height * 0.14),
        width: rect.width * 0.62,
        height: rect.height * 0.45,
      ),
      _contactPaint,
    );
  }

  static ui.Paint _paint({required int alpha, required double blur}) =>
      ui.Paint()
        ..color = const ui.Color(0xff000000).withAlpha(alpha)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur);
}
