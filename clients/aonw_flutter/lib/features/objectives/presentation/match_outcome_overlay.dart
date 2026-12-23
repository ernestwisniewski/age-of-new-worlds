import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../audio/presentation/game_audio_actions.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

part 'match_outcome_copy.dart';
part 'match_outcome_metrics.dart';
part 'match_outcome_standings.dart';

final class MatchOutcomeOverlay extends StatelessWidget {
  const MatchOutcomeOverlay({
    required this.outcome,
    required this.playerNames,
    this.actorPlayerId,
    this.turnNumber,
    this.playerColors = const {},
    this.progress,
    this.onReturnToMenu,
    super.key,
  });

  final GameOutcomeView outcome;
  final Map<String, String> playerNames;
  final String? actorPlayerId;
  final int? turnNumber;
  final Map<String, int> playerColors;
  final PlayerVictoryView? progress;
  final VoidCallback? onReturnToMenu;

  String _name(AonwLocalizations l10n, String id) {
    final name = playerNames[id];
    return name == null || name.trim().isEmpty
        ? l10n.activityText('unknownPlayer')
        : name;
  }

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
          const ModalBarrier(dismissible: false, color: Colors.black54),
          MapGamepadRegion(
            section: MapHudSection.globalActions,
            priority: MapGamepadPriority.modal,
            scrollBeforeFocus: true,
            onCancel: returnToMenu,
            child: Material(
              type: MaterialType.transparency,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AonwSpacing.lg),
                  child: Center(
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
    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.matchFinishedTitle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AonwModalSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  key: const ValueKey('outcome-summary'),
                  primary: false,
                  child: _summary(l10n, tone),
                ),
              ),
              if (onReturnToMenu != null) _action(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(AonwLocalizations l10n, _OutcomeTone tone) {
    final copy = _outcomeCopy(l10n, match);
    final metrics = _outcomeMetrics(l10n, match, tone.color);
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OutcomeHeader(
            condition: copy.condition,
            tone: tone,
            turnNumber: match.turnNumber,
          ),
          const AonwGoldDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  copy.subtitle,
                  key: const ValueKey('outcome-winner'),
                  textAlign: TextAlign.center,
                  style: AonwTextStyles.body.copyWith(
                    color: AonwColorTokens.textPrimary,
                    height: 1.35,
                  ),
                ),
                if (metrics.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...metrics,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    child: AonwButton(
      key: const ValueKey('outcome-return-menu'),
      label: l10n.returnToMenuAction.toUpperCase(),
      autofocus: true,
      icon: AonwToolbarIcon(
        AonwToolbarIconData.back,
        size: 17,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
      onPressed: onReturnToMenu,
    ),
  );
}

final class _OutcomeHeader extends StatelessWidget {
  const _OutcomeHeader({
    required this.condition,
    required this.tone,
    required this.turnNumber,
  });

  final String condition;
  final _OutcomeTone tone;
  final int? turnNumber;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tone.color.withAlpha(32), tone.color.withAlpha(0)],
      ),
    ),
    child: Column(
      spacing: 7,
      children: [
        _emblem(),
        Semantics(
          header: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tone.title.toUpperCase(),
              key: const ValueKey('outcome-title'),
              style: AonwTextStyles.brandTitle.copyWith(
                color: tone.color,
                fontSize: 22,
              ),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 4,
          children: [
            Text(
              condition.toUpperCase(),
              key: const ValueKey('outcome-condition'),
              style: AonwTextStyles.bodyStrong,
              textAlign: TextAlign.center,
            ),
            if (turnNumber case final turn?)
              Text(
                context.aonwL10n.turnSummary('label', turn, 0, 0),
                key: const ValueKey('outcome-turn'),
                style: AonwTextStyles.bodyStrong.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _emblem() => DecoratedBox(
    decoration: ShapeDecoration(
      color: tone.color.withAlpha(26),
      shape: CircleBorder(side: BorderSide(color: tone.color.withAlpha(135))),
    ),
    child: Padding(
      padding: const EdgeInsets.all(9),
      child: AonwToolbarIcon(tone.icon, size: 27, color: tone.color),
    ),
  );
}
