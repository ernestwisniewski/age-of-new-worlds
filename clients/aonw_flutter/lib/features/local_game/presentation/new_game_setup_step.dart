import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../audio/presentation/game_audio_actions.dart';
import '../application/local_game_catalog.dart';
import '../application/local_game_session_port.dart';
import 'local_game_launch_mode.dart';
import 'new_game_opponent_setup.dart';
import 'new_game_widgets.dart';

final class NewGameSetupStep extends StatelessWidget {
  const NewGameSetupStep({
    required this.launchMode,
    required this.scenario,
    required this.humanCountry,
    required this.opponents,
    required this.fogEnabled,
    required this.turnMode,
    required this.paceProfile,
    required this.onScenarioChanged,
    required this.onOpponentCountChanged,
    required this.onHumanCountryChanged,
    required this.onOpponentCountryChanged,
    required this.onOpponentControlChanged,
    required this.onOpponentDifficultyChanged,
    required this.onOpponentPersonaChanged,
    required this.onFogChanged,
    required this.onTurnModeChanged,
    required this.onPaceChanged,
    super.key,
  });

  final LocalGameLaunchModeView launchMode;
  final LocalGameCatalogEntryView scenario;
  final LocalPlayerCountryView humanCountry;
  final List<NewGameOpponentView> opponents;
  final bool fogEnabled;
  final LocalTurnModeView turnMode;
  final LocalPaceProfileView paceProfile;
  final ValueChanged<LocalGameCatalogEntryView> onScenarioChanged;
  final ValueChanged<int> onOpponentCountChanged;
  final ValueChanged<LocalPlayerCountryView> onHumanCountryChanged;
  final void Function(int index, LocalPlayerCountryView value)
  onOpponentCountryChanged;
  final void Function(int index, LocalPlayerControlView value)
  onOpponentControlChanged;
  final void Function(int index, LocalAiDifficultyView value)
  onOpponentDifficultyChanged;
  final void Function(int index, LocalAiPersonaView value)
  onOpponentPersonaChanged;
  final ValueChanged<bool> onFogChanged;
  final ValueChanged<LocalTurnModeView> onTurnModeChanged;
  final ValueChanged<LocalPaceProfileView> onPaceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final plan = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _civilizationSection(context, l10n),
        const SizedBox(height: AonwSpacing.md),
        _gameSetupSection(context, l10n),
        const SizedBox(height: AonwSpacing.md),
        _paceSection(context, l10n),
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _opponentsSection(l10n),
        const SizedBox(height: AonwSpacing.md),
        _facts(l10n),
      ],
    );
    return LayoutBuilder(
      key: const ValueKey('new-game-setup'),
      builder: (context, constraints) {
        final split =
            constraints.maxWidth >= 860 &&
            MediaQuery.textScalerOf(context).scale(14) <= 21;
        if (!split) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [plan, const SizedBox(height: 12), details],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: plan),
            const SizedBox(width: 12),
            Expanded(flex: 5, child: details),
          ],
        );
      },
    );
  }

  Widget _civilizationSection(BuildContext context, AonwLocalizations l10n) =>
      NewGameSection(
        keyName: 'civilization-section',
        title: l10n.chooseCivilizationTitle,
        icon: Icons.flag_outlined,
        child: _countryField(
          context,
          keyName: 'human-country',
          label: l10n.humanCountryLabel,
          value: humanCountry,
          onChanged: onHumanCountryChanged,
        ),
      );

  Widget _gameSetupSection(BuildContext context, AonwLocalizations l10n) =>
      NewGameSection(
        keyName: 'game-setup-section',
        title: l10n.gameSetupTitle,
        icon: Icons.tune,
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, bounds) {
                final map = _scenarioField(context, l10n);
                final turns = _turnModeField(context, l10n);
                if (bounds.maxWidth <
                    MediaQuery.textScalerOf(context).scale(660)) {
                  return Column(
                    children: [
                      map,
                      const SizedBox(height: AonwSpacing.md),
                      turns,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: map),
                    const SizedBox(width: AonwSpacing.md),
                    Expanded(child: turns),
                  ],
                );
              },
            ),
            SwitchListTile.adaptive(
              key: const ValueKey('fog-of-war'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.fogOfWarLabel),
              value: fogEnabled,
              onChanged: context.withGameSoundValue(onFogChanged),
            ),
          ],
        ),
      );

  Widget _opponentsSection(AonwLocalizations l10n) => NewGameSection(
    keyName: 'opponents-section',
    title: l10n.opponentsTitle,
    icon: Icons.groups_outlined,
    child: NewGameOpponentSetup(
      launchMode: launchMode,
      opponents: opponents,
      capacity: scenario.opponentCount,
      onCountChanged: onOpponentCountChanged,
      onCountryChanged: onOpponentCountryChanged,
      onControlChanged: onOpponentControlChanged,
      onDifficultyChanged: onOpponentDifficultyChanged,
      onPersonaChanged: onOpponentPersonaChanged,
    ),
  );

  Widget _paceSection(BuildContext context, AonwLocalizations l10n) =>
      NewGameSection(
        title: l10n.gamePaceTitle,
        icon: Icons.timer_outlined,
        child: DropdownButtonFormField<LocalPaceProfileView>(
          key: const ValueKey('game-pace'),
          isExpanded: true,
          isDense: false,
          itemHeight: null,
          initialValue: paceProfile,
          items: [
            for (final profile in LocalPaceProfileView.values)
              DropdownMenuItem(
                value: profile,
                child: Text(l10n.gamePaceName(profile.name)),
              ),
          ],
          onChanged: context.withGameSoundValue(
            (value) => onPaceChanged(value!),
          ),
        ),
      );

  Widget _turnModeField(BuildContext context, AonwLocalizations l10n) => Column(
    key: const ValueKey('turn-mode'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l10n.turnModeTitle, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AonwSpacing.sm),
      if (launchMode == LocalGameLaunchModeView.singlePlayer)
        SegmentedButton<LocalTurnModeView>(
          key: const ValueKey('turn-mode-selector'),
          segments: [
            for (final value in LocalTurnModeView.values)
              ButtonSegment(
                value: value,
                icon: Icon(
                  value == LocalTurnModeView.sequential
                      ? Icons.redo
                      : Icons.sync_alt,
                ),
                label: Text(l10n.turnModeName(value.name)),
              ),
          ],
          selected: {turnMode},
          onSelectionChanged: context.withGameSoundValue(
            (values) => onTurnModeChanged(values.single),
          ),
        )
      else
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.redo),
          title: Text(l10n.turnModeName(LocalTurnModeView.sequential.name)),
        ),
      const SizedBox(height: AonwSpacing.sm),
      Text(
        turnMode == LocalTurnModeView.simultaneous &&
                launchMode == LocalGameLaunchModeView.singlePlayer
            ? l10n.turnModeSimultaneousDescription
            : l10n.turnModeSequentialDescription,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  Widget _scenarioField(BuildContext context, AonwLocalizations l10n) =>
      DropdownButtonFormField<LocalGameCatalogEntryView>(
        isExpanded: true,
        isDense: false,
        itemHeight: null,
        key: ValueKey(('scenario', scenario.id)),
        initialValue: scenario,
        decoration: InputDecoration(labelText: l10n.scenarioLabel),
        items: [
          for (final entry
              in launchMode == LocalGameLaunchModeView.hotseat
                  ? LocalGameCatalog.hotseatEntries
                  : LocalGameCatalog.entries)
            DropdownMenuItem(
              value: entry,
              child: NewGameMapCard(
                name: l10n.localScenarioName(entry.id.name),
                dimensions: '${entry.columns} × ${entry.rows}',
                selected: entry == scenario,
              ),
            ),
        ],
        onChanged: context.withGameSoundValue(
          (value) => onScenarioChanged(value!),
        ),
      );

  Widget _countryField(
    BuildContext context, {
    required String keyName,
    required String label,
    required LocalPlayerCountryView value,
    required ValueChanged<LocalPlayerCountryView> onChanged,
  }) => DropdownButtonFormField<LocalPlayerCountryView>(
    isExpanded: true,
    isDense: false,
    itemHeight: null,
    key: ValueKey((keyName, value)),
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final country in LocalPlayerCountryView.values)
        DropdownMenuItem(
          value: country,
          child: Text(context.aonwL10n.countryName(country.name)),
        ),
    ],
    onChanged: context.withGameSoundValue((value) => onChanged(value!)),
  );

  Widget _facts(AonwLocalizations l10n) => Column(
    children: [
      NewGameFact(
        title: l10n.victoryPathsTitle,
        body: l10n.victoryPathsBody,
        icon: Icons.emoji_events_outlined,
      ),
      const SizedBox(height: AonwSpacing.md),
      NewGameFact(
        title: l10n.settlementToEmpireTitle,
        body: l10n.settlementToEmpireBody,
        icon: Icons.account_balance_outlined,
      ),
    ],
  );
}
