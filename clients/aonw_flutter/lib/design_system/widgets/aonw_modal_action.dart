import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// The framed dialogs use a gold confirmation and a quieter cancel action.
final class AonwModalAction extends StatelessWidget {
  const AonwModalAction({
    required this.buttonKey,
    required this.label,
    required this.onPressed,
    this.primary = false,
    super.key,
  });

  final Key buttonKey;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: primary
          ? AonwColorTokens.background
          : AonwColorTokens.textSecondary,
      textStyle: AonwTextStyles.menuButton.copyWith(height: 17 / 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    final child = TextButtonTheme(
      data: const TextButtonThemeData(),
      child: TextButton(
        key: buttonKey,
        style: style,
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
    if (!primary || onPressed == null) return child;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AonwColorTokens.brand, Color(0xFFB68838)],
        ),
      ),
      child: child,
    );
  }
}
