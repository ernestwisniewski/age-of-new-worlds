part of 'turn_hud.dart';

final class _EndTurnBorder extends StatelessWidget {
  const _EndTurnBorder({
    required this.visual,
    required this.waiting,
    required this.focused,
    required this.pulse,
    required this.child,
  });

  final _EndTurnVisual visual;
  final bool waiting;
  final bool focused;
  final AnimationController pulse;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AonwRadii.button),
        boxShadow: waiting
            ? null
            : [
                const BoxShadow(
                  color: Color(0x73000000),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
                BoxShadow(color: visual.glow.withAlpha(96), blurRadius: 20),
              ],
      ),
      child: child,
    );
    return AnimatedBuilder(
      animation: pulse,
      child: surface,
      builder: (context, child) => CustomPaint(
        foregroundPainter: _TurnBorderPainter(
          progress: pulse.isAnimating ? pulse.value : null,
          color: focused
              ? Theme.of(context).colorScheme.onSurface
              : visual.border,
          glow: visual.glow,
          focused: focused,
        ),
        child: child,
      ),
    );
  }
}

final class _TurnBorderPainter extends CustomPainter {
  const _TurnBorderPainter({
    required this.progress,
    required this.color,
    required this.glow,
    required this.focused,
  });

  final double? progress;
  final Color color;
  final Color glow;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = Curves.easeInOut.transform(progress ?? 0);
    final rect = BorderRadius.circular(
      AonwRadii.button,
    ).toRRect((Offset.zero & size).deflate(1.2 + pulse * 0.2));
    if (progress != null) {
      canvas.drawRRect(
        rect,
        Paint()
          ..color = glow.withAlpha((42 + pulse * 74).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 + pulse * 2.6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    canvas.drawRRect(
      rect,
      Paint()
        ..color = progress == null
            ? color
            : Color.lerp(
                glow,
                Colors.white,
                0.16,
              )!.withAlpha((188 + pulse * 56).round())
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = focused
            ? 2.5
            : progress == null
            ? 1.4
            : 1.7 + pulse,
    );
  }

  @override
  bool shouldRepaint(covariant _TurnBorderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.glow != glow ||
      oldDelegate.focused != focused;
}
