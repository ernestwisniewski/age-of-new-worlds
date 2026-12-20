part of 'fog_map_layer.dart';

/// The archived shader operates before the board's vertical projection.
/// Only the visible part of the red-channel mask needs a texture. Keep a
/// margin for panning and the largest (5.8 unit) blur tap.
final class _FogShader {
  static const _perspective = MapViewportProjection.perspectiveY;
  static const _textureLimit = 2048;
  static const _overscan = 192.0;
  static const _kernel = 8.0;
  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  ui.Image? _mask;
  ui.Rect _board = ui.Rect.zero;
  ui.Rect _mistBounds = ui.Rect.zero;
  ui.Rect _window = ui.Rect.zero;
  double? _shaderTime;
  ui.Offset? _previousCenter;
  double _time = 0;
  bool _reduced = false;
  int builds = 0;

  bool get canAnimate => _program != null && !_reduced;
  ui.Size? get maskSize => _mask == null
      ? null
      : ui.Size(_mask!.width.toDouble(), _mask!.height.toDouble());

  Future<void> load() async {
    try {
      _program = await ui.FragmentProgram.fromAsset('shaders/fog_of_war.frag');
    } catch (_) {
      // The batched paths remain available on renderers without runtime effects.
      _program = null;
    }
  }

  void configure(MapStaticRenderCache cache, ui.Rect explored) {
    final bounds = cache.geometry.bounds;
    _board = ui.Rect.fromLTWH(
      0,
      0,
      bounds.width,
      bounds.height,
    ).inflate(3 * cache.geometry.radius);
    // The browser can fill unexplored space without allocating a viewport-
    // sized texture. The supplied bounds already include the blur footprint.
    _mistBounds = kIsWeb ? _unproject(explored) : _board;
  }

  void advance(double dt) {
    if (!_reduced && dt.isFinite && dt > 0) _time += dt;
  }

  void setReducedMotion(bool enabled) {
    _reduced = enabled;
    if (enabled) _time = 0;
  }

  void invalidate({required bool resetTime}) {
    _shader?.dispose();
    _shader = null;
    _shaderTime = null;
    _mask?.dispose();
    _mask = null;
    _window = ui.Rect.zero;
    _previousCenter = null;
    if (resetTime) _time = 0;
  }

  ui.Rect _unproject(ui.Rect rect) => ui.Rect.fromLTRB(
    rect.left,
    rect.top / _perspective,
    rect.right,
    rect.bottom / _perspective,
  );

  bool render(ui.Canvas canvas, MapStaticRenderCache cache, MapFogView fog) {
    if (_program == null) return false;
    final visible = _board.intersect(_unproject(mapWorldClipBounds(canvas)));
    if (visible.isEmpty) return true;
    final mist = visible.intersect(_mistBounds);
    canvas
      ..save()
      ..scale(1, _perspective)
      ..translate(_board.left, _board.top);
    final rect = visible.shift(-_board.topLeft);
    if (mist.isEmpty) {
      canvas.drawRect(rect, ui.Paint());
    } else {
      if (mist != visible) {
        // Use complementary hard clips so fractional zoom cannot leave a
        // translucent seam between solid black and the shader.
        final clip = mist.shift(-_board.topLeft);
        canvas
          ..save()
          ..clipRect(clip, clipOp: ui.ClipOp.difference, doAntiAlias: false)
          ..drawRect(rect, ui.Paint())
          ..restore()
          ..clipRect(clip, doAntiAlias: false);
      }
      canvas.drawRect(rect, ui.Paint()..shader = _shaderFor(mist, cache, fog));
    }
    canvas.restore();
    return true;
  }

  ui.FragmentShader _shaderFor(
    ui.Rect mist,
    MapStaticRenderCache cache,
    MapFogView fog,
  ) {
    final required = mist.inflate(_kernel).intersect(_board);
    if (_mask == null || _window.intersect(required) != required) {
      _buildMask(mist, cache, fog);
    }
    // Skwasm drops its native shader even when a uniform is set to the
    // same value. Camera frames often share a mist animation tick.
    if (_shaderTime != _time) {
      _shader!.setFloat(2, _time);
      _shaderTime = _time;
    }
    return _shader!;
  }

