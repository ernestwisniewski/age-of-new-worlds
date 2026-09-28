import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';

/// Selection and turn controls share one measured layout above the safe area.
/// The command stays outside the selection's scrollable content.
final class MapBottomDock extends StatelessWidget {
  const MapBottomDock({this.selection, this.command, super.key});

  final Widget? selection;
  final Widget? command;

  @override
  Widget build(BuildContext context) {
    if (selection == null && command == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      left: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AonwHudSideMenuLayout.panelLeft(context),
          0,
          10,
          8,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => _layout(constraints),
        ),
      ),
    );
  }

  Widget _layout(BoxConstraints constraints) {
    final short =
        constraints.maxHeight < 520 &&
        constraints.maxWidth > constraints.maxHeight;
    return MapBottomDockLayout(
      shortLandscape: short,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          key: const ValueKey('map-bottom-dock'),
          constraints: BoxConstraints(
            maxWidth: 840,
            maxHeight: _height(constraints.maxHeight, short),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selection case final content?) Flexible(child: content),
              if (selection != null && command != null)
                const SizedBox(height: AonwSpacing.sm),
              ?command,
            ],
          ),
        ),
      ),
    );
  }

  double _height(double available, bool short) => math.max(
    0,
    math.min(available * (short ? 0.7 : 0.52), available - (short ? 128 : 160)),
  );
}

/// Shares the actual map viewport policy with the selection surface.
final class MapBottomDockLayout extends InheritedWidget {
  const MapBottomDockLayout({
    required this.shortLandscape,
    required super.child,
    super.key,
  });

  final bool shortLandscape;

  static bool isShortLandscape(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MapBottomDockLayout>()
          ?.shortLandscape ??
      false;

  @override
  bool updateShouldNotify(MapBottomDockLayout oldWidget) =>
      shortLandscape != oldWidget.shortLandscape;
}
