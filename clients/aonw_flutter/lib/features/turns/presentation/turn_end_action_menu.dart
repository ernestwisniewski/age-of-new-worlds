part of 'turn_hud.dart';

final class _EndTurnActionMenu extends StatelessWidget {
  const _EndTurnActionMenu({
    required this.compact,
    required this.scale,
    required this.visual,
    required this.options,
    required this.recipient,
    required this.currentIndex,
    required this.enabled,
    required this.onSelected,
    required this.preview,
  });

  final bool compact;
  final double scale;
  final _EndTurnVisual visual;
  final List<PendingTurnActionView> options;
  final PlayerMapView? recipient;
  final int currentIndex;
  final bool enabled;
  final ValueChanged<PendingTurnActionView> onSelected;
  final PendingTurnActionView? preview;

  static double width(bool compact, double scale) =>
      ((compact ? 42 : 50) * scale).clamp(48, double.infinity);

  static double cardWidth(double scale) => (64 * scale).clamp(64, 88);

  int get _displayIndex =>
      currentIndex >= 0 && currentIndex < options.length ? currentIndex : 0;

  @override
  Widget build(BuildContext context) => FocusTraversalOrder(
    order: const NumericFocusOrder(4),
    child: SizedBox(
      key: const ValueKey('turn-action-menu'),
      width: MapBottomDockLayout.of(context)?.card == true
          ? cardWidth(scale)
          : width(compact, scale),
      height: AonwSizes.minimumInteractive,
      child: Material(
        type: MaterialType.transparency,
        child: PopupMenuButton<PendingTurnActionView>(
          enabled: enabled,
          tooltip: context.aonwL10n.turnActionListTooltip,
          padding: EdgeInsets.zero,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 6),
          color: AonwMapStyle.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AonwRadii.button),
            side: BorderSide(color: visual.glow.withAlpha(160), width: 1.2),
          ),
          onSelected: onSelected,
          itemBuilder: (context) => [
            for (var index = 0; index < options.length; index++)
              CheckedPopupMenuItem<PendingTurnActionView>(
                key: ValueKey(('turn-action-menu-item', index)),
                value: options[index],
                checked: index == _displayIndex,
                child: _TurnActionMenuItem(
                  target: options[index],
                  index: index,
                  recipient: recipient,
                ),
              ),
          ],
          child: _surface(context),
        ),
      ),
    ),
  );

  Widget _surface(BuildContext context) {
    const corners = BorderRadius.horizontal(
      right: Radius.circular(AonwRadii.button),
    );
    final surface = visual.surface.copyWith(borderRadius: corners);
    if (AonwHudFrame.reservesMenu(context)) {
      return Ink(
        decoration: surface,
        child: Center(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: AonwMapStyle.line)),
            ),
            padding: const EdgeInsets.all(AonwSpacing.xs),
            child: _progress(context),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: surface,
      child: ClipRRect(
        borderRadius: corners,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (preview case final target?)
              _TurnActionThumbnail(
                target: target,
                recipient: recipient,
                compact: compact,
                foreground: visual.foreground,
                menu: true,
              ),
            Center(
              child: Padding(
                padding: EdgeInsets.only(
                  left: compact ? 4 : 5,
                  right: compact ? 3 : 4,
                ),
                child: _progress(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progress(BuildContext context) {
    final framed = AonwHudFrame.reservesMenu(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_displayIndex + 1}/${options.length}',
              key: const ValueKey('turn-action-progress'),
              maxLines: 1,
              style: TextStyle(
                fontFamily: AonwTypography.bodyFamily,
                fontSize: framed
                    ? 13
                    : compact
                    ? 11
                    : 12,
                fontWeight: FontWeight.w700,
                height: 1,
                color: framed
                    ? AonwColorTokens.textBright
                    : visual.foreground.withAlpha(230),
                fontFeatures: AonwTypography.tabularFigures,
                shadows: framed
                    ? null
                    : [
                        Shadow(
                          color: visual.glow.withAlpha(230),
                          blurRadius: compact ? 5 : 6,
                        ),
                        const Shadow(
                          color: Color(0xAA000000),
                          blurRadius: 3,
                          offset: Offset(0, 0.6),
                        ),
                      ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 2),
        AonwToolbarIcon(
          AonwToolbarIconData.chevronDown,
          size: framed
              ? 14
              : compact
              ? 10
              : 12,
          color: visual.foreground.withAlpha(230),
        ),
      ],
    );
  }
}

final class _TurnActionMenuItem extends StatelessWidget {
  const _TurnActionMenuItem({
    required this.target,
    required this.index,
    required this.recipient,
  });

  final PendingTurnActionView target;
  final int index;
  final PlayerMapView? recipient;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 180),
    child: Row(
      children: [
        Text(
          '${index + 1}.',
          style: const TextStyle(
            color: AonwColorTokens.brand,
            fontFamily: AonwTypography.bodyFamily,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1,
            fontFeatures: AonwTypography.tabularFigures,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _TurnActionCopy.label(context.aonwL10n, target, recipient),
                style: const TextStyle(
                  color: AonwColorTokens.textBright,
                  fontFamily: AonwTypography.headingFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _TurnActionCopy.kind(context.aonwL10n, target),
                style: AonwTextStyles.bodySmall.copyWith(
                  color: switch (target) {
                    PendingUnitTurnActionView(withdrawalDue: != null) =>
                      AonwMapStyle.gold,
                    _ => AonwMapStyle.muted,
                  },
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
