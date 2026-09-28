part of 'multiplayer_screen.dart';

final class _LobbyPanel extends StatelessWidget {
  const _LobbyPanel({required this.controller, required this.state});

  final MultiplayerController controller;
  final MultiplayerLobby state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return ListView(
      padding: const EdgeInsets.all(AonwSpacing.lg),
      children: [
        _LobbyAccountPanel(controller: controller, state: state),
        const SizedBox(height: AonwSpacing.md),
        AonwPanel(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LobbyEntryPanel(controller: controller, state: state),
              _LobbyProgress(state: state),
              const SizedBox(height: AonwSpacing.lg),
              Text(
                l10n.yourMatches,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AonwSpacing.sm),
              if (state.matches.isEmpty)
                Text(l10n.noMultiplayerMatches)
              else
                for (final match in state.matches)
                  _LobbyMatchCard(
                    controller: controller,
                    match: match,
                    busy: state.busy,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _LobbyAccountPanel extends StatelessWidget {
  const _LobbyAccountPanel({required this.controller, required this.state});

  final MultiplayerController controller;
  final MultiplayerLobby state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return AonwPanel(
      semanticLabel: l10n.multiplayerLobbyTitle,
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.multiplayerLobbyTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AonwSpacing.xs),
          SelectableText(l10n.signedInAccount(state.account.userId)),
          const SizedBox(height: AonwSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AonwSpacing.sm,
            runSpacing: AonwSpacing.sm,
            children: [
              TextButton.icon(
                onPressed: context.withGameSound(
                  state.busy ? null : controller.refreshLobby,
                ),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.refreshMatches),
              ),
              TextButton(
                onPressed: context.withGameSound(
                  state.busy ? null : controller.signOut,
                  cue: GameSoundCue.menuBack,
                ),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _MultiplayerCreateMatchPanel extends StatefulWidget {
  const _MultiplayerCreateMatchPanel({
    required this.controller,
    required this.busy,
    required this.visibility,
  });

  final MultiplayerController controller;
  final bool busy;
  final MultiplayerLobbyVisibility visibility;

  @override
  State<_MultiplayerCreateMatchPanel> createState() =>
      _MultiplayerCreateMatchPanelState();
}

final class _MultiplayerCreateMatchPanelState
    extends State<_MultiplayerCreateMatchPanel> {
  var _scenario = LocalGameCatalog.entries.first;
  var _country = LocalPlayerCountryView.poland;
  var _fogEnabled = true;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return AonwPanel(
      semanticLabel: l10n.multiplayerSetupTitle,
      maxWidth: 760,
      padding: const EdgeInsets.all(AonwSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.multiplayerSetupTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AonwSpacing.xs),
          Text(l10n.multiplayerSetupIntro),
          const SizedBox(height: AonwSpacing.lg),
          if (widget.visibility != MultiplayerLobbyVisibility.quickplay)
            TextField(
              key: const ValueKey('multiplayer-lobby-name'),
              controller: _name,
              enabled: !widget.busy,
              maxLength: 80,
              decoration: InputDecoration(labelText: l10n.lobbyCopy('name')),
            ),
          if (widget.visibility == MultiplayerLobbyVisibility.quickplay)
            Text(l10n.lobbyCopy('quickPreferred')),
          _civilizationSection(l10n),
          const SizedBox(height: AonwSpacing.md),
          _gameSetupSection(l10n),
          const SizedBox(height: AonwSpacing.md),
          _facts(l10n),
          const SizedBox(height: AonwSpacing.lg),
          FilledButton.icon(
            key: const ValueKey('multiplayer-create-match'),
            onPressed: context.withGameSound(widget.busy ? null : _createMatch),
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              widget.visibility == MultiplayerLobbyVisibility.quickplay
                  ? l10n.lobbyCopy('quickJoin')
                  : l10n.continueToLobby,
            ),
          ),
        ],
      ),
    );
  }

  Widget _civilizationSection(AonwLocalizations l10n) => NewGameSection(
    keyName: 'multiplayer-civilization-section',
    title: l10n.chooseCivilizationTitle,
    icon: Icons.flag_outlined,
    child: DropdownButtonFormField<LocalPlayerCountryView>(
      isExpanded: true,
      isDense: false,
      itemHeight: null,
      key: ValueKey(('multiplayer-country', _country)),
      initialValue: _country,
      decoration: InputDecoration(labelText: l10n.humanCountryLabel),
      items: [
        for (final country in LocalPlayerCountryView.values)
          DropdownMenuItem(
            value: country,
            child: Text(l10n.countryName(country.name)),
          ),
      ],
      onChanged: context.withGameSoundValue(
        widget.busy ? null : (value) => setState(() => _country = value!),
      ),
    ),
  );

  Widget _gameSetupSection(AonwLocalizations l10n) => NewGameSection(
    keyName: 'multiplayer-game-setup-section',
    title: l10n.gameSetupTitle,
    icon: Icons.tune,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<LocalGameCatalogEntryView>(
          isExpanded: true,
          isDense: false,
          itemHeight: null,
          key: ValueKey(('multiplayer-scenario', _scenario.id)),
          initialValue: _scenario,
          decoration: InputDecoration(labelText: l10n.scenarioLabel),
          items: [
            for (final entry in LocalGameCatalog.entries)
              DropdownMenuItem(
                value: entry,
                child: Text(l10n.localScenarioName(entry.id.name)),
              ),
          ],
          onChanged: context.withGameSoundValue(
            widget.busy ? null : (value) => setState(() => _scenario = value!),
          ),
        ),
        const SizedBox(height: AonwSpacing.md),
        Text(l10n.turnModeTitle, style: Theme.of(context).textTheme.titleSmall),
        ListTile(
          key: const ValueKey('multiplayer-turn-mode'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.sync_alt),
          title: Text(l10n.turnModeName(LocalTurnModeView.simultaneous.name)),
          subtitle: Text(l10n.multiplayerTurnModeDescription),
        ),
        SwitchListTile.adaptive(
          key: const ValueKey('multiplayer-fog-of-war'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.fogOfWarLabel),
          value: _fogEnabled,
          onChanged: context.withGameSoundValue(
            widget.busy ? null : (value) => setState(() => _fogEnabled = value),
          ),
        ),
      ],
    ),
  );

  Widget _facts(AonwLocalizations l10n) => Column(
    children: [
      NewGameFact(
        title: l10n.mapSetupTitle,
        body: l10n.mapSetupDetails(
          l10n.localScenarioName(_scenario.id.name),
          _scenario.columns,
          _scenario.rows,
          _scenario.maximumPlayers,
        ),
        icon: Icons.map_outlined,
      ),
      const SizedBox(height: AonwSpacing.md),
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

  void _createMatch() {
    final setup = MultiplayerMatchSetupView(
      mapId: _scenario.mapId,
      creatorCountry: _country.name,
      fogEnabled: _fogEnabled,
      visibility: widget.visibility,
      name: _name.text.trim(),
    );
    if (widget.visibility == MultiplayerLobbyVisibility.quickplay) {
      widget.controller.quickplay(setup);
    } else {
      widget.controller.createMatch(setup);
    }
  }
}

final class _LobbyProgress extends StatelessWidget {
  const _LobbyProgress({required this.state});

  final MultiplayerLobby state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (state.failureCode case final code?) ...[
        const SizedBox(height: AonwSpacing.sm),
        _FailureText(code: code),
      ],
      if (state.busy) ...[
        const SizedBox(height: AonwSpacing.md),
        AonwProgressIndicator(
          semanticLabel: context.aonwL10n.loadingMultiplayer,
        ),
      ],
    ],
  );
}
