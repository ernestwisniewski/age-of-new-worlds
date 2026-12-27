import 'package:flutter/material.dart';

import '../aonw_tokens.dart';
import 'aonw_toolbar_icon.dart';

export 'aonw_toolbar_icon.dart';

/// Applies the same presentation through focus, order and builder wrappers.
/// The individual action owns its caption, even when two icons are identical.
final class AonwToolbarCaptions extends InheritedWidget {
  const AonwToolbarCaptions({
    required this.compact,
    required super.child,
    super.key,
  });

  final bool compact;

  static AonwToolbarCaptions? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AonwToolbarCaptions>();

  @override
  bool updateShouldNotify(AonwToolbarCaptions oldWidget) =>
      oldWidget.compact != compact;
}

final class AonwToolbarButton extends StatefulWidget {
  const AonwToolbarButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
    this.information = false,
    this.prominent = false,
    this.danger = false,
    this.autofocus = false,
    this.focusNode,
    this.color,
    this.badgeLabel,
    this.iconOverlay,
    this.showLabel = false,
    this.filled = false,
    this.labelStyle = AonwTextStyles.actionLabel,
    this.label,
    this.disabledOpacity,
    super.key,
  });

  final String tooltip;
  final AonwToolbarIconData icon;
  final VoidCallback? onPressed;
  final bool selected;
  final bool information;
  final bool prominent;
  final bool danger;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color? color;
  final String? badgeLabel;
  final Widget? iconOverlay;
  final bool showLabel;
  final bool filled;
  final TextStyle labelStyle;
  final String? label;
  final double? disabledOpacity;

  // Only an explicit cancellation caption uses the archived chip layout.
  // Local targeting controls display their tooltip at the standard width.
  bool get _hasCancellationCaption =>
      danger && selected && showLabel && label != null;

  @override
  State<AonwToolbarButton> createState() => _ToolbarButtonState();
}