  // Keep the trailing strip on short return pans. Never retain a second
  // image or reduce the texel density to fit the extra coverage.
  ui.Rect _maskWindow(ui.Rect visible) {
    final padded = visible.inflate(_overscan);
    final next = _board.intersect(
      ui.Rect.fromLTRB(
        padded.left.floorToDouble(),
        padded.top.floorToDouble(),
        padded.right.ceilToDouble(),
        padded.bottom.ceilToDouble(),
      ),
    );
    final previous = _previousCenter;
    if (previous == null || !_window.overlaps(next)) return next;
    final lastPan = _window.center - previous;
    final pan = next.center - _window.center;
    final recent = _window.intersect(next.inflate(_overscan));
    final combined = next.expandToInclude(recent);
    final backX = lastPan.dx * pan.dx < 0 && combined.width <= _textureLimit;
    final backY = lastPan.dy * pan.dy < 0 && combined.height <= _textureLimit;
    return ui.Rect.fromLTRB(
      backX ? combined.left : next.left,
      backY ? combined.top : next.top,
      backX ? combined.right : next.right,
      backY ? combined.bottom : next.bottom,
    );
  }

  void _buildMask(ui.Rect visible, MapStaticRenderCache cache, MapFogView fog) {
    final window = _maskWindow(visible);
    final previous = _window.isEmpty ? null : _window.center;
    invalidate(resetTime: false);
    _previousCenter = previous;
    _window = window;
    final windowWidth = _window.width.ceil();
    final windowHeight = _window.height.ceil();
    final width = math.min(_textureLimit, windowWidth);
    final height = math.min(_textureLimit, windowHeight);
    final scaleX = width / windowWidth;
    final scaleY = height / windowHeight;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(scaleX, scaleY)
      ..translate(-_window.left, -_window.top);
    _paintMask(canvas, cache, fog);
    final picture = recorder.endRecording();
    try {
      _mask = picture.toImageSync(width, height);
    } finally {
      picture.dispose();
    }
    // The full-board mask allocates whole texels, even when the last hex
    // ends on a fractional row. Position the crop in that same texture
    // space so panning across cache windows cannot move the edge.
    final fullWidth = _board.width.ceil();
    final fullHeight = _board.height.ceil();
    _shader = _program!.fragmentShader()
      ..setFloat(0, _board.width)
      ..setFloat(1, _board.height)
      ..setFloat(3, (_window.left - _board.left) * scaleX)
      ..setFloat(4, (_window.top - _board.top) * scaleY)
      ..setFloat(5, 1 / width)
      ..setFloat(6, 1 / height)
      ..setFloat(7, fullWidth * scaleX)
      ..setFloat(8, fullHeight * scaleY)
      ..setImageSampler(0, _mask!);
    builds++;
  }

  void _paintMask(
    ui.Canvas canvas,
    MapStaticRenderCache cache,
    MapFogView fog,
  ) {
    const hidden = ui.Color(0xffff0000);
    const discovered = ui.Color(0xff8a0000);
    const visible = ui.Color(0xff000000);
    final paint = ui.Paint()
      ..blendMode = ui.BlendMode.src
      ..color = hidden;
    canvas.drawRect(_board, paint);
    canvas.scale(1, 1 / _perspective);
    paint.color = visible;
    final paths = cache.tilePaths.entries
        .where((entry) => _unproject(entry.value.getBounds()).overlaps(_window))
        .toList(growable: false);
    for (final entry in paths) {
      canvas.drawPath(entry.value, paint);
    }
    for (final entry in paths) {
      final status = fog.visibilityAt(entry.key);
      if (status == MapFogVisibilityView.visible) continue;
      paint.color = status == MapFogVisibilityView.hidden ? hidden : discovered;
      canvas.drawPath(entry.value, paint);
    }
  }
}
