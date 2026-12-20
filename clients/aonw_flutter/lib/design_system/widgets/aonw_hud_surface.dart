import 'package:flutter/material.dart';

import '../aonw_button_styles.dart';
import '../aonw_tokens.dart';
import 'aonw_hud_frame.dart';
import 'aonw_panel_ornaments.dart';
import 'aonw_toolbar_icon.dart';

enum AonwHudElevation { flat, raised, floating, modal }

enum AonwHudBadgeTone { count, score, domination }

enum AonwHudSideAction {
  objectives,
  research,
  diplomacy,
  empire,
  activity,
  save,
  mapMode,
}

abstract final class AonwHudSideMenuLayout {
  static const extent = AonwSizes.minimumInteractive;
  static const railExtent = 44.0;
  static const itemGap = 4.0;
  static const separatorHeight = 10.0;

  static double left(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 700;
    return MediaQuery.paddingOf(context).left + (compact ? 8 : 10);
  }

  static double top(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final width = size.width - padding.horizontal;
    final compactPortrait =
        width < 620 && size.height - padding.vertical >= width;
    return padding.top + (compactPortrait ? 86 : 70);
  }

  static bool _shortViewport(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    return size.height < 560 && size.width - padding.horizontal >= 400;
  }

  static double actionTop(BuildContext context, AonwHudSideAction action) {
    if (AonwHudFrame.verticalRail(context)) {
      return _railTop(context, action);
    }
    final first = top(context) + extent + separatorHeight + itemGap * 2;
    if (_shortViewport(context)) {
      return action == AonwHudSideAction.mapMode ? first : top(context);
    }
    return first + action.index * (extent + itemGap);
  }

  static double _railTop(BuildContext context, AonwHudSideAction action) {
    final guide = AonwHudFrame.of(context)!.hasGuide ? 48.0 : 0.0;
    final objectives = top(context) + 62 + guide;
    return objectives +
        switch (action) {
          AonwHudSideAction.objectives => 0,
          AonwHudSideAction.activity => 62,
          AonwHudSideAction.research => 110,
          AonwHudSideAction.empire => 158,
          AonwHudSideAction.diplomacy => 206,
          AonwHudSideAction.save => 254,
          AonwHudSideAction.mapMode => 302,
        };
  }

  static double actionLeft(BuildContext context, AonwHudSideAction action) {
    if (!_shortViewport(context) || action == AonwHudSideAction.mapMode) {
      return left(context);
    }
    return left(context) +
        extent +
        separatorHeight +
        itemGap * 2 +
        action.index * (extent + itemGap);
  }

  // A short viewport puts the side actions in a row across the map.
  static double panelTop(BuildContext context) =>
      top(context) + (_shortViewport(context) ? extent + itemGap : 0);

  static double panelLeft(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 700;
    return left(context) + extent + (compact ? 8 : 10);
  }
}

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
    final rail = AonwHudFrame.verticalRail(context);
    final color = rail && active
        ? AonwColorTokens.brandLight
        : AonwColorTokens.brand;
    final contents = Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          icon: switch (mapIcon) {
            final glyph? when AonwHudFrame.reservesMenu(context) =>
              AonwToolbarIcon(
                glyph,
                size: 18,
                color: onPressed == null ? AonwColorTokens.textTertiary : color,
              ),
            _ => icon,
          },
          onPressed: onPressed,
          onLongPress: onLongPress,
          isSelected: active,
          style: rail
              ? _railButtonStyle(color)
              : AonwButtonStyles.icon(Theme.of(context).colorScheme),
        ),
        if (badgeLabel case final label?)
          Positioned(
            right: -3,
            top: -3,
            child: IgnorePointer(
              child: _HudBadge(label: label, tone: badgeTone),
            ),
          ),
      ],
    );
    return rail ? _railSurface(context, contents) : contents;
  }

  Widget _railSurface(BuildContext context, Widget contents) {
    // IconButton paints its own border behind the badge. The live rail uses
    // a shared Material so the rim is drawn over both the icon and the badge.
    final contrast = MediaQuery.highContrastOf(context);
    const gold = AonwColorTokens.brand;
    return Material(
      color: AonwColorTokens.background.withAlpha(contrast ? 255 : 205),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        side: BorderSide(
          color: active ? gold : gold.withAlpha(contrast ? 240 : 92),
          width: active && contrast ? 2 : 1,
        ),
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
    iconSize: 18,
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

final class AonwHudSideMenuSeparator extends StatelessWidget {
  const AonwHudSideMenuSeparator({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AonwHudFrame.verticalRail(context)
        ? AonwHudSideMenuLayout.railExtent
        : AonwHudSideMenuLayout.extent,
    height: AonwHudSideMenuLayout.separatorHeight,
    child: Center(
      child: ColoredBox(
        color: AonwColorTokens.brand.withAlpha(92),
        child: const SizedBox(width: 22, height: 1),
      ),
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
          color: AonwHudFrame.verticalRail(context)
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
          background: AonwColorTokens.brand,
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
