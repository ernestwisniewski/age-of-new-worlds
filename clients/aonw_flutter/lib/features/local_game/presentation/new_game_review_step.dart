import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/local_game_catalog.dart';
import '../application/local_game_session_port.dart';
import 'local_game_launch_mode.dart';
import 'new_game_opponent_setup.dart';
import 'new_game_widgets.dart';

final class NewGameReviewStep extends StatelessWidget {
  const NewGameReviewStep({
    required this.actualMode,
    required this.scenario,
    required this.humanCountry,
    required this.opponents,
    required this.fogEnabled,
    required this.turnMode,
    required this.selectedPace,
    required this.failed,
    super.key,
  });

  final LocalGameLaunchModeView actualMode;
  final LocalGameCatalogEntryView scenario;
  final LocalPlayerCountryView humanCountry;
  final List<NewGameOpponentView> opponents;
  final bool fogEnabled;
  final LocalTurnModeView turnMode;
  final LocalPaceProfileView selectedPace;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      key: const ValueKey('new-game-review'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summary(l10n),
        if (failed) ...[
          const SizedBox(height: AonwSpacing.md),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.localGameStartFailed,
              key: const ValueKey('new-game-failure'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  Widget _summary(AonwLocalizations l10n) {
    final country = l10n.countryName(humanCountry.name);
    return NewGameSection(
      keyName: 'game-summary',
      title: l10n.gameSummaryTitle,
      icon: Icons.fact_check_outlined,
      child: Column(
        children: [
          NewGameSummaryRow(
            icon: Icons.smart_toy_outlined,
            label: l10n.summaryModeLabel,
            value: l10n.localModeName(actualMode.name),
          ),
          NewGameSummaryRow(
            icon: Icons.redo,
            label: l10n.summaryTurnModeLabel,
            value: l10n.turnModeName(turnMode.name),
          ),
          NewGameSummaryRow(
            icon: Icons.timer_outlined,
            label: l10n.gamePaceTitle,
            value: l10n.gamePaceName(selectedPace.name),
          ),
          NewGameSummaryRow(
            icon: Icons.flag_outlined,
            label: l10n.summaryCivilizationLabel,
            value: '${l10n.defaultPlayerName} · $country',
          ),
          for (var index = 0; index < opponents.length; index++)
            _opponentRow(l10n, index, opponents[index]),
          NewGameSummaryRow(
            icon: Icons.map_outlined,
            label: l10n.summaryMapLabel,
            value: l10n.localScenarioName(scenario.id.name),
          ),
          NewGameSummaryRow(
            icon: Icons.cloud_outlined,
            label: l10n.summaryFogLabel,
            value: l10n.fogSettingName(fogEnabled ? 'enabled' : 'disabled'),
          ),
        ],
      ),
    );
  }

  NewGameSummaryRow _opponentRow(
    AonwLocalizations l10n,
    int index,
    NewGameOpponentView opponent,
  ) {
    final number = index + 2;
    final name = opponent.control == LocalPlayerControlView.ai
        ? l10n.defaultNumberedAiName(number)
        : l10n.defaultNumberedPlayerName(number);
    final profile = opponent.control == LocalPlayerControlView.ai
        ? ' · ${l10n.aiDifficultyName(opponent.difficulty.name)}'
              ' · ${l10n.aiPersonaName(opponent.persona.name)}'
        : '';
    return NewGameSummaryRow(
      icon: Icons.groups_outlined,
      label: l10n.opponentNumberLabel(index + 1),
      value:
          '$name · ${l10n.countryName(opponent.country.name)} · '
          '${l10n.participantControlName(opponent.control.name)}$profile',
    );
  }
}
