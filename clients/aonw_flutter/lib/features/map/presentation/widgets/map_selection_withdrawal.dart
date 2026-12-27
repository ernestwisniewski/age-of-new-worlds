part of 'map_selection_overlay.dart';

extension _WithdrawalHint on MapSelectionOverlay {
  _WithdrawalTileHint? _withdrawalHint() {
    final ready = controller.state;
    if (controller.readOnly ||
        !interaction.moveTargeting ||
        ready is! GameSessionReady ||
        !identical(ready.interaction, interaction) ||
        !identical(ready.recipient, scene.player)) {
      return null;
    }
    final cycle = projectWithdrawalPreviewCycle(
      map: scene.map,
      player: scene.player,
      interaction: interaction,
    );
    if (cycle == null) return null;
    return _WithdrawalTileHint(
      count: cycle.count,
      current: cycle.current,
      focusNode: withdrawalFocus,
      onPreview: _previewAction(ready, cycle),
    );
  }

  VoidCallback? _previewAction(
    GameSessionReady ready,
    WithdrawalPreviewCycle cycle,
  ) {
    final target = cycle.next;
    if (target == null) {
      // The sole route is already on screen. Keep the button focused and
      // let the player return to its destination after panning away.
      final current = ready.interaction.currentRouteFor(ready.recipient);
      if (cycle.current == null ||
          current == null ||
          onFocusWithdrawal == null) {
        return null;
      }
      return () {
        if (identical(controller.state, ready)) {
          onFocusWithdrawal!(current.target, false);
        }
      };
    }
    return () async {
      final focused = withdrawalFocus?.hasFocus ?? false;
      if (await controller.previewReachableMove(ready, target)) {
        onFocusWithdrawal?.call(target, focused);
      }
    };
  }
}

final class _WithdrawalTileHint extends StatelessWidget {
  const _WithdrawalTileHint({
    required this.count,
    required this.current,
    required this.focusNode,
    required this.onPreview,
  });

  final int count;
  final int? current;
  final FocusNode? focusNode;
  final VoidCallback? onPreview;

  // Leave the map and side controls clear at large text sizes. The same
  // control remains in the scrollable unit details on compact screens.
  Widget? aboveToolbar(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return height >= 540 && height >= 500 * scale ? this : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final color = count == 0
        ? AonwColorTokens.warning
        : MapPalette.withdrawalTarget;
    final action = switch (current) {
      null => l10n.withdrawalPreviewFirst,
      _ when count == 1 => l10n.withdrawalPreviewFocus,
      _ => l10n.withdrawalPreviewNext,
    };
    final content = _content(l10n, color);
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Tooltip(
        message: onPreview == null
            ? l10n.withdrawalTileHelp
            : '$action\n${l10n.withdrawalTileHelp}',
        excludeFromSemantics: onPreview != null,
        child: AonwHudSurface(
          key: const ValueKey('withdrawal-tile-hint'),
          elevation: AonwHudElevation.flat,
          liveRegion: true,
          accent: color,
          padding: EdgeInsets.zero,
          child: onPreview == null
              ? content
              : Semantics(
                  button: true,
                  hint: action,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      focusNode: focusNode,
                      onTap: onPreview,
                      borderRadius: BorderRadius.circular(AonwRadii.panel),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: content,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _content(AonwLocalizations l10n, Color color) {
    final label = switch (current) {
      final index? => l10n.withdrawalTilePosition(index, count),
      null when count == 0 => l10n.withdrawalNoTile,
      null => l10n.withdrawalTileCount(count),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AonwSpacing.sm,
        children: [
          Icon(
            count == 0 ? Icons.info_outline : Icons.check_rounded,
            color: color,
            size: 20,
          ),
          Flexible(
            child: Text(
              label,
              style: AonwTextStyles.bodyStrong.copyWith(color: color),
            ),
          ),
          if (onPreview != null)
            Icon(
              current != null && count == 1
                  ? Icons.my_location_rounded
                  : Icons.chevron_right_rounded,
              color: color,
              size: 22,
            ),
        ],
      ),
    );
  }
}
