import 'package:flutter/widgets.dart';

enum FirstTurnGuideAnchor { selection, resources, menu, research, turn }

final class FirstTurnGuideTargets {
  final _keys = <FirstTurnGuideAnchor, GlobalKey>{};
  GlobalKey keyFor(FirstTurnGuideAnchor anchor) => _keys.putIfAbsent(
    anchor,
    () => GlobalKey(debugLabel: 'guide-${anchor.name}'),
  );

  Rect? rectFor(FirstTurnGuideAnchor anchor, RenderBox relativeTo) {
    final box = _keys[anchor]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return (box.localToGlobal(Offset.zero) -
            relativeTo.localToGlobal(Offset.zero)) &
        box.size;
  }
}

final class FirstTurnGuideTargetScope extends InheritedWidget {
  const FirstTurnGuideTargetScope({
    required this.targets,
    required super.child,
    super.key,
  });
  final FirstTurnGuideTargets targets;
  static FirstTurnGuideTargets? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<FirstTurnGuideTargetScope>()
      ?.targets;
  @override
  bool updateShouldNotify(FirstTurnGuideTargetScope oldWidget) =>
      !identical(targets, oldWidget.targets);
}

final class FirstTurnGuideTarget extends StatelessWidget {
  const FirstTurnGuideTarget({
    required this.anchor,
    required this.child,
    super.key,
  });
  final FirstTurnGuideAnchor anchor;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final targets = FirstTurnGuideTargetScope.of(context);
    return targets == null
        ? child
        : KeyedSubtree(key: targets.keyFor(anchor), child: child);
  }
}
