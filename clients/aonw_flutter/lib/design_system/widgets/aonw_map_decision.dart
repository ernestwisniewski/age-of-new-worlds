import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// A fixed pair of actions below the map preview. The feature supplying the
/// preview owns the command, its enabled state and any accessible explanation.
final class AonwMapDecision extends StatelessWidget {
  const AonwMapDecision({required this.cancel, this.confirm, super.key});

  final Widget cancel;
  final Widget? confirm;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(9)),
  );
  static const _padding = EdgeInsets.symmetric(horizontal: 8);
  static const _size = Size(48, 48);
  static const _style = TextStyle(
    fontFamily: AonwTypography.bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 2, child: cancel),
      if (confirm case final button?) ...[
        const SizedBox(width: AonwSpacing.sm),
        Expanded(flex: 3, child: button),
      ],
    ],
  );

  static Widget cancelButton({
    required Key key,
    required String label,
    required VoidCallback? onPressed,
    String? description,
  }) => OutlinedButton(
    key: key,
    style: OutlinedButton.styleFrom(
      foregroundColor: AonwColorTokens.textBright,
      disabledForegroundColor: AonwMapStyle.muted,
      backgroundColor: AonwMapStyle.surface,
      side: const BorderSide(color: AonwMapStyle.line),
      shape: _shape,
      padding: _padding,
      minimumSize: _size,
    ),
    onPressed: onPressed,
    child: _caption(label, description),
  );

  static Widget confirmButton({
    required Key key,
    required String label,
    required VoidCallback? onPressed,
    String? description,
    bool destructive = false,
    bool wrap = true,
  }) => FilledButton(
    key: key,
    style: FilledButton.styleFrom(
      backgroundColor: destructive ? AonwColorTokens.danger : AonwMapStyle.gold,
      foregroundColor: destructive ? Colors.white : AonwMapStyle.surface,
      disabledBackgroundColor: AonwMapStyle.subtle,
      disabledForegroundColor: AonwMapStyle.muted,
      side: onPressed != null
          ? BorderSide.none
          : const BorderSide(color: AonwMapStyle.line),
      shape: _shape,
      padding: _padding,
      minimumSize: _size,
    ),
    onPressed: onPressed,
    child: wrap
        ? _wrappedCaption(label, description)
        : _caption(label, description),
  );

  static Widget _caption(String label, String? description) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(label, semanticsLabel: description, maxLines: 1, style: _style),
  );

  // Wrap longer translated orders before scaling. Keep the longest word
  // intact and limit the height so a large label cannot push the turn offscreen.
  static Widget _wrappedCaption(String label, String? description) => SizedBox(
    height: _size.height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: _style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = math.max(
          constraints.maxWidth,
          painter.minIntrinsicWidth.ceilToDouble() + 1,
        );
        painter.dispose();
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Text(
              label,
              semanticsLabel: description,
              textAlign: TextAlign.center,
              style: _style,
            ),
          ),
        );
      },
    ),
  );
}
