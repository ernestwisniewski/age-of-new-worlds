import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// Cinzel heading and diamond rule used in the archived game dialogs.
final class AonwModalHeading extends StatelessWidget {
  const AonwModalHeading({
    required this.label,
    required this.accent,
    this.textKey,
    this.maxLines,
    this.wrap = false,
    this.compact = false,
    super.key,
  });

  final String label;
  final Color accent;
  final Key? textKey;
  final int? maxLines;
  final bool wrap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 10;
    final lines = maxLines ?? (largeText || wrap ? null : 1);
    return Semantics(
      header: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compact ? 22 : 30),
        child: Row(
          children: [
            Flexible(
              flex: 4,
              child: Tooltip(
                message: label,
                excludeFromSemantics: true,
                child: Text(
                  label,
                  key: textKey,
                  maxLines: lines,
                  overflow: lines == null ? null : TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color.lerp(accent, AonwColorTokens.brandLight, 0.35),
                    fontFamily: AonwTypography.headingFamily,
                    fontSize: compact ? 11 : 15.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    height: 1.05,
                    fontFeatures: AonwTypography.tabularFigures,
                    shadows: [
                      Shadow(
                        color: AonwColorTokens.background.withAlpha(235),
                        offset: const Offset(0, 1),
                      ),
                      Shadow(
                        color: AonwColorTokens.background.withAlpha(210),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                      Shadow(color: accent.withAlpha(120), blurRadius: 18),
                    ],
                  ),
                ),
              ),
            ),
            if (!largeText) ...[
              const SizedBox(width: 7),
              Flexible(flex: 2, child: _rule()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _rule() {
    return Row(
      children: [
        Transform.rotate(
          angle: 0.7853981634,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AonwColorTokens.brandLight.withAlpha(190),
              boxShadow: [
                BoxShadow(color: accent.withAlpha(85), blurRadius: 8),
              ],
            ),
            child: const SizedBox.square(dimension: 4),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent.withAlpha(150), accent.withAlpha(0)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AonwColorTokens.background.withAlpha(190),
                  blurRadius: 5,
                ),
              ],
            ),
            child: const SizedBox(height: 1.2),
          ),
        ),
      ],
    );
  }
}
