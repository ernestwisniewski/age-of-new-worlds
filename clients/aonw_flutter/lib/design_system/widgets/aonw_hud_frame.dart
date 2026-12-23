import 'package:flutter/material.dart';

/// Space shared by the map's return button, resource strip and side controls.
/// Replays and embedded views can display the controls without a menu.
final class AonwHudFrame extends InheritedWidget {
  const AonwHudFrame({
    required this.hasMenu,
    required this.hasGuide,
    this.hasHintMenu = false,
    required super.child,
    super.key,
  });

  final bool hasMenu;
  final bool hasGuide;

  /// The rail reserves space for the guide before it can restore notices.
  final bool hasHintMenu;

  static AonwHudFrame? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AonwHudFrame>();

  static bool reservesMenu(BuildContext context) =>
      of(context)?.hasMenu ?? false;

  static bool verticalRail(BuildContext context) =>
      reservesMenu(context) && MediaQuery.sizeOf(context).height >= 700;

  @override
  bool updateShouldNotify(AonwHudFrame oldWidget) =>
      hasMenu != oldWidget.hasMenu ||
      hasGuide != oldWidget.hasGuide ||
      hasHintMenu != oldWidget.hasHintMenu;
}
