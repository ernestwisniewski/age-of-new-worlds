import 'package:flutter/material.dart';

/// Space shared by the map's return button, resource strip and side controls.
/// Replays and embedded views can display the controls without a menu.
final class AonwHudFrame extends InheritedWidget {
  const AonwHudFrame({
    required this.hasMenu,
    required this.hasGuide,
    required super.child,
    super.key,
  });

  final bool hasMenu;
  final bool hasGuide;

  static AonwHudFrame? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AonwHudFrame>();

  static bool reservesMenu(BuildContext context) =>
      of(context)?.hasMenu ?? false;

  static bool verticalRail(BuildContext context) =>
      reservesMenu(context) && MediaQuery.sizeOf(context).height >= 700;

  @override
  bool updateShouldNotify(AonwHudFrame oldWidget) =>
      hasMenu != oldWidget.hasMenu || hasGuide != oldWidget.hasGuide;
}
