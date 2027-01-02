// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AonwLocalizationsEn extends AonwLocalizations {
  AonwLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get foundingChooseTiles => 'Choose the highlighted tiles on the map.';

  @override
  String get foundingReady => 'You can now found the city.';

  @override
  String get foundingTileList => 'Tile list';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Here',
      'north': 'North',
      'northEast': 'Northeast',
      'east': 'East',
      'southEast': 'Southeast',
      'south': 'South',
      'southWest': 'Southwest',
      'west': 'West',
      'northWest': 'Northwest',
      'other': 'Here',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Attack';

  @override
  String get combatCancelAttack => 'Cancel attack';

  @override
  String get combatAttackInstructionEmpty =>
      'Choose a highlighted enemy or its hex to see the combat forecast.';

  @override
  String get combatAttackInstructionSelected =>
      'Review the combat forecast and confirm the attack.';

  @override
  String get combatPreviewBody =>
      'Damage and retaliation are ranges. Confirm to issue the attack.';

  @override
  String get combatForecastTitle => 'Combat forecast';

  @override
  String get combatAttackerLabel => 'Attacker';

  @override
  String get combatDefenderLabel => 'Defender';

  @override
  String researchUnlockSource(String technology) {
    return 'Unlocked by: $technology';
  }

  @override
  String get moveTargeting => 'Move';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Main menu';

  @override
  String get mainMenuWelcome =>
      'Welcome to the Age of New Worlds. Build cities, lead commanders, discover new lands, and write the history of your civilization.';

  @override
  String get mainMenuSynopsisTitle => 'Build · Research · Command';

  @override
  String get mainMenuWhatsNew => 'What\'s new';

  @override
  String get singlePlayer => 'Single player';

  @override
  String get singlePlayerSublabel => 'Play against the computer';

  @override
  String get multiplayerSublabel => 'Play online';

  @override
  String get hotseat => 'Hotseat';

  @override
  String get hotseatSublabel => 'Players sharing one device';

  @override
  String get hotseatUnavailable => 'Hotseat setup is not available yet.';

  @override
  String get hotseatHandoffTitle => 'Pass the device';

  @override
  String hotseatHandoffBody(String name) {
    return 'Give the device to $name. Their map remains hidden until they confirm.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Continue as $name';
  }

  @override
  String get hotseatHandoffSwitching => 'Preparing the next player';

  @override
  String get hotseatHandoffFailure =>
      'The next local player could not be opened safely.';

  @override
  String get loadGame => 'Load game';

  @override
  String get loadGameSublabel => 'Saved games and replays';

  @override
  String get exitGame => 'Exit';

  @override
  String get instructions => 'Manual';

  @override
  String get creditsTitle => 'Credits';

  @override
  String creditsCreatedBy(String name) {
    return 'Created by $name';
  }

  @override
  String get devlogLinkLabel => 'Development journal: ernest.dev';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackDescription =>
      'Share ideas, report problems and follow development with the Age of New Worlds community.';

  @override
  String get openFeedback => 'Open r/aonw';

  @override
  String get externalLinkUnavailable =>
      'External links are unavailable on this platform.';

  @override
  String get serverUpdateSoon =>
      'A newer version is ready and will appear on this platform soon. Check your store or launcher again shortly.';

  @override
  String get continueGame => 'Continue';

  @override
  String get resumingGame => 'Resuming game';

  @override
  String get newGame => 'New game';

  @override
  String get multiplayerTitle => 'Multiplayer';

  @override
  String get multiplayerUnavailable =>
      'Multiplayer is unavailable in this build.';

  @override
  String get loadingMultiplayer => 'Connecting to multiplayer';

  @override
  String get multiplayerAuthenticationTitle => 'AoNW account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidPassword => 'Use at least 12 characters.';

  @override
  String get invalidDisplayName => 'Enter a display name.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get createAccount => 'Create account';

  @override
  String get createNewAccount => 'Create a new account';

  @override
  String get useExistingAccount => 'Use an existing account';

  @override
  String get multiplayerLobbyTitle => 'Match lobby';

  @override
  String signedInAccount(String userId) {
    return 'Account: $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Create online game';

  @override
  String get multiplayerSetupIntro =>
      'Choose your civilization and map before opening the authoritative waiting room.';

  @override
  String get multiplayerTurnModeDescription =>
      'All players act during one shared turn. The engine resolves it after every required submission or the authoritative timeout.';

  @override
  String get continueToLobby => 'Continue to lobby';

  @override
  String get createMultiplayerMatch => 'Create match';

  @override
  String get joinMultiplayerMatch => 'Join match';

  @override
  String get matchIdLabel => 'Match ID';

  @override
  String get playerSeatLabel => 'Player seat';

  @override
  String get playerSeatOne => 'Player one';

  @override
  String get playerSeatTwo => 'Player two';

  @override
  String playerSeatNumber(int number) {
    return 'Player $number';
  }

  @override
  String get refreshMatches => 'Refresh matches';

  @override
  String get yourMatches => 'Your matches';

  @override
  String get noMultiplayerMatches => 'No joined matches yet.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Revision $revision · event offset $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'waiting room',
      'running': 'in progress',
      'finished': 'finished',
      'abandoned': 'abandoned',
      'other': 'unknown',
    });
    return 'Status: $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Match waiting room';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Ready',
      'connected': 'Connected',
      'connecting': 'Connecting',
      'reconnecting': 'Reconnecting',
      'offline': 'Offline',
      'open': 'Open seat',
      'other': 'Offline',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Ready';

  @override
  String get multiplayerNotReady => 'Not ready';

  @override
  String get multiplayerSeatOpen => 'Open player seat';

  @override
  String get multiplayerHumanSeat => 'Human';

  @override
  String get multiplayerAiSeat => 'Computer';

  @override
  String get multiplayerHost => 'Host';

  @override
  String get multiplayerCurrentPlayer => 'You';

  @override
  String get markReady => 'Mark ready';

  @override
  String get markNotReady => 'Withdraw readiness';

  @override
  String get waitingForPlayers =>
      'Every human player must be connected and ready before the match starts.';

  @override
  String get refreshMatch => 'Refresh match';

  @override
  String get leaveMultiplayerMatch => 'Leave match';

  @override
  String get multiplayerResignTitle => 'Resign from this match?';

  @override
  String get multiplayerResignBody =>
      'Your participation will end immediately and this action cannot be undone.';

  @override
  String get multiplayerResignConfirm => 'Resign';

  @override
  String get multiplayerMatchTitle => 'Online match';

  @override
  String get multiplayerParticipants => 'Participants';

  @override
  String get multiplayerRemoveParticipant => 'Remove';

  @override
  String get multiplayerRemoveParticipantTitle => 'Remove participant?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return 'Remove $name from this match? They will no longer be able to reconnect.';
  }

  @override
  String get cancelDialog => 'Cancel';

  @override
  String matchIdentifier(String matchId) {
    return 'Match: $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Player: $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Turn $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Submitted $submitted of $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Visible units: $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'connecting',
      'ready': 'online',
      'reconnecting': 'reconnecting',
      'resyncing': 'synchronizing',
      'failed': 'offline',
      'closed': 'closed',
      'other': 'unavailable',
    });
    return 'Connection: $_temp0';
  }

  @override
  String get submitTurn => 'Submit turn';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get backToLobby => 'Back to lobby';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required': 'Update the client before connecting.',
      'authentication_required': 'Sign in again to continue.',
      'invalid_authentication_response':
          'The authentication response was invalid.',
      'authentication_identity_changed':
          'The account identity changed during refresh.',
      'connection_interrupted':
          'The connection was interrupted. Reconnect to synchronize the match.',
      'invalid_server_response': 'The server response failed validation.',
      'invalid_command_sequence': 'The command sequence was not contiguous.',
      'invalid_resync_sequence': 'The synchronized state moved backwards.',
      'invalid_match_lifecycle':
          'The match lifecycle response was inconsistent.',
      'match_not_found': 'The match was not found.',
      'match_not_started': 'The match has not been started by its host.',
      'match_already_started': 'The match has already started.',
      'host_required': 'Only the host can perform this action.',
      'lobby_not_ready':
          'Every human player must be connected and ready before the match starts.',
      'participant_not_claimable':
          'Computer-controlled seats cannot be claimed.',
      'participant_not_active': 'That participant is no longer active.',
      'invalid_kick_target': 'The host cannot remove itself.',
      'player_seat_taken': 'That player seat is already occupied.',
      'other': 'The multiplayer request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'How to play';

  @override
  String get helpIntroduction =>
      'Build a civilization turn by turn. The engine resolves every rule; this guide explains the decisions available in the client.';

  @override
  String get helpObjectiveTitle => 'Pursue the objective';

  @override
  String get helpObjectiveBody =>
      'Expand, develop cities and complete the scenario objectives before your opponent. Open Strategic objectives on the map to review the authored goals.';

  @override
  String get helpMapTitle => 'Explore and command';

  @override
  String get helpMapBody =>
      'Select a visible hex to inspect it. Select your unit, choose a highlighted destination and confirm the route. Keyboard, gamepad and touch controls use the same commands.';

  @override
  String get helpDevelopmentTitle => 'Develop your civilization';

  @override
  String get helpDevelopmentBody =>
      'Use city, research, production, worker, logistics, artifact and diplomacy panels when their actions become available.';

  @override
  String get helpTurnTitle => 'End the turn deliberately';

  @override
  String get helpTurnBody =>
      'Finish your actions, then end the turn. The computer completes its authoritative turn before control returns to you.';

  @override
  String get helpSaveReplayTitle => 'Save and review';

  @override
  String get helpSaveReplayBody =>
      'Save from the map. Continue opens the latest valid save, and Replay reviews the authoritative command history without changing the game.';

  @override
  String get startOnboarding => 'Start guided introduction';

  @override
  String get onboardingTitle => 'Guided introduction';

  @override
  String onboardingProgress(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get onboardingExploreTitle => 'Read the map';

  @override
  String get onboardingExploreBody =>
      'The map shows only information visible to your player. Select hexes to inspect terrain, cities and units, then pan or zoom to plan your next action.';

  @override
  String get onboardingCommandTitle => 'Give precise commands';

  @override
  String get onboardingCommandBody =>
      'Available destinations and actions come from the game engine. Choose one, review the preview and confirm; rejected or stale commands never change the match.';

  @override
  String get onboardingDevelopTitle => 'Build a long-term advantage';

  @override
  String get onboardingDevelopBody =>
      'Cities, production, research, workers, logistics, artifacts and diplomacy shape your strategy. Their panels expose only actions currently allowed by the engine.';

  @override
  String get onboardingContinueTitle => 'Continue with confidence';

  @override
  String get onboardingContinueBody =>
      'Save the authoritative match before leaving. Continue validates it in a fresh engine session, while Replay provides a read-only review of the same history.';

  @override
  String get previousOnboardingStep => 'Previous';

  @override
  String get nextOnboardingStep => 'Next';

  @override
  String get skipOnboarding => 'Skip';

  @override
  String get finishOnboarding => 'Create a game';

  @override
  String get newGameTitle => 'Create local game';

  @override
  String get singlePlayerSetupTitle => 'Play with the computer';

  @override
  String get singlePlayerSetupIntro =>
      'Choose your civilization and set up your game.';

  @override
  String get hotseatSetupTitle => 'Play in hotseat mode';

  @override
  String get hotseatSetupIntro =>
      'Share one device. Every human view stays hidden until the next player confirms the handoff.';

  @override
  String get chooseCivilizationTitle => 'Choose civilization';

  @override
  String get gameSetupTitle => 'Game setup';

  @override
  String get gamePaceTitle => 'Game pace';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 min',
      'normal90': '≈ 90 min',
      'long120': '≈ 120 min',
      'unlimited': 'Unlimited',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Turn mode';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Traditional',
      'simultaneous': 'Simultaneous',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Civilizations complete and resolve their turns one after another.';

  @override
  String get turnModeSimultaneousDescription =>
      'You and the computer act within one shared turn before the engine resolves its common phases.';

  @override
  String get opponentsTitle => 'Opponents';

  @override
  String get opponentControlLabel => 'Opponent control';

  @override
  String opponentNumberLabel(int number) {
    return 'Opponent $number';
  }

  @override
  String get humanOpponent => 'Human player';

  @override
  String get aiOpponent => 'Computer';

  @override
  String get mapSetupTitle => 'Map';

  @override
  String get mapSetupBody =>
      'A compact authored 7 × 7 map for a focused two-civilization match.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players civilizations';
  }

  @override
  String get victoryPathsTitle => 'Victory paths';

  @override
  String get victoryPathsBody =>
      'Conquest, domination, culture and score are resolved by the game engine.';

  @override
  String get settlementToEmpireTitle => 'From settlement to empire';

  @override
  String get settlementToEmpireBody =>
      'Explore, found cities, research, produce armies and build lasting advantages.';

  @override
  String get continueToSummary => 'Continue to summary';

  @override
  String get gameSummaryTitle => 'Expedition ready';

  @override
  String get gameSummaryIntro =>
      'Review every local participant before creating the match.';

  @override
  String get summaryModeLabel => 'Mode';

  @override
  String get summaryTurnModeLabel => 'Turns';

  @override
  String get summaryCivilizationLabel => 'Your civilization';

  @override
  String get summaryOpponentLabel => 'Opponent';

  @override
  String get summaryMapLabel => 'Map';

  @override
  String get summaryFogLabel => 'Fog of war';

  @override
  String get summaryAiLabel => 'Computer profile';

  @override
  String get changeSetup => 'Change setup';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Single player',
      'hotseat': 'Hotseat',
      'other': 'Local game',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Human',
      'ai': 'Computer',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Enabled',
      'disabled': 'Disabled',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Player 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Player $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Computer $number';
  }

  @override
  String get scenarioLabel => 'Map';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Starter',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Local map',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Your country';

  @override
  String get aiCountryLabel => 'AI country';

  @override
  String get aiDifficultyLabel => 'AI difficulty';

  @override
  String get aiPersonaLabel => 'AI personality';

  @override
  String get fogOfWarLabel => 'Fog of war';

  @override
  String get startGame => 'Start game';

  @override
  String get startingGame => 'Starting game';

  @override
  String get localGameStartFailed => 'The local game could not be started.';

  @override
  String get saveGame => 'Save game';

  @override
  String get savingGame => 'Saving game';

  @override
  String get gameSaved => 'Game saved';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Saving is unavailable for this session.',
      'exportFailed': 'The game could not be exported.',
      'writeFailed': 'The save file could not be stored.',
      'other': 'The game could not be saved.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Saved games are unavailable on this platform.',
      'missing': 'No saved game was found.',
      'unreadable': 'The saved game could not be read.',
      'incompatible':
          'The saved game is invalid or incompatible with the current game.',
      'other': 'The saved game could not be resumed.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Load game';

  @override
  String get loadGameEmpty => 'No saved games were found.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Single player · $scenario';
  }

  @override
  String get importSave => 'Import save';

  @override
  String get exportSave => 'Export';

  @override
  String get saveTransferUnavailable =>
      'Save import and export are unavailable on this platform.';

  @override
  String saveImportCompleted(String map) {
    return 'Imported $map as a separate saved game.';
  }

  @override
  String saveExportCompleted(String map) {
    return 'Exported $map.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Save transfer is unavailable on this platform.',
      'unreadable': 'The selected save file could not be read.',
      'tooLarge': 'The selected save file exceeds the 16 MiB limit.',
      'incompatible':
          'The selected save is invalid or does not match an installed map, ruleset, or engine version.',
      'missing': 'The selected saved game no longer exists.',
      'writeFailed': 'The imported save could not be stored.',
      'exportFailed': 'The save file could not be exported.',
      'other': 'The save transfer could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Replay';

  @override
  String get loadingReplay => 'Loading replay';

  @override
  String get replayUnavailable => 'Replay playback is unavailable.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Replay playback is unavailable on this platform.',
      'missing': 'No replay was found. Save a local game first.',
      'unreadable': 'The replay file could not be read.',
      'incompatible':
          'The replay is invalid or incompatible with the current game.',
      'seekFailed': 'The requested replay frame could not be loaded.',
      'other': 'The replay could not be opened.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Replay map';

  @override
  String get replayControls => 'Replay controls';

  @override
  String get playReplay => 'Play replay';

  @override
  String get pauseReplay => 'Pause replay';

  @override
  String get saveAndExit => 'Save and exit';

  @override
  String get exitWithoutSaving => 'Exit without saving';

  @override
  String get unsavedGameWarning =>
      'Changes since the last save will be lost if you exit without saving.';

  @override
  String get gameMenuTitle => 'Game menu';

  @override
  String get mapLayersTitle => 'Map layers';

  @override
  String get backToMenu => 'Back to main menu';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position of $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return '$value× speed';
  }

  @override
  String get aiTurnRunning => 'The computer is taking its turn.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed': 'The computer turn could not be completed.',
      'responseIncompatible':
          'The computer turn response is incompatible with this client.',
      'incomplete':
          'The computer did not complete its turn within the safe command budget.',
      'other': 'The computer turn could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Player';

  @override
  String get defaultAiName => 'Computer';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Poland',
      'ukraine': 'Ukraine',
      'germany': 'Germany',
      'france': 'France',
      'unitedKingdom': 'United Kingdom',
      'italy': 'Italy',
      'spain': 'Spain',
      'netherlands': 'Netherlands',
      'sweden': 'Sweden',
      'russia': 'Russia',
      'unitedStates': 'United States',
      'canada': 'Canada',
      'china': 'China',
      'korea': 'Korea',
      'japan': 'Japan',
      'portugal': 'Portugal',
      'india': 'India',
      'brazil': 'Brazil',
      'indonesia': 'Indonesia',
      'mexico': 'Mexico',
      'turkey': 'Turkey',
      'saudiArabia': 'Saudi Arabia',
      'egypt': 'Egypt',
      'greece': 'Greece',
      'other': 'Unknown country',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Easy',
      'normal': 'Normal',
      'hard': 'Hard',
      'veryHard': 'Very hard',
      'other': 'Unknown difficulty',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Balanced',
      'aggressive': 'Aggressive',
      'expansive': 'Expansive',
      'economic': 'Economic',
      'scientific': 'Scientific',
      'other': 'Unknown personality',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Unknown route';

  @override
  String get pageUnavailable => 'Page unavailable';

  @override
  String unknownRouteMessage(String location) {
    return 'Unknown route: $location';
  }

  @override
  String get missingRouteLocation => '(missing)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Map $mapId, $cols by $rows hexes';
  }

  @override
  String get mapInputHint =>
      'Use WASD or arrow keys to pan the camera, Enter to select, M for movement, I to inspect, R to switch map views, brackets for pending actions, and Space for the next action or to end the turn. Use Tab to focus controls. Long press a hex to choose an object. To execute a movement preview, use Confirm; Tab and Enter activate the button.';

  @override
  String locationOption(int index) {
    return 'Destination $index';
  }

  @override
  String get tileDetails => 'Tile details';

  @override
  String get unexploredTile => 'Unexplored tile';

  @override
  String get turnNextUnit => 'Next unit';

  @override
  String get turnChooseProduction => 'Choose production';

  @override
  String get turnSelectUnit => 'Select unit';

  @override
  String get artifactOnMap => 'On the map';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns turns remaining',
      one: '1 turn remaining',
    );
    return 'Excavation · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Required hold turns: $holdTurns · Victory points: $victoryPoints · Gold per turn: $goldPerTurn';
  }

  @override
  String get noHexSelected => 'No hex selected';

  @override
  String get mapViewModeTooltip => 'Change map view mode';

  @override
  String get mapViewGraphicUnavailable =>
      'Graphic view is unavailable for this map.';

  @override
  String get mapViewModeGraphic => 'Graphic';

  @override
  String get mapViewModeTiles => 'Tiles';

  @override
  String get selectionTerrain => 'Terrain';

  @override
  String unitLabel(String unitId) {
    return 'Unit $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Withdrawal tiles · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Withdrawal tile · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Preview the lowest-cost withdrawal route';

  @override
  String get withdrawalPreviewNext => 'Preview the next withdrawal route';

  @override
  String get withdrawalPreviewFocus => 'Center the map on the withdrawal tile';

  @override
  String get withdrawalNoTile => 'No withdrawal tile this turn';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'No free, visible tile in reach',
      'promise': 'Tiles too close to cities covered by promises',
      'threat': 'All tiles are in range of visible enemies',
      'mixed': 'Tiles are too close to cities or in enemy range',
      'other': 'No safe tile in reach',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Find a longer route';

  @override
  String get withdrawalFindingRoute => 'Checking routes…';

  @override
  String get withdrawalNoRoute => 'No route found to nearby visible tiles';

  @override
  String get withdrawalRouteFailed => 'Could not check routes. Try again.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Suggested route · low risk',
      'tight': 'Suggested route · tight deadline',
      'high': 'Suggested route · high risk',
      'other': 'Suggested route',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · leave the area on turn $exitTurn · due on turn $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Stop in enemy range on turn $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Compares up to eight nearby destinations. The risk of breaking a promise depends on planned stops and visible cities. Conditions can change before arrival.';

  @override
  String get withdrawalTileHelp =>
      'Look for tiles within reach this turn, outside visible enemy range and more than 2 tiles from visible cities covered by your promises.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Destination near $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Stop near $city on turn $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'From turn $turn onward, stay more than 2 tiles away.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Route cost $totalCost · $remaining left';
  }

  @override
  String get confirmMove => 'Confirm move';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Choose a destination. Markers show this turn’s range.';

  @override
  String get movingUnit => 'Moving unit';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Unit actions',
      'fortify': 'Fortify',
      'skip': 'Skip',
      'cancel': 'Cancel action',
      'executing': 'Executing unit action',
      'logisticsTitle': 'Logistics',
      'logisticsLoading': 'Loading logistics options',
      'logisticsEmpty': 'No logistics actions are currently available.',
      'autoExplore': 'Auto explore',
      'merchantRoute': 'Assign trade route',
      'merchantTravel': 'Move to city',
      'detachTroop': 'Detach troop',
      'heal': 'Heal',
      'stopHealing': 'Stop healing',
      'stopFortifying': 'Stop fortifying',
      'cancelAutoExplore': 'Cancel exploration',
      'cancelAutoWork': 'Cancel auto work',
      'cancelExcavation': 'Cancel artifact excavation',
      'cancelAttack': 'Cancel attack',
      'cancelWorkerBuild': 'Cancel improvement build',
      'endWorkerAssignment': 'End work',
      'cancelTradeRouteSelection': 'Cancel trade route selection',
      'cancelMerchantMoveToCity': 'Cancel city travel',
      'cancelCommanderMerge': 'Cancel troop merge',
      'cancelMove': 'Cancel move',
      'other': 'Unit action',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'The unit action request could not be completed.',
      'responseIncompatible':
          'The unit action response is incompatible with this client.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'stale': 'The game state changed. Review the unit and try again.',
      'matchFinished': 'The match has already finished.',
      'unitUnavailable': 'That unit is no longer available to command.',
      'unitBusy': 'That unit is busy and cannot perform this action now.',
      'internal': 'The unit action could not be applied. Try again.',
      'logisticsRequestFailed': 'The logistics request could not be completed.',
      'logisticsResponseIncompatible':
          'The logistics response is incompatible with this client.',
      'logisticsOptionUnavailable':
          'That logistics option is no longer available.',
      'combatFailureRequestFailed':
          'The combat request could not be completed.',
      'combatFailureResponseIncompatible':
          'The combat response is incompatible with this client.',
      'combatFailureSessionUnavailable':
          'The local game session is unavailable.',
      'combatFailureTargetUnavailable':
          'No attack preview is available for that target.',
      'combatFailureStaleRevision':
          'The game state changed. Review it and try again.',
      'combatFailureMatchFinished': 'The match has already finished.',
      'combatFailureAttackerNotFound':
          'The attacking unit is no longer available.',
      'combatFailureAttackerNotControlled':
          'The attacking unit is not controlled by this player.',
      'combatFailureAttackerUnavailable': 'The attacking unit is unavailable.',
      'combatFailureAttackerExhausted': 'The attacking unit is exhausted.',
      'combatFailureAttackerOutOfBounds':
          'The attacking unit is outside the map.',
      'combatFailureAttackerCannotAttack': 'That unit cannot attack.',
      'combatFailureAttackTargetNotVisible': 'The target is not visible.',
      'combatFailureAttackTargetOutOfBounds': 'The target is outside the map.',
      'combatFailureAttackTargetNotFound': 'No target is present there.',
      'combatFailureAttackTargetNotEnemy': 'That target is not an enemy.',
      'combatFailureAttackTargetProtectedByTreaty':
          'A treaty protects that target.',
      'combatFailureAttackTargetOutOfRange': 'The target is out of range.',
      'combatFailureAttackCityHasNoHealth': 'That city cannot be attacked.',
      'combatFailureTurnPlayerNotActive': 'This player cannot act now.',
      'combatFailureStateRevisionOverflow':
          'The game state cannot advance further.',
      'combatFailureUnitDefinitionMissing':
          'That unit has no combat definition.',
      'other': 'The unit action could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'New events · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Turn $turn recap';
  }

  @override
  String completedTurnCount(int count) {
    return 'Recorded events · $count';
  }

  @override
  String get completedTurnEmpty => 'No events recorded for this turn.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Withdrawal due on turn $turn';
  }

  @override
  String get turnActionForeignContact => 'Foreign unit in sight';

  @override
  String get turnActionAwaitingOrders => 'Awaiting orders';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'TURN $turn',
      'progress': 'Ready: $submitted of $required',
      'other': 'TURN $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'Your turn',
      'statusFinished': 'Turn finished',
      'statusSubmitted': 'Turn submitted',
      'statusWaiting': 'Waiting',
      'statusPendingAction': 'Action required',
      'actionEnd': 'End turn',
      'actionSubmit': 'Submit turn',
      'actionSubmitting': 'Submitting turn',
      'actionEnding': 'Ending turn',
      'outcomeConquest': 'Conquest victory',
      'outcomeDomination': 'Domination victory',
      'outcomeCultural': 'Cultural victory',
      'outcomeScore': 'Score victory',
      'outcomeResignation': 'Match ended by resignation',
      'outcomeDraw': 'Draw',
      'outcomeOngoing': 'Match in progress',
      'activityTitle': 'Activity',
      'activityArtifact': 'Artifact activity',
      'activityCity': 'City activity',
      'activityResearch': 'Research progress',
      'activityObjective': 'Strategic objective update',
      'activityOutcome': 'Match outcome updated',
      'activityCombat': 'Combat activity',
      'activityDiplomacy': 'Diplomatic activity',
      'activityUnit': 'Unit activity',
      'activityTurn': 'Turn updated',
      'activityWorker': 'Worker job completed',
      'combatTitle': 'Combat',
      'combatLoading': 'Loading combat preview',
      'combatTarget': 'Target',
      'combatDistance': 'Distance',
      'combatOutgoing': 'Outgoing damage',
      'combatRetaliation': 'Retaliation damage',
      'combatNone': 'None',
      'combatCapture': 'Capture city',
      'combatDestroy': 'Destroy city',
      'combatConfirm': 'Confirm attack',
      'combatExecuting': 'Resolving combat',
      'combatResolved': 'Combat resolved',
      'combatAttackerHp': 'Attacker health',
      'combatDefenderHp': 'Defender health',
      'combatEventUnitAttacked': 'Unit attacked',
      'combatEventCityAttacked': 'City attacked',
      'combatEventCombatResolved': 'Combat resolved',
      'combatEventUnitGainedExperience': 'Unit gained experience',
      'combatEventUnitKilled': 'Unit defeated',
      'combatEventUnitRetreated': 'Unit retreated',
      'combatEventCityCaptured': 'City captured',
      'combatEventCityDestroyed': 'City destroyed',
      'combatEventDiplomaticScoreChanged': 'Diplomatic relation changed',
      'other': 'Game activity',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'The turn request could not be completed.',
      'responseIncompatible':
          'The turn response is incompatible with this client.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'stale_revision': 'The game state changed. Review it and try again.',
      'match_finished': 'The match has already finished.',
      'turn_player_not_controlled': 'This player cannot end the current turn.',
      'turn_player_not_active': 'This player is not active.',
      'turn_scope_invalid': 'The current turn scope is invalid.',
      'turn_processor_unsupported': 'A required turn processor is unavailable.',
      'turn_number_overflow': 'The next turn cannot be represented.',
      'state_revision_overflow': 'The game revision cannot be advanced.',
      'other': 'The turn could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Loading map';

  @override
  String get mapLoadingFailed => 'Map loading failed';

  @override
  String get mapUnavailable => 'Map unavailable';

  @override
  String get mapAdapterUnavailable =>
      'The native game adapter is unavailable on this platform.';

  @override
  String get mapClientIncompatible =>
      'The native game adapter is incompatible with this client.';

  @override
  String get mapLoadSuperseded => 'A newer map request replaced this one.';

  @override
  String get mapLoadFailure => 'The map could not be loaded.';

  @override
  String get movementRequestFailed =>
      'The movement request could not be completed.';

  @override
  String get movementResponseIncompatible =>
      'The movement response is incompatible with this client.';

  @override
  String get movementSessionUnavailable =>
      'The local game session is unavailable.';

  @override
  String get moveRejectedStale =>
      'The game state changed. Review the latest position and try again.';

  @override
  String get moveRejectedUnitUnavailable =>
      'That unit is no longer available to move.';

  @override
  String get moveRejectedUnitBusy => 'That unit is busy and cannot move now.';

  @override
  String get moveRejectedTargetUnavailable =>
      'That destination is not available.';

  @override
  String get moveRejectedMovementInsufficient =>
      'The unit does not have enough movement remaining.';

  @override
  String get moveRejectedPathUnavailable =>
      'No valid route to that destination is available.';

  @override
  String get moveRejectedInternal =>
      'The move could not be applied. Try again.';

  @override
  String get retry => 'Retry';

  @override
  String get openSettings => 'Open settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get audioSettings => 'Audio';

  @override
  String get cameraSettings => 'Camera';

  @override
  String get cameraSensitivity => 'Zoom sensitivity';

  @override
  String get animationSettings => 'Animations';

  @override
  String get showUnitMovementAnimations => 'Show unit movement animations';

  @override
  String get showUnitIdleAnimations => 'Show unit idle animations';

  @override
  String get showRouteAnimations => 'Show planned route animations';

  @override
  String get showCombatAnimations => 'Show combat animations';

  @override
  String get cinematicCamera => 'Cinematic camera';

  @override
  String get smoothCameraMovement => 'Smooth camera movement';

  @override
  String get mapSettings => 'Map';

  @override
  String get mapGrid => 'Hex borders';

  @override
  String get mapGridDescription => 'Show black borders around map hexes.';

  @override
  String get mapResourceIcons => 'Resource icons';

  @override
  String get mapResourceIconsDescription =>
      'Show resources available on map hexes.';

  @override
  String get mapTerrainIcons => 'Terrain icons';

  @override
  String get mapTerrainIconsDescription =>
      'Show the terrain tags assigned to each hex.';

  @override
  String get mapHeightBadges => 'Height labels';

  @override
  String get mapHeightBadgesDescription =>
      'Show the authored height of raised hexes.';

  @override
  String get mapElevationWalls => 'Elevation walls';

  @override
  String get mapElevationWallsDescription =>
      'Show neighbor-aware depth on raised hexes.';

  @override
  String get accessibilitySettings => 'Accessibility';

  @override
  String get reducedMotion => 'Reduce motion';

  @override
  String get reducedMotionDescription =>
      'Avoid nonessential animations and transitions.';

  @override
  String get highContrast => 'High contrast';

  @override
  String get highContrastDescription =>
      'Increase contrast in the application interface.';

  @override
  String get resetSettings => 'Restore defaults';

  @override
  String get objectivesTitle => 'Strategic objectives';

  @override
  String get openObjectives => 'Open objectives';

  @override
  String get closeObjectives => 'Close objectives';

  @override
  String get objectivesEmpty => 'This map has no objectives.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Controlled by $player\nHold progress: $turns / $required';
  }

  @override
  String get objectiveControlUnknown => 'No known controller';

  @override
  String get objectivesAuthoredRules =>
      'Control these locations and hold them for the required number of turns.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruins',
      'strategicPass': 'Strategic pass',
      'holySite': 'Holy site',
      'legendaryResource': 'Legendary resource',
      'other': 'Strategic objective',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Match finished';

  @override
  String outcomeWinner(String playerId) {
    return 'Winner: $playerId';
  }

  @override
  String get outcomeNoWinner => 'No winner';

  @override
  String get outcomeFinalScore => 'Final score';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId: $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'City economy',
      'sources': 'Yield sources',
      'gross': 'Before adjustments',
      'net': 'Final yield',
      'growth': 'Population growth',
      'storedFood': 'Stored food',
      'growthCost': 'Food needed for growth',
      'populationUpkeep': 'Population upkeep',
      'netFood': 'Food surplus',
      'foodAfterBuildings': 'Food after buildings',
      'stabilityFoodBonus': 'Stability food bonus',
      'foodDeposit': 'Food deposited per turn',
      'growthHalted': 'Growth halted',
      'noGrowthEstimate': 'No growth at the current rate',
      'estimateHint':
          'The estimate assumes the current food deposit remains unchanged.',
      'science': 'Science per turn',
      'base': 'Base science',
      'buildings': 'Buildings',
      'specialization': 'Specialization',
      'technology': 'Technology',
      'capAdjustment': 'Science cap adjustment',
      'artifacts': 'Artifacts',
      'wonders': 'Wonders',
      'project': 'Active project',
      'total': 'Total',
      'cohesion': 'Cohesion',
      'coreCity': 'Core city',
      'distance': 'Distance from core',
      'connected': 'Connected to the core city',
      'disconnected': 'Disconnected from the core city',
      'cohesionCost': 'Cohesion cost',
      'projectProduction': 'Production converted',
      'projectOutput': 'Project output',
      'before': 'Base',
      'adjustment': 'Modifiers',
      'after': 'Net',
      'growthStabilityShort': 'Low stability',
      'growthFoodShort': 'No growth',
      'growthStabilityHint':
          'Low stability stops food deposits. Improve empire stability to restart them.',
      'growthFoodHint':
          'No food goes into storage. Assign residents to tiles that yield more food.',
      'growthEstimateUnavailable': 'Growth estimate unavailable',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'City center',
      'population': 'Worked by population',
      'worker': 'Worked by units',
      'passiveImprovement': 'Passive improvements',
      'artifact': 'Artifacts',
      'buildings': 'Buildings',
      'wonders': 'Wonders',
      'technology': 'Technology',
      'specialization': 'Specialization',
      'technologyGoldBonus': 'Technology gold bonus',
      'wonderGoldBonus': 'Wonder gold bonus',
      'stability': 'Stability adjustment',
      'wonderProductionBonus': 'Wonder production bonus',
      'populationUpkeep': 'Population upkeep',
      'wealthProject': 'Wealth project',
      'roadConnection': 'Road connection',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Growth in $turns turns at this rate',
      one: 'Growth in 1 turn at this rate',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'City',
      'foundingTitle': 'Found a city',
      'loading': 'Loading city details',
      'owner': 'Owner',
      'unknownOwner': 'Unknown owner',
      'completedStructures': 'Buildings and wonders',
      'noCompletedStructures': 'No completed buildings or wonders.',
      'health': 'Health',
      'population': 'Population',
      'territory': 'Territory',
      'foundingSelection': 'Initial territory',
      'foundingConfirm': 'Found city',
      'foundingCancel': 'Cancel',
      'foundingLocked': 'You cannot issue orders now.',
      'foundingIncomplete': 'Choose valid city tiles first.',
      'executing': 'Applying city action',
      'cityYield': 'Yield',
      'food': 'Food',
      'production': 'Production',
      'gold': 'Gold',
      'defense': 'Defense',
      'workedHexes': 'Worked hexes',
      'workedHexSelect': 'Manage worked hexes',
      'workedHexHint': 'Select a highlighted controlled hex on the map.',
      'expansion': 'Preferred expansion',
      'expansionSelect': 'Choose expansion',
      'expansionHint': 'Select a highlighted expansion hex on the map.',
      'managementCancel': 'Finish map selection',
      'pinned': 'Pinned',
      'automatic': 'Automatic',
      'pinTiles': 'Select a tile to pin it. Select it again to release it.',
      'pinLimit': 'Unpin a tile before assigning another.',
      'noTiles': 'No tiles can be assigned yet.',
      'finish': 'Done',
      'perTurn': 'Per turn',
      'tilePinned': 'Tile pinned',
      'tileUnpinned': 'Tile unpinned',
      'outputUnchanged': 'City output unchanged',
      'currentTileOutput': 'Numbers on tiles show their current contribution.',
      'other': 'City',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The city request could not be completed.',
      'responseIncompatible':
          'The city response is incompatible with this client.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision': 'The game state changed. Review the city and try again.',
      'matchFinished': 'The match has already finished.',
      'cityFounderNotFound': 'The founding unit is no longer available.',
      'cityFounderNotControlled':
          'The founding unit is not controlled by this player.',
      'cityFounderBusy': 'The founding unit is busy.',
      'cityFounderInvalid': 'That unit cannot found a city.',
      'cityFounderNoSettlers': 'The founding unit has no settlers.',
      'citySiteInvalid': 'A city cannot be founded at that site.',
      'cityCenterOccupied': 'The city center is occupied.',
      'cityCenterClaimed': 'The city center is already claimed.',
      'cityCenterTooClose': 'The city center is too close to another city.',
      'cityControlledHexesInvalid':
          'The selected initial territory is invalid.',
      'cityNotFound': 'That city is no longer available.',
      'cityNotControlled': 'That city is not controlled by this player.',
      'workedHexUnavailable': 'That worked hex is unavailable.',
      'workedHexLimitReached': 'The city has reached its worked-hex limit.',
      'cityExpansionHexUnavailable': 'That expansion hex is unavailable.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The city request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Worker',
      'loading': 'Loading worker options',
      'empty': 'No worker action is currently available.',
      'executing': 'Applying worker action',
      'buildCharges': 'Build charges',
      'progress': 'Progress',
      'assigned': 'Assigned hex',
      'openActions': 'Improve hex',
      'closeActions': 'Cancel selection',
      'selectImprovement': 'Select',
      'confirmImprovement': 'Confirm improvement',
      'cancelJob': 'Cancel construction',
      'assign': 'Assign to hex',
      'cancelAssignment': 'Cancel assignment',
      'buildRoad': 'Build road',
      'automate': 'Automate',
      'plannedWork': 'Planned work',
      'recommended': 'Recommended',
      'selected': 'Selected',
      'blocked': 'Unavailable',
      'noChange': 'No change to yields',
      'other': 'Worker',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'Unavailable here',
      'notControlled': 'Outside city territory',
      'cityCenter': 'City center',
      'alreadyImproved': 'Already improved',
      'requiresResearch': 'Research required',
      'requiresTerrain': 'Unsuitable terrain',
      'requiresRiver': 'River required',
      'requiresResource': 'Required resource missing',
      'other': 'Unavailable here',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Potential losses after withdrawal';

  @override
  String get roadRepairImpact => 'Restored by this repair';

  @override
  String get roadImpactCities => 'Cities with a connection bonus';

  @override
  String get roadImpactUnits => 'Supplied units';

  @override
  String get roadImpactEstimate =>
      'Estimate based on visible roads and enemy forces. Other routes may exist.';

  @override
  String get roadImpactUnknown => 'Visible roads alone show no clear losses.';

  @override
  String roadDamageCount(int count) {
    return 'Damaged roads · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Show damage at $col, $row';
  }

  @override
  String get roadDamageHint =>
      'An amber break marks a damaged road. Send a worker there to repair it.';

  @override
  String get roadRepairFind => 'Plan repairs';

  @override
  String get roadRepairPriorityArmy => 'Army';

  @override
  String get repairPriorityShortage => 'Shortages';

  @override
  String get repairRelievesShortage => 'Helps with a shortage';

  @override
  String get roadRepairPriorityEconomy => 'Economy';

  @override
  String get roadRepairUnavailable =>
      'No safe route to the damaged site. Check visibility and nearby enemies.';

  @override
  String get roadRepairActive => 'Repairs in progress';

  @override
  String get roadRepairStopped => 'Repair halted';

  @override
  String get roadRepairConfirm => 'Send worker';

  @override
  String get roadRepairSafety =>
      'The worker moves one hex per turn and makes the repair on the turn after arrival. The order stops if the route becomes unsafe.';

  @override
  String get roadRepairCities => 'City bonuses restored';

  @override
  String get roadRepairNow => 'This turn';

  @override
  String get roadRepairAllAssigned =>
      'Every damaged site already has a worker assigned.';

  @override
  String get pillageImprovement => 'Pillage improvement';

  @override
  String get repairImprovement => 'Repair improvement';

  @override
  String get pillageImprovementEffect =>
      'The tile loses its bonus until repaired. Any extraction here stops. City losses depend on how the tile is used.';

  @override
  String get repairImprovementEffect =>
      'Restore the tile bonus without spending a build charge. The city’s gain depends on how the tile is used.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource per turn';
  }

  @override
  String get improvementDamageStatus => 'Pillaged';

  @override
  String get pillagedImprovement =>
      'Pillaged. The tile bonus is inactive until a worker repairs this improvement.';

  @override
  String improvementDamageCount(int count) {
    return 'Damaged improvements · $count';
  }

  @override
  String get improvementDamageHint =>
      'Move a worker here to repair the damage.';

  @override
  String get pillageRoad => 'Pillage road';

  @override
  String get repairRoad => 'Repair road';

  @override
  String get pillageRoadEffect =>
      'This segment will stop carrying supplies and speeding up movement until repaired. Other routes may keep the enemy supplied. Tile improvements stay intact.';

  @override
  String get repairRoadEffect =>
      'This segment will speed up movement again. Supplies can return if there is an open route to your city.';

  @override
  String get workerRoadPlan => 'Plan road to city';

  @override
  String get workerRoadChoose => 'Choose a destination';

  @override
  String get workerRoadConfirm => 'Build route';

  @override
  String workerRoadSegments(int count) {
    return 'New segments · $count';
  }

  @override
  String get workerRoadSafety =>
      'The worker stops if the route becomes unsafe. Supply is shown before the map limit.';

  @override
  String workerRoadActive(String city) {
    return 'Road to $city';
  }

  @override
  String get workerRoadHint =>
      'Start in or next to your city, or on a road linked to it. Scout a safe route to another city.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The worker request could not be completed.',
      'responseIncompatible':
          'The worker response is incompatible with this client.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision':
          'The game state changed. Review the worker and try again.',
      'matchFinished': 'The match has already finished.',
      'workerNotFound': 'The worker is no longer available.',
      'workerNotControlled': 'The worker is not controlled by this player.',
      'workerUnavailable': 'The worker is unavailable.',
      'workerNoMovementPoints': 'The worker has no movement points.',
      'workerQueuedPathActive': 'The worker has an active movement order.',
      'workerImprovementNotSelected': 'Select an improvement first.',
      'workerActionNotControlled':
          'The pending worker action is not controlled.',
      'workerImprovementUnavailable': 'That improvement is unavailable.',
      'workerJobNotActive': 'The worker has no active construction.',
      'workerAssignmentUnavailable': 'The worker cannot be assigned here.',
      'workerAssignmentNotActive': 'The worker has no active assignment.',
      'workerRoadUnavailable': 'Road construction is unavailable here.',
      'roadConstructionExistingRoad': 'A road already exists here.',
      'roadConstructionCity': 'A road cannot be built on a city center.',
      'roadConstructionEnemyTerritory':
          'A road cannot be built in enemy territory.',
      'roadConstructionImpassableTerrain':
          'A road cannot be built on this terrain.',
      'workerAutomationNotActive': 'Worker automation is not active.',
      'workerAutomationNoTarget': 'Worker automation found no target.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The worker request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'One-time cost';

  @override
  String productionOilUpkeep(int amount) {
    return 'Upkeep · $amount oil/turn';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Production and resources',
      'loading': 'Loading production options',
      'executing': 'Updating city production',
      'current': 'Current production',
      'invested': 'Invested',
      'overflow': 'Overflow',
      'resources': 'Strategic resources',
      'buildings': 'Buildings',
      'units': 'Units',
      'projects': 'Projects',
      'wonders': 'Wonders',
      'specializations': 'Specializations',
      'rush': 'Rush production',
      'cost': 'cost',
      'requires': 'requires',
      'empty': 'No option is currently available.',
      'choose': 'Choose a production target for this city.',
      'ready': 'Ready to complete',
      'spawnBlocked': 'Waiting for a free tile',
      'noEstimate': 'No completion estimate',
      'continuous': 'Continuous project',
      'futureBuildings': 'Future buildings',
      'futureBuildingsHint': 'Unlock these buildings through research.',
      'completedBuildings': 'Completed buildings',
      'produce': 'Produce',
      'inProgress': 'In progress',
      'details': 'Details',
      'completed': 'Completed in this city',
      'search': 'Search production',
      'clearSearch': 'Clear search',
      'noSearchResults': 'No matching production',
      'other': 'Production',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The production request could not be completed.',
      'responseIncompatible': 'The production response is incompatible.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision': 'The city changed. Review production and try again.',
      'matchFinished': 'The match has already finished.',
      'cityNotFound': 'The city is no longer available.',
      'cityNotControlled': 'The city is not controlled by this player.',
      'buildingNotAvailable': 'This building is unavailable.',
      'unitProductionInvalidResourceOption': 'That resource option is invalid.',
      'unitProductionNotAvailable': 'This unit is unavailable.',
      'unitProductionRequiresResource': 'Select a resource option.',
      'unitProductionMissingStrategicResource':
          'Required resources are missing.',
      'unitProductionRequiresCoast': 'This unit requires a coastal city.',
      'unitSupplyLimitReached': 'The unit supply limit is reached.',
      'wonderNotAvailable': 'This wonder is unavailable.',
      'citySpecializationLocked': 'This specialization is locked.',
      'citySpecializationUnchanged': 'This specialization is already active.',
      'citySpecializationMissingBuilding': 'A required building is missing.',
      'productionQueueEmpty': 'The production queue is empty.',
      'projectCannotBeRushed': 'A continuous project cannot be rushed.',
      'rushProductionUnavailable': 'Rush production is unavailable.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The production request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'World artifacts',
      'executing': 'Applying artifact action',
      'startExcavation': 'Start excavation',
      'storeInCity': 'Store in city',
      'targetPlayer': 'Target player',
      'onMap': 'On map at',
      'carried': 'Carried by',
      'stored': 'Stored in',
      'excavation': 'Excavation at',
      'turnsRemaining': 'turns remaining',
      'excavateStep': 'Excavate',
      'carryStep': 'Carry',
      'storeStep': 'Store',
      'bonus': 'Bonus when stored',
      'distinct': 'Distinct artifacts',
      'unknownUnit': 'Unknown unit',
      'unknownCity': 'Unknown city',
      'trade': 'Transfer artifact',
      'offeredGold': 'Gold to include',
      'other': 'Artifact',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Ancient Imperial Crown',
      'astronomersTablets': 'Astronomer’s Tablets',
      'prophetMask': 'Prophet’s Mask',
      'heroSword': 'Hero’s Sword',
      'merchantsSeal': 'Merchant’s Seal',
      'firstPeoplesChronicle': 'First People’s Chronicle',
      'templeReliquary': 'Temple Reliquary',
      'queensMirror': 'Queen’s Mirror',
      'other': 'World artifact',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'A symbol of power from a vanished dynasty.',
      'astronomersTablets': 'Ancient star charts carved in stone.',
      'prophetMask': 'A ceremonial mask once worn by oracles.',
      'heroSword': 'The blade of a legendary commander.',
      'merchantsSeal': 'The emblem of the first merchant guilds.',
      'firstPeoplesChronicle':
          'A record of the oldest settlements and borders.',
      'templeReliquary': 'A sacred vessel from a long-lost temple.',
      'queensMirror': 'A treasure passed down through the royal court.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 defense',
      'astronomersTablets': '+1 science',
      'prophetMask': '+1 gold',
      'heroSword': '+2 XP for units trained here',
      'merchantsSeal': '+2 gold',
      'firstPeoplesChronicle': '+1 food',
      'templeReliquary': '+1 food and +1 defense',
      'queensMirror': '+1 gold',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' and $gold gold',
      zero: '',
    );
    return '$recipient receives $artifact$_temp0 immediately.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Carried by $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Stored in $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The artifact request could not be completed.',
      'responseIncompatible': 'The artifact response is incompatible.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision':
          'The game state changed. Review the artifact and try again.',
      'matchFinished': 'The match has already finished.',
      'unitNotFound': 'The unit is no longer available.',
      'unitNotControlled': 'The unit is not controlled by this player.',
      'unitUnavailable': 'The unit is unavailable.',
      'unitAlreadyCarryingArtifact': 'The unit already carries an artifact.',
      'artifactNotFound': 'The artifact is no longer available.',
      'unitNotCarryingArtifact': 'The unit is not carrying an artifact.',
      'cityNotFound': 'The city is no longer available.',
      'cityNotControlled': 'The city is not controlled by this player.',
      'unitNotInCity': 'The unit is not in that city.',
      'cityArtifactSlotFull': 'The city artifact slot is full.',
      'artifactTradeActorUnavailable': 'This player cannot trade artifacts.',
      'artifactTradeTargetInvalid': 'The target player is invalid.',
      'artifactTradeGoldInvalid': 'The gold offer is invalid.',
      'artifactTradeBlockedByWar': 'Artifact trade is blocked by war.',
      'artifactTradeGoldUnavailable': 'The offered gold is unavailable.',
      'offeredArtifactUnavailable': 'The offered artifact is unavailable.',
      'targetArtifactSlotUnavailable': 'The target has no artifact slot.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The artifact request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Show active research';

  @override
  String get researchLocateSelection => 'Show selected technology';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Recommendations',
      'title': 'Research',
      'open': 'Open research',
      'close': 'Close research',
      'loading': 'Loading research options',
      'retry': 'Retry',
      'selecting': 'Selecting technology',
      'selectionRequired': 'Select a technology to continue',
      'sciencePerTurn': 'Science per turn',
      'overflow': 'Stored science',
      'active': 'Active technology',
      'none': 'None',
      'cost': 'Cost',
      'progress': 'Progress',
      'boost': 'Boost discount',
      'prerequisites': 'Prerequisites',
      'blockedBy': 'Blocked by',
      'unlocks': 'Unlocks',
      'choose': 'Select',
      'tree': 'Technology tree',
      'catalog': 'Research catalog',
      'backToTree': 'Back to tree',
      'treeUnavailable': 'The dependency diagram is unavailable.',
      'other': 'Research',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Researched',
      'active': 'Active',
      'available': 'Available',
      'lockedByPrerequisites': 'Prerequisites required',
      'lockedByTechnology': 'Blocked by technology',
      'other': 'Unavailable',
    });
    return '$_temp0';
  }

  @override
  String researchUnlock(String kind, String target) {
    return '$kind: $target';
  }

  @override
  String researchFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The research request could not be completed.',
      'responseIncompatible': 'The research response is incompatible.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision': 'Research changed. Review the options and try again.',
      'technologyPlayerNotControlled': 'This player cannot select research.',
      'technologyNotAvailable': 'This technology is not available.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The research request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomacy',
      'open': 'Open diplomacy',
      'close': 'Close diplomacy',
      'noContacts': 'No contacts',
      'compose': 'New action',
      'target': 'Counterpart',
      'action': 'Action',
      'send': 'Send',
      'invalid': 'Review the form terms.',
      'pending': 'Sending diplomacy action',
      'relations': 'Relations',
      'proposals': 'Proposals',
      'messages': 'Private messages',
      'agreements': 'Resource agreements',
      'accept': 'Accept',
      'reject': 'Reject',
      'amount': 'Amount',
      'goldPerTurn': 'Gold per turn',
      'duration': 'Turns',
      'resource': 'Resource',
      'offered': 'Offered resource',
      'requested': 'Requested resource',
      'topic': 'Topic',
      'other': 'Diplomacy',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'The diplomacy request could not be completed.',
      'responseIncompatible': 'The diplomacy response is incompatible.',
      'sessionUnavailable': 'The local game session is unavailable.',
      'staleRevision':
          'Diplomacy changed. Review the current state and try again.',
      'matchFinished': 'The match has already finished.',
      'diplomacyPlayerNotControlled':
          'This player cannot issue diplomacy actions.',
      'diplomacyTargetNotDiscovered': 'This counterpart is not available.',
      'diplomacyProposalNotAllowed': 'This proposal is not allowed.',
      'diplomacyDuplicateProposal': 'This proposal already exists.',
      'diplomacyProposalNotFound': 'This proposal no longer exists.',
      'diplomacyProposalPaymentUnavailable':
          'The proposal payment is unavailable.',
      'diplomacyMessageCooldown': 'A similar message was sent too recently.',
      'diplomacyDuplicateMessage': 'This message already exists.',
      'diplomacyMessageNotFound': 'This message no longer exists.',
      'diplomacyMessageUnavailable': 'This message cannot be used now.',
      'diplomacyTruceActive': 'A truce is active.',
      'diplomacyWarAlreadyActive': 'War is already active.',
      'diplomacyInvalidGoldAmount': 'The gold amount is invalid.',
      'diplomacyGoldGiftBlockedByRelation': 'This relation blocks gold gifts.',
      'diplomacyGoldUnavailable': 'The required gold is unavailable.',
      'diplomacyGoldGiftUnavailable': 'This gold gift is unavailable.',
      'invalidResourceTradeTarget': 'The resource trade target is invalid.',
      'invalidResourceTradeResource': 'The selected resource is invalid.',
      'invalidResourceTradeTerms': 'The resource trade terms are invalid.',
      'resourceTradeBlockedByWar': 'War blocks this resource trade.',
      'resourceTradeGoldUnavailable': 'Trade gold is unavailable.',
      'resourceTradeAlreadyActive': 'This resource trade is already active.',
      'invalidResourceTradeAgreementId': 'The agreement identity is invalid.',
      'resourceTradeAgreementIdConflict': 'The agreement identity conflicts.',
      'resourceTradeExportUnavailable': 'The resource export is unavailable.',
      'resourceTradeOfferUnavailable': 'The offered resource is unavailable.',
      'resourceTradeRequestUnavailable':
          'The requested resource is unavailable.',
      'stateRevisionOverflow': 'The game state cannot advance further.',
      'other': 'The diplomacy request could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Farm',
      'riverFarm': 'River farm',
      'mine': 'Mine',
      'lumberMill': 'Lumber mill',
      'pasture': 'Pasture',
      'camp': 'Camp',
      'quarry': 'Quarry',
      'fishingBoats': 'Fishing boats',
      'orchard': 'Orchard',
      'plantation': 'Plantation',
      'vineyard': 'Vineyard',
      'tradingPost': 'Trading post',
      'prospectorCamp': 'Prospector camp',
      'horseRanch': 'Horse ranch',
      'pearlDivers': 'Pearl divers',
      'coalShaft': 'Coal shaft',
      'oilWell': 'Oil well',
      'bauxiteMine': 'Bauxite mine',
      'uraniumMine': 'Uranium mine',
      'wheat': 'Wheat',
      'fish': 'Fish',
      'deer': 'Deer',
      'sheep': 'Sheep',
      'rice': 'Rice',
      'cow': 'Cow',
      'apple': 'Apple',
      'banana': 'Banana',
      'citrus': 'Citrus',
      'gold': 'Gold',
      'silver': 'Silver',
      'gems': 'Gems',
      'silk': 'Silk',
      'spices': 'Spices',
      'cotton': 'Cotton',
      'grapes': 'Grapes',
      'ivory': 'Ivory',
      'pearls': 'Pearls',
      'coffee': 'Coffee',
      'cocoa': 'Cocoa',
      'tobacco': 'Tobacco',
      'sugar': 'Sugar',
      'iron': 'Iron',
      'coal': 'Coal',
      'oil': 'Oil',
      'aluminium': 'Aluminium',
      'uranium': 'Uranium',
      'horses': 'Horses',
      'marble': 'Marble',
      'commander': 'Commander',
      'warrior': 'Warrior',
      'archer': 'Archer',
      'settler': 'Settler',
      'worker': 'Worker',
      'merchant': 'Merchant',
      'scout': 'Scout',
      'spearman': 'Spearman',
      'cavalry': 'Cavalry',
      'catapult': 'Catapult',
      'heavyInfantry': 'Heavy infantry',
      'fieldCannon': 'Field cannon',
      'rifleman': 'Rifleman',
      'tank': 'Tank',
      'scoutShip': 'Scout ship',
      'warship': 'Warship',
      'reconPlane': 'Recon plane',
      'building': 'Building',
      'improvement': 'Improvement',
      'resourceVisibility': 'Resource visibility',
      'unit': 'Unit',
      'wonder': 'Wonder',
      'friendly': 'Friendly',
      'neutral': 'Neutral',
      'hostile': 'Hostile',
      'truce': 'Truce',
      'war': 'War',
      'warning': 'Warning',
      'complaint': 'Complaint',
      'request': 'Request',
      'praise': 'Praise',
      'threat': 'Threat',
      'cooperation': 'Cooperation',
      'troopsNearCities': 'Troops near cities',
      'citiesTooClose': 'Cities too close',
      'blockedRoutes': 'Blocked routes',
      'withdrawScouts': 'Withdraw scouts',
      'avoidEscalation': 'Avoid escalation',
      'commonEnemy': 'Common enemy',
      'expansionProvocation': 'Expansion provocation',
      'peacefulPraise': 'Peaceful praise',
      'conciliatory': 'Conciliatory',
      'evasive': 'Evasive',
      'aggressive': 'Aggressive',
      'declareWar': 'Declare war',
      'goldGift': 'Gold gift',
      'friendshipProposal': 'Friendship proposal',
      'truceProposal': 'Truce proposal',
      'message': 'Message',
      'resourceTrade': 'Resource trade',
      'resourceExchange': 'Resource exchange',
      'granary': 'Granary',
      'workshop': 'Workshop',
      'industry': 'Industry',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Agriculture',
      'woodworking': 'Woodworking',
      'mining': 'Mining',
      'animalHusbandry': 'Animal husbandry',
      'hunting': 'Hunting',
      'fishing': 'Fishing',
      'craftsmanship': 'Craftsmanship',
      'trade': 'Trade',
      'storage': 'Storage',
      'waterEngineering': 'Water engineering',
      'stoneworking': 'Stoneworking',
      'militaryOrganization': 'Military organization',
      'advancedTrade': 'Advanced trade',
      'construction': 'Construction',
      'navigation': 'Navigation',
      'irrigation': 'Irrigation',
      'banking': 'Banking',
      'engineering': 'Engineering',
      'metallurgy': 'Metallurgy',
      'horsebackRiding': 'Horseback riding',
      'ironWorking': 'Iron working',
      'coalMining': 'Coal mining',
      'machinery': 'Machinery',
      'administration': 'Administration',
      'logistics': 'Logistics',
      'shipbuilding': 'Shipbuilding',
      'tactics': 'Tactics',
      'economy': 'Economy',
      'urbanization': 'Urbanization',
      'fortifications': 'Fortifications',
      'strategy': 'Strategy',
      'specialization': 'Specialization',
      'writing': 'Writing',
      'mathematics': 'Mathematics',
      'medicine': 'Medicine',
      'civilService': 'Civil service',
      'siegecraft': 'Siegecraft',
      'cartography': 'Cartography',
      'guilds': 'Guilds',
      'law': 'Law',
      'education': 'Education',
      'urbanPlanning': 'Urban planning',
      'navalDoctrine': 'Naval doctrine',
      'steel': 'Steel',
      'bureaucracy': 'Bureaucracy',
      'nationalism': 'Nationalism',
      'scientificMethod': 'Scientific method',
      'steamPower': 'Steam power',
      'electricity': 'Electricity',
      'combustion': 'Combustion',
      'flight': 'Flight',
      'massProduction': 'Mass production',
      'radio': 'Radio',
      'nuclearPhysics': 'Nuclear physics',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Growth',
      'industry': 'Industry',
      'commerce': 'Commerce',
      'science': 'Science',
      'military': 'Military',
      'wealth': 'Wealth',
      'research': 'Research',
      'granary': 'Granary',
      'waterMill': 'Water mill',
      'workshop': 'Workshop',
      'storehouse': 'Storehouse',
      'housing': 'Housing',
      'merchantHall': 'Merchant hall',
      'stonemason': 'Stonemason',
      'barracks': 'Barracks',
      'marketplace': 'Marketplace',
      'port': 'Port',
      'aqueduct': 'Aqueduct',
      'forge': 'Forge',
      'stable': 'Stable',
      'bank': 'Bank',
      'buildersGuild': 'Builders’ guild',
      'factory': 'Factory',
      'lighthouse': 'Lighthouse',
      'trainingGrounds': 'Training grounds',
      'townHall': 'Town hall',
      'monument': 'Monument',
      'archive': 'Archive',
      'academy': 'Academy',
      'university': 'University',
      'observatory': 'Observatory',
      'laboratory': 'Laboratory',
      'reactor': 'Reactor',
      'courthouse': 'Courthouse',
      'court': 'Court',
      'governorsOffice': 'Governor’s office',
      'surveyorsOffice': 'Surveyors’ office',
      'planningOffice': 'Planning office',
      'apothecary': 'Apothecary',
      'publicBaths': 'Public baths',
      'hospital': 'Hospital',
      'ministries': 'Ministries',
      'walls': 'Walls',
      'armory': 'Armory',
      'siegeWorkshop': 'Siege workshop',
      'citadel': 'Citadel',
      'warCollege': 'War college',
      'conscriptionOffice': 'Conscription office',
      'borderFort': 'Border fort',
      'airfield': 'Airfield',
      'artisansGuild': 'Artisans’ guild',
      'masterWorkshop': 'Master workshop',
      'steelworks': 'Steelworks',
      'railDepot': 'Rail depot',
      'powerPlant': 'Power plant',
      'assemblyPlant': 'Assembly plant',
      'refinery': 'Refinery',
      'mapRoom': 'Map room',
      'shipyard': 'Shipyard',
      'dryDock': 'Dry dock',
      'navalAcademy': 'Naval academy',
      'harborCustoms': 'Harbor customs',
      'museum': 'Museum',
      'parliament': 'Parliament',
      'broadcastTower': 'Broadcast tower',
      'worldFairGrounds': 'World fair grounds',
      'greatLibrary': 'Great Library',
      'hangingGardens': 'Hanging Gardens',
      'greatWall': 'Great Wall',
      'petra': 'Petra',
      'centralBank': 'Central Bank',
      'imperialUniversity': 'Imperial University',
      'grandCathedral': 'Grand Cathedral',
      'motherFactory': 'Mother Factory',
      'nationalObservatory': 'National Observatory',
      'svalbardSeedVault': 'Svalbard Seed Vault',
      'grandExposition': 'Grand Exposition',
      'other': 'Unknown city content',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Friendship',
      'truce': 'Truce',
      'other': 'Unknown proposal',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Road',
      'unitKilled': 'KO',
      'unitRetreated': 'Retreat',
      'artifactExcavationStarted': 'Excavate',
      'artifactCarried': 'Artifact carried',
      'artifactStored': 'Artifact stored',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'FOOD',
      'production': 'PROD',
      'gold': 'GOLD',
      'defense': 'DEF',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement => 'Focus camera on my unit movement';

  @override
  String get followOwnUnitMovement => 'Track my unit movement with camera';

  @override
  String get focusForeignUnitMovement => 'Focus camera on enemy unit movement';

  @override
  String get followForeignUnitMovement =>
      'Track enemy unit movement with camera';

  @override
  String get gameSoundsLabel => 'Game sounds';

  @override
  String get soundVolumeLabel => 'Sound volume';

  @override
  String get gameMusicLabel => 'Game music';

  @override
  String get musicVolumeLabel => 'Music volume';

  @override
  String get natureSoundsLabel => 'Nature sounds';

  @override
  String get natureVolumeLabel => 'Nature volume';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Ideal city site',
      'goodCitySite': 'Good city site',
      'fertileField': 'Fertile field',
      'fertilePlains': 'Fertile plains',
      'richPlain': 'Rich plain',
      'strategicBorderland': 'Strategic borderland',
      'strategicField': 'Strategic field',
      'defensivePosition': 'Defensive position',
      'fertileForest': 'Fertile forest',
      'forestBackline': 'Forest backline',
      'forestForge': 'Forest forge',
      'wildLand': 'Wild land',
      'richWilds': 'Rich wilds',
      'exoticBackline': 'Exotic backline',
      'difficultStrategicTerrain': 'Difficult strategic terrain',
      'highGround': 'High ground',
      'riverHills': 'River hills',
      'industrialStronghold': 'Industrial stronghold',
      'richHills': 'Rich hills',
      'barrenLand': 'Barren land',
      'oasis': 'Oasis',
      'tradeOasis': 'Trade oasis',
      'desertDeposits': 'Desert deposits',
      'harshLand': 'Harsh land',
      'coldPastures': 'Cold pastures',
      'resourceOutpost': 'Resource outpost',
      'hostileLand': 'Hostile land',
      'arcticDeposits': 'Arctic deposits',
      'coast': 'Coast',
      'fishingCoast': 'Fishing coast',
      'richCoast': 'Rich coast',
      'riverPort': 'River port',
      'regionalPortHeart': 'Regional port hub',
      'openSea': 'Open sea',
      'naturalBarrier': 'Natural barrier',
      'promisingLand': 'Promising land',
      'weakLand': 'Weak land',
      'ordinaryLand': 'Ordinary land',
      'mapTile': 'Map tile',
      'other': 'Map tile',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'A high-value settlement tile with food, growth, and expansion pressure already lined up.',
      'goodCitySite':
          'Solid terrain for a city center with enough baseline value to support early growth.',
      'fertileField':
          'River-fed grassland that favors food, population growth, and worker improvements.',
      'fertilePlains':
          'Open plains with river support, useful for balanced food and production.',
      'richPlain':
          'A valuable open tile with luxury or trade value worth bringing inside borders.',
      'strategicBorderland':
          'Good land with strategic value, useful for expansion before rivals claim it.',
      'strategicField':
          'A plains tile tied to strategic resources or pressure on the frontier.',
      'defensivePosition':
          'Terrain that improves defensive control and helps hold nearby approaches.',
      'fertileForest':
          'A forest with river support, mixing growth potential with natural cover.',
      'forestBackline':
          'A safer forest tile that can support growth or hunting-oriented improvements.',
      'forestForge':
          'Forest with industrial resource value, promising for production once improved.',
      'wildLand':
          'Dense terrain with friction; useful only when you have a clear worker or expansion plan.',
      'richWilds':
          'Wild terrain with enough fertility or resources to justify careful development.',
      'exoticBackline':
          'A jungle or wetland tile carrying luxury value for later borders and trade.',
      'difficultStrategicTerrain':
          'Hard terrain with strategic resource value; powerful later, awkward early.',
      'highGround':
          'Hills that favor defense and map control more than fast growth.',
      'riverHills':
          'Hills beside a river, combining defense with better economic potential.',
      'industrialStronghold':
          'Hills with industrial resources, a strong production target for a city.',
      'richHills':
          'Hills with wealth resources, useful for gold or production-focused expansion.',
      'barrenLand':
          'Dry land with little immediate value unless later tech or borders change the plan.',
      'oasis':
          'Desert softened by river access, turning weak land into a usable growth tile.',
      'tradeOasis':
          'A desert trade pocket that can become valuable with the right improvement.',
      'desertDeposits':
          'Poor settlement land with a strategic deposit that matters more in later eras.',
      'harshLand':
          'Cold or rough land with limited early economy and slow development.',
      'coldPastures':
          'Cold terrain with enough pasture value to support a border city.',
      'resourceOutpost':
          'Remote cold land worth claiming mainly for the resource it protects.',
      'hostileLand':
          'Unfriendly ground with weak settlement value and few immediate returns.',
      'arcticDeposits':
          'Snowy resource land that is hard to use but can matter strategically.',
      'coast': 'Coastal land that opens naval access and flexible city growth.',
      'fishingCoast':
          'Coast with food value, a strong reason to work or settle near the water.',
      'richCoast':
          'Coastal luxury or trade value worth folding into city borders.',
      'riverPort':
          'A river mouth with trade and movement value for a coastal city.',
      'regionalPortHeart':
          'A strong coastal center where river and resource value stack together.',
      'openSea':
          'Water that is useful for ships and scouting, but not for land settlement.',
      'naturalBarrier':
          'Blocked terrain that shapes movement and defense rather than economy.',
      'promisingLand':
          'A generally useful tile with enough value to inspect before moving on.',
      'weakLand': 'Low-return terrain that rarely deserves early worker time.',
      'ordinaryLand':
          'A normal tile with no standout strength, useful when it fits the city plan.',
      'mapTile':
          'A plain map tile without enough information to make a strong judgment.',
      'other':
          'A plain map tile without enough information to make a strong judgment.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Good development site',
      'defendHere': 'Good defensive position',
      'exploitEconomy': 'Worth exploiting',
      'avoid': 'Avoid without a plan',
      'neutral': 'Inspect before moving',
      'other': 'Inspect before moving',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'If borders are free, consider founding or steering a settler here.',
      'defendHere':
          'Use it to anchor units, protect borders, or cover nearby cities.',
      'exploitEconomy':
          'Bring it inside borders and assign a worker when the city can benefit.',
      'avoid':
          'Skip it early unless a resource, route, or military need changes the value.',
      'neutral':
          'Scout neighboring tiles and compare resources before committing a worker or settler.',
      'other':
          'Scout neighboring tiles and compare resources before committing a worker or settler.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Hex inspection',
      'close': 'Close inspection',
      'loading': 'Inspecting hex…',
      'requestFailed': 'The hex could not be inspected. Try again.',
      'responseIncompatible': 'The hex inspection response is incompatible.',
      'sessionUnavailable': 'The game session is unavailable.',
      'description': 'Description',
      'terrain': 'Terrain',
      'resources': 'Resources',
      'none': 'None',
      'height': 'Height',
      'improvements': 'Possible improvements',
      'noImprovements': 'No matching improvements.',
      'fromStart': 'Available from the start',
      'unlocked': 'Technology unlocked',
      'locked': 'Technology required',
      'riverBonus': 'River bonus',
      'defenseBonus': 'Defensive terrain',
      'outsideCity': 'Outside controlled city borders',
      'cityCenter': 'City center',
      'alreadyImproved': 'This hex is already improved',
      'objective': 'Map objective',
      'other': 'Hex inspection',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Works for $city';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    return 'Build time: $turns turns';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Ocean',
      'coast': 'Coast',
      'lake': 'Lake',
      'plains': 'Plains',
      'grassland': 'Grassland',
      'desert': 'Desert',
      'tundra': 'Tundra',
      'snow': 'Snow',
      'mountain': 'Mountain',
      'hills': 'Hills',
      'wetlands': 'Wetlands',
      'jungle': 'Jungle',
      'forest': 'Forest',
      'river': 'River',
      'other': 'Plains',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Gamepad';

  @override
  String get gamepadEnabled => 'Gamepad input';

  @override
  String get gamepadDeadzone => 'Gamepad deadzone';

  @override
  String get gamepadCameraSensitivity => 'Gamepad camera sensitivity';

  @override
  String get gamepadInvertCameraY => 'Invert gamepad camera Y';

  @override
  String get gamepadButtonBindings => 'Button bindings';

  @override
  String get gamepadAxisBindings => 'Axis bindings';

  @override
  String get gamepadResetBindings => 'Reset bindings';

  @override
  String get gamepadUnassigned => 'Unassigned';

  @override
  String gamepadAssignedTo(String action) {
    return 'Assigned to: $action';
  }

  @override
  String get gamepadActionConfirm => 'Confirm';

  @override
  String get gamepadActionCancel => 'Cancel';

  @override
  String get gamepadActionMoveMode => 'Movement mode';

  @override
  String get gamepadActionInspect => 'Inspect hex';

  @override
  String get gamepadActionHudPrevious => 'Previous HUD section';

  @override
  String get gamepadActionHudNext => 'Next HUD section';

  @override
  String get gamepadActionPrevious => 'Previous pending action';

  @override
  String get gamepadActionNext => 'Next pending action';

  @override
  String get gamepadActionPrimary => 'Primary action';

  @override
  String get gamepadActionUp => 'D-pad up';

  @override
  String get gamepadActionDown => 'D-pad down';

  @override
  String get gamepadActionLeft => 'D-pad left';

  @override
  String get gamepadActionRight => 'D-pad right';

  @override
  String get gamepadActionZoomIn => 'Zoom in';

  @override
  String get gamepadActionZoomOut => 'Zoom out';

  @override
  String get gamepadActionCursorX => 'Cursor X';

  @override
  String get gamepadActionCursorY => 'Cursor Y';

  @override
  String get gamepadActionCameraX => 'Camera X';

  @override
  String get gamepadActionCameraY => 'Camera Y';

  @override
  String get gamepadControlHome => 'Home';

  @override
  String get gamepadControlTouchpad => 'Touchpad';

  @override
  String get gamepadControlLeftStickX => 'Left stick X';

  @override
  String get gamepadControlLeftStickY => 'Left stick Y';

  @override
  String get gamepadControlRightStickX => 'Right stick X';

  @override
  String get gamepadControlRightStickY => 'Right stick Y';

  @override
  String get gamepadControlLeftTrigger => 'Left trigger (LT)';

  @override
  String get gamepadControlRightTrigger => 'Right trigger (RT)';

  @override
  String get keyboardSettings => 'Keyboard';

  @override
  String get keyboardScope =>
      'Map shortcuts work while the map has keyboard focus. Click the map to return focus to it.';

  @override
  String get keyboardPanKeys => 'W / A / S / D or arrow keys';

  @override
  String get keyboardPan => 'Pan the camera';

  @override
  String get keyboardSelect =>
      'Select the hex under the pointer, or the current selection';

  @override
  String get keyboardMove => 'Toggle movement targeting for the selected unit';

  @override
  String get keyboardInspect =>
      'Inspect the hex under the pointer, the selected hex, or the center of the view';

  @override
  String get keyboardMapMode => 'Switch between graphic and tile map views';

  @override
  String get keyboardPending => 'Previous / next pending turn action';

  @override
  String get keyboardSpace => 'Space';

  @override
  String get keyboardPrimary =>
      'Go to the next pending action; end the turn when none remain';

  @override
  String get keyboardCancel =>
      'Close the active panel or cancel the current interaction';

  @override
  String get keyboardFocus => 'Focus the next / previous control';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeDescription =>
      'Applied in addition to your system text size.';

  @override
  String get textScaleStandard => 'Standard (100%)';

  @override
  String get textScaleLarge => 'Large (115%)';

  @override
  String get textScaleExtraLarge => 'Extra large (130%)';

  @override
  String get languageSettings => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get windowSettingsTitle => 'Window';

  @override
  String get windowModeFullscreen => 'Full screen';

  @override
  String get windowModeWindowed => 'Windowed';

  @override
  String get windowSettingsBusy => 'Changing window mode…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load':
          'Window preferences could not be loaded. The default mode was requested.',
      'apply':
          'The window mode could not be changed. Try choosing a mode again.',
      'save':
          'The window preference could not be saved. Try choosing a mode again.',
      'restore':
          'The previous window mode could not be restored. Choose a mode again.',
      'other': 'The window operation could not be completed.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automation';

  @override
  String get advanceActions => 'Advance to the next action';

  @override
  String get advanceActionsDescription =>
      'After completing an action, select the next unit, city or research that needs your attention.';

  @override
  String get automaticEndTurn => 'End turns automatically';

  @override
  String get automaticEndTurnDescription =>
      'End your turn when no actions remain. Manual choices and open panels pause automation.';

  @override
  String get performanceSettings => 'Performance';

  @override
  String get showFps => 'Show FPS';

  @override
  String get showFpsDescription => 'Show the frame rate throughout the app.';

  @override
  String get showMapZoom => 'Show map zoom';

  @override
  String get showMapZoomDescription =>
      'Show the current zoom while the map is open.';

  @override
  String get aiSettings => 'AI';

  @override
  String get aiBatterySaver => 'AI battery saver';

  @override
  String get aiBatterySaverDescription =>
      'Reduces tactical search work during local AI turns.';

  @override
  String get mapAppearanceSettings => 'Map appearance';

  @override
  String get mapMarkingsSettings => 'Map markings';

  @override
  String get preferredMapViewMode => 'Default map view';

  @override
  String get preferredMapViewModeDescription =>
      'Used when opening a game or replay.';

  @override
  String get mapCitySites => 'City sites';

  @override
  String get mapCitySitesDescription =>
      'Show potential city sites on discovered terrain.';

  @override
  String get mapCityGrowth => 'City growth';

  @override
  String get mapCityGrowthDescription =>
      'Show discovered tiles outside known city territory.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}T';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Enabled',
      'gold': 'Gold',
      'science': 'Science',
      'stability': 'Stability',
      'resources': 'Resources',
      'victory': 'Victory',
      'turn': 'Turn',
      'close': 'Close details',
      'treasury': 'Treasury',
      'income': 'Income',
      'cityIncome': 'City income',
      'projectIncome': 'Project income',
      'upkeep': 'Unit upkeep',
      'netPerTurn': 'Per turn',
      'freeUnits': 'Free units',
      'paidUnits': 'Paid units',
      'nextWorker': 'Next worker upkeep',
      'activeResearch': 'Active research',
      'overflow': 'Stored science',
      'sources': 'Sources',
      'baseOrder': 'Base order',
      'buildings': 'Buildings',
      'luxuries': 'Luxuries',
      'technologies': 'Technologies',
      'artifacts': 'Artifacts',
      'wonders': 'Wonders',
      'cities': 'Cities',
      'population': 'Population',
      'cohesion': 'Cohesion',
      'conqueredCities': 'Conquered cities',
      'warWeariness': 'War weariness',
      'hegemony': 'Hegemony tax',
      'relativeStanding': 'Relative standing',
      'totalSources': 'Total sources',
      'totalCosts': 'Total costs',
      'stockpile': 'Stockpile',
      'output': 'Output per turn',
      'empty': 'No sources',
      'score': 'Score',
      'conquest': 'Conquest',
      'domination': 'Domination',
      'culture': 'Culture',
      'holdTurns': 'Hold turns',
      'remainingTurns': 'Remaining turns',
      'turnLimit': 'Turn limit',
      'submitted': 'Submitted',
      'required': 'Required submissions',
      'content': 'Content',
      'stable': 'Stable',
      'strained': 'Strained',
      'unrest': 'Unrest',
      'warning': 'Warning',
      'negativeBalance': 'The treasury is negative.',
      'deficitWithinThreeTurns':
          'At the current income, the treasury will be negative within three turns.',
      'shortage': 'Insufficient resources for unlocked units',
      'victoryCritical': 'A victory condition is approaching.',
      'leader': 'Leader',
      'noVictory': 'No victory condition',
      'goalCompact': 'Goal',
      'scoreCapCompact': 'CAP',
      'summary': 'Summary',
      'projects': 'Projects',
      'wealth': 'Wealth',
      'scienceTitle': 'Science and research',
      'scienceRate': 'Science / turn',
      'band': 'Current state',
      'netStability': 'Net stability',
      'costs': 'Costs',
      'empireSize': 'Empire size',
      'frontier': 'Frontier cohesion',
      'hegemonyPressure': 'Hegemony pressure',
      'other': 'Resources',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Autosave';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Players',
      'active': 'Active',
      'finished': 'Turn finished',
      'submitted': 'Submitted',
      'waiting': 'Waiting',
      'ended': 'Match ended',
      'privateStatus': 'Turn status is private',
      'noContact': 'No diplomatic contact',
      'other': 'Players',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Completed online matches',
      'loading': 'Loading match history',
      'empty': 'No completed matches yet.',
      'failed': 'Match history could not be loaded. Try refreshing.',
      'refresh': 'Refresh',
      'previous': 'Previous page',
      'next': 'Next page',
      'turn': 'Final turn',
      'won': 'You won',
      'lost': 'You lost',
      'resigned': 'You resigned',
      'removed': 'You were removed from the match',
      'other': 'Completed online matches',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Your profile',
      'description':
          'Changing your display name keeps your account and multiplayer matches.',
      'save': 'Save name',
      'saved': 'Display name saved.',
      'taken': 'This display name is already taken.',
      'changed': 'The account changed. Load the profile again.',
      'other': 'Your profile',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Technology discovered';

  @override
  String get showResearchDiscoveries => 'Show research discoveries';

  @override
  String get researchDiscoverySuppress => 'Do not show again';

  @override
  String get researchDiscoveryMinimize => 'Minimize';

  @override
  String get researchDiscoveryRestore => 'Restore discovery';

  @override
  String get researchDiscoveryContinue => 'OK';

  @override
  String researchRecommendationRank(int rank) {
    return 'Recommendation $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Estimated turns: $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Active boost lowers the research cost.',
      'workerYields':
          'New tile improvements quickly turn resources into yield.',
      'unlocks': 'New unlocks',
      'effects': 'A permanent bonus applies to the whole economy.',
      'nearCompletion': 'Near completion',
      'other': 'Recommendations',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Opens the basic growth path. Farms and river farms let population grow faster and stabilize the first city.',
      'woodworking':
          'Develops the production side of mining. Lumber mills turn forests into production without going deep into metallurgy.',
      'mining':
          'Opens the path of industry and infrastructure. Mines are the first major jump in city production.',
      'animalHusbandry':
          'Strengthens growth through animal resources. Pastures build a food economy and prepare the way to horseback riding.',
      'hunting':
          'Opens the military and exploration branch. Provides camps and the first ranged unit for city production.',
      'fishing':
          'Develops cities near water. Fishing boats help coastal cities grow faster and prepare the way to the port.',
      'craftsmanship':
          'The first city production upgrade. The workshop keeps later buildings and units from blocking the queue too long.',
      'trade':
          'The first step in the gold economy. The merchant hall gives a city a simple financial payoff after choosing a growth branch.',
      'storage':
          'Stabilizes city growth. Storage helps maintain food pace and reduces the risk of development stalls.',
      'waterEngineering':
          'Expands the water growth path. The water mill rewards cities that control rivers.',
      'stoneworking':
          'Combines production and defense. Quarries and the stonemason strengthen cities in the infrastructure branch.',
      'militaryOrganization':
          'Builds the first military core of a city. Barracks strengthen production and defense before later army bonuses appear.',
      'advancedTrade':
          'Develops the economy after trade. The marketplace is a stronger gold building and prepares the path to banking.',
      'construction':
          'Expands territory and city maturity. Housing increases tile control and leads to administration and engineering.',
      'navigation':
          'Opens a city payoff for the coast. The port requires coast/ocean access and rewards waterfront cities with food and gold.',
      'irrigation':
          'Specializes water-based growth. The aqueduct grants a strong food bonus and additional territorial control.',
      'banking':
          'Specializes the trade branch. The bank turns earlier markets into strong city income and unlocks the wider economy.',
      'engineering':
          'Construction specialization. The builders guild speeds production and increases the controlled tile limit.',
      'metallurgy':
          'A strong industrial payoff after stoneworking. The forge raises production and prepares the path to iron and coal.',
      'horsebackRiding':
          'A technology linking growth and war. The stable supports cities that invested earlier in animals and hunting.',
      'ironWorking':
          'An industrial resource effect. Each controlled iron resource increases city production.',
      'coalMining':
          'A later industrial resource effect. Controlled coal increases city production and supports the factory path.',
      'machinery':
          'A late infrastructure payoff. The factory gives a large production increase to cities that entered engineering.',
      'administration':
          'Links infrastructure with economy. Town halls and monuments strengthen mature cities and lead to urbanization.',
      'logistics':
          'Speeds unit production. This is the main technology for players who want to field armies from cities more often.',
      'shipbuilding':
          'Develops the coastal/exploration subbranch. The lighthouse requires coast access and strengthens waterfront cities.',
      'tactics':
          'Military city specialization. Training grounds add defense and production for military centers.',
      'economy':
          'A systemic payoff for banking. Increases gold generated by city economies.',
      'urbanization':
          'The final direction for large-city growth. Increases the population limit once the population system starts using hard caps.',
      'fortifications':
          'Strengthens city defense. Grants a defensive bonus to the city economy, with its full meaning growing after combat and siege expansion.',
      'strategy':
          'The final military direction. Strengthens army effectiveness as a late-game payoff after logistics.',
      'specialization':
          'The final civic/economy payoff. Unlocks city specializations, adds city science, and helps finish late technologies in longer matches.',
      'writing':
          'The first step toward science, law, and administration. The archive gives a city a permanent research base.',
      'mathematics':
          'Connects science with territorial planning. The surveyor office helps cities control borders more effectively.',
      'medicine':
          'Develops health and long-term growth in large cities through apothecaries, baths, and hospitals.',
      'civilService':
          'Improves management of a large empire and unlocks courts that stabilize cities.',
      'siegecraft':
          'Opens siege warfare. Catapults and siege workshops break fortress cities.',
      'cartography':
          'Develops exploration, maps, and the coast. Grants the map room and the first scout ships.',
      'guilds':
          'Gives production cities a stage between the workshop and industry.',
      'law':
          'Introduces order, policies, and civilian governance through courts.',
      'education':
          'Builds the full science path for cities through academies and universities.',
      'urbanPlanning':
          'Develops great cities and territorial control through spatial planning.',
      'navalDoctrine':
          'Turns ports into centers of fleets, shipyards, and force projection at sea.',
      'steel':
          'Introduces heavy industry and heavy infantry for the later front.',
      'bureaucracy':
          'Provides a major civic goal after administration: offices, ministries, museums, and parliament.',
      'nationalism':
          'Combines border defense, mobilization, and empire identity.',
      'scientificMethod':
          'Prepares late science, laboratories, observatories, and technology projects.',
      'steamPower': 'Opens rail, heavier logistics, and steam industry.',
      'electricity': 'Introduces power, infrastructure, and information reach.',
      'combustion': 'Gives oil importance and unlocks modern frontline units.',
      'flight':
          'Introduces aviation, reconnaissance, and force projection over the front.',
      'massProduction':
          'Develops final industrial production, tanks, and assembly plants.',
      'radio':
          'Strengthens empire communication, visibility, and influence through broadcast towers.',
      'nuclearPhysics':
          'Opens the reactor, uranium, and late endgame projects.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Victory';

  @override
  String get gameOutcomeDefeatTitle => 'Defeat';

  @override
  String get gameOutcomeDrawTitle => 'Draw';

  @override
  String get gameOutcomeCompleteTitle => 'Game over';

  @override
  String get gameOutcomeConditionConquest => 'Conquest';

  @override
  String get gameOutcomeConditionScore => 'Score';

  @override
  String get gameOutcomeConditionScoreDraw => 'Score draw';

  @override
  String get gameOutcomeConditionDomination => 'Domination';

  @override
  String get gameOutcomeConditionResignation => 'Resignation';

  @override
  String get gameOutcomeConquestNoWinner => 'One empire remains on the map.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner is the last empire on the map.';
  }

  @override
  String get gameOutcomeScoreNoWinner => 'The turn limit decided the result.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner wins after the turn limit.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'Turn limit reached. The highest score is tied.';

  @override
  String get gameOutcomeDominationNoWinner => 'Map control was held.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner holds territorial domination.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'The match ended by resignation.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner wins after the other empires resigned.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Winner';

  @override
  String get gameOutcomeConditionMetric => 'Condition';

  @override
  String get gameOutcomeEliminationMetric => 'Elimination';

  @override
  String get gameOutcomeMapControlMetric => 'Map control';

  @override
  String get gameOutcomeHoldMetric => 'Hold';

  @override
  String get gameOutcomeThresholdMetric => 'Threshold';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required turns';
  }

  @override
  String get returnToMenuAction => 'Return to menu';

  @override
  String get researchDetails => 'Details';

  @override
  String get gameOutcomeExhibition => 'Great Heritage Exhibition';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner completed the Great Heritage Exhibition.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'The Great Heritage Exhibition has concluded.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Victory',
      'defeat': 'Defeat',
      'draw': 'Draw',
      'complete': 'Match finished',
      'control': 'Map control',
      'threshold': 'Required control',
      'other': 'Match finished',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'barter',
      'importDirection': 'Importing',
      'exportDirection': 'Exporting',
      'title': 'Strategic economy',
      'healthy': 'Strategic supply is stable.',
      'resources': 'Strategic resources',
      'alerts': 'Economic alerts',
      'allocations': 'Production allocations',
      'noAllocations': 'No strategic resources are allocated.',
      'sources': 'Sources',
      'noSources': 'No active strategic resource sources.',
      'agreements': 'Active agreements',
      'noAgreements': 'No active resource agreements.',
      'partners': 'Trade partners',
      'noPartners': 'No known civilization is available for resource trade.',
      'openTrade': 'Open trade',
      'goToCity': 'Go to city',
      'stored': 'Stored',
      'allocated': 'Allocated',
      'controlled': 'Controlled deposits',
      'available': 'Available',
      'production': 'Domestic production',
      'imports': 'Imports',
      'exports': 'Exports',
      'tankDemand': 'Tank fuel / turn',
      'fuelCoverage': 'Fuel coverage',
      'sustained': 'Stable',
      'fuelShortfall': 'Shortfall next turn',
      'fuelForecast':
          'The forecast assumes the same number of tanks, oil production and deliveries.',
      'fuelAdvice':
          'If oil runs short after trade, each of your tanks loses 1 movement point for that turn.',
      'fuelRecovery':
          'Secure enough oil through production or imports to restore full movement next turn.',
      'fuelLimited': 'Each of your tanks has 1 less movement point this turn.',
      'inspectOil': 'Show deposit',
      'importOil': 'Negotiate import',
      'net': 'Net / turn',
      'stockWarningDetail':
          'New production that requires this resource is blocked.',
      'tradeWarningDetail':
          'Review the agreement before the strategic flow changes.',
      'other': 'Strategic economy',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues require attention.',
      one: '1 issue requires attention.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Tank fuel shortfall next turn · $amount oil';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'No free $resourceName';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'Not enough free $resourceName';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turns',
      one: '1 turn',
    );
    return '$resourceName agreement expires in $_temp0';
  }

  @override
  String resourceInventoryTradeFlow(
    String direction,
    int amount,
    String resourceName,
    String price,
    int remainingTurns,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns turns left',
      one: '1 turn left',
    );
    return '$direction: $amount $resourceName/turn · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn gold/turn';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Buildable now ($count)';
  }

  @override
  String get productionStabilityBuildings => 'Stability buildings';

  @override
  String get productionStabilityEmpty =>
      'No buildings that improve stability can be started in this city right now.';

  @override
  String get productionShowFullCatalog => 'Show full catalog';

  @override
  String get productionShowAllBuildings => 'Show all buildings';

  @override
  String get productionComparisonTitle => 'Building comparison';

  @override
  String get productionComparisonReference => 'Pinned';

  @override
  String get productionComparisonCandidate => 'Selected';

  @override
  String get productionPinBuilding => 'Compare with another building';

  @override
  String get productionClearComparison => 'End comparison';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost production';
  }

  @override
  String productionRate(int amount) {
    return '$amount production / turn';
  }

  @override
  String get cityProductionChangeTitle => 'Change production?';

  @override
  String get cityProductionChangeWarning =>
      'The current production target will be replaced. All progress will carry over to the new target.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Releases: $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Allocates: $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Free after change: $resources';
  }

  @override
  String get cityProductionChangeAction => 'Change production';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Rush +$production production · $gold gold';
  }

  @override
  String productionTreasury(int gold) {
    return 'Available gold: $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'About $turns turns',
      one: 'About 1 turn',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount gold / turn';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount science / turn';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Strengthens science cities and prepares the path to higher education.',
      'airfield':
          'A military airfield for aviation, reconnaissance, and modern force projection.',
      'apothecary': 'Early city health that helps maintain steady growth.',
      'aqueduct':
          'Delivers water, supporting growth and further city expansion.',
      'archive':
          'The first knowledge building, organizing records and supporting research.',
      'armory': 'A better recruitment and equipment center for troops.',
      'artisansGuild':
          'A production stage before the factory, based on crafts and workshops.',
      'assemblyPlant': 'An endgame industrial building for mass production.',
      'bank': 'Centralizes finance and significantly increases city income.',
      'barracks': 'Provides military infrastructure and additional defense.',
      'borderFort': 'Strengthens defense and visibility on empire borders.',
      'broadcastTower':
          'Strengthens empire influence, visibility, and communication.',
      'buildersGuild':
          'Gathers construction specialists, accelerating production and territorial growth.',
      'citadel': 'Late strategic defense for cities on important borders.',
      'conscriptionOffice':
          'Mobilizes the army and speeds preparation of new troops.',
      'court': 'Develops law, city policies, and civilian control.',
      'courthouse':
          'Stabilizes large or captured cities through legal administration.',
      'dryDock': 'A late naval port for larger warships.',
      'factory':
          'A later-game industrial building that grants a large production bonus.',
      'forge': 'Concentrates metalworking and greatly increases production.',
      'governorsOffice':
          'Strengthens city specialization and territorial management.',
      'granary': 'An early food building that stabilizes city growth.',
      'harborCustoms': 'A port office strengthening trade and coastal control.',
      'hospital': 'Late population infrastructure for long-term development.',
      'housing': 'Expands living space and lets the city control more tiles.',
      'laboratory': 'Support for late technology projects and modern science.',
      'lighthouse':
          'Strengthens the coastal economy through navigation and trade.',
      'mapRoom': 'Supports exploration, visibility, and expedition planning.',
      'marketplace': 'Develops urban trade and greatly increases gold income.',
      'masterWorkshop': 'A specialized workshop for production-focused cities.',
      'merchantHall': 'Organizes local trade and increases city income.',
      'ministries':
          'A limited empire building that strengthens administration and gold.',
      'monument': 'A symbol of city prestige, providing gold and defense.',
      'museum':
          'A prestigious empire building that strengthens city influence.',
      'navalAcademy': 'A naval military academy for specialized ports.',
      'observatory':
          'Links geography with science and supports advanced research.',
      'parliament': 'A limited civic building for a mature state.',
      'planningOffice':
          'Develops the city through planning, production, and territorial control.',
      'port': 'Opens the city to sea trade and coastal food.',
      'powerPlant':
          'Late energy infrastructure for strong industrial production.',
      'publicBaths': 'Improve stability and growth in larger cities.',
      'railDepot':
          'A rail depot improving logistics and mobility between cities.',
      'reactor':
          'A powerful endgame building requiring uranium and strong infrastructure.',
      'refinery': 'Processes oil for modern armies and late projects.',
      'shipyard': 'Develops fleets and production in port cities.',
      'siegeWorkshop':
          'Produces and maintains the support base for siege engines.',
      'stable': 'Supports breeding and logistics, adding food and production.',
      'steelworks': 'Heavy industry based on iron or coal.',
      'stonemason': 'Strengthens the city construction and defensive base.',
      'storehouse': 'Improves harvest storage and increases stored food.',
      'surveyorsOffice':
          'Eases border planning and increases city control range.',
      'townHall':
          'The city administration center, strengthening economy and territorial control.',
      'trainingGrounds':
          'Develops military training and improves city defense.',
      'university': 'A later science building for large, developed cities.',
      'walls': 'Early city defense against the first attacks.',
      'warCollege':
          'A military academy that strengthens army and general coordination.',
      'waterMill': 'Uses controlled river tiles to increase city food.',
      'workshop': 'A basic craft center that raises city production.',
      'worldFairGrounds':
          'A peaceful prestige project for a rich, developed city.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'A ranged unit that attacks from farther away but defends poorly in melee.',
      'catapult':
          'A siege engine with longer range, effective against fortifications.',
      'cavalry':
          'A mobile strike unit that quickly responds to weak points on the front.',
      'commander':
          'A general commands an army, leads reconnaissance, and can act faster than regular troops.',
      'fieldCannon': 'Modern field artillery for ranged bombardment.',
      'heavyInfantry':
          'Durable frontline infantry with high defense and solid attack.',
      'merchant':
          'Travels automatically between your cities along a trade route and can enter occupied friendly city centers.',
      'reconPlane':
          'A reconnaissance aircraft with long vision range and very high mobility.',
      'rifleman': 'A modern line infantry unit, steady in attack and defense.',
      'scout':
          'A fast reconnaissance unit for exploring the map and detecting threats.',
      'scoutShip':
          'A light ship for coastal reconnaissance and protecting early sea routes.',
      'settler':
          'Founds new cities and expands the empire, but needs protection on the road.',
      'spearman':
          'Early defensive infantry, good for covering cities and stopping charges.',
      'tank': 'A heavy armored unit with high strength and high mobility.',
      'warrior': 'A basic combat unit for city defense and melee fighting.',
      'warship': 'A strong combat ship for sea control and ranged bombardment.',
      'worker':
          'Improves tiles around cities, increasing food, production, and gold.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionWonderDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'centralBank':
          'A financial institution that boosts empire gold and grants an immediate treasury reserve.',
      'grandCathedral':
          'A civic and spiritual landmark that adds stability when supported by marble.',
      'grandExposition':
          'A late cultural showcase that turns global attention into gold and stability.',
      'greatLibrary':
          'A world center of written knowledge. Adds science across the empire and completes the current research when finished.',
      'greatWall':
          'A defensive megaproject that strengthens every city\'s ability to withstand attacks.',
      'hangingGardens':
          'A legendary garden complex that turns a river city into a food engine for the whole empire.',
      'imperialUniversity':
          'A prestigious campus that lifts science in every city.',
      'motherFactory':
          'A heavy industrial complex that boosts empire production and surges the host city forward when finished.',
      'nationalObservatory':
          'A mountain-facing observatory that advances late scientific output across the empire.',
      'petra':
          'A stone-carved trade wonder that makes a desert host city productive and wealthy.',
      'svalbardSeedVault':
          'A polar preservation site that improves food security and empire stability.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cityProductionSortLabel => 'Sort';

  @override
  String get cityBuildingSortRecommended => 'Recommended';

  @override
  String get cityBuildingSortFastestImpact => 'Fastest impact';

  @override
  String get cityBuildingSortBestReturn => 'Best return';

  @override
  String get cityBuildingSortGrowth => 'Growth';

  @override
  String get cityBuildingSortIndustry => 'Industry';

  @override
  String get cityBuildingSortScience => 'Science';

  @override
  String get cityBuildingSortDefenseMilitary => 'Defense / military';

  @override
  String get cityBuildingSortEconomy => 'Economy';

  @override
  String get technologyDetailsStatus => 'Status';

  @override
  String get technologyDetailsCost => 'Cost';

  @override
  String get technologyDetailsProgress => 'Progress';

  @override
  String get technologyDetailsPrerequisites => 'Requirements';

  @override
  String get technologyDetailsEffects => 'Effects';

  @override
  String get technologyDetailsNoEffects => 'No passive effects';

  @override
  String commonListOr(String first, String last) {
    return '$first or $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'None';

  @override
  String get buildingDetailsYieldImpact => 'City impact';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Technology: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Coastal access';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Resource: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield to city yield';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield per controlled river tile (max $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount city controlled tile limit';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% food stored after turn';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value food';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return '$value production';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return '$value gold';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return '$value defense';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return '$value science';
  }

  @override
  String get buildingDetailsNoYieldChange => 'No resource change';

  @override
  String get wonderDetailsStandingEffects => 'Standing effects';

  @override
  String get wonderDetailsCompletionEffects => 'Completion effects';

  @override
  String get wonderDetailsNoStandingEffects => 'No standing effects';

  @override
  String get wonderDetailsNoCompletionEffects => 'No completion effects';

  @override
  String get wonderDetailsRequirementAdjacentRiver => 'Adjacent river';

  @override
  String get wonderDetailsRequirementAdjacentMountain => 'Adjacent mountain';

  @override
  String wonderDetailsRequirementTerrain(String terrain) {
    return 'Terrain: $terrain';
  }

  @override
  String wonderDetailsEmpireFlatYieldEffect(String yield) {
    return '$yield in every city';
  }

  @override
  String wonderDetailsHostCityFlatYieldEffect(String yield) {
    return '$yield in the host city';
  }

  @override
  String wonderDetailsEmpireScienceEffect(String amount) {
    return '$amount science in every city';
  }

  @override
  String wonderDetailsEmpireGoldMultiplierEffect(String percent) {
    return '$percent empire gold';
  }

  @override
  String wonderDetailsEmpireProductionMultiplierEffect(String percent) {
    return '$percent empire production';
  }

  @override
  String wonderDetailsStabilityEffect(String amount) {
    return '$amount stability';
  }

  @override
  String get wonderDetailsGrantFreeTechnology =>
      'Completes the active research';

  @override
  String wonderDetailsProductionBurst(int amount) {
    return '+$amount production overflow in the host city';
  }

  @override
  String wonderDetailsGrantGold(int amount) {
    return '+$amount gold';
  }

  @override
  String unitSelectionMovementSubtitle(String movement) {
    return 'Move $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Turn skipped',
      'other': 'Order active',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify': 'Hold position until cancelled.',
      'cancelFirst': 'Cancel the current order first.',
      'noTarget': 'No targets in range.',
      'waiting': 'Waiting for the current action to finish.',
      'other': 'Order unavailable.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Production',
      'economy': 'Economy',
      'buildings': 'Buildings',
      'artifacts': 'Artifacts',
      'objectives': 'Goals',
      'tiles': 'Work tiles',
      'expand': 'Expand',
      'improve': 'Improve',
      'road': 'Road',
      'assign': 'Assign',
      'automate': 'Auto work',
      'explore': 'Explore',
      'trade': 'Trade',
      'travel': 'Travel',
      'stop': 'Stop',
      'excavate': 'Dig',
      'store': 'Store',
      'units': 'Units',
      'undoSkip': 'Undo skip',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'More';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return 'Move $movement • HP $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Healing · +$amount HP/turn';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'Hold position and recover $amount HP per turn until fully healed.';
  }

  @override
  String get endTurnSupplyRisk => 'Wounded units out of supply';

  @override
  String get endTurnSupplyHelp =>
      'These units heal more slowly while fortified. Select a unit to check its route back to supply.';

  @override
  String get endTurnCombinedRisk => 'Before ending the turn';

  @override
  String get supplyRecoveryTitle => 'Resupply';

  @override
  String get supplyRecoveryPreview => 'Preview route to supply';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Turns · $turns   Movement · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Fortified healing · +$here → +$there HP/turn';
  }

  @override
  String get supplyRecoveryNone => 'No safe route through visible tiles.';

  @override
  String get supplyRecoveryBlocked =>
      'Movement is unavailable or the unit already has orders.';

  @override
  String get supplyRecoveryChanged =>
      'The route has changed. Select the unit again.';

  @override
  String get supplyRecoveryHint =>
      'Before each turn’s move, the unit checks the route and stops if it is unsafe or the destination loses supply.';

  @override
  String get supplyReturnStopped => 'Return to supply halted';

  @override
  String get supplyReturnStoppedHelp =>
      'Select a unit to preview another route. The unit waits for your order.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Part of the route went out of sight.',
      'occupied': 'A tile on the route was occupied.',
      'blockade': 'A blockade cut off the route.',
      'threatenedRoad': 'Enemy forces threatened a supply road.',
      'enemyRange': 'Part of the route came within enemy attack range.',
      'supplyLost': 'The destination lost its supply.',
      'routeUnavailable': 'The unit could no longer follow the route.',
      'other': 'The unit could no longer follow the route.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Find another route to supply';

  @override
  String get supplyReturnGuard => 'Return monitored each turn';

  @override
  String unitSupplyLost(int count) {
    return 'Supply lost · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Supply restored · $count';
  }

  @override
  String get workerBypassPlan => 'Plan bypass';

  @override
  String get workerRoadRoutes => 'Plan route';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Bypass ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Units resupplied · $count';
  }

  @override
  String get workerBypassChange => 'Change bypass';

  @override
  String get workerBypassReplace => 'Confirm new route';

  @override
  String get workerBypassCurrent => 'Current route';

  @override
  String get workerBypassAlternative => 'Alternative route';

  @override
  String get turnBypassTitle => 'Bypass construction';

  @override
  String get turnBypassHelp =>
      'Select a worker to inspect the road. Closing this window keeps all current orders.';

  @override
  String get turnBypassStop => 'Stop construction';

  @override
  String get turnBypassStopConfirm =>
      'Stop building this bypass? Completed segments will remain. Progress on the unfinished segment will be lost.';

  @override
  String get turnBypassKeep => 'Keep building';

  @override
  String get turnBypassPreview => 'Preview alternative';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Part of the route went out of sight.',
      'occupied': 'A tile on the route was occupied.',
      'blockade': 'A blockade cut the road.',
      'enemyRange': 'The route came within enemy attack range.',
      'anchorLost': 'The supplying city was lost.',
      'routeUnavailable': 'The worker could no longer follow the route.',
      'displaced': 'The worker was forced off the construction site.',
      'other': 'The worker could no longer follow the route.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Bypass stopped · target ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Preview route to original target';

  @override
  String get turnBypassUnavailable => 'No safe bypass is available from here.';

  @override
  String get turnBypassNoMoves =>
      'The worker needs movement to start a new route.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'Construction is on track.',
      'unsafe': 'The remaining route may be unsafe.',
      'unneeded': 'The bypass no longer improves the supply network.',
      'betterRoute': 'A better bypass is available.',
      'interrupted': 'Construction stopped before the bypass was complete.',
      'other':
          'The route could not be checked. Select the worker to try again.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Bypass construction';

  @override
  String get workerBypassConfirm => 'Build bypass';

  @override
  String get workerBypassSafety =>
      'The forecast assumes units and blockades stay in place. The worker stops if the route becomes unsafe. Supply is shown before the map limit.';

  @override
  String get supplyBypassFind => 'Find a bypass';

  @override
  String get supplyBypassMore => 'Check more workers';

  @override
  String get supplyBypassWorkers => 'Choose a worker to preview the route';

  @override
  String get supplyBypassUnavailable =>
      'No safe bypass found. Scout around the blockade and position a worker near a connected road.';

  @override
  String get supplyBypassChanged =>
      'Could not verify the bypass. Check the network and try again.';

  @override
  String get supplyBypassNoWorkers =>
      'No free worker with movement left this turn.';

  @override
  String get supplyDisruptions => 'Supply disruptions';

  @override
  String get supplyPathBlockades => 'Blockades on this route';

  @override
  String get supplyDispatch => 'Dispatch road';

  @override
  String get supplyOtherBlockades => 'Other blockades';

  @override
  String get supplyCutUnits => 'Cut-off units';

  @override
  String get supplyDisconnectedRoads => 'Disconnected roads';

  @override
  String get supplyThreatenedRoads => 'Threatened roads';

  @override
  String get supplyClearHint =>
      'Clear the marked blockades to reopen this route, or move the unit back into supply.';

  @override
  String get supplyThreatHint =>
      'These roads still deliver supplies. Guard them against nearby enemies.';

  @override
  String get supplyDetourHint =>
      'Clear the blockade to reopen the road. A bypass can restore deliveries to cut-off units.';

  @override
  String get supplyMapTitle => 'Supply';

  @override
  String get supplyMapShow => 'Show supply on map';

  @override
  String get supplyMapHide => 'Hide supply on map';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'City',
      'road': 'Road',
      'blockade': 'Blockade',
      'threat': 'Threat',
      'other': 'Destination',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'City supply',
      'road': 'Road supply',
      'none': 'Out of supply',
      'lost': 'Supply lost',
      'restored': 'Supply restored',
      'other': 'Supply unknown',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'City supply',
      'road': 'Road supply',
      'cut': 'Supply cut off by an enemy blockade',
      'noRoad': 'Supply needs one of your open roads next to the city center',
      'outOfRange': 'Out of supply range',
      'other': 'Out of supply range',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Hex ($col, $row) · Distance $distance · Range $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'While fortified · +$amount HP/turn';
  }

  @override
  String get unitDetailsMovement => 'Movement';

  @override
  String get unitDetailsCombat => 'Combat';

  @override
  String get unitDetailsPace => 'Pace';

  @override
  String get visualCurrentLabel => 'Now';

  @override
  String get visualAfterLabel => 'After change';

  @override
  String get eventCombatStatAttack => 'attack';

  @override
  String get eventCombatStatDefense => 'defense';

  @override
  String get eventCombatStatHp => 'HP';

  @override
  String get eventCombatStatRange => 'range';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Food deposited per turn',
      'tileLimit': 'Controlled tile limit',
      'base': 'Base',
      'effective': 'With technology',
      'upkeep': 'Base upkeep / turn',
      'supplyUsed': 'Supply in use (excluding this queue)',
      'supplyCost': 'Supply cost',
      'resourceOptions': 'Strategic resource alternatives',
      'riverApplications': 'Applied river tiles',
      'movement': 'Movement points / turn',
      'other': 'Base',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'No controller',
      'contested': 'Contested',
      'holding': 'Holding',
      'completed': 'Completed',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Undisclosed participant';

  @override
  String diplomacyRelationScore(int score) {
    return 'Relations: $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Relation change: $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Expires on turn $turn';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Created: turn $created · Expires: turn $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Contacts',
      'replies': 'Needs reply',
      'wars': 'At war',
      'treaties': 'Treaties',
      'trade': 'Trade deals',
      'search': 'Find a contact',
      'clear': 'Clear search',
      'empty': 'No matching contacts',
      'back': 'Back to negotiations',
      'due': 'Replies due',
      'next': 'First expiry',
      'free': 'No gold payment',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'War ends trade and clears proposals and messages between you. Mutual contacts may turn against you.',
      'gift': 'The gold transfers immediately.',
      'friendship': 'If accepted, relations become friendly.',
      'truce':
          'If accepted, a temporary truce begins and you pay the offered gold.',
      'message':
          'The other player can reply. Their response may change relations.',
      'needConflict': 'A truce requires hostility or war.',
      'needPeace':
          'Friendship requires neutral or hostile relations or a truce.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return 'Declare war on $name?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'You receive $gold gold if you accept.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'You pay $gold gold if they accept.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutral';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'A temporary truce begins. Both sides cancel planned attacks against each other.',
      'friendship':
          'Relations become friendly. Both sides cancel planned attacks against each other.',
      'decline': 'Relations worsen. No gold changes hands.',
      'conciliatory': 'Relations improve markedly.',
      'neutral': 'Relations improve slightly.',
      'evasive': 'Relations worsen.',
      'aggressive': 'Relations worsen sharply.',
      'withdrawal':
          'A conciliatory reply promises to keep all your units more than 2 tiles from their cities. Breaking the promise harms relations.',
      'later': 'You can reply in Diplomacy until the deadline.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Units per turn: $amount · Gold per turn: $gold · Turns remaining: $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'Awaiting response';

  @override
  String get cityStoredArtifacts => 'Stored artifacts';

  @override
  String get cityArtifactContribution => 'Artifact contribution to this city';

  @override
  String get commonEmpire => 'Empire';

  @override
  String get globalHudCloseEmpire => 'Close empire';

  @override
  String get unitsSection => 'Units';

  @override
  String get commonCities => 'Cities';

  @override
  String get empireReturn => 'Return to empire';

  @override
  String get empirePriorities => 'Priorities';

  @override
  String get empireNoPriorities => 'Nothing needs attention in this report.';

  @override
  String get empireMorePriorities => 'More priorities';

  @override
  String get empireFewerPriorities => 'Show fewer';

  @override
  String get empireCommitments => 'Commitments';

  @override
  String get saferRouteFind => 'Find a safer route';

  @override
  String get saferRouteTitle => 'Compare routes';

  @override
  String get saferRouteCurrent => 'Current order';

  @override
  String get saferRouteProposed => 'Proposed route';

  @override
  String get saferRouteChanged =>
      'The destination will change. The unit will stop at the new destination.';

  @override
  String get saferRouteSame =>
      'The route will change, but the destination stays the same.';

  @override
  String get saferRouteTrade => 'The trade route will serve a different city.';

  @override
  String get saferRouteLower => 'No known risks at planned stops';

  @override
  String get saferRouteNone =>
      'No safer route found among nearby visible tiles. Your order is unchanged.';

  @override
  String get saferRouteMerchantNone =>
      'No safe direct journey to another city is available. The merchant’s order is unchanged.';

  @override
  String get saferRouteConfirm => 'Change order';

  @override
  String get saferRouteBack => 'Back';

  @override
  String get saferRouteInfo =>
      'Compare the remaining travel time and movement cost. The assessment covers visible threats and active promises.';

  @override
  String get saferRouteChangeTarget => 'Change destination';

  @override
  String get saferRouteMapKey => 'Current and proposed destinations';

  @override
  String get routePrioritySafety => 'Safety';

  @override
  String get routePrioritySpeed => 'Speed';

  @override
  String get routePriorityCost => 'Movement cost';

  @override
  String get routePriorityLabel => 'Priority';

  @override
  String get routePriorityHint =>
      'Safety favors routes with fewer stops in or next to withdrawal zones or just outside enemy range.';

  @override
  String routeNearDanger(int count) {
    return 'Stops near danger · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Tiles from original destination · $count';
  }

  @override
  String get routeSameTarget => 'Same destination';

  @override
  String routeSelected(int number) {
    return 'Selected route $number';
  }

  @override
  String get routeRecommended => 'Recommended';

  @override
  String routeAlternatives(int count) {
    return 'Alternatives · $count';
  }

  @override
  String get routeShowMap => 'Preview on map';

  @override
  String get routeMapAdd => 'Add route';

  @override
  String get routeMapRemove => 'Remove second route';

  @override
  String routeMapSwap(int number) {
    return 'Select route $number';
  }

  @override
  String routeMapNumber(int number) {
    return 'Route $number';
  }

  @override
  String get routeMapShared => 'Shared segment';

  @override
  String get routeMapEqual => 'Same time';

  @override
  String get routeMapClear => 'No known danger';

  @override
  String get routeMapNearby => 'Near danger';

  @override
  String get routeMapBoth => 'Both routes';

  @override
  String get routeMapNextComparison => 'Next comparison route';

  @override
  String get routeMapPreviousComparison => 'Previous comparison route';

  @override
  String get routeMapBack => 'Compare';

  @override
  String get routeMapThreat => 'Enemy range';

  @override
  String get routeMapWithdrawal => 'Withdrawal zone';

  @override
  String get routeMapAll => 'Entire route';

  @override
  String routeMapStop(int number, int total) {
    return 'Stop $number of $total';
  }

  @override
  String get routeMapNext => 'Next stop';

  @override
  String get routeMapPrevious => 'Previous stop';

  @override
  String get routeMapNextRoute => 'Next route';

  @override
  String get routeMapPreviousRoute => 'Previous route';

  @override
  String get routeMapMerchant => 'Only the destination is known.';

  @override
  String get routeMapTurns => 'Numbers indicate arrival turns.';

  @override
  String get routeMapDestination => 'Destination';

  @override
  String get routeTimeline => 'Timeline';

  @override
  String get routeTimelineEvents => 'Key events';

  @override
  String get routeTimelineDanger => 'First danger';

  @override
  String get routeTimelineClear => 'Clear of danger';

  @override
  String get routeTimelineDeadline => 'Withdrawal deadline';

  @override
  String get routeTimelineArrival => 'Arrival';

  @override
  String get routeTimelineDeparture => 'Leaving the withdrawal zone';

  @override
  String get routeTimelinePast => 'Past turn';

  @override
  String get routeTimelinePlay => 'Play simulation';

  @override
  String get routeTimelinePause => 'Pause simulation';

  @override
  String get routeTimelineRestart => 'Replay simulation';

  @override
  String get routeTimelineNext => 'Next turn';

  @override
  String get routeTimelinePrevious => 'Previous turn';

  @override
  String get routeTimelineBack => 'Back to routes';

  @override
  String routeTimelineTurn(int turn) {
    return 'End of turn $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Clear of danger on turn $turn';
  }

  @override
  String get routeTimelineAvoided => 'Avoids the withdrawal zone';

  @override
  String get routeTimelineOutside => 'Outside known danger';

  @override
  String routeTimelineMargin(String duration) {
    return 'Buffer · $duration';
  }

  @override
  String get routeTimelineTight => 'No time to spare';

  @override
  String routeTimelineLate(String duration) {
    return 'Late by $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · due on turn $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Tile ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Routes at risk';

  @override
  String get turnRouteRiskHelp =>
      'A planned stop could put a unit in enemy range or break a withdrawal promise. Select a unit to review its route on the map.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · planned stop on turn $turn · withdrawal due on turn $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · destination on turn $turn · withdrawal due on turn $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Keep units more than 2 tiles from these cities to avoid harming relations. Select a unit to locate it on the map.';

  @override
  String get endTurnAnyway => 'End turn anyway';

  @override
  String get endTurnPlannedStop => 'Planned stop';

  @override
  String get empireWithdrawalRisk => 'Promise at risk';

  @override
  String get empireWithdrawalRule =>
      'From the due turn onward, keep all units more than 2 tiles from the other party’s cities. Warnings cover visible cities only.';

  @override
  String get empireWithdrawalClear =>
      'No units near visible cities covered by a promise.';

  @override
  String get empirePromiseActive => 'In force';

  @override
  String get empireByPartner => 'By partner';

  @override
  String get empireExposure => 'In enemy range';

  @override
  String get empireExposureHint =>
      'Visible hostile units can reach these locations with an attack. Select a city or unit to inspect it on the map.';

  @override
  String get empireTreasuryNegative => 'Treasury in deficit';

  @override
  String get empireTreasuryRisk => 'Deficit projected within 3 turns';

  @override
  String get empireResourceShortage => 'Resource shortages';

  @override
  String get empireStatsTitle => 'Empire status';

  @override
  String get empireStatsSubtitle =>
      'A quick read of readiness, composition, and city growth';

  @override
  String get empireStatsReadinessTitle => 'Unit readiness';

  @override
  String get empireStatsUnitCompositionTitle => 'Unit composition';

  @override
  String get empireStatsCityComparisonTitle => 'City comparison';

  @override
  String get empireStatsOrders => 'With orders';

  @override
  String get empireStatsNoMovement => 'No movement';

  @override
  String get empireStatsAveragePopulation => 'Avg. pop.';

  @override
  String get empireStatsTotalBuildings => 'Buildings';

  @override
  String get empireStatsStoredArtifacts => 'Artifacts';

  @override
  String get empireStatsTerritory => 'Territory';

  @override
  String get empireStatsCitiesProducing => 'Production';

  @override
  String get empireStatsOther => 'Other';

  @override
  String get empireStatsEmptyUnits => 'No units to analyze';

  @override
  String get empireStatsEmptyCities => 'No cities to analyze';

  @override
  String get empireStatsMetricPopulation => 'Pop.';

  @override
  String get empireStatsMetricProduction => 'Prod.';

  @override
  String get empireStatsMetricFood => 'Food';

  @override
  String get empireStatsMetricGold => 'Gold';

  @override
  String get empireUnitsEmptyTitle => 'No units';

  @override
  String get empireUnitsEmptyBody =>
      'New units will appear here after city production or event recruitment.';

  @override
  String get empireCitiesEmptyTitle => 'No cities';

  @override
  String get empireCitiesEmptyBody =>
      'Found your first city with a settler to unlock production, science, and empire borders.';

  @override
  String get empireShowUnitTooltip => 'Show unit on the map';

  @override
  String get empireShowCityTooltip => 'Show city on the map';

  @override
  String get empireNoFoodDeposit => 'No food added to stores';

  @override
  String get empireChooseProduction => 'Choose production';

  @override
  String get empireCityGrowth => 'Growth (food/turn)';

  @override
  String get empireSearchUnits => 'Find by name or unit type';

  @override
  String get empireNoMatchingUnits => 'No matching units';

  @override
  String get empireAllUnits => 'All units';

  @override
  String get empireUnitStatus => 'Unit status';

  @override
  String get empireGoldSources => 'Income and expenses';

  @override
  String get empireRoadNetwork => 'Road network';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold gold/turn · +$supply supply';
  }

  @override
  String get empireRoadIsolated => 'No connection';

  @override
  String empireRoadBlockades(int count) {
    return 'Blockades · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Show blockade at $col, $row';
  }

  @override
  String get empireRoadLegend =>
      'Link your cities with your own roads. Gold lines mark the network. Red bars mark roads blocked by enemy troops. Each city earns one bonus. Supply is shown before the map limit.';

  @override
  String get empireGoldBalance => 'Gold per turn';

  @override
  String get empireReviewCities => 'Cities to review';

  @override
  String get empireNoCityIssues => 'No cities need review.';

  @override
  String get empireNoProductionOutput => 'No production per turn';

  @override
  String get empireGoldNet => 'Net balance';

  @override
  String get empireStabilityResearch => 'Stability research';

  @override
  String get empireStabilityTruce => 'Truce talks';

  @override
  String get empireStabilityCityChoice =>
      'Choose a city to see what you can build.';

  @override
  String get empireStabilityApplied => 'Stability used for current city yields';

  @override
  String get empireStabilityAdvice => 'How to maintain stability';

  @override
  String get empireStabilityForecast => 'Stability forecast';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content': 'At this level, each city would store more food.',
      'stable': 'This level leaves city yields unchanged.',
      'strained':
          'At this level, cities would earn less gold and store no new food.',
      'unrest':
          'At this level, cities would earn less gold, produce less and store no new food.',
      'other': 'The effect of this level on city yields is unknown.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war': 'Consider a truce. War weariness falls once all wars end.',
      'peace': 'In peacetime, war weariness falls automatically each turn.',
      'frontier':
          'Settle near your core city. Keep each city’s territory connected.',
      'conqueredCities':
          'Conquered cities cost extra stability. Strengthen order before your next conquest.',
      'empireSize':
          'Each additional city costs stability. Develop existing cities before expanding.',
      'population':
          'Large cities cost stability. Build structures that improve order.',
      'hegemonyPressure':
          'You control a large share of the land. Postpone further expansion.',
      'relativeStanding':
          'Controlling more than an equal share of land costs stability. Improve order to offset it.',
      'buildings': 'Build a town hall or monument if available.',
      'luxuries':
          'Claim a tile with a new type of luxury. Extra copies give no stability bonus.',
      'research': 'Check whether you can research Law or Administration.',
      'other': 'Check which costs reduce stability the most.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Find a city';

  @override
  String get empireNoMatchingCities => 'No matching cities';

  @override
  String get empireSortAscending => 'Sort lowest first';

  @override
  String get empireSortDescending => 'Sort highest first';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Loading empire overview',
      'failed': 'The empire overview could not be loaded.',
      'ready': 'Ready',
      'population': 'Population',
      'science': 'Science',
      'defense': 'Defense',
      'producing': 'Producing',
      'idle': 'Idle',
      'readyUnits': 'Ready units',
      'idleCities': 'Cities without production',
      'fortified': 'Fortified',
      'autoExploring': 'Auto exploration',
      'autoWorking': 'Automated work',
      'building': 'Construction',
      'working': 'Working',
      'enRoute': 'En route',
      'founding': 'Founding a city',
      'excavating': 'Excavating',
      'other': 'Empire',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Relation history',
      'loading': 'Loading relation history',
      'retry': 'Try again',
      'empty': 'No recorded changes.',
      'earlier': 'Earlier changes',
      'changes': 'Show changes',
      'score': 'Score',
      'other': 'Relation history',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Recorded adjustment',
      'unitAttack': 'Unit attack',
      'cityAttack': 'City attack',
      'declarationOfWar': 'Declaration of war',
      'warmongerPenalty': 'Warmonger penalty',
      'proposalAccepted': 'Proposal accepted',
      'proposalRejected': 'Proposal rejected',
      'messageResponse': 'Message response',
      'commonEnemyCooperation': 'Common enemy cooperation',
      'goldGift': 'Gold gift',
      'promiseBroken': 'Broken promise',
      'other': 'Recorded adjustment',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Turn $turn · change $delta · score $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Turns $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatic request',
      'minimize': 'Minimize',
      'later': 'Later',
      'expired': 'Response window closed',
      'other': 'Diplomatic request',
    });
    return '$_temp0';
  }

  @override
  String diplomacyNoticeCount(int count) {
    return 'Diplomacy ($count)';
  }

  @override
  String diplomacyEventText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatic news',
      'contact': 'You have established contact with this civilization.',
      'accepted': 'Proposal accepted',
      'rejected': 'Proposal rejected',
      'expired': 'Proposal expired',
      'promiseBroken': 'Promise broken',
      'close': 'Close',
      'truceExpired': 'Truce expired',
      'other': 'Diplomatic news',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Promise due: turn $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Received: turn $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Your next goal',
      'threat': 'Territorial pressure',
      'other': 'Your next goal',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'No applicable victory goal.',
      'conquest': 'Eliminate the remaining opponents.',
      'expandTerritory': 'Additional passable hexes to control: $remaining.',
      'holdTerritory': 'Consecutive turns to hold control: $remaining.',
      'collectArtifacts':
          'Additional distinct artifact types to store: $remaining.',
      'holdArtifacts': 'Consecutive turns to keep the collection: $remaining.',
      'awaitScore': 'Turns until score resolution: $remaining.',
      'ready': 'The threshold and hold requirement are satisfied.',
      'other': 'No applicable victory goal.',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceThreat(
    String level,
    String player,
    int hexes,
    int turns,
  ) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'approaching':
          '$player is approaching the control threshold. Additional hexes: $hexes.',
      'holding':
          '$player is holding the control threshold. Break their control within $turns turns.',
      'imminent':
          '$player poses an imminent domination threat. Remaining hold turns: $turns.',
      'other':
          '$player is approaching the control threshold. Additional hexes: $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Loading trade offers',
      'retry': 'Try again',
      'war': 'Trade is unavailable during war.',
      'noPurchases': 'No resources available to purchase.',
      'noExchanges': 'No resource exchanges available.',
      'exchange': 'Resource exchange',
      'other': 'Resource exchange',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return 'Offer $offered for $requested';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'This partner does not currently offer $resourceName. Choose another partner or resource.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Maximum payment: $gold gold per turn';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Your selection',
      'resources': 'Resources and goals',
      'menu': 'Game menu',
      'orders': 'Unit orders',
      'research': 'Research',
      'city': 'Cities and production',
      'nextAction': 'Next action',
      'endTurn': 'End your turn',
      'other': 'Your selection',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Select a unit or city to see its actions. Long press a hex, or use Inspect, to choose among its units, city and terrain.',
      'resources':
          'Open a resource in the top bar to inspect its breakdown. The goals panel shows the victory conditions and your current progress.',
      'menu':
          'Use the top-left menu to save a local game, open diplomacy, change map layers or adjust settings. The icons on the left open goals, research and your empire.',
      'orders':
          'Choose a tile to preview the route. Select it again or use Confirm move to start moving. To cancel the preview, use Cancel or Esc.',
      'research':
          'Open research to browse technologies, requirements and recommendations. Choose an available technology when research needs your attention.',
      'city':
          'Select one of your cities to inspect its economy and production. Choose from the available projects and review their costs before confirming.',
      'nextAction':
          'Use the turn button to find the next unit, city or research decision. Select the counter to see all pending actions.',
      'endTurn':
          'When you are ready, use the turn button. It ends your turn or submits your orders for simultaneous resolution. You can reopen this guide with the help button.',
      'other':
          'Select one of your units or cities. The selection panel shows its details and available actions.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Open first-turn guide',
      'minimize': 'Minimize guide',
      'previous': 'Previous',
      'next': 'Next',
      'done': 'Finish',
      'skip': 'Skip guide',
      'disable': 'Turn off guide',
      'other': 'Open first-turn guide',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Road',
      'title': 'Activity log',
      'close': 'Close activity log',
      'loading': 'Loading activity…',
      'failed': 'Activity could not be loaded.',
      'empty': 'No recorded activity in this category.',
      'earlier': 'Earlier activity',
      'all': 'All',
      'combat': 'Combat',
      'city': 'Cities',
      'diplomacy': 'Diplomacy',
      'technology': 'Technology',
      'artifactExcavationStarted': 'Excavation started',
      'artifactCarried': 'Artifact picked up',
      'artifactStored': 'Artifact stored',
      'other': 'Other',
      'timeline': 'Activity by turn',
      'details': 'Details',
      'focus': 'Show recorded location',
      'truncated': 'Only the most recent activity is retained.',
      'partial': 'Earlier activity is unavailable for this save.',
      'production': 'Refunded production',
      'delta': 'Relation change',
      'score': 'Relation score',
      'expires': 'Expires on turn',
      'net': 'Stability balance',
      'holdTurns': 'Turns held',
      'requiredHoldTurns': 'Required turns',
      'victoryPoints': 'Victory points',
      'goldPerTurn': 'Gold per turn',
      'controlPercent': 'Territory control (%)',
      'requiredControlPercent': 'Required control (%)',
      'unknownPlayer': 'Unknown participant',
      'accepted': 'Accepted',
      'rejected': 'Rejected',
      'combatResolved': 'Combat resolved',
      'unitKilled': 'Unit defeated',
      'unitRetreated': 'Unit retreated',
      'cityFounded': 'City founded',
      'cityBuiltBuilding': 'Building completed',
      'cityProducedUnit': 'Unit produced',
      'cityBuiltWonder': 'Wonder completed',
      'wonderProductionRefunded': 'Wonder production refunded',
      'cityClaimedHex': 'City expanded',
      'cityCaptured': 'City captured',
      'cityDestroyed': 'City destroyed',
      'workerCompletedJob': 'Worker job completed',
      'technologyResearched': 'Technology discovered',
      'diplomaticScoreChanged': 'Diplomatic relations changed',
      'diplomaticProposalSent': 'Diplomatic proposal sent',
      'diplomaticProposalResponded': 'Diplomatic proposal answered',
      'diplomaticProposalExpired': 'Diplomatic proposal expired',
      'diplomaticMessageSent': 'Diplomatic message sent',
      'diplomaticMessageResponded': 'Diplomatic message answered',
      'diplomaticPromiseBroken': 'Diplomatic promise broken',
      'diplomaticRelationChanged': 'Diplomatic status changed',
      'stabilityBandChanged': 'Stability changed',
      'mapObjectiveSecured': 'Map objective secured',
      'dominationThresholdReached': 'Domination threshold reached',
      'matchEnded': 'Match ended',
      'allPlayersSubmitted': 'All turns submitted',
      'playerTimedOut': 'Turn timed out',
      'playerKicked': 'Participant removed',
      'playerResigned': 'Participant resigned',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Turn $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Quickplay',
      'publicBrowse': 'Browse public matches',
      'publicHost': 'Host a public match',
      'privateHost': 'Host a private match',
      'privateJoin': 'Join a private match',
      'other': 'Quickplay',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Multiplayer mode',
      'name': 'Match name',
      'publicEmpty': 'No public matches are available.',
      'publicTitle': 'Public matches',
      'more': 'More matches',
      'code': 'Invitation code',
      'joinPrivate': 'Join with invitation',
      'copy': 'Copy invitation',
      'copied': 'Invitation copied.',
      'copyFailed': 'Could not copy the invitation.',
      'inviteIntro': 'Share this code with your friends.',
      'quickWait':
          'Waiting for players. The match starts automatically when everyone is connected.',
      'quickJoin': 'Find a match',
      'quickPreferred': 'Your preferred civilization is used when available.',
      'unnamed': 'Public match',
      'privateDenied':
          'The invitation is invalid or this lobby is no longer available.',
      'full': 'The lobby is full. Refresh the list.',
      'other': 'Public matches',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return '$occupied / $total players';
  }

  @override
  String get onlineReferenceHelp =>
      'Online reference: sign in to the same account and server to resume or replay.';

  @override
  String get onlineReferenceCompleted => 'Online match reference is ready.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Sign in to the matching account and server before importing this online reference.';

  @override
  String get turnActionButtonLabel => 'Action';

  @override
  String get endTurnButtonLabel => 'End turn';

  @override
  String get waitingTurnButtonLabel => 'Waiting';

  @override
  String get waitingForPlayersTooltip => 'Waiting for other players';

  @override
  String submitTurnTooltip(int turn) {
    return 'Submit readiness on turn $turn';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'End turn $turn';
  }

  @override
  String get nextActionTooltip => 'Go to the next action';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Go to the next action ($count left)';
  }

  @override
  String get turnActionListTooltip => 'Choose an action from the list';

  @override
  String get turnActionUnitKind => 'Unit';

  @override
  String get turnActionCityProductionKind => 'City';

  @override
  String get turnActionResearchKind => 'Research';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return '$cityName production';
  }

  @override
  String get turnActionResearchLabel => 'Choose research';

  @override
  String get turnWorkLoadingTooltip => 'Loading turn actions';

  @override
  String get bottomToolbarResolvingTurn => 'Resolving turn';

  @override
  String get armyTitle => 'Army';

  @override
  String get armyEmpty => 'This army has no troops.';

  @override
  String get armyUndisclosed => 'Army composition is undisclosed.';

  @override
  String get armyUnknownTroop => 'Unknown troop';

  @override
  String get armyClose => 'Return to unit';

  @override
  String armyDetachTroop(String troop) {
    return 'Detach $troop';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop: $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Trade route',
      'travelTitle': 'Travel to a city',
      'routeInstruction':
          'Choose your destination city on the map or below. The merchant returns to the starting city automatically after arrival.',
      'travelInstruction':
          'Choose your destination city on the map or below. This journey ends at its city center.',
      'cancelRoute': 'Cancel route selection',
      'cancelTravel': 'Cancel journey selection',
      'empty': 'No reachable destination cities.',
      'cancelRouteOrder': 'Cancel trade route',
      'cancelTravelOrder': 'Cancel current journey',
      'sortName': 'City name',
      'sortTime': 'Travel time',
      'sortCost': 'Movement cost',
      'other': 'Merchant',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'This unit is working.',
      'fortified': 'Cancel fortification first.',
      'routeConflict': 'Cancel the current trade route first.',
      'merchantNotInCity':
          'Start the trade route from one of your city centers.',
      'noDestination': 'There is no other destination city.',
      'noPath': 'No route to a destination city.',
      'matchFinished': 'The match has ended.',
      'turnPlayerNotActive': 'Wait for your turn.',
      'stateRevisionOverflow': 'This action is unavailable.',
      'other': 'This action is unavailable.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points movement points';
  }

  @override
  String merchantDestinationCostCompact(String points) {
    return '$points MP';
  }

  @override
  String merchantDestinationEta(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'New proposal';

  @override
  String get diplomacyIncomingMessageTitle => 'New dispatch';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'From: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Civilization encountered';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'The civilization of $civilizationName has appeared on the horizon. A new neighbor, rival, or future ally is now part of your world.';
  }

  @override
  String get diplomacyNoticeOk => 'OK';

  @override
  String get diplomacyHideEncounters => 'Hide encounters this game';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Casimir III the Great',
      'ukraine': 'Yaroslav the Wise',
      'germany': 'Otto von Bismarck',
      'france': 'Napoleon Bonaparte',
      'unitedKingdom': 'Queen Victoria',
      'italy': 'Julius Caesar',
      'spain': 'Isabella I',
      'netherlands': 'William of Orange',
      'sweden': 'Gustavus Adolphus',
      'russia': 'Catherine the Great',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong the Great',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Henry the Navigator',
      'india': 'Ashoka',
      'brazil': 'Pedro II',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juarez',
      'turkey': 'Suleiman the Magnificent',
      'saudiArabia': 'Ibn Saud',
      'egypt': 'Hatshepsut',
      'greece': 'Pericles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyProposalOffer(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'truce': 'Truce proposal',
      'friendship': 'Friendship proposal',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities': 'Too many troops are positioned near my cities.',
      'citiesTooClose': 'You are founding cities too close to my borders.',
      'blockedRoutes': 'Your units are blocking my routes.',
      'withdrawScouts': 'Please withdraw your scouts from my territory.',
      'avoidEscalation': 'Our civilizations should avoid further escalation.',
      'commonEnemy': 'A common enemy threatens us both.',
      'expansionProvocation': 'Your expansion is seen as a provocation.',
      'peacefulPraise': 'We value the peaceful relations between our peoples.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '1 turn',
      zero: '0 turns',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Ready';

  @override
  String get turnEtaNoProgress => 'no progress';

  @override
  String get technologyUnlockEffect => 'Effect';

  @override
  String get technologyButtonResearched => 'RESEARCHED';

  @override
  String get technologyButtonActive => 'ACTIVE';

  @override
  String get technologyButtonResearch => 'RESEARCH';

  @override
  String get technologyButtonLocked => 'LOCKED';

  @override
  String get technologyTreeTitle => 'TECHNOLOGY TREE';

  @override
  String get technologyRecommendationsTitle => 'Recommended research';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Show tree ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Why now';

  @override
  String get technologyFullTreeTitle => 'Full technology tree';

  @override
  String get technologyRecommendationsBackAction => 'Recommendations';

  @override
  String get technologyPrerequisitesNone => 'None';

  @override
  String get technologyStateCompleted => 'Completed';

  @override
  String get technologyStateInProgress => 'In progress';

  @override
  String get technologyStateAvailable => 'Available';

  @override
  String get technologyDetailsUnlocks => 'Unlocks';

  @override
  String get technologyUnlockFieldImprovementCategory => 'Field improvement';

  @override
  String technologyBlockedBy(String technology) {
    return 'Blocked by: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Requires: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Building';

  @override
  String get productionCategoryUnit => 'Unit';

  @override
  String get productionCategoryWonder => 'Wonder';

  @override
  String get technologyUnlocksNone => 'No direct unlocks';

  @override
  String get objectivesMenuClosePrefix => 'Close objectives';

  @override
  String get objectivesMenuOpenPrefix => 'Objectives';

  @override
  String objectivesMenuTooltip(
    String prefix,
    String descriptor,
    String title,
    String progress,
    String count,
  ) {
    return '$prefix: $descriptor - $title ($progress, $count)';
  }

  @override
  String objectivesMenuCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objectives',
      one: '1 objective',
    );
    return '$_temp0';
  }

  @override
  String get objectivesMenuBadgeScore => 'PTS';

  @override
  String get objectivesMenuBadgeDomination => 'DOM';

  @override
  String get objectivesMenuDescriptorDomination => 'domination';

  @override
  String get objectivesMenuDescriptorDominationThreat => 'domination threat';

  @override
  String get objectivesMenuDescriptorScoreLead => 'lead defense';

  @override
  String get objectivesMenuDescriptorScorePressure => 'score pressure';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'active objective';

  @override
  String get objectivesPanelTitle => 'OBJECTIVES';

  @override
  String get objectiveMicroTooltipLabel => 'Why';

  @override
  String get objectiveOverviewGuidanceLabel => 'ACTIVE OBJECTIVE';

  @override
  String get objectiveOverviewStrategicLabel => 'URGENT';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'SCORE PRESSURE';

  @override
  String get objectiveOverviewScoreProtectLabel => 'DEFEND LEAD';

  @override
  String get objectiveOverviewDominationHoldLabel => 'DOMINATION';

  @override
  String get objectiveOverviewDominationThreatLabel => 'DOMINATION THREAT';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Top priority: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Progress $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Foundation';

  @override
  String get objectivePhaseExpansion => 'Expansion';

  @override
  String get objectivePhasePressure => 'Pressure';

  @override
  String get objectivePhaseEndgame => 'Endgame';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ science tempo',
      'foundCapital': '+ production base',
      'exploreNearby': '+ better decisions',
      'queueWorker': '+ field development',
      'improveFirstHex': '+ stronger economy',
      'foundSecondCity': '+ empire scale',
      'buildFirstBuilding': '+ lasting city advantage',
      'improveThreeHexes': '+ stable income',
      'foundThirdCity': '+ map scale',
      'exploreRegion': '+ strategic plan',
      'buildCombatForce': '+ border security',
      'raiseStability': '+ steady growth',
      'holdDomination': '+ map victory',
      'breakDominationHold': '+ countdown stopped',
      'holdScoreLead': '+ score-cap win',
      'overtakeScoreLeader': '+ score-cap chance',
      'secureMapObjective': '+ objective rewards',
      'breakMapObjectiveHold': '+ denied objective',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'Research turns every following turn toward a specific development path.',
      'foundCapital':
          'The capital unlocks production, growth, and territorial reach.',
      'exploreNearby':
          'Early scouting helps choose city sites and avoid blind moves.',
      'queueWorker': 'A worker turns good tiles into steady resource growth.',
      'improveFirstHex':
          'The first improvement shows which part of the city economy should grow fastest.',
      'foundSecondCity':
          'A second city increases production pace without waiting on one capital.',
      'buildFirstBuilding':
          'Buildings stay in the city and scale across many turns.',
      'improveThreeHexes':
          'Three improvements create a stable base for armies, research, or expansion.',
      'foundThirdCity':
          'A third city gives you a second development front and more decisions every turn.',
      'exploreRegion':
          'A wider map reveals rivals, strategic resources, and safe borders.',
      'buildCombatForce':
          'A steady screen protects settlers, workers, and developed cities.',
      'raiseStability':
          'Strained and unrest empires lose city growth and part of their yields until stability recovers.',
      'holdDomination':
          'Domination ends the game before the score cap if you hold the required map percentage for consecutive turns.',
      'breakDominationHold':
          'If a rival falls below the control threshold, their hold turns reset to zero.',
      'holdScoreLead':
          'The score cap decides the match when the turn limit passes, so the point lead must last to the end.',
      'overtakeScoreLeader':
          'Build cities, population, technologies, units, and improvements; if scores tie, the score cap ends in a draw.',
      'secureMapObjective':
          'Map objectives use triangle markers and grant their victory points or gold only after consecutive control.',
      'breakMapObjectiveHold':
          'Moving onto the objective with your own force contests control and resets the rival\'s progress.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Choose research';

  @override
  String get objectiveChooseResearchHint =>
      'Set your development direction before the first turn ends.';

  @override
  String get objectiveFoundCapitalTitle => 'Found your first city';

  @override
  String get objectiveFoundCapitalHint =>
      'Your settler should quickly turn good terrain into a capital.';

  @override
  String get objectiveExploreNearbyTitle => 'Explore nearby land';

  @override
  String get objectiveExploreNearbyHint =>
      'Your warrior should reveal nearby resources and city sites.';

  @override
  String get objectiveQueueWorkerTitle => 'Queue a worker';

  @override
  String get objectiveQueueWorkerHint =>
      'A worker turns food and production on the map into a real advantage.';

  @override
  String get objectiveImproveFirstHexTitle => 'Improve your first tile';

  @override
  String get objectiveImproveFirstHexHint =>
      'The first improvement should support food, production, or gold.';

  @override
  String get objectiveFoundSecondCityTitle => 'Found a second city';

  @override
  String get objectiveFoundSecondCityHint =>
      'A second settlement opens expansion without flooding the map with units.';

  @override
  String get objectiveBuildFirstBuildingTitle => 'Build your first building';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'The first building should strengthen food, production, or gold.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Improve three tiles';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Several improvements turn a starting camp into an economy.';

  @override
  String get objectiveFoundThirdCityTitle => 'Found a third city';

  @override
  String get objectiveFoundThirdCityHint =>
      'A third settlement creates a true empire and a second expansion direction.';

  @override
  String get objectiveExploreRegionTitle => 'Explore the region';

  @override
  String get objectiveExploreRegionHint =>
      'A wider map reveals resources, rivals, and places worth defending.';

  @override
  String get objectiveBuildCombatForceTitle => 'Build a defensive force';

  @override
  String get objectiveBuildCombatForceHint =>
      'Several troops let you protect expansion and pressure rivals.';

  @override
  String get objectiveRaiseStabilityTitle => 'Restore stability';

  @override
  String get objectiveRaiseStabilityHint =>
      'Your empire is strained. Add order buildings, connect luxuries, or consolidate before it slips into unrest.';

  @override
  String get objectiveHoldDominationTitle => 'Hold domination';

  @override
  String get objectiveHoldDominationHint =>
      'You are above the map threshold. Keep control until the countdown ends.';

  @override
  String get objectiveBreakDominationHoldTitle => 'Break a rival\'s domination';

  @override
  String get objectiveBreakDominationHoldHint =>
      'A rival is above the map threshold. Take territory before they hold the objective.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Hold the lead';

  @override
  String get objectiveHoldScoreLeadHint =>
      'The turn limit is close. Protect your score and avoid losing your edge in the final turns.';

  @override
  String get objectiveOvertakeScoreLeaderTitle => 'Catch the score leader';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'The turn limit is close. You need fast score growth or a weaker leader.';

  @override
  String get objectiveSecureMapObjectiveTitle => 'Secure the map objective';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Keep a unit on this tile or control it with a city for the required number of turns.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle => 'Interrupt rival control';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Move onto the marked tile before your rival claims the reward.';

  @override
  String get helpPopupsTitle => 'Hints';

  @override
  String get autoTurnHintTitle => 'Auto turn completion';

  @override
  String get autoTurnHintBody =>
      'Auto turn completion submits the turn when no important actions remain. Auto action completion can be controlled separately in map options.';

  @override
  String get autoTurnHintEnableAction => 'Enable';

  @override
  String get autoTurnHintDisableAction => 'Disable';

  @override
  String get autoTurnHintStatusOn => 'Enabled';

  @override
  String get autoTurnHintStatusOff => 'Disabled';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Quick toggle for automatic turn flow.';

  @override
  String get firstTurnTutorialPopupTitle => 'Tutorial';

  @override
  String get firstTurnTutorialPopupSubtitle => 'First-turn guide';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Farm',
      'riverFarm': 'River Farm',
      'mine': 'Mine',
      'lumberMill': 'Lumber Mill',
      'pasture': 'Pasture',
      'camp': 'Camp',
      'quarry': 'Quarry',
      'fishingBoats': 'Fishing Boats',
      'orchard': 'Orchard',
      'plantation': 'Plantation',
      'vineyard': 'Vineyard',
      'tradingPost': 'Trading Post',
      'prospectorCamp': 'Prospector Camp',
      'horseRanch': 'Horse Ranch',
      'pearlDivers': 'Pearl Divers',
      'coalShaft': 'Coal Shaft',
      'oilWell': 'Oil Well',
      'bauxiteMine': 'Bauxite Mine',
      'uraniumMine': 'Uranium Mine',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Movement mode';

  @override
  String get cityProductionAvailableLabel => 'Available';

  @override
  String get cityProductionAvailableUnitLabel => 'Available';

  @override
  String cityProductionCostShort(int production) {
    return '$production prod.';
  }

  @override
  String cityProductionPaceShort(int production) {
    return '$production prod./turn';
  }

  @override
  String get productionButtonLocked => 'LOCKED';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep gold/turn';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'terrain',
      'fortification': 'fortification',
      'technology': 'technology',
      'counter': 'unit matchup',
      'troopComposition': 'troop composition',
      'veterancy': 'experience',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => 'Why this forecast?';

  @override
  String get combatPreviewNoSourcesLine =>
      'No modifiers apply: base unit stats and the combat result decide this forecast.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return '$movement tiles/turn';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Open the worker panel from the bottom toolbar. Select an improvement for this hex, then confirm construction.';

  @override
  String get modeBannerAttackTargetingTitle => 'Attack';

  @override
  String get technologyEraFoundation => 'Foundation';

  @override
  String get technologyEraSettlement => 'Settlement';

  @override
  String get technologyEraExpansion => 'Expansion';

  @override
  String get technologyEraSpecialization => 'Specialization';

  @override
  String get technologyEraIndustry => 'Industry';

  @override
  String get technologyEraStrategy => 'Strategy';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return '+$production production for each controlled resource: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent gold in city economy';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount city defense';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent unit production in cities';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return '+$percent army strength';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount max city territory';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount science per city';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Have $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Control $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'wheat',
      'fish': 'fish',
      'deer': 'deer',
      'sheep': 'sheep',
      'rice': 'rice',
      'cow': 'cattle',
      'apple': 'apples',
      'banana': 'bananas',
      'citrus': 'citrus',
      'gold': 'gold',
      'silver': 'silver',
      'gems': 'gems',
      'silk': 'silk',
      'spices': 'spices',
      'cotton': 'cotton',
      'grapes': 'grapes',
      'ivory': 'ivory',
      'pearls': 'pearls',
      'coffee': 'coffee',
      'cocoa': 'cocoa',
      'tobacco': 'tobacco',
      'sugar': 'sugar',
      'iron': 'iron',
      'coal': 'coal',
      'oil': 'oil',
      'aluminium': 'aluminum',
      'uranium': 'uranium',
      'horses': 'horses',
      'marble': 'marble',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Have ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Control: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return '$value attack';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return '$value defense';
  }

  @override
  String get technologyEffectNoArmyStatsBonus => 'No army stat bonus';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts for armies';
  }

  @override
  String get technologyDetailsBoosts => 'Boosts';

  @override
  String get technologyDetailsNoBoosts => 'No boosts';

  @override
  String get technologyBoostActiveBest => 'The best available boost is active.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (-$discount cost)';
  }

  @override
  String get firstTurnMovementTip => 'Choose a tile to plan your move.';
}
