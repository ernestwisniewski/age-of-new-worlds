import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../design_system/assets/sprite_frame_id.dart';
import '../../design_system/assets/sprite_frame_repository.dart';
import '../../features/cities/read_model/city_view.dart';
import 'map_sprite_catalog.dart';

typedef _Mip = ({ui.Image image, ui.Rect source});

/// Reproduce the archived atlas sampling grid while keeping the split pages.
/// At strategic zoom a 120 px city fits in the 128 px quarter-size mip.
final class CitySpriteMipCache {
  static const _capacity = 8; // Under 1 MiB of RGBA base images per world.
  static const _source = ui.Rect.fromLTWH(2, 2, 512, 320);
  static final _filter = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  final _entries = <SpriteFrameId, _Mip>{};

  @visibleForTesting
  int get debugImageCount => _entries.length;

  bool paint(
    ui.Canvas canvas,
    SpriteFrame frame,
    CityView city, {
    required ui.Rect destination,
    required double physicalScale,
  }) {
    if (physicalScale >= 1 ||
        frame.source != _source ||
        frame.image.width != 516 ||
        frame.image.height != 324 ||
        frame.trimOffset != ui.Offset.zero ||
        frame.originalSize != _source.size) {
      return false;
    }
    final mip = _entries.remove(frame.id) ?? _build(frame, city);
    _entries[frame.id] = mip;
    if (_entries.length > _capacity) {
      _entries.remove(_entries.keys.first)!.image.dispose();
    }
    canvas.drawImageRect(mip.image, mip.source, destination, _filter);
    return true;
  }

  _Mip _build(SpriteFrame frame, CityView city) {
    final details = city.ownedDetails;
    final level = MapSpriteCatalog.cityVisualLevel(details?.population ?? 1);
    // Each legacy page was three columns by four rows of 516 x 324.
    // Keep the entire quarter-width (odd mip widths affect sampling).
    // For height only the row's phase modulo four texels is needed:
    // 324 / 4 = 81, so successive rows start one texel later.
    final x = 129.0 * (level % 3);
    final y = (details?.architecture.index ?? 0).toDouble();
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..translate(x, y)
      ..scale(0.25)
      ..drawImage(frame.image, ui.Offset.zero, _filter);
    final picture = recorder.endRecording();
    try {
      return (
        image: picture.toImageSync(387, 84),
        source: ui.Rect.fromLTWH(x + 0.5, y + 0.5, 128, 80),
      );
    } finally {
      picture.dispose();
    }
  }

  void clear() {
    for (final mip in _entries.values) {
      mip.image.dispose();
    }
    _entries.clear();
  }
}
