import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/read_model/map_reference_bundle.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flame/components.dart';
import 'package:flutter/scheduler.dart';
import 'package:web/web.dart' as web;

import 'paint_intervals.dart';

@JS('performance.memory')
external _Heap? get _heap;

extension type _Heap(JSObject _) implements JSObject {
  external double get usedJSHeapSize;
}

String _mib(num bytes) => '${(bytes / 1048576).toStringAsFixed(2)} MiB';

/// Returns a final check to run after the game widget has been disposed.
Future<void Function()> profileMap(
  AonwFlameGame game,
  MapReferenceBundle reference,
  StringBuffer log,
) async {
  final cache = game.images;
  Iterable<String> pages() =>
      cache.keys.where((key) => key.startsWith('map-reference/'));
  final originals = {for (final key in pages()) key: cache.fromCache(key)};
  if (originals.isEmpty || originals.length != reference.pages.length) {
    throw StateError('Expected exactly one cached image per map page');
  }
  final encoded = reference.pages.fold<int>(0, (n, p) => n + p.bytes.length);
  final rgba = originals.values.fold<int>(
    0,
    (n, i) => n + i.width * i.height * 4,
  );
  final center = game.mapCamera.viewportCenter!;
  final focal = Vector2(center.x, center.y);
  log.writeln(
    'Dravonia ${center.x * 2}x${center.y * 2} DPR ${web.window.devicePixelRatio}, '
    '${originals.length} pages: ${_mib(encoded)} encoded, ${_mib(rgba)} RGBA8',
  );

  final probe = _PaintProbe();
  game.camera.viewport.add(probe);
  try {
    await game.ready();
    for (final zoom in [false, true]) {
      await _gesture(game, probe, focal, zoom, log);
      if (pages().length != originals.length ||
          pages().any(
            (key) => !identical(cache.fromCache(key), originals[key]),
          )) {
        throw StateError('Map images changed during camera motion');
      }
    }
  } finally {
    probe.removeFromParent();
  }

  return () {
    if (pages().isNotEmpty) throw StateError('Map pages retained after exit');
    log.writeln('Map profile complete');
  };
}

final class _PaintProbe extends Component {
  final paints = PaintIntervals();

  @override
  void render(ui.Canvas canvas) {
    paints.record(
      SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds,
    );
  }
}

// Feed touch coordinates to the same input surface as the viewport listener.
// Moving both fingers in the same frame keeps the pinch centered.
Future<void> _gesture(
  AonwFlameGame game,
  _PaintProbe probe,
  Vector2 focal,
  bool zoom,
  StringBuffer log,
) async {
  final camera = game.mapCamera;
  final center = camera.viewportCenter!;
  final initial = camera.worldAtScreen(center)!;
  final initialZoom = camera.zoom;
  final name = zoom ? 'Pinch' : 'Pan';
  final start = zoom ? 40.0 : 0.0;
  game.handleViewportPointerDown(1, focal - Vector2(start, 0));
  if (zoom) game.handleViewportPointerDown(2, focal + Vector2(start, 0));

  Future<void> move(int step) async {
    if (web.document.hidden || camera.viewportCenter != center) {
      throw StateError('Keep the tab visible and viewport size fixed');
    }
    final wave = math.sin(step * math.pi / 30);
    final distance = zoom ? start * (1 + 0.35 * wave) : 180 * wave;
    final delta = Vector2(distance, 0);
    game.handleViewportPointerMove(1, focal - delta);
    if (zoom) game.handleViewportPointerMove(2, focal + delta);
    await SchedulerBinding.instance.endOfFrame;
    if (step == 15) {
      final moved = zoom
          ? (camera.zoom - initialZoom).abs() > 0.05
          : (camera.worldAtScreen(center)!.x - initial.x).abs() > 30;
      if (!moved) throw StateError('$name did not move the camera');
    }
  }

  try {
    for (var i = -12; i < 0; i++) {
      await move(i);
    }
    final result = await _measure(probe.paints, move);
    final offset = camera.worldAtScreen(center)!;
    if ((offset.x - initial.x).abs() > 1 ||
        (camera.zoom - initialZoom).abs() > 0.01) {
      throw StateError('$name did not restore the camera');
    }
    log.writeln('$name: $result');
  } finally {
    game.handleViewportPointerCancel(1);
    if (zoom) game.handleViewportPointerCancel(2);
  }
}

Future<String> _measure(
  PaintIntervals paints,
  Future<void> Function(int) move,
) async {
  final previous = ui.Image.onCreate;
  var created = 0;
  var bytes = 0;
  final heapStart = _heap?.usedJSHeapSize;
  paints.reset();
  ui.Image.onCreate = (image) {
    previous?.call(image);
    created++;
    bytes += image.width * image.height * 4;
  };
  try {
    for (var i = 0; i <= 120; i++) {
      await move(i);
    }
  } finally {
    ui.Image.onCreate = previous;
  }
  final heapEnd = _heap?.usedJSHeapSize;
  final heap = heapStart != null && heapEnd != null
      ? '${_mib(heapStart)} -> ${_mib(heapEnd)}'
      : 'unavailable';
  return '${paints.summary()}, $created new images '
      '(${_mib(bytes)} cumulative RGBA8), JS heap $heap';
}
