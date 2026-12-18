import 'package:flutter/material.dart';

import '../assets/sprite_animation_adjustments.dart';
import '../assets/sprite_frame_adjustment.dart';
import '../assets/sprite_frame_id.dart';
import '../assets/sprite_frame_repository.dart';
import '../assets/sprite_frames.dart';

/// The first idle frame, with the same authored crop and offset as the map.
final class AonwUnitPortrait extends StatelessWidget {
  const AonwUnitPortrait({
    required this.sequence,
    required this.size,
    super.key,
  });

  final SpriteSequenceId sequence;
  final double size;

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<SpriteAnimationAdjustments>(
        future: SpriteAnimationAdjustments.load(),
        builder: (context, snapshot) => AonwSpriteThumbnail(
          frame: sequence.frame(0),
          size: size,
          cropToContent: true,
          raised: true,
          fit: BoxFit.contain,
          adjustment: snapshot.data?.forFrame(sequence, 0),
        ),
      );
}

/// A static HUD image sharing the same scoped atlas pages as the map.
final class AonwSpriteThumbnail extends StatefulWidget {
  const AonwSpriteThumbnail({
    required this.frame,
    this.size = 72,
    this.fit = BoxFit.fill,
    this.raised = false,
    this.cropToContent = false,
    this.adjustment,
    super.key,
  });

  final SpriteFrameId frame;
  final SpriteFrameAdjustment? adjustment;
  final double size;

  /// Use the sharp, shadowed sprite treatment of the illustrated dialogs.
  final bool raised;

  /// Fits the visible sprite instead of the full animation cell.
  final bool cropToContent;
  final BoxFit fit;

  @override
  State<AonwSpriteThumbnail> createState() => _AonwSpriteThumbnailState();
}

final class _AonwSpriteThumbnailState extends State<AonwSpriteThumbnail> {
  final _scope = SpriteFrames.createScope();
  late Future<SpriteFrame> _future;

  @override
  void initState() {
    super.initState();
    _future = _scope.load(widget.frame);
  }

  @override
  void didUpdateWidget(AonwSpriteThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frame != widget.frame) _future = _scope.load(widget.frame);
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: FutureBuilder<SpriteFrame>(
      key: ValueKey(widget.frame),
      future: _future,
      initialData: _scope.cached(widget.frame),
      builder: (context, snapshot) => switch (snapshot.data) {
        final frame? => CustomPaint(
          painter: _ThumbnailPainter(
            frame,
            widget.fit,
            widget.raised,
            widget.cropToContent,
            widget.adjustment,
          ),
        ),
        null => const SizedBox.shrink(),
      },
    ),
  );
}

final class _ThumbnailPainter extends CustomPainter {
  const _ThumbnailPainter(
    this.frame,
    this.fit,
    this.raised,
    this.cropToContent,
    this.adjustment,
  );

  final SpriteFrame frame;
  final SpriteFrameAdjustment? adjustment;
  final bool raised;
  final bool cropToContent;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    final source = cropToContent
        ? frame.contentBounds
        : Offset.zero & frame.originalSize;
    if (source.isEmpty) return;
    final fitted = applyBoxFit(fit, source.size, size);
    final logical = Alignment.center.inscribe(fitted.source, source);
    final target = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & size,
    );
    final geometry =
        adjustment?.geometryFor(
          frame,
          baseSize: logical.size,
          destination: target,
          logicalSource: logical,
        ) ??
        frame.geometryFor(logicalSource: logical, destination: target);
    if (geometry.source.isEmpty || geometry.destination.isEmpty) return;
    if (raised) {
      canvas.drawImageRect(
        frame.image,
        geometry.source,
        geometry.destination.shift(Offset(0, size.shortestSide * 0.035)),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            Colors.black.withAlpha(100),
            BlendMode.srcIn,
          ),
      );
    }
    canvas.drawImageRect(
      frame.image,
      geometry.source,
      geometry.destination,
      Paint()
        ..filterQuality = raised ? FilterQuality.high : FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_ThumbnailPainter oldDelegate) =>
      !identical(frame, oldDelegate.frame) ||
      fit != oldDelegate.fit ||
      raised != oldDelegate.raised ||
      adjustment != oldDelegate.adjustment ||
      cropToContent != oldDelegate.cropToContent;
}
