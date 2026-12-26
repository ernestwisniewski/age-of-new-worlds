part of 'turn_hud.dart';

final class _EndTurnMainSurface extends StatelessWidget {
  const _EndTurnMainSurface({
    required this.compact,
    required this.width,
    required this.joined,
    required this.duration,
    required this.visual,
    required this.preview,
    required this.recipient,
  });

  final bool compact;
  final double width;
  final bool joined;
  final Duration duration;
  final _EndTurnVisual visual;
  final PendingTurnActionView? preview;
  final PlayerMapView? recipient;

  @override
  Widget build(BuildContext context) {
    if (joined && MapBottomDockLayout.of(context)?.card == true) {
      return _cardLabel();
    }
    return AnimatedContainer(
      duration: duration,
      curve: AonwMotion.stateChange,
      width: width,
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        // In the game HUD only the main segment casts a shadow. The menu
        // uses a translucent gradient over the map.
        boxShadow: joined && AonwHudFrame.reservesMenu(context)
            ? visual.shadows
            : null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: visual.gradient,
        ),
        borderRadius: BorderRadius.horizontal(
          left: const Radius.circular(AonwRadii.button),
          right: Radius.circular(joined ? 0 : AonwRadii.button),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (preview case final target?)
            _TurnActionThumbnail(
              target: target,
              recipient: recipient,
              compact: compact,
              foreground: visual.foreground,
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 12,
              vertical: 8,
            ),
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: AonwMotion.enter,
              switchOutCurve: AonwMotion.exit,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _label(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardLabel() => Container(
    alignment: Alignment.centerLeft,
    width: width,
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: Row(
      children: [
        AonwToolbarIcon(visual.icon, size: 20, color: AonwMapStyle.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            visual.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AonwTextStyles.commandLabel.copyWith(
              fontSize: 16,
              color: AonwColorTokens.brandLight,
              height: 1.15,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _label() => Row(
    key: ValueKey(visual.label),
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwToolbarIcon(
        visual.icon,
        size: compact ? 12 : 16,
        color: visual.foreground,
      ),
      SizedBox(width: compact ? 4 : 6),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            visual.label,
            maxLines: 1,
            style: TextStyle(
              color: visual.foreground,
              fontFamily: AonwTypography.bodyFamily,
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ),
    ],
  );
}
