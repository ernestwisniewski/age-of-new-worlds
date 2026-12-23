import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';

/// The ring shows disclosed current HP before an attack or resolved HP
/// afterwards. The preview supplies only the effective maximum.
final class CombatHealthRing extends StatelessWidget {
  const CombatHealthRing({
    required this.hitPoints,
    required this.maximum,
    required this.attacker,
    required this.size,
    this.accent,
    super.key,
  });

  final int? hitPoints;
  final int maximum;
  final bool attacker;
  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final current = hitPoints;
    final fraction =
        current != null && current >= 0 && current <= maximum && maximum > 0
        ? current / maximum
        : null;
    final value = current == null
        ? '—/$maximum'
        : fraction == null
        ? '$current'
        : '$current/$maximum';
    final color =
        accent ??
        (attacker ? AonwColorTokens.brandLight : AonwColorTokens.success);
    final role = l10n.turnText(
      attacker ? 'combatAttackerHp' : 'combatDefenderHp',
    );
    return Semantics(
      label: '$role: $value ${l10n.eventCombatStatHp}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _HealthPainter(fraction, color),
          child: _label(value, l10n.eventCombatStatHp, color),
        ),
      ),
    );
  }

  Widget _label(String value, String unit, Color accent) => Center(
    child: FractionallySizedBox(
      widthFactor: .64,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AonwTextStyles.cardTitle.copyWith(
                color: accent,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                shadows: [
                  Shadow(
                    color: AonwColorTokens.background.withAlpha(220),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            Text(
              unit,
              style: AonwTextStyles.labelSmall.copyWith(
                color: AonwColorTokens.textSecondary,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _HealthPainter extends CustomPainter {
  const _HealthPainter(this.fraction, this.accent);
  final double? fraction;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final width = side < 94 ? 9.0 : 11.0;
    final radius = math.max(0.0, (side - width) / 2);
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = AonwColorTokens.background.withAlpha(150);
    canvas.drawCircle(center, radius, paint);
    if (fraction case final filled?) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * filled,
        false,
        paint..color = accent,
      );
    } else {
      canvas.drawCircle(
        center,
        radius,
        paint
          ..strokeWidth = 2
          ..color = accent.withAlpha(150),
      );
    }
  }

  @override
  bool shouldRepaint(_HealthPainter oldDelegate) =>
      fraction != oldDelegate.fraction || accent != oldDelegate.accent;
}
