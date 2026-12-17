import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../audio/presentation/game_audio_actions.dart';
import 'expedition_backdrop.dart';
import 'local_game_launch_mode.dart';

/// Keeps the two expedition steps and the launch action in client state.
final class ExpeditionFrame extends StatelessWidget {
  const ExpeditionFrame({
    required this.mode,
    required this.reviewing,
    required this.starting,
    required this.mapName,
    required this.mapDetails,
    required this.seats,
    required this.onReviewChanged,
    required this.onStart,
    required this.child,
    super.key,
  });

  final LocalGameLaunchModeView mode;
  final bool reviewing;
  final bool starting;
  final String mapName;
  final String mapDetails;
  final String seats;
  final ValueChanged<bool> onReviewChanged;
  final VoidCallback onStart;
  final Widget child;

  bool get _shared => mode == LocalGameLaunchModeView.hotseat;
  IconData get _icon => _shared ? Icons.groups : Icons.smart_toy;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      title: Text(context.aonwL10n.newGame, style: AonwTextStyles.screenTitle),
      backgroundColor: AonwColorTokens.background.withAlpha(220),
      scrolledUnderElevation: 0,
    ),
    body: ExpeditionBackdrop(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              key: ValueKey(reviewing),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context.aonwL10n),
                  _steps(context),
                  const SizedBox(height: 14),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: _actionBar(context),
  );

  Widget _header(AonwLocalizations l10n) {
    final title = _shared
        ? l10n.hotseatSetupTitle
        : l10n.singlePlayerSetupTitle;
    final intro = _shared
        ? l10n.hotseatSetupIntro
        : l10n.singlePlayerSetupIntro;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      padding: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(92)),
        ),
        boxShadow: [
          BoxShadow(
            color: AonwColorTokens.background.withAlpha(90),
            blurRadius: 22,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _badge(_icon, null),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading(title),
                const SizedBox(height: 8),
                Text(
                  reviewing ? l10n.gameSummaryIntro : intro,
                  style: AonwTextStyles.bodySmall,
                ),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _badge(Icons.public, '${l10n.scenarioLabel} · $mapName'),
                    _badge(Icons.groups_outlined, seats),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(String title) => LayoutBuilder(
    builder: (context, bounds) => Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: bounds.maxWidth - 36),
          child: Text(
            title,
            style: AonwTextStyles.cardTitle.copyWith(fontSize: 14),
          ),
        ),
        const SizedBox(width: 8),
        Transform.rotate(
          angle: 0.785398,
          child: const ColoredBox(
            color: AonwColorTokens.brandLight,
            child: SizedBox.square(dimension: 4),
          ),
        ),
        const SizedBox(width: 6),
        const Expanded(child: Divider(color: AonwColorTokens.brandDark)),
      ],
    ),
  );

  Widget _badge(IconData icon, String? label) => Container(
    padding: EdgeInsets.all(label == null ? 9 : 6),
    decoration: BoxDecoration(
      color: label == null
          ? AonwColorTokens.brand.withAlpha(32)
          : AonwColorTokens.background.withAlpha(185),
      borderRadius: BorderRadius.circular(label == null ? 10 : 16),
      border: Border.all(color: AonwColorTokens.brandDark),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: label == null ? 18 : 13, color: AonwColorTokens.brand),
        if (label != null) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AonwTextStyles.bodyStrong.copyWith(fontSize: 11),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _steps(BuildContext context) {
    final l10n = context.aonwL10n;
    return LayoutBuilder(
      builder: (context, bounds) {
        final largeText = MediaQuery.textScalerOf(context).scale(12) > 16;
        final width = largeText && bounds.maxWidth < 520
            ? bounds.maxWidth
            : ((bounds.maxWidth - 8) / 2).clamp(0.0, largeText ? 288.0 : 196.0);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SizedBox(
              width: width,
              child: _step(
                context,
                false,
                Icons.auto_awesome,
                l10n.gameSetupTitle,
              ),
            ),
            SizedBox(
              width: width,
              child: _step(
                context,
                true,
                Icons.flag_outlined,
                l10n.gameSummaryTitle,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _step(BuildContext context, bool review, IconData icon, String label) {
    final selected = reviewing == review;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? AonwColorTokens.brand.withAlpha(55)
            : AonwColorTokens.background.withAlpha(115),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected
                ? AonwColorTokens.brand
                : AonwColorTokens.brandDark.withAlpha(140),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          key: ValueKey(('expedition-step', review)),
          borderRadius: BorderRadius.circular(12),
          onTap: context.withGameSound(
            starting || selected ? null : () => onReviewChanged(review),
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 130),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(review ? '2' : '1', style: AonwTextStyles.chipLabel),
                const SizedBox(width: 8),
                Icon(icon, color: AonwColorTokens.brand, size: 16),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: AonwTextStyles.actionLabel.copyWith(
                      color: selected
                          ? AonwColorTokens.brandLight
                          : AonwColorTokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionBar(BuildContext context) {
    final l10n = context.aonwL10n;
    final back = OutlinedButton.icon(
      key: const ValueKey('back-to-setup'),
      onPressed: context.withGameSound(
        starting ? null : () => onReviewChanged(false),
        cue: GameSoundCue.menuBack,
      ),
      icon: const Icon(Icons.arrow_back, size: 16),
      label: Text(
        l10n.changeSetup,
        style: AonwTextStyles.menuButton,
        textAlign: TextAlign.center,
      ),
    );
    return _ExpeditionBar(
      summary: _summary(l10n),
      next: _primaryAction(context, l10n),
      back: reviewing ? back : null,
    );
  }

  Widget _summary(AonwLocalizations l10n) => Row(
    children: [
      Icon(_icon, color: AonwColorTokens.brand, size: 18),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (reviewing ? mapName : l10n.localModeName(mode.name))
                  .toUpperCase(),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.brandLight,
              ),
            ),
            Text(mapDetails, style: AonwTextStyles.cardMeta),
          ],
        ),
      ),
    ],
  );

  Widget _primaryAction(BuildContext context, AonwLocalizations l10n) =>
      FilledButton.icon(
        clipBehavior: Clip.antiAlias,
        key: ValueKey(reviewing ? 'start-game' : 'continue-to-summary'),
        onPressed: context.withGameSound(
          starting
              ? null
              : reviewing
              ? onStart
              : () => onReviewChanged(true),
        ),
        style:
            FilledButton.styleFrom(
              minimumSize: const Size(176, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              foregroundColor: AonwColorTokens.background,
              textStyle: AonwTextStyles.menuButton,
            ).copyWith(
              backgroundBuilder: (context, states, child) => DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AonwColorTokens.brand, Color(0xFFB78838)],
                  ),
                ),
                child: child,
              ),
            ),
        icon: starting
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                reviewing ? Icons.play_arrow : Icons.arrow_forward,
                size: 16,
              ),
        label: Text(
          starting
              ? l10n.startingGame
              : reviewing
              ? l10n.startGame
              : l10n.continueToSummary,
          textAlign: TextAlign.center,
        ),
      );
}

final class _ExpeditionBar extends StatelessWidget {
  const _ExpeditionBar({required this.summary, required this.next, this.back});

  final Widget summary;
  final Widget next;
  final Widget? back;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _bar(constraints.biggest),
  );

  Widget _bar(Size size) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AonwColorTokens.background,
      border: Border(top: BorderSide(color: AonwColorTokens.brandDark)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: size.width < 720
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (size.height >= 540) ...[summary, const SizedBox(height: 8)],
                next,
                if (back case final action?) ...[
                  const SizedBox(height: 8),
                  action,
                ],
              ],
            )
          : Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: size.width * 0.62),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (back case final action?) ...[
                        Flexible(child: action),
                        const SizedBox(width: 8),
                      ],
                      Flexible(child: next),
                    ],
                  ),
                ),
              ],
            ),
    ),
  );
}
