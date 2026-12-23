import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../l10n/l10n.dart';
import '../application/turn_presentation_queue.dart';

/// A transient map label. The queue owns the order and the map keeps input.
final class TurnBanner extends StatefulWidget {
  const TurnBanner({
    required this.presentation,
    required this.onFinished,
    this.superseded = false,
    this.duration = const Duration(milliseconds: 2200),
    super.key,
  });

  final TurnPresentation? presentation;
  final VoidCallback onFinished;
  final bool superseded;
  final Duration duration;

  @override
  State<TurnBanner> createState() => _TurnBannerState();
}

final class _TurnBannerState extends State<TurnBanner> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleCompletion();
  }

  @override
  void didUpdateWidget(TurnBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.presentation?.turn != widget.presentation?.turn ||
        oldWidget.duration != widget.duration ||
        oldWidget.superseded != widget.superseded) {
      _scheduleCompletion();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scheduleCompletion() {
    _timer?.cancel();
    if (widget.presentation == null) return;
    // Rapid turn advances must not leave the map announcing an older number.
    final duration = widget.superseded ? Duration.zero : widget.duration;
    _timer = Timer(duration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    final presentation = widget.presentation;
    if (presentation == null || widget.superseded) {
      return const SizedBox.shrink();
    }
    final turn = presentation.turn;
    final label = _TurnLabel(turn: turn);
    final size = MediaQuery.sizeOf(context);
    // Keep the central unit and its order markers visible on a tall board.
    final y = size.height < 480
        ? -.12
        : size.height > size.width
        ? -.58
        : -.36;
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment(0, y),
          child: Semantics(
            key: const ValueKey('turn-banner'),
            liveRegion: true,
            label: context.aonwL10n.turnSummary('label', turn, 0, 0),
            excludeSemantics: true,
            child: MediaQuery.disableAnimationsOf(context)
                ? label
                : TweenAnimationBuilder<double>(
                    key: ValueKey(turn),
                    duration: widget.duration,
                    tween: Tween(begin: 0, end: 1),
                    builder: _animate,
                    child: label,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _animate(BuildContext context, double t, Widget? child) {
    final opacity = switch (t) {
      < .18 => AonwMotion.enter.transform(t / .18),
      > .68 => 1 - AonwMotion.exit.transform((t - .68) / .32),
      _ => 1.0,
    };
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, 10 - 28 * t),
        child: Transform.scale(scale: .94 + .10 * t, child: child),
      ),
    );
  }
}

final class _TurnLabel extends StatelessWidget {
  const _TurnLabel({required this.turn});

  final int turn;

  static const _number = TextStyle(
    fontFamily: AonwTypography.headingFamily,
    fontSize: 54,
    fontWeight: FontWeight.w400,
    fontFeatures: AonwTypography.tabularFigures,
    letterSpacing: 0,
    height: .94,
  );

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    final ink = contrast ? Colors.white : AonwColorTokens.brandLight;
    return LayoutBuilder(
      builder: (context, bounds) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: bounds.maxWidth * .66,
          maxHeight: bounds.maxHeight * .34,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: contrast ? AonwColorTokens.background : null,
              gradient: contrast ? null : _shade,
              borderRadius: BorderRadius.circular(AonwRadii.panel),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  const AonwGoldDivider(width: 128, alpha: 255),
                  Text(
                    context.aonwL10n.resourceText('turn').toUpperCase(),
                    style: AonwTextStyles.bodyStrong.copyWith(
                      letterSpacing: 2,
                      height: 1,
                      color: ink,
                      shadows: const [Shadow(blurRadius: 4)],
                    ),
                  ),
                  _outlinedNumber(ink),
                  const AonwGoldDivider(width: 128, alpha: 255),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _shade = RadialGradient(
    radius: .5,
    colors: [Color(0xD90A0A0E), Color(0x950A0A0E), Color(0x000A0A0E)],
    stops: [0, .56, 1],
  );

  Widget _outlinedNumber(Color ink) => Stack(
    alignment: Alignment.center,
    children: [
      Text(
        '$turn',
        style: _number.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 2.7
            ..color = AonwColorTokens.background,
          shadows: const [
            Shadow(blurRadius: 16, offset: Offset(0, 4)),
            Shadow(color: Color(0x96D2A856), blurRadius: 26),
          ],
        ),
      ),
      Text('$turn', style: _number.copyWith(color: ink)),
    ],
  );
}
