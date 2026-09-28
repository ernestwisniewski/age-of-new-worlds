import 'package:flutter/material.dart';

import '../aonw_button_styles.dart';

/// Labeled icon action with native keyboard, focus and long-press behavior.
final class AonwIconButton extends StatelessWidget {
  const AonwIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected,
    this.autofocus = false,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool? selected;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    icon: Icon(icon),
    onPressed: onPressed,
    isSelected: selected,
    autofocus: autofocus,
    style: AonwButtonStyles.icon(Theme.of(context).colorScheme),
  );
}
