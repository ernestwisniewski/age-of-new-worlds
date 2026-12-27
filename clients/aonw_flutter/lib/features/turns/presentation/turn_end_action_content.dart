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
      constraints: const BoxConstraints(
        minHeight: AonwSizes.minimumInteractive,
      ),
      decoration: visual.surface.copyWith(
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
    constraints: const BoxConstraints(minHeight: AonwSizes.minimumInteractive),
    padding: const EdgeInsets.all(AonwSpacing.xs),
    child: Row(
      children: [
        AonwToolbarIcon(visual.icon, size: 18, color: AonwMapStyle.gold),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: Text(
            visual.label,
            style: AonwTextStyles.commandLabel.copyWith(
              color: visual.foreground,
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
