import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';

final class MapSelectionActionStrip extends StatelessWidget {
  const MapSelectionActionStrip({
    required this.identity,
    required this.groups,
    super.key,
  });

  final Object identity;
  final List<List<Widget>> groups;

  @override
  Widget build(BuildContext context) =>
      _SelectionActionStripBody(key: ValueKey(identity), groups: groups);
}

final class _SelectionActionStripBody extends StatefulWidget {
  const _SelectionActionStripBody({required this.groups, super.key});

  final List<List<Widget>> groups;

  @override
  State<_SelectionActionStripBody> createState() =>
      _SelectionActionStripBodyState();
}

final class _SelectionActionStripBodyState
    extends State<_SelectionActionStripBody> {
  final _scrollController = ScrollController(keepScrollOffset: false);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups.where((group) => group.isNotEmpty).toList();
    if (groups.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: AonwSizes.minimumInteractive,
      child: Align(
        child: SingleChildScrollView(
          key: const ValueKey('map-selection-action-scroll'),
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < groups.length; index++) ...[
                if (index > 0) const _ActionGroupSeparator(),
                ..._actions(groups[index]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(List<Widget> actions) => [
    for (var index = 0; index < actions.length; index++) ...[
      if (index > 0) const SizedBox(width: AonwSpacing.sm),
      Builder(
        builder: (context) => Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (focused) {
              unawaited(
                Scrollable.ensureVisible(
                  context,
                  alignment: 0.5,
                  duration: AonwMotion.snap,
                ),
              );
            }
          },
          child: actions[index],
        ),
      ),
    ],
  ];
}

final class _ActionGroupSeparator extends StatelessWidget {
  const _ActionGroupSeparator();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      key: const ValueKey('map-selection-action-separator'),
      width: 14,
      child: Center(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: Colors.white.withAlpha(36),
            shape: AonwHudFrame.reservesMenu(context)
                ? const StadiumBorder()
                : const RoundedRectangleBorder(),
          ),
          child: const SizedBox(width: 1, height: 28),
        ),
      ),
    ),
  );
}
