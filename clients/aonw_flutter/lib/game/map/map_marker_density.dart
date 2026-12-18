import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart' show Curves;

/// MarkerDensityPolicy and unit_marker_renderer_layout from the 2D client.
/// Keep symbols legible at strategic zoom without moving their map anchors.
final class MapMarkerDensity {
  const MapMarkerDensity(this.zoom, {this.compactPortrait = false});

  final double zoom;
  final bool compactPortrait;

  double get worldScale =>
      zoom >= 0.55 ? 1 : (0.55 / zoom).clamp(1.0, 2.75).toDouble();
  // The archived artifact and objective badges capped the shared density scale.
  double get badgeScale =>
      zoom.isFinite && zoom > 0 ? worldScale.clamp(1.0, 2.4) : 1;
  double get spriteScale => 1 - 0.32 * ((1 - zoom) / 0.2).clamp(0.0, 1.0);
  bool get showState => zoom >= (compactPortrait ? 0.75 : 0.65);
  double get _emphasis => ((1 - zoom) / 0.65).clamp(0.0, 1.0).toDouble();

  double statusWidth(double width) =>
      ui.lerpDouble(math.max(28, width * 0.68), 24, _emphasis)!;

  double statusTop(double centerY, double baseTop) {
    final t = _emphasis;
    final tucked = math.max(baseTop, centerY - 2);
    if (t <= 0.72) {
      return ui.lerpDouble(
        baseTop,
        tucked,
        Curves.easeOutCubic.transform(t / 0.72),
      )!;
    }
    return ui.lerpDouble(
      tucked,
      centerY + 15,
      Curves.easeInCubic.transform((t - 0.72) / 0.28),
    )!;
  }
}

final class MapMarkerPulse {
  static const _period = 1.15;
  double _elapsed = 0;
  bool active = false;
  bool reducedMotion = false;

  void update(double dt) {
    _elapsed = active && !reducedMotion ? (_elapsed + dt) % _period : 0;
  }

  double get value => active && !reducedMotion
      ? 0.5 + math.sin((_elapsed / _period) * math.pi * 2) * 0.5
      : 0;
}
