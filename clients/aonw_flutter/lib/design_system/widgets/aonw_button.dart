import 'package:flutter/material.dart';

import '../aonw_button_styles.dart';
import '../aonw_tokens.dart';
import 'aonw_progress_indicator.dart';

enum AonwButtonVariant { primary, secondary, quiet, destructive }

/// Shared action styling while retaining Flutter's focus and input behavior.
final class AonwButton extends StatelessWidget {
  const AonwButton({
    required this.label,
    required this.onPressed,
    this.variant = AonwButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.loadingLabel,
    this.disabledReason,
    this.semanticLabel,
    this.autofocus = false,
    this.focusNode,
    super.key,
  }) : assert(!loading || loadingLabel != null);

  final String label;
  final VoidCallback? onPressed;
  final AonwButtonVariant variant;
  final Widget? icon;
  final bool loading;

  /// Supply in both idle and loading states to reserve a stable content size.
  final String? loadingLabel;
  final String? disabledReason;
  final String? semanticLabel;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final action = loading ? null : onPressed;
    final style = AonwButtonStyles.action(
      Theme.of(context).colorScheme,
      outlined: variant == AonwButtonVariant.secondary,
      destructive: variant == AonwButtonVariant.destructive,
    );
    final content = _content();
    final button = switch (variant) {
      AonwButtonVariant.primary ||
      AonwButtonVariant.destructive => FilledButton(
        onPressed: action,
        style: style,
        autofocus: autofocus,
        focusNode: focusNode,
        child: content,
      ),
      AonwButtonVariant.secondary => OutlinedButton(
        onPressed: action,
        style: style,
        autofocus: autofocus,
        focusNode: focusNode,
        child: content,
      ),
      AonwButtonVariant.quiet => TextButton(
        onPressed: action,
        style: style,
        autofocus: autofocus,
        focusNode: focusNode,
        child: content,
      ),
    };
    final reason = disabledReason;
    return action == null && !loading && reason != null
        ? Tooltip(message: reason, child: button)
        : button;
  }

  Widget _content() {
    final leading = loading
        ? ExcludeSemantics(
            child: AonwProgressIndicator(
              semanticLabel: loadingLabel!,
              compact: true,
            ),
          )
        : icon;
    final content = _labelRow(
      loading ? loadingLabel! : label,
      leading: leading,
      semanticsLabel: loading ? loadingLabel : semanticLabel,
    );
    if (loadingLabel == null) return content;
    return Semantics(
      liveRegion: loading,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final value in [label, loadingLabel!])
            Visibility(
              visible: false,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: _labelRow(value),
            ),
          content,
        ],
      ),
    );
  }

  Widget _labelRow(String label, {Widget? leading, String? semanticsLabel}) {
    final text = Text(
      label,
      semanticsLabel: semanticsLabel,
      textAlign: TextAlign.center,
    );
    return icon == null && loadingLabel == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: AonwSizes.compactProgress,
                child: leading,
              ),
              const SizedBox(width: AonwSpacing.sm),
              Flexible(child: text),
            ],
          );
  }
}
