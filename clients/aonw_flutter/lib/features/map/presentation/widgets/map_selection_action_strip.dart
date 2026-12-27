import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../../l10n/l10n.dart';
import 'map_bottom_dock.dart';

part 'map_selection_command_grid.dart';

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
  bool _more = false;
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
    final card = MapBottomDockLayout.of(context)?.card == true;
    final primary = groups.first.first;
    if (card &&
        groups.length > 1 &&
        primary is AonwToolbarButton &&
        primary.icon == AonwToolbarIconData.foundCity) {
      return _settler(primary, groups.skip(1).toList());
    }
    if (AonwHudFrame.reservesMenu(context)) {
      return _commands(groups);
    }
    return SizedBox(
      height: AonwSizes.minimumInteractive,
      child: _strip(groups),
    );
  }

  Widget _commands(List<List<Widget>> groups, {bool secondary = false}) =>
      _SelectionCommandGrid(
        actions: groups.expand((group) => group).toList(),
        secondary: secondary,
      );

  Widget _settler(Widget primary, List<List<Widget>> other) {
    final label = context.aonwL10n.moreUnitActions;
    final large = MediaQuery.textScalerOf(context).scale(14) > 18;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Row(
          children: [
            Expanded(flex: 5, child: primary),
            const SizedBox(width: 4),
            Flexible(
              flex: large ? 2 : 3,
              child: Semantics(
                expanded: _more,
                child: OutlinedButton(
                  key: const ValueKey('more-unit-actions'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AonwMapStyle.line),
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AonwColorTokens.textBright,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => setState(() => _more = !_more),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _more ? Icons.expand_less : Icons.expand_more,
                        semanticLabel: large ? label : null,
                      ),
                      if (!large)
                        Flexible(
                          child: Text(
                            label,
                            style: AonwTextStyles.commandLabel,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_more) _commands(other, secondary: true),
      ],
    );
  }

  Widget _strip(List<List<Widget>> groups) => Align(
    child: SingleChildScrollView(
      key: const ValueKey('map-selection-action-scroll'),
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.hardEdge,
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
      _focusableAction(actions[index]),
    ],
  ];
}

Widget _focusableAction(Widget action) => Builder(
  builder: (context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) {
      if (!focused) return;
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignment: .5,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AonwMotion.snap,
        ),
      );
    },
    child: action,
  ),
);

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
            shape: const RoundedRectangleBorder(),
          ),
          child: const SizedBox(width: 1, height: 28),
        ),
      ),
    ),
  );
}
