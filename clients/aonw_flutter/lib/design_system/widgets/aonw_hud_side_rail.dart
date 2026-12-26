part of 'aonw_hud_surface.dart';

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
  static const railExtent = extent;
  static const itemGap = 4.0;
  static const separatorHeight = 10.0;

  static double left(BuildContext context) {
    if (AonwHudFrame.reservesMenu(context)) {
      return MediaQuery.paddingOf(context).left + AonwMapStyle.inset;
    }
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 700;
    return MediaQuery.paddingOf(context).left + (compact ? 8 : 10);
  }

  static double top(BuildContext context) {
    if (AonwHudFrame.reservesMenu(context)) {
      return MediaQuery.paddingOf(context).top + 76;
    }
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
    if (AonwHudFrame.reservesMenu(context)) {
      return top(context) + (_shortViewport(context) ? 0 : _offset(action));
    }
    final first = top(context) + extent + separatorHeight + itemGap * 2;
    if (_shortViewport(context)) {
      return action == AonwHudSideAction.mapMode ? first : top(context);
    }
    return first + action.index * (extent + itemGap);
  }

  // The full menu owns diplomacy. Its old slot now opens Help.
  static double _offset(AonwHudSideAction action) =>
      extent *
      switch (action) {
        AonwHudSideAction.objectives => 0,
        AonwHudSideAction.research => 1,
        AonwHudSideAction.empire => 2,
        AonwHudSideAction.activity => 3,
        AonwHudSideAction.diplomacy => 4,
        AonwHudSideAction.save => 5,
        AonwHudSideAction.mapMode => 6,
      };

  static double actionLeft(BuildContext context, AonwHudSideAction action) {
    if (AonwHudFrame.reservesMenu(context)) {
      return left(context) + (_shortViewport(context) ? _offset(action) : 0);
    }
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

/// Shared background for the map controls. The individual buttons remain
/// in their own overlays so open panels retain their original stacking order.
final class AonwHudSideRail extends StatelessWidget {
  const AonwHudSideRail({required this.includeHints, super.key});

  final bool includeHints;

  @override
  Widget build(BuildContext context) {
    if (!AonwHudFrame.reservesMenu(context) ||
        AonwHudFrame.hidesSideActions(context)) {
      return const SizedBox.shrink();
    }
    final horizontal = AonwHudSideMenuLayout._shortViewport(context);
    final showHelp = includeHints && AonwHudFrame.of(context)!.hasGuide;
    const extent = AonwHudSideMenuLayout.extent;
    final length = extent * (showHelp ? 5 : 4);
    final highContrast = MediaQuery.highContrastOf(context);
    return Positioned(
      left: AonwHudSideMenuLayout.left(context),
      top: AonwHudSideMenuLayout.top(context),
      width: horizontal ? length : extent,
      height: horizontal ? extent : length,
      child: IgnorePointer(
        child: DecoratedBox(
          key: const ValueKey('map-side-rail'),
          decoration: BoxDecoration(
            color: AonwMapStyle.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: highContrast ? AonwMapStyle.muted : AonwMapStyle.line,
              width: highContrast ? 2 : 1,
            ),
          ),
        ),
      ),
    );
  }
}
