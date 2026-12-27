part of 'map_selection_overlay.dart';

extension _WithdrawalHint on MapSelectionOverlay {
  _WithdrawalTileHint? _withdrawalHint() {
    final ready = controller.state;
    if (controller.readOnly ||
        ready is! GameSessionReady ||
        !identical(ready.interaction, interaction) ||
        !identical(ready.recipient, scene.player)) {
      return null;
    }
    if (withdrawalOutOfMoves(scene.player, interaction)) {
      return const _WithdrawalTileHint(_SpentWithdrawal(), multiline: true);
    }
    if (!interaction.moveTargeting) return null;
    final cycle = projectWithdrawalPreviewCycle(
      map: scene.map,
      player: scene.player,
      interaction: interaction,
    );
    if (cycle == null) return null;
    if (cycle.count == 0) return _withdrawalFallback(ready);
    return _WithdrawalTileHint(
      _WithdrawalCounter(
        count: cycle.count,
        current: cycle.current,
        focusNode: withdrawalFocus,
        onPreview: _previewAction(ready, cycle),
      ),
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
      return _focusPreview(ready);
    }
    return () async {
      final focused = withdrawalFocus?.hasFocus ?? false;
      if (await controller.previewReachableMove(ready, target)) {
        onFocusWithdrawal?.call(target, focused);
      }
    };
  }

  VoidCallback? _focusPreview(GameSessionReady ready) {
    final current = ready.interaction.currentRouteFor(ready.recipient);
    if (current == null || onFocusWithdrawal == null) return null;
    return () {
      if (identical(controller.state, ready)) {
        onFocusWithdrawal!(current.target, false);
      }
    };
  }
}

final class _WithdrawalTileHint {
  const _WithdrawalTileHint(
    this.child, {
    this.assessed = false,
    this.multiline = false,
  });

  final Widget child;
  final bool assessed;
  final bool multiline;

  // Keep the map clear at large text sizes. The control remains in the
  // scrollable unit details on compact screens.
  Widget? aboveToolbar(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (multiline && useDetails(context)) return null;
    return height >= 540 && height >= 500 * scale ? child : null;
  }

  // With stacked shortcuts and two rows of orders a multiline explanation
  // can displace the toolbar. Give it the scrollable area instead.
  static bool useDetails(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return scale > 1.2 ||
        size.width - padding.horizontal < 360 * scale ||
        size.height - padding.vertical < 600 * scale;
  }
}

final class _WithdrawalCounter extends StatelessWidget {
  const _WithdrawalCounter({
    required this.count,
    required this.current,
    required this.focusNode,
    required this.onPreview,
  });

  final int count;
  final int? current;
  final FocusNode? focusNode;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    const color = MapPalette.withdrawalTarget;
    final action = switch (current) {
      null => l10n.withdrawalPreviewFirst,
      _ when count == 1 => l10n.withdrawalPreviewFocus,
      _ => l10n.withdrawalPreviewNext,
    };
    return _WithdrawalSurface(
      color: color,
      action: action,
      help: l10n.withdrawalTileHelp,
      onPreview: onPreview,
      focusNode: focusNode,
      content: _content(l10n, color),
    );
  }

  Widget _content(AonwLocalizations l10n, Color color) {
    final label = switch (current) {
      final index? => l10n.withdrawalTilePosition(index, count),
      null => l10n.withdrawalTileCount(count),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AonwSpacing.sm,
        children: [
          Icon(Icons.check_rounded, color: color, size: 20),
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

final class _WithdrawalSurface extends StatelessWidget {
  const _WithdrawalSurface({
    required this.color,
    required this.help,
    required this.content,
    this.action,
    this.onPreview,
    this.focusNode,
    super.key,
  });

  final Color color;
  final String help;
  final String? action;
  final VoidCallback? onPreview;
  final FocusNode? focusNode;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Tooltip(
        message: onPreview == null ? help : '$action\n$help',
        excludeFromSemantics: onPreview != null,
        child: AonwHudSurface(
          key: const ValueKey('withdrawal-tile-hint'),
          elevation: AonwHudElevation.flat,
          maxWidth: 470,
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
}
