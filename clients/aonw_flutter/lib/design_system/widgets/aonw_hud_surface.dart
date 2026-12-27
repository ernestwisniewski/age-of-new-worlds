import 'package:flutter/material.dart';

import '../aonw_button_styles.dart';
import '../aonw_tokens.dart';
import 'aonw_hud_frame.dart';
import 'aonw_panel_ornaments.dart';
import 'aonw_toolbar_icon.dart';

part 'aonw_hud_side_rail.dart';

enum AonwHudElevation { flat, raised, floating, modal }

enum AonwHudBadgeTone { count, score, domination }

final class AonwHudSurface extends StatelessWidget {
  const AonwHudSurface({
    required this.child,
    this.elevation = AonwHudElevation.raised,
    this.accent = AonwColorTokens.brand,
    this.background,
    this.semanticLabel,
    this.liveRegion = false,
    this.maxWidth,
    this.ornamented = false,
    this.opaque = false,
    this.padding = const EdgeInsets.all(AonwSpacing.md),
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AonwRadii.panel),
    ),
    super.key,
  });

  final Widget child;
  final AonwHudElevation elevation;
  final Color accent;
  final Color? background;
  final String? semanticLabel;
  final bool liveRegion;
  final double? maxWidth;
  final bool ornamented;
  final bool opaque;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    final spec = _HudSurfaceSpec.forElevation(elevation);
    final highContrast = MediaQuery.highContrastOf(context);
    final colors = Theme.of(context).colorScheme;
    Widget content = Padding(padding: padding, child: child);
    if (maxWidth case final width?) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: content,
      );
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      liveRegion: liveRegion,
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _surfaceColor(spec, colors, highContrast),
            borderRadius: borderRadius,
            border: Border.all(
              color: highContrast
                  ? colors.outline
                  : spec.borderColor(accent).withAlpha(spec.borderAlpha),
              width: highContrast ? 2 : spec.borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(spec.shadowAlpha),
                blurRadius: spec.blurRadius,
                offset: spec.shadowOffset,
              ),
              if (elevation == AonwHudElevation.modal)
                BoxShadow(
                  color: accent.withAlpha(spec.glowAlpha),
                  blurRadius: spec.blurRadius,
                ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: ornamented
                ? Stack(
                    children: [
                      const Positioned.fill(child: AonwPanelOrnaments()),
                      content,
                    ],
                  )
                : content,
          ),
        ),
      ),
    );
  }

  Color _surfaceColor(
    _HudSurfaceSpec spec,
    ColorScheme colors,
    bool highContrast,
  ) {
    if (highContrast) return colors.surface;
    final color = background ?? spec.background;
    return opaque ? color : color.withAlpha(spec.backgroundAlpha);
  }
}

final class AonwHudIconButton extends StatelessWidget {
  const AonwHudIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.active = false,
    this.onLongPress,
    this.badgeLabel,
    this.badgeTone = AonwHudBadgeTone.count,
    this.mapIcon,
    super.key,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool active;
  final VoidCallback? onLongPress;
  final String? badgeLabel;
  final AonwHudBadgeTone badgeTone;
  final AonwToolbarIconData? mapIcon;

  @override
  Widget build(BuildContext context) {
    if (AonwHudFrame.hidesSideActions(context) && mapIcon != null) {
      return const SizedBox.shrink();
    }
    final rail = AonwHudFrame.reservesMenu(context);
    final color = rail ? AonwColorTokens.brandLight : AonwColorTokens.brand;
    final contents = Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          icon: _icon(rail, color),
          onPressed: onPressed,
          onLongPress: onLongPress,
          isSelected: active,
          style: rail
              ? _railButtonStyle(color)
              : AonwButtonStyles.icon(Theme.of(context).colorScheme),
        ),
        if (badgeLabel case final label?)
          Positioned(
            right: rail ? 0 : -3,
            top: rail ? 0 : -3,
            child: IgnorePointer(
              child: _HudBadge(label: label, tone: badgeTone),
            ),
          ),
      ],
    );
    return rail ? _railSurface(context, contents) : contents;
  }

  Widget _icon(bool rail, Color color) {
    final glyph = mapIcon;
    if (!rail || glyph == null) return icon;
    return AonwToolbarIcon(
      glyph,
      size: 21,
      color: onPressed == null ? AonwColorTokens.textTertiary : color,
    );
  }

  Widget _railSurface(BuildContext context, Widget contents) {
    final contrast = MediaQuery.highContrastOf(context);
    return Material(
      color: active ? AonwMapStyle.subtle : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: active
            ? BorderSide(color: AonwMapStyle.gold, width: contrast ? 2 : 1)
            : BorderSide.none,
      ),
      child: contents,
    );
  }
}