final class _ToolbarButtonState extends State<AonwToolbarButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final layout = AonwToolbarCaptions.of(context);
    final style = _ToolbarButtonStyle(widget, captioned: layout != null);
    return Tooltip(
      message: widget.tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        label: widget.tooltip,
        button: true,
        enabled: widget.onPressed != null,
        selected: widget.selected,
        onTap: widget.onPressed,
        child: ExcludeSemantics(
          child: AnimatedOpacity(
            opacity: widget.onPressed != null
                ? 1
                : widget.disabledOpacity ?? style.disabledOpacity,
            duration: AonwMotion.snap,
            child: AnimatedContainer(
              duration: AonwMotion.snap,
              curve: AonwMotion.enter,
              width: layout == null ? _width(context) : null,
              height: layout == null ? AonwSizes.minimumInteractive : null,
              // A border on the background changes the InkWell's layout.
              // Gamepad traversal compares these rectangles after each step.
              decoration: style.decoration(focused: _focused),
              foregroundDecoration: style.outline(focused: _focused),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: widget.onPressed,
                  autofocus: widget.autofocus,
                  focusNode: widget.focusNode,
                  canRequestFocus: widget.onPressed != null,
                  onFocusChange: _focusChanged,
                  borderRadius: BorderRadius.circular(AonwRadii.chip),
                  hoverColor: style.accent.withAlpha(22),
                  focusColor: style.accent.withAlpha(28),
                  splashColor: style.accent.withAlpha(42),
                  child: Padding(
                    padding: style.card
                        ? const EdgeInsets.all(1)
                        : EdgeInsets.zero,
                    child: _content(style, layout),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _focusChanged(bool focused) {
    if (_focused != focused) setState(() => _focused = focused);
  }

  double _width(BuildContext context) {
    if (!widget.showLabel) return AonwSizes.minimumInteractive;
    final caption = widget.label ?? widget.tooltip;
    final sourceWidth = caption.length > 24
        ? 304.0
        : caption.length > 14
        ? 216.0
        : 136.0;
    final scaler = MediaQuery.textScalerOf(context);
    final fontSize = widget.labelStyle.fontSize ?? 14;
    final normalScale = scaler.scale(fontSize) <= fontSize;
    if (normalScale &&
        !widget._hasCancellationCaption &&
        widget.labelStyle == AonwTextStyles.actionLabel) {
      return sourceWidth;
    }
    final label = TextPainter(
      text: TextSpan(text: caption, style: widget.labelStyle),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    // At 1x the original cancellation label can use the trailing 12 px of
    // padding. At larger scales leave space on both sides of the caption.
    final readableWidth = label.width.ceilToDouble() + (normalScale ? 44 : 56);
    final labelWidth = label.width.ceilToDouble() + 60;
    label.dispose();
    if (widget.labelStyle != AonwTextStyles.actionLabel) return labelWidth;
    return readableWidth > sourceWidth ? readableWidth : sourceWidth;
  }

  Widget _content(_ToolbarButtonStyle style, AonwToolbarCaptions? layout) =>
      Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: layout == null
                ? _mainContent(style)
                : _withCaption(style, layout.compact),
          ),
          if (widget.badgeLabel case final badge?)
            Positioned(
              top: layout == null ? -5 : 1,
              right: layout == null ? -5 : 1,
              child: _ToolbarButtonBadge(
                label: badge,
                color: layout == null ? style.accent : AonwMapStyle.gold,
                includeShadow: layout == null && !widget.information,
              ),
            ),
        ],
      );

  Widget _icon(_ToolbarButtonStyle style, double size) {
    final icon = AonwToolbarIcon(
      widget.icon,
      color: style.foreground,
      size: size,
    );
    if (widget.iconOverlay == null) return icon;
    return Stack(
      alignment: Alignment.center,
      children: [icon, widget.iconOverlay!],
    );
  }

  Widget _withCaption(_ToolbarButtonStyle style, bool compact) {
    final icon = _icon(style, compact ? 20 : 21);
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        widget.label ?? widget.tooltip,
        maxLines: 1,
        style: AonwTextStyles.bodyStrong.copyWith(
          color: style.captionColor,
          fontSize: 13.5,
          height: 1.15,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: compact
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                icon,
                Flexible(child: text),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                icon,
                Flexible(child: text),
              ],
            ),
    );
  }

  Widget _mainContent(_ToolbarButtonStyle style) {
    final icon = _icon(style, widget.information || widget.showLabel ? 20 : 28);
    if (!widget.showLabel) return icon;
    final label = Text(
      widget.label ?? widget.tooltip,
      maxLines: 1,
      softWrap: !widget._hasCancellationCaption,
      overflow: widget._hasCancellationCaption
          ? TextOverflow.visible
          : TextOverflow.ellipsis,
      style: widget.labelStyle.copyWith(color: style.foreground),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Flexible(
            child: style.card
                ? FittedBox(fit: BoxFit.scaleDown, child: label)
                : label,
          ),
        ],
      ),
    );
  }
}

final class _ToolbarButtonStyle {
  const _ToolbarButtonStyle(this.button, {required this.captioned});

  final bool captioned;

  final AonwToolbarButton button;

  Color get _baseAccent =>
      button.color ??
      (button.information ? AonwColorTokens.textMuted : AonwColorTokens.brand);

  Color get _selectedAccent =>
      button.information ? _baseAccent : AonwColorTokens.brand;

  Color get _dangerFill =>
      Color.lerp(AonwColorTokens.danger, AonwColorTokens.copper, 0.18)!;

  Color get accent {
    if (button.danger) return _dangerFill;
    return button.selected ? _selectedAccent : _baseAccent;
  }

  bool get card =>
      captioned ||
      (button.filled && button.icon == AonwToolbarIconData.foundCity);

  double get disabledOpacity {
    if (card) return 0.62;
    return button.information ? 0.44 : 0.42;
  }

  bool get _primary => button.selected || button.filled;

  Color get captionColor =>
      _primary || button.danger ? foreground : AonwColorTokens.textPrimary;

