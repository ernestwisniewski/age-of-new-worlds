import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../audio/presentation/game_audio_actions.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

part 'match_outcome_copy.dart';
part 'match_outcome_metrics.dart';

final class MatchOutcomeOverlay extends StatelessWidget {
  const MatchOutcomeOverlay({
    required this.outcome,
    required this.playerNames,
    this.actorPlayerId,
    this.progress,
    this.onReturnToMenu,
    super.key,
  });

  final GameOutcomeView outcome;
  final Map<String, String> playerNames;
  final String? actorPlayerId;
  final PlayerVictoryView? progress;
  final VoidCallback? onReturnToMenu;

  String _name(String id) => playerNames[id] ?? id;

  @override
  Widget build(BuildContext context) {
    if (!outcome.isTerminal) return const SizedBox.shrink();
    final returnToMenu = context.withGameSound(
      onReturnToMenu,
      cue: GameSoundCue.menuBack,
    );
    return BlockSemantics(
      child: Stack(
        key: const ValueKey('terminal-outcome'),
        children: [
          const ModalBarrier(dismissible: false),
          MapGamepadRegion(
            section: MapHudSection.globalActions,
            priority: MapGamepadPriority.modal,
            scrollBeforeFocus: true,
            onCancel: returnToMenu,
            child: Material(
              type: MaterialType.transparency,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AonwSpacing.lg),
                    child: _OutcomeSurface(
                      match: this,
                      onReturnToMenu: returnToMenu,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _OutcomeSurface extends StatelessWidget {
  const _OutcomeSurface({required this.match, required this.onReturnToMenu});

  final MatchOutcomeOverlay match;
  final VoidCallback? onReturnToMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final tone = _outcomeTone(l10n, match);
    final copy = _outcomeCopy(l10n, match);
    final metrics = _outcomeMetrics(l10n, match, tone.color);
    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.matchFinishedTitle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: DecoratedBox(
          decoration: _decoration(tone.color),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Semantics(
              container: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OutcomeHeader(condition: copy.condition, tone: tone),
                  const SizedBox(height: 14),
                  Text(
                    copy.subtitle,
                    key: const ValueKey('outcome-winner'),
                    style: AonwTextStyles.body.copyWith(
                      color: AonwColorTokens.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  if (metrics.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ...metrics,
                  ],
                  const SizedBox(height: 18),
                  _action(l10n, tone.color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decoration(Color accent) => BoxDecoration(
    color: AonwColorTokens.surface.withAlpha(246),
    border: Border.all(color: accent.withAlpha(190)),
    borderRadius: BorderRadius.circular(8),
    boxShadow: const [
      BoxShadow(
        color: Color(0x96000000),
        blurRadius: 28,
        offset: Offset(0, 14),
      ),
    ],
  );

  Widget _action(AonwLocalizations l10n, Color accent) => Align(
    alignment: Alignment.centerRight,
    child: ElevatedButton(
      key: const ValueKey('outcome-return-menu'),
      autofocus: true,
      onPressed: onReturnToMenu,
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: AonwColorTokens.background,
        disabledBackgroundColor: accent.withAlpha(80),
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: AonwTextStyles.menuButton,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AonwToolbarIcon(
            AonwToolbarIconData.back,
            size: 17,
            color: AonwColorTokens.background,
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(l10n.returnToMenuAction.toUpperCase())),
        ],
      ),
    ),
  );
}

final class _OutcomeHeader extends StatelessWidget {
  const _OutcomeHeader({required this.condition, required this.tone});

  final String condition;
  final _OutcomeTone tone;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: tone.color.withAlpha(34),
          border: Border.all(color: tone.color.withAlpha(160)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: AonwToolbarIcon(tone.icon, color: tone.color),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AonwModalHeading(
              label: tone.title.toUpperCase(),
              accent: tone.color,
              textKey: const ValueKey('outcome-title'),
            ),
            const SizedBox(height: 5),
            Text(
              condition.toUpperCase(),
              key: const ValueKey('outcome-condition'),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
