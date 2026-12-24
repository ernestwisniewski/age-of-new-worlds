import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../../l10n/l10n.dart';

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
    final content = _strip(groups);
    final l10n = context.aonwL10n;
    final labels = {
      AonwToolbarIconData.move: l10n.moveTargeting,
      AonwToolbarIconData.attack: l10n.combatAttackAction,
      AonwToolbarIconData.skipTurn: l10n.unitActionLabel('skip'),
      AonwToolbarIconData.defense: l10n.unitActionLabel('fortify'),
      AonwToolbarIconData.heartPlus: l10n.unitActionLabel('heal'),
    };
    if (!_showCaptions(context, groups, labels)) {
      return SizedBox(height: AonwSizes.minimumInteractive, child: content);
    }
    return AonwToolbarCaptions(
      labels: labels,
      child: SizedBox(height: AonwToolbarCaptions.size.height, child: content),
    );
  }

  bool _showCaptions(
    BuildContext context,
    List<List<Widget>> groups,
    Map<AonwToolbarIconData, String> labels,
  ) {
    final screen = MediaQuery.sizeOf(context);
    if (screen.width < 380 ||
        screen.height < 630 ||
        MediaQuery.textScalerOf(context).scale(12) > 15 ||
        !AonwHudFrame.reservesMenu(context)) {
      return false;
    }
    final actions = groups.expand((group) => group);
    return actions.length <= 4 &&
        actions.every(
          (action) =>
              action is AonwToolbarButton &&
              !action.danger &&
              labels.containsKey(action.icon),
        );
  }

  Widget _strip(List<List<Widget>> groups) => Align(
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
            if (index > 0)
              if (groups.length >= 4 && MediaQuery.sizeOf(context).width < 420)
                const SizedBox(width: 8)
              else
                const _ActionGroupSeparator(),
            ..._actions(groups[index]),
          ],
        ],
      ),
    ),
  );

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