ButtonStyle _railButtonStyle(Color color) {
  const size = Size.square(AonwHudSideMenuLayout.railExtent);
  return IconButton.styleFrom(
    backgroundColor: Colors.transparent,
    foregroundColor: color,
    iconSize: 21,
    fixedSize: size,
    minimumSize: size,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AonwRadii.panel),
    ),
  ).copyWith(
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? const BorderSide(color: AonwColorTokens.textBright, width: 2)
          : BorderSide.none,
    ),
  );
}

final class AonwHudTopFade extends StatelessWidget {
  const AonwHudTopFade({this.height = 96, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AonwColorTokens.background.withAlpha(232),
              AonwColorTokens.background.withAlpha(126),
              AonwColorTokens.background.withAlpha(0),
            ],
          ),
        ),
      ),
    ),
  );
}

final class AonwHudMapVignette extends StatelessWidget {
  const AonwHudMapVignette({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 0.92,
          colors: [
            Colors.transparent,
            AonwColorTokens.background.withAlpha(120),
          ],
          stops: const [0.68, 1],
        ),
      ),
    ),
  );
}

final class _HudBadge extends StatelessWidget {
  const _HudBadge({required this.label, required this.tone});

  final String label;
  final AonwHudBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    const dark = AonwColorTokens.background;
    final (fill, stroke, ink, width) = switch (tone) {
      AonwHudBadgeTone.count => (AonwColorTokens.brand, dark, dark, 1.2),
      AonwHudBadgeTone.score => (
        AonwColorTokens.scienceAccent,
        dark,
        dark,
        1.3,
      ),
      AonwHudBadgeTone.domination => (
        AonwColorTokens.dangerSubtle,
        AonwColorTokens.danger,
        AonwColorTokens.brandLight,
        1.4,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AonwRadii.pill),
        border: Border.all(
          color: AonwHudFrame.reservesMenu(context)
              ? stroke.withAlpha(220)
              : stroke,
          width: width,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: ink,
                fontFamily: AonwTypography.headingFamily,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _HudSurfaceSpec {
  const _HudSurfaceSpec({
    required this.background,
    required this.backgroundAlpha,
    required this.borderAlpha,
    required this.borderWidth,
    required this.blurRadius,
    required this.shadowAlpha,
    required this.shadowOffset,
    this.glowAlpha = 0,
    this.useLightBorder = false,
  });

  factory _HudSurfaceSpec.forElevation(AonwHudElevation elevation) =>
      switch (elevation) {
        AonwHudElevation.flat => const _HudSurfaceSpec(
          background: AonwColorTokens.surface,
          backgroundAlpha: 210,
          borderAlpha: 60,
          borderWidth: 1,
          blurRadius: 12,
          shadowAlpha: 80,
          shadowOffset: Offset(0, 4),
        ),
        AonwHudElevation.raised => const _HudSurfaceSpec(
          background: AonwColorTokens.surface,
          backgroundAlpha: 230,
          borderAlpha: 160,
          borderWidth: 1,
          blurRadius: 18,
          shadowAlpha: 115,
          shadowOffset: Offset(0, 7),
        ),
        AonwHudElevation.floating => const _HudSurfaceSpec(
          background: AonwColorTokens.background,
          backgroundAlpha: 215,
          borderAlpha: 110,
          borderWidth: 1,
          blurRadius: 10,
          shadowAlpha: 92,
          shadowOffset: Offset(0, 4),
        ),
        AonwHudElevation.modal => const _HudSurfaceSpec(
          background: AonwColorTokens.surface,
          backgroundAlpha: 235,
          borderAlpha: 220,
          borderWidth: 1,
          blurRadius: 20,
          shadowAlpha: 115,
          shadowOffset: Offset(0, 6),
          glowAlpha: 90,
          useLightBorder: true,
        ),
      };

  final Color background;
  final int backgroundAlpha;
  final int borderAlpha;
  final double borderWidth;
  final double blurRadius;
  final int shadowAlpha;
  final Offset shadowOffset;
  final int glowAlpha;
  final bool useLightBorder;

  Color borderColor(Color accent) =>
      useLightBorder ? AonwColorTokens.brandLight : accent;
}
