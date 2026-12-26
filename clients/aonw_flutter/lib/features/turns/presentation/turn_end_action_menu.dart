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

  static double cardWidth(double scale) => (72 * scale).clamp(72, 108);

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
      height: 48,
      child: Material(
        type: MaterialType.transparency,
        child: PopupMenuButton<PendingTurnActionView>(
          enabled: enabled,
          tooltip: context.aonwL10n.turnActionListTooltip,
          padding: EdgeInsets.zero,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 6),
          color: AonwColorTokens.surface.withAlpha(235),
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
          child: MapBottomDockLayout.of(context)?.card == true
              ? Center(
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: AonwMapStyle.line),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    child: _progress(context),
                  ),
                )
              : _surface(context),
        ),
      ),
    ),
  );

  Widget _surface(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: visual.gradient,
      ),
      borderRadius: const BorderRadius.horizontal(
        right: Radius.circular(AonwRadii.button),
      ),
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.horizontal(
        right: Radius.circular(AonwRadii.button),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (preview case final target?
              when !AonwHudFrame.reservesMenu(context))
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

  Widget _progress(BuildContext context) {
    final card = MapBottomDockLayout.of(context)?.card == true;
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
                fontSize: card
                    ? 15
                    : compact
                    ? 11
                    : 12,
                fontWeight: FontWeight.w700,
                height: 1,
                color: card
                    ? AonwColorTokens.textBright
                    : visual.foreground.withAlpha(230),
                fontFeatures: AonwTypography.tabularFigures,
                shadows: card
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
          size: card
              ? 16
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
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _TurnActionCopy.kind(context.aonwL10n, target),
                style: const TextStyle(
                  color: AonwColorTokens.textSecondary,
                  fontFamily: AonwTypography.bodyFamily,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
