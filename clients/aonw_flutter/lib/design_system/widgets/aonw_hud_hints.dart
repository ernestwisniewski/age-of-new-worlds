import 'package:flutter/widgets.dart';

import 'aonw_toolbar_icon.dart';

/// The popup owner supplies its current restore action. No notice or
/// recipient data survives a handoff, dismissal or session change here.
typedef AonwHudHint = ({
  String id,
  String title,
  String subtitle,
  AonwToolbarIconData icon,
  VoidCallback restore,
});

final class AonwHudHints extends InheritedWidget {
  const AonwHudHints({required this.entries, required super.child, super.key});

  final List<AonwHudHint> entries;

  static List<AonwHudHint> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AonwHudHints>()?.entries ??
      const [];

  @override
  bool updateShouldNotify(AonwHudHints oldWidget) =>
      entries != oldWidget.entries;
}