  Color get foreground {
    if (card) {
      if (button.danger) return AonwMapStyle.dangerText;
      return _primary ? AonwColorTokens.background : AonwMapStyle.muted;
    }
    if (button.danger) return Colors.black;
    if (button.filled && button.onPressed == null) {
      return AonwColorTokens.textSecondary;
    }
    if (button.selected || button.filled) return AonwColorTokens.background;
    return button.information
        ? accent
        : Color.lerp(accent, Colors.white, 0.22)!;
  }

  Color get fill {
    if (button.danger) return _dangerFill.withAlpha(245);
    if (button.filled) {
      return button.onPressed == null ? AonwColorTokens.surface : accent;
    }
    if (button.selected) return accent.withAlpha(235);
    if (button.prominent) {
      return Color.lerp(AonwColorTokens.surface, accent, 0.18)!.withAlpha(230);
    }
    return AonwColorTokens.surface.withAlpha(210);
  }

  Color get borderColor {
    if (button.danger) {
      final border = Color.lerp(
        const Color(0xFF5A2425),
        AonwColorTokens.copperDeep,
        0.22,
      )!;
      return button._hasCancellationCaption ? border.withAlpha(255) : border;
    }
    return accent.withAlpha(_highlighted ? 220 : 160);
  }

  double get _borderWidth {
    if (button.danger) return button.selected ? 1.8 : 1.6;
    if (button.selected) return 2;
    return button.prominent ? 1.7 : 1.2;
  }

  bool get _highlighted => button.selected || button.prominent;
  bool get _raised => _highlighted || button.danger;
  double get _shadowBlur => button.selected
      ? 20
      : _raised
      ? 18
      : 12;
  double get _shadowOffset => button.selected
      ? 6
      : _raised
      ? 7
      : 4;

  (Color, Color) get _cardColors => switch ((button.danger, _primary)) {
    (true, _) => (AonwColorTokens.dangerSubtle, AonwMapStyle.dangerEdge),
    (_, true) => (AonwMapStyle.gold, AonwMapStyle.gold),
    _ => (AonwMapStyle.subtle, AonwMapStyle.line),
  };

  BoxDecoration decoration({required bool focused}) {
    if (!card) return _floatingDecoration(focused);
    return BoxDecoration(
      color: _cardColors.$1,
      borderRadius: BorderRadius.circular(10),
    );
  }

  BoxDecoration? outline({required bool focused}) {
    if (!card) return null;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: focused ? AonwColorTokens.textBright : _cardColors.$2,
        width: focused ? 2 : 1,
      ),
    );
  }

  BoxDecoration _floatingDecoration(bool focused) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(AonwRadii.chip),
      border: Border.all(
        color: focused ? AonwColorTokens.textBright : borderColor,
        width: focused ? 2 : _borderWidth,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(_raised ? 115 : 80),
          blurRadius: _shadowBlur,
          offset: Offset(0, _shadowOffset),
        ),
        if (_highlighted && button.onPressed != null && !button.danger)
          BoxShadow(
            color: accent.withAlpha(button.selected ? 90 : 78),
            blurRadius: _shadowBlur,
          ),
      ],
    );
  }
}

final class _ToolbarButtonBadge extends StatelessWidget {
  const _ToolbarButtonBadge({
    required this.label,
    required this.color,
    required this.includeShadow,
  });

  final String label;
  final Color color;
  final bool includeShadow;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withAlpha(235),
      borderRadius: BorderRadius.circular(AonwRadii.pill),
      border: Border.all(color: AonwColorTokens.background.withAlpha(220)),
      boxShadow: includeShadow
          ? [
              BoxShadow(
                color: Colors.black.withAlpha(115),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      child: Text(
        label,
        style: const TextStyle(
          color: AonwColorTokens.background,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          // The original command badge inherited Material bodyMedium tracking.
          letterSpacing: 0.25,
          fontFeatures: AonwTypography.tabularFigures,
        ),
      ),
    ),
  );
}
