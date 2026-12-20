part of 'map_hint_menu.dart';

/// The help list opens one contextual card. Only the explicit automation
/// action changes settings. Minimizing either card returns to the map.
final class _HintBanner extends StatelessWidget {
  const _HintBanner({
    required this.mode,
    required this.settings,
    required this.compact,
    required this.close,
    super.key,
  });

  final _ModeHint? mode;
  final ClientSettingsController settings;
  final bool compact;
  final VoidCallback close;

  Color get _accent =>
      mode == null ? AonwColorTokens.info : AonwColorTokens.brand;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: Colors.transparent,
      child: AonwHudSurface(
        key: const ValueKey('map-hint-panel'),
        background: AonwColorTokens.surfaceDeep,
        accent: _accent,
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          primary: false,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 9 : 11,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AonwToolbarIcon(
                  mode?.icon ?? AonwToolbarIconData.skipTurn,
                  size: 28,
                  color: _accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _content(context)),
            ],
          ),
        ),
      ),
    );
    if (settings.settings.reducedMotion ||
        MediaQuery.disableAnimationsOf(context)) {
      return card;
    }
    return TweenAnimationBuilder<Offset>(
      tween: Tween(begin: const Offset(0, -0.18), end: Offset.zero),
      duration: AonwMotion.slide,
      curve: AonwMotion.enter,
      builder: (context, offset, child) =>
          FractionalTranslation(translation: offset, child: child),
      child: card,
    );
  }

  Widget _content(BuildContext context) {
    final text = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                mode?.title ?? text.autoTurnHintTitle,
                style: const TextStyle(
                  color: AonwColorTokens.brandLight,
                  fontFamily: AonwTypography.headingFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              key: const ValueKey('minimize-map-hint'),
              autofocus: true,
              tooltip: text.researchDiscoveryMinimize,
              onPressed: close,
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: _accent,
                side: BorderSide.none,
                padding: EdgeInsets.zero,
                minimumSize: MediaQuery.accessibleNavigationOf(context)
                    ? const Size.square(48)
                    : const Size.square(28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.remove, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          mode?.body ?? text.autoTurnHintBody,
          style: const TextStyle(
            color: AonwColorTokens.textSecondary,
            fontSize: 11,
            height: 1.22,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (mode == null) ...[
          SizedBox(height: compact ? 8 : 10),
          _automation(text),
        ],
      ],
    );
  }

  Widget _automation(AonwLocalizations text) {
    final enabled = settings.settings.automation.endTurn;
    final accent = enabled
        ? AonwColorTokens.success
        : AonwColorTokens.textTertiary;
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AonwColorTokens.chipSurface.withAlpha(160),
            border: Border.all(color: accent.withAlpha(110)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Text(
              enabled ? text.autoTurnHintStatusOn : text.autoTurnHintStatusOff,
              style: TextStyle(
                color: enabled ? accent : AonwColorTokens.textSecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ),
        AonwButton(
          key: const ValueKey('toggle-automatic-end-turn'),
          label: enabled
              ? text.autoTurnHintDisableAction
              : text.autoTurnHintEnableAction,
          onPressed: _toggleEndTurn,
        ),
      ],
    );
  }

  void _toggleEndTurn() {
    final current = settings.settings;
    settings.update(
      current.copyWith(
        automation: current.automation.copyWith(
          endTurn: !current.automation.endTurn,
        ),
      ),
    );
    close();
  }
}
