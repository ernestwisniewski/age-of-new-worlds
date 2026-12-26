import 'package:flutter/material.dart';

/// Space shared by the map's return button, resource strip and side controls.
/// Replays and embedded views can display the controls without a menu.
final class AonwHudFrame extends InheritedWidget {
  const AonwHudFrame({
    required this.hasMenu,
    required this.hasGuide,
    this.hasHintMenu = false,
    this.hideSideActions = false,
    required super.child,
    super.key,
  });

  final bool hasMenu;
  final bool hasGuide;
  final bool hideSideActions;

  /// The rail reserves space for the guide before it can restore notices.
  final bool hasHintMenu;

  static AonwHudFrame? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AonwHudFrame>();

  static bool reservesMenu(BuildContext context) =>
      of(context)?.hasMenu ?? false;

  static bool hidesSideActions(BuildContext context) =>
      of(context)?.hideSideActions ?? false;

  @override
  bool updateShouldNotify(AonwHudFrame oldWidget) =>
      hasMenu != oldWidget.hasMenu ||
      hasGuide != oldWidget.hasGuide ||
      hideSideActions != oldWidget.hideSideActions ||
      hasHintMenu != oldWidget.hasHintMenu;
}
