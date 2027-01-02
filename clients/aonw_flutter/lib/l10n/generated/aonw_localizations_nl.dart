// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AonwLocalizationsNl extends AonwLocalizations {
  AonwLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get foundingChooseTiles => 'Kies de gemarkeerde tegels op de kaart.';

  @override
  String get foundingReady => 'Je kunt de stad nu stichten.';

  @override
  String get foundingTileList => 'Tegellijst';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Hier',
      'north': 'Noord',
      'northEast': 'Noordoost',
      'east': 'Oost',
      'southEast': 'Zuidoost',
      'south': 'Zuid',
      'southWest': 'Zuidwest',
      'west': 'West',
      'northWest': 'Noordwest',
      'other': 'Hier',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Aanval';

  @override
  String get combatCancelAttack => 'Aanval annuleren';

  @override
  String get combatAttackInstructionEmpty =>
      'Kies een gemarkeerde vijand of zijn hex om de gevechtsvoorspelling te zien.';

  @override
  String get combatAttackInstructionSelected =>
      'Controleer de gevechtsvoorspelling en bevestig de aanval.';

  @override
  String get combatPreviewBody =>
      'Schade en tegenaanval worden als bereiken getoond. Bevestig om de aanval te bevelen.';

  @override
  String get combatForecastTitle => 'Gevechtsvoorspelling';

  @override
  String get combatAttackerLabel => 'Aanvaller';

  @override
  String get combatDefenderLabel => 'Verdediger';

  @override
  String researchUnlockSource(String technology) {
    return 'Ontgrendeld door: $technology';
  }

  @override
  String get moveTargeting => 'Verplaatsen';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Hoofdmenu';

  @override
  String get mainMenuWelcome =>
      'Welkom bij Age of New Worlds. Bouw steden, leid commandanten, ontdek nieuwe landen en schrijf de geschiedenis van je beschaving.';

  @override
  String get mainMenuSynopsisTitle => 'Bouw · Onderzoek · Voer het bevel';

  @override
  String get mainMenuWhatsNew => 'Wat is er nieuw';

  @override
  String get singlePlayer => 'Eén speler';

  @override
  String get singlePlayerSublabel => 'Speel tegen de computer';

  @override
  String get multiplayerSublabel => 'Speel online';

  @override
  String get hotseat => 'Hotseat';

  @override
  String get hotseatSublabel => 'Spelers delen één apparaat';

  @override
  String get hotseatUnavailable => 'Hotseat instellen is nog niet beschikbaar.';

  @override
  String get hotseatHandoffTitle => 'Geef het apparaat door';

  @override
  String hotseatHandoffBody(String name) {
    return 'Geef het apparaat aan $name. De kaart blijft verborgen totdat deze speler bevestigt.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Doorgaan als $name';
  }

  @override
  String get hotseatHandoffSwitching => 'De volgende speler wordt voorbereid';

  @override
  String get hotseatHandoffFailure =>
      'De sessie van de volgende lokale speler kon niet veilig worden geopend.';

  @override
  String get loadGame => 'Spel laden';

  @override
  String get loadGameSublabel => 'Opgeslagen spellen en herhalingen';

  @override
  String get exitGame => 'Afsluiten';

  @override
  String get instructions => 'Handleiding';

  @override
  String get creditsTitle => 'Credits';

  @override
  String creditsCreatedBy(String name) {
    return 'Gemaakt door $name';
  }

  @override
  String get devlogLinkLabel => 'Ontwikkeldagboek: ernest.dev';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackDescription =>
      'Deel ideeën, meld problemen en volg de ontwikkeling met de community van Age of New Worlds.';

  @override
  String get openFeedback => 'r/aonw openen';

  @override
  String get externalLinkUnavailable =>
      'Externe links zijn niet beschikbaar op dit platform.';

  @override
  String get serverUpdateSoon =>
      'Er staat een nieuwe versie klaar die binnenkort op dit platform verschijnt. Kijk over enige tijd opnieuw in je winkel of launcher.';

  @override
  String get continueGame => 'Doorgaan';

  @override
  String get resumingGame => 'Spel wordt hervat';

  @override
  String get newGame => 'Nieuw spel';

  @override
  String get multiplayerTitle => 'Multiplayer';

  @override
  String get multiplayerUnavailable =>
      'Multiplayer is niet beschikbaar in deze versie.';

  @override
  String get loadingMultiplayer => 'Verbinding maken met multiplayer';

  @override
  String get multiplayerAuthenticationTitle => 'AoNW-account';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Wachtwoord';

  @override
  String get displayNameLabel => 'Weergavenaam';

  @override
  String get invalidEmail => 'Voer een geldig e-mailadres in.';

  @override
  String get invalidPassword => 'Gebruik minstens 12 tekens.';

  @override
  String get invalidDisplayName => 'Voer een weergavenaam in.';

  @override
  String get signIn => 'Inloggen';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get createAccount => 'Account aanmaken';

  @override
  String get createNewAccount => 'Een nieuw account aanmaken';

  @override
  String get useExistingAccount => 'Een bestaand account gebruiken';

  @override
  String get multiplayerLobbyTitle => 'Partijlobby';

  @override
  String signedInAccount(String userId) {
    return 'Account: $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Online spel aanmaken';

  @override
  String get multiplayerSetupIntro =>
      'Kies je beschaving en kaart voordat je de door de server beheerde wachtkamer opent.';

  @override
  String get multiplayerTurnModeDescription =>
      'Alle spelers handelen tijdens één gedeelde beurt. De spelengine verwerkt die nadat alle vereiste bevestigingen binnen zijn of de termijn van de server is verstreken.';

  @override
  String get continueToLobby => 'Doorgaan naar de lobby';

  @override
  String get createMultiplayerMatch => 'Partij aanmaken';

  @override
  String get joinMultiplayerMatch => 'Deelnemen aan partij';

  @override
  String get matchIdLabel => 'Partij-ID';

  @override
  String get playerSeatLabel => 'Spelersplaats';

  @override
  String get playerSeatOne => 'Speler één';

  @override
  String get playerSeatTwo => 'Speler twee';

  @override
  String playerSeatNumber(int number) {
    return 'Speler $number';
  }

  @override
  String get refreshMatches => 'Partijen vernieuwen';

  @override
  String get yourMatches => 'Jouw partijen';

  @override
  String get noMultiplayerMatches => 'Je neemt nog niet deel aan een partij.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Revisie $revision · gebeurtenispositie $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'wachtkamer',
      'running': 'bezig',
      'finished': 'afgelopen',
      'abandoned': 'verlaten',
      'other': 'onbekend',
    });
    return 'Status: $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Wachtkamer van de partij';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Gereed',
      'connected': 'Verbonden',
      'connecting': 'Verbinden',
      'reconnecting': 'Opnieuw verbinden',
      'offline': 'Offline',
      'open': 'Vrije plek',
      'other': 'Offline',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Klaar';

  @override
  String get multiplayerNotReady => 'Niet klaar';

  @override
  String get multiplayerSeatOpen => 'Vrije spelersplaats';

  @override
  String get multiplayerHumanSeat => 'Mens';

  @override
  String get multiplayerAiSeat => 'Computer';

  @override
  String get multiplayerHost => 'Host';

  @override
  String get multiplayerCurrentPlayer => 'Jij';

  @override
  String get markReady => 'Gereedheid bevestigen';

  @override
  String get markNotReady => 'Gereedheid intrekken';

  @override
  String get waitingForPlayers =>
      'Elke menselijke speler moet verbonden en gereed zijn voordat de wedstrijd begint.';

  @override
  String get refreshMatch => 'Partij vernieuwen';

  @override
  String get leaveMultiplayerMatch => 'Partij verlaten';

  @override
  String get multiplayerResignTitle => 'Deze partij opgeven?';

  @override
  String get multiplayerResignBody =>
      'Je deelname eindigt onmiddellijk. Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get multiplayerResignConfirm => 'Opgeven';

  @override
  String get multiplayerMatchTitle => 'Online partij';

  @override
  String get multiplayerParticipants => 'Deelnemers';

  @override
  String get multiplayerRemoveParticipant => 'Verwijderen';

  @override
  String get multiplayerRemoveParticipantTitle => 'Deelnemer verwijderen?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return '$name uit deze partij verwijderen? Deze speler kan daarna niet opnieuw verbinden.';
  }

  @override
  String get cancelDialog => 'Annuleren';

  @override
  String matchIdentifier(String matchId) {
    return 'Partij: $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Speler: $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Beurt $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Bevestigd: $submitted van $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Zichtbare eenheden: $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'verbinden',
      'ready': 'online',
      'reconnecting': 'opnieuw verbinden',
      'resyncing': 'synchroniseren',
      'failed': 'offline',
      'closed': 'gesloten',
      'other': 'niet beschikbaar',
    });
    return 'Verbinding: $_temp0';
  }

  @override
  String get submitTurn => 'Beurt bevestigen';

  @override
  String get reconnect => 'Opnieuw verbinden';

  @override
  String get backToLobby => 'Terug naar de lobby';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required':
          'Werk de client bij voordat je verbinding maakt.',
      'authentication_required': 'Log opnieuw in om door te gaan.',
      'invalid_authentication_response':
          'Het authenticatieantwoord was ongeldig.',
      'authentication_identity_changed':
          'De accountidentiteit is tijdens het vernieuwen veranderd.',
      'connection_interrupted':
          'De verbinding is onderbroken. Verbind opnieuw om de partij te synchroniseren.',
      'invalid_server_response':
          'Het serverantwoord heeft de validatie niet doorstaan.',
      'invalid_command_sequence': 'De opdrachtenreeks was niet aaneengesloten.',
      'invalid_resync_sequence':
          'De gesynchroniseerde toestand is teruggegaan.',
      'invalid_match_lifecycle':
          'Het antwoord over het partijverloop was tegenstrijdig.',
      'match_not_found': 'De partij is niet gevonden.',
      'match_not_started': 'De host heeft de partij nog niet gestart.',
      'match_already_started': 'De partij is al begonnen.',
      'host_required': 'Alleen de host kan deze actie uitvoeren.',
      'lobby_not_ready':
          'Elke menselijke speler moet verbonden en gereed zijn voordat de wedstrijd begint.',
      'participant_not_claimable':
          'Computerbestuurde plaatsen kunnen niet worden overgenomen.',
      'participant_not_active': 'Die deelnemer is niet meer actief.',
      'invalid_kick_target': 'De host kan zichzelf niet verwijderen.',
      'player_seat_taken': 'Die spelersplaats is al bezet.',
      'other': 'Het multiplayerverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'Hoe speel je';

  @override
  String get helpIntroduction =>
      'Bouw beurt voor beurt een beschaving op. De spelengine past alle regels toe; deze gids legt de beschikbare beslissingen in de client uit.';

  @override
  String get helpObjectiveTitle => 'Streef je doel na';

  @override
  String get helpObjectiveBody =>
      'Breid uit, ontwikkel steden en voltooi de scenariodoelen vóór je tegenstander. Open de strategische doelen op de kaart om de vastgelegde doelen te bekijken.';

  @override
  String get helpMapTitle => 'Verken en voer het bevel';

  @override
  String get helpMapBody =>
      'Selecteer een zichtbare hex om die te inspecteren. Selecteer je eenheid, kies een gemarkeerde bestemming en bevestig de route. Toetsenbord, gamepad en aanraakbediening gebruiken dezelfde opdrachten.';

  @override
  String get helpDevelopmentTitle => 'Ontwikkel je beschaving';

  @override
  String get helpDevelopmentBody =>
      'Gebruik de panelen voor steden, onderzoek, productie, werkers, logistiek, artefacten en diplomatie zodra hun acties beschikbaar zijn.';

  @override
  String get helpTurnTitle => 'Beëindig de beurt bewust';

  @override
  String get helpTurnBody =>
      'Rond je acties af en beëindig dan de beurt. De computer voltooit zijn door de spelengine gecontroleerde beurt voordat jij weer de controle krijgt.';

  @override
  String get helpSaveReplayTitle => 'Opslaan en terugkijken';

  @override
  String get helpSaveReplayBody =>
      'Sla op vanuit de kaart. Doorgaan opent het laatste geldige opgeslagen spel. Een herhaling toont de geschiedenis van bevestigde opdrachten zonder het spel te veranderen.';

  @override
  String get startOnboarding => 'Begeleide introductie starten';

  @override
  String get onboardingTitle => 'Begeleide introductie';

  @override
  String onboardingProgress(int step, int count) {
    return 'Stap $step van $count';
  }

  @override
  String get onboardingExploreTitle => 'Lees de kaart';

  @override
  String get onboardingExploreBody =>
      'De kaart toont alleen informatie die jouw speler kan zien. Selecteer hexen om terrein, steden en eenheden te inspecteren. Verschuif de kaart of zoom in om je volgende actie te plannen.';

  @override
  String get onboardingCommandTitle => 'Geef nauwkeurige opdrachten';

  @override
  String get onboardingCommandBody =>
      'Beschikbare bestemmingen en acties komen van de spelengine. Kies een optie, bekijk het voorbeeld en bevestig. Afgewezen of verouderde opdrachten veranderen de partij nooit.';

  @override
  String get onboardingDevelopTitle => 'Bouw een blijvend voordeel op';

  @override
  String get onboardingDevelopBody =>
      'Steden, productie, onderzoek, werkers, logistiek, artefacten en diplomatie bepalen je strategie. Hun panelen tonen alleen acties die de spelengine op dat moment toestaat.';

  @override
  String get onboardingContinueTitle => 'Ga met vertrouwen verder';

  @override
  String get onboardingContinueBody =>
      'Sla de bevestigde partijtoestand op voordat je vertrekt. Doorgaan valideert die in een nieuwe sessie van de spelengine. Een herhaling laat je dezelfde geschiedenis bekijken zonder die te veranderen.';

  @override
  String get previousOnboardingStep => 'Vorige';

  @override
  String get nextOnboardingStep => 'Volgende';

  @override
  String get skipOnboarding => 'Overslaan';

  @override
  String get finishOnboarding => 'Een spel aanmaken';

  @override
  String get newGameTitle => 'Lokaal spel aanmaken';

  @override
  String get singlePlayerSetupTitle => 'Tegen de computer spelen';

  @override
  String get singlePlayerSetupIntro => 'Kies je beschaving en stel je spel in.';

  @override
  String get hotseatSetupTitle => 'In Hotseat-modus spelen';

  @override
  String get hotseatSetupIntro =>
      'Deel één apparaat. De weergave van elke menselijke speler blijft verborgen totdat de volgende speler de overdracht bevestigt.';

  @override
  String get chooseCivilizationTitle => 'Beschaving kiezen';

  @override
  String get gameSetupTitle => 'Spelinstellingen';

  @override
  String get gamePaceTitle => 'Speltempo';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 min',
      'normal90': '≈ 90 min',
      'long120': '≈ 120 min',
      'unlimited': 'Onbeperkt',
      'other': 'Onbekend',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Beurtmodus';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Traditioneel',
      'simultaneous': 'Gelijktijdig',
      'other': 'Onbekend',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Beschavingen voltooien en verwerken hun beurten na elkaar.';

  @override
  String get turnModeSimultaneousDescription =>
      'Jij en de computer handelen tijdens één gedeelde beurt voordat de spelengine de gemeenschappelijke fasen verwerkt.';

  @override
  String get opponentsTitle => 'Tegenstanders';

  @override
  String get opponentControlLabel => 'Besturing tegenstander';

  @override
  String opponentNumberLabel(int number) {
    return 'Tegenstander $number';
  }

  @override
  String get humanOpponent => 'Menselijke speler';

  @override
  String get aiOpponent => 'Computer';

  @override
  String get mapSetupTitle => 'Kaart';

  @override
  String get mapSetupBody =>
      'Een compacte, ontworpen kaart van 7 × 7 vakken voor een gerichte partij tussen twee beschavingen.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players beschavingen';
  }

  @override
  String get victoryPathsTitle => 'Wegen naar de overwinning';

  @override
  String get victoryPathsBody =>
      'De spelengine bepaalt overwinningen door verovering, dominantie, cultuur en punten.';

  @override
  String get settlementToEmpireTitle => 'Van nederzetting tot rijk';

  @override
  String get settlementToEmpireBody =>
      'Verken, sticht steden, doe onderzoek, vorm legers en bouw blijvende voordelen op.';

  @override
  String get continueToSummary => 'Doorgaan naar overzicht';

  @override
  String get gameSummaryTitle => 'Expeditie gereed';

  @override
  String get gameSummaryIntro =>
      'Controleer alle lokale deelnemers voordat je de partij aanmaakt.';

  @override
  String get summaryModeLabel => 'Modus';

  @override
  String get summaryTurnModeLabel => 'Beurten';

  @override
  String get summaryCivilizationLabel => 'Jouw beschaving';

  @override
  String get summaryOpponentLabel => 'Tegenstander';

  @override
  String get summaryMapLabel => 'Kaart';

  @override
  String get summaryFogLabel => 'Oorlogsmist';

  @override
  String get summaryAiLabel => 'Computerprofiel';

  @override
  String get changeSetup => 'Instellingen wijzigen';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Eén speler',
      'hotseat': 'Hotseat',
      'other': 'Lokaal spel',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Mens',
      'ai': 'Computer',
      'other': 'Onbekend',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Ingeschakeld',
      'disabled': 'Uitgeschakeld',
      'other': 'Onbekend',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Speler 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Speler $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Computer $number';
  }

  @override
  String get scenarioLabel => 'Kaart';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Startkaart',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Lokale kaart',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Jouw land';

  @override
  String get aiCountryLabel => 'AI-land';

  @override
  String get aiDifficultyLabel => 'AI-moeilijkheid';

  @override
  String get aiPersonaLabel => 'AI-persoonlijkheid';

  @override
  String get fogOfWarLabel => 'Oorlogsmist';

  @override
  String get startGame => 'Spel starten';

  @override
  String get startingGame => 'Spel wordt gestart';

  @override
  String get localGameStartFailed => 'Het lokale spel kon niet worden gestart.';

  @override
  String get saveGame => 'Spel opslaan';

  @override
  String get savingGame => 'Spel wordt opgeslagen';

  @override
  String get gameSaved => 'Spel opgeslagen';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Opslaan is niet beschikbaar voor deze sessie.',
      'exportFailed': 'Het spel kon niet worden geëxporteerd.',
      'writeFailed': 'Het opslagbestand kon niet worden bewaard.',
      'other': 'Het spel kon niet worden opgeslagen.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Opgeslagen spellen zijn niet beschikbaar op dit platform.',
      'missing': 'Er is geen opgeslagen spel gevonden.',
      'unreadable': 'Het opgeslagen spel kon niet worden gelezen.',
      'incompatible':
          'Het opgeslagen spel is ongeldig of niet compatibel met het huidige spel.',
      'other': 'Het opgeslagen spel kon niet worden hervat.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Spel laden';

  @override
  String get loadGameEmpty => 'Er zijn geen opgeslagen spellen gevonden.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Eén speler · $scenario';
  }

  @override
  String get importSave => 'Opgeslagen spel importeren';

  @override
  String get exportSave => 'Exporteren';

  @override
  String get saveTransferUnavailable =>
      'Het importeren en exporteren van opgeslagen spellen is niet beschikbaar op dit platform.';

  @override
  String saveImportCompleted(String map) {
    return '$map is als afzonderlijk opgeslagen spel geïmporteerd.';
  }

  @override
  String saveExportCompleted(String map) {
    return '$map is geëxporteerd.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Het overzetten van opgeslagen spellen is niet beschikbaar op dit platform.',
      'unreadable': 'Het geselecteerde opslagbestand kon niet worden gelezen.',
      'tooLarge':
          'Het geselecteerde opslagbestand overschrijdt de limiet van 16 MiB.',
      'incompatible':
          'Het geselecteerde opgeslagen spel is ongeldig of komt niet overeen met een geïnstalleerde kaart, regelset of versie van de spelengine.',
      'missing': 'Het geselecteerde opgeslagen spel bestaat niet meer.',
      'writeFailed': 'Het geïmporteerde spel kon niet worden opgeslagen.',
      'exportFailed': 'Het opslagbestand kon niet worden geëxporteerd.',
      'other': 'Het opgeslagen spel kon niet worden overgezet.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Herhaling';

  @override
  String get loadingReplay => 'Herhaling wordt geladen';

  @override
  String get replayUnavailable => 'Herhalingen afspelen is niet beschikbaar.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Herhalingen afspelen is niet beschikbaar op dit platform.',
      'missing': 'Er is geen herhaling gevonden. Sla eerst een lokaal spel op.',
      'unreadable': 'Het herhalingsbestand kon niet worden gelezen.',
      'incompatible':
          'De herhaling is ongeldig of niet compatibel met het huidige spel.',
      'seekFailed':
          'De gevraagde stap van de herhaling kon niet worden geladen.',
      'other': 'De herhaling kon niet worden geopend.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Herhalingskaart';

  @override
  String get replayControls => 'Herhalingsbediening';

  @override
  String get playReplay => 'Herhaling afspelen';

  @override
  String get pauseReplay => 'Herhaling pauzeren';

  @override
  String get saveAndExit => 'Opslaan en afsluiten';

  @override
  String get exitWithoutSaving => 'Afsluiten zonder opslaan';

  @override
  String get unsavedGameWarning =>
      'Als je afsluit zonder op te slaan, verlies je de wijzigingen sinds de laatste opslag.';

  @override
  String get gameMenuTitle => 'Spelmenu';

  @override
  String get mapLayersTitle => 'Kaartlagen';

  @override
  String get backToMenu => 'Terug naar het hoofdmenu';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position van $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return 'Snelheid $value×';
  }

  @override
  String get aiTurnRunning => 'De computer is aan de beurt.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed': 'De computerbeurt kon niet worden voltooid.',
      'responseIncompatible':
          'Het antwoord op de computerbeurt is niet compatibel met deze client.',
      'incomplete':
          'De computer heeft zijn beurt niet binnen de veilige opdrachtenlimiet voltooid.',
      'other': 'De computerbeurt kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Speler';

  @override
  String get defaultAiName => 'Computer';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Polen',
      'ukraine': 'Oekraïne',
      'germany': 'Duitsland',
      'france': 'Frankrijk',
      'unitedKingdom': 'Verenigd Koninkrijk',
      'italy': 'Italië',
      'spain': 'Spanje',
      'netherlands': 'Nederland',
      'sweden': 'Zweden',
      'russia': 'Rusland',
      'unitedStates': 'Verenigde Staten',
      'canada': 'Canada',
      'china': 'China',
      'korea': 'Korea',
      'japan': 'Japan',
      'portugal': 'Portugal',
      'india': 'India',
      'brazil': 'Brazilië',
      'indonesia': 'Indonesië',
      'mexico': 'Mexico',
      'turkey': 'Turkije',
      'saudiArabia': 'Saoedi-Arabië',
      'egypt': 'Egypte',
      'greece': 'Griekenland',
      'other': 'Onbekend land',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Makkelijk',
      'normal': 'Normaal',
      'hard': 'Moeilijk',
      'veryHard': 'Zeer moeilijk',
      'other': 'Onbekende moeilijkheid',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Evenwichtig',
      'aggressive': 'Agressief',
      'expansive': 'Expansionistisch',
      'economic': 'Economisch',
      'scientific': 'Wetenschappelijk',
      'other': 'Onbekende persoonlijkheid',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Onbekende pagina';

  @override
  String get pageUnavailable => 'Pagina niet beschikbaar';

  @override
  String unknownRouteMessage(String location) {
    return 'Onbekende pagina: $location';
  }

  @override
  String get missingRouteLocation => '(ontbreekt)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Kaart $mapId, $cols bij $rows hexen';
  }

  @override
  String get mapInputHint =>
      'Gebruik WASD of de pijltjestoetsen om de camera te verschuiven, Enter om te selecteren, M voor verplaatsen, I om te inspecteren, R om de kaartweergave te wisselen, vierkante haakjes voor openstaande acties en Spatie voor de volgende actie of om de beurt te beëindigen. Gebruik Tab om bedieningselementen te focussen. Houd een vak ingedrukt om een object te kiezen. Voer een verplaatsing uit het voorbeeld uit met Bevestigen; gebruik Tab en Enter voor de knop.';

  @override
  String locationOption(int index) {
    return 'Bestemming $index';
  }

  @override
  String get tileDetails => 'Velddetails';

  @override
  String get unexploredTile => 'Onverkend veld';

  @override
  String get turnNextUnit => 'Volgende eenheid';

  @override
  String get turnChooseProduction => 'Productie kiezen';

  @override
  String get turnSelectUnit => 'Eenheid kiezen';

  @override
  String get artifactOnMap => 'Op de kaart';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns beurten resterend',
      one: '1 beurt resterend',
    );
    return 'Opgraving · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Vereiste bezettingsbeurten: $holdTurns · Overwinningspunten: $victoryPoints · Goud per beurt: $goldPerTurn';
  }

  @override
  String get noHexSelected => 'Geen hex geselecteerd';

  @override
  String get mapViewModeTooltip => 'Kaartweergave wijzigen';

  @override
  String get mapViewGraphicUnavailable =>
      'Grafische weergave is niet beschikbaar voor deze kaart.';

  @override
  String get mapViewModeGraphic => 'Grafisch';

  @override
  String get mapViewModeTiles => 'Tegels';

  @override
  String get selectionTerrain => 'Terrein';

  @override
  String unitLabel(String unitId) {
    return 'Eenheid $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Terugtrekvakken · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Terugtrekvak · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Toon de terugtrekroute die de minste bewegingspunten kost';

  @override
  String get withdrawalPreviewNext => 'Toon de volgende terugtrekroute';

  @override
  String get withdrawalPreviewFocus => 'Centreer de kaart op het terugtrekvak';

  @override
  String get withdrawalNoTile => 'Geen terugtrekvak deze beurt';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'Geen vrij, zichtbaar vak binnen bereik',
      'promise':
          'Vakken te dicht bij steden waarvoor je een belofte hebt gedaan',
      'threat': 'Alle vakken liggen binnen bereik van zichtbare vijanden',
      'mixed': 'Vakken liggen te dicht bij steden of binnen vijandelijk bereik',
      'other': 'Geen veilig vak binnen bereik',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Zoek een langere route';

  @override
  String get withdrawalFindingRoute => 'Routes controleren…';

  @override
  String get withdrawalNoRoute =>
      'Geen route naar zichtbare vakken in de buurt gevonden';

  @override
  String get withdrawalRouteFailed =>
      'Kan de routes niet controleren. Probeer het opnieuw.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Voorgestelde route · laag risico',
      'tight': 'Voorgestelde route · krappe termijn',
      'high': 'Voorgestelde route · hoog risico',
      'other': 'Voorgestelde route',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · gebied verlaten in beurt $exitTurn · deadline in beurt $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Stop binnen vijandelijk bereik in beurt $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Vergelijkt maximaal acht bestemmingen in de buurt. Het risico dat je een belofte breekt hangt af van geplande tussenstops en zichtbare steden. De situatie kan vóór aankomst veranderen.';

  @override
  String get withdrawalTileHelp =>
      'Kies een vak dat je deze beurt kunt bereiken, buiten het bereik van zichtbare vijanden en meer dan 2 vakken van de zichtbare steden waarvoor je een belofte hebt gedaan.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Bestemming bij $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Tussenstop bij $city in beurt $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'Houd vanaf beurt $turn meer dan 2 vakken afstand.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Routekosten $totalCost · $remaining over';
  }

  @override
  String get confirmMove => 'Verplaatsing bevestigen';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns beurten',
      one: '1 beurt',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Kies een doel. De markeringen tonen het bereik voor deze beurt.';

  @override
  String get movingUnit => 'Eenheid wordt verplaatst';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Eenheidsacties',
      'fortify': 'Verschansen',
      'skip': 'Overslaan',
      'cancel': 'Actie annuleren',
      'executing': 'Eenheidsactie wordt uitgevoerd',
      'logisticsTitle': 'Logistiek',
      'logisticsLoading': 'Logistieke opties worden geladen',
      'logisticsEmpty': 'Er zijn momenteel geen logistieke acties beschikbaar.',
      'autoExplore': 'Automatisch verkennen',
      'merchantRoute': 'Handelsroute toewijzen',
      'merchantTravel': 'Naar stad verplaatsen',
      'detachTroop': 'Troep afsplitsen',
      'heal': 'Genezen',
      'stopHealing': 'Stop met genezen',
      'stopFortifying': 'Stop met versterken',
      'cancelAutoExplore': 'Verkenning annuleren',
      'cancelAutoWork': 'Automatisch werk annuleren',
      'cancelExcavation': 'Artefactopgraving annuleren',
      'cancelAttack': 'Aanval annuleren',
      'cancelWorkerBuild': 'Verbetering annuleren',
      'endWorkerAssignment': 'Werk beëindigen',
      'cancelTradeRouteSelection': 'Handelsrouteselectie annuleren',
      'cancelMerchantMoveToCity': 'Stadsreis annuleren',
      'cancelCommanderMerge': 'Troepen samenvoegen annuleren',
      'cancelMove': 'Zet annuleren',
      'other': 'Eenheidsactie',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed':
          'Het verzoek voor de eenheidsactie kon niet worden voltooid.',
      'responseIncompatible':
          'Het antwoord op de eenheidsactie is niet compatibel met deze client.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'stale':
          'De speltoestand is veranderd. Controleer de eenheid en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'unitUnavailable': 'Die eenheid kan geen opdrachten meer ontvangen.',
      'unitBusy': 'Die eenheid is bezig en kan deze actie nu niet uitvoeren.',
      'internal':
          'De eenheidsactie kon niet worden toegepast. Probeer het opnieuw.',
      'logisticsRequestFailed':
          'Het logistieke verzoek kon niet worden voltooid.',
      'logisticsResponseIncompatible':
          'Het logistieke antwoord is niet compatibel met deze client.',
      'logisticsOptionUnavailable':
          'Die logistieke optie is niet meer beschikbaar.',
      'combatFailureRequestFailed':
          'Het gevechtsverzoek kon niet worden voltooid.',
      'combatFailureResponseIncompatible':
          'Het gevechtsantwoord is niet compatibel met deze client.',
      'combatFailureSessionUnavailable':
          'De lokale spelsessie is niet beschikbaar.',
      'combatFailureTargetUnavailable':
          'Er is geen aanvalsvoorbeeld beschikbaar voor dat doel.',
      'combatFailureStaleRevision':
          'De speltoestand is veranderd. Controleer die en probeer het opnieuw.',
      'combatFailureMatchFinished': 'De partij is al afgelopen.',
      'combatFailureAttackerNotFound':
          'De aanvallende eenheid is niet meer beschikbaar.',
      'combatFailureAttackerNotControlled':
          'Deze speler bestuurt de aanvallende eenheid niet.',
      'combatFailureAttackerUnavailable':
          'De aanvallende eenheid is niet beschikbaar.',
      'combatFailureAttackerExhausted': 'De aanvallende eenheid is uitgeput.',
      'combatFailureAttackerOutOfBounds':
          'De aanvallende eenheid bevindt zich buiten de kaart.',
      'combatFailureAttackerCannotAttack': 'Die eenheid kan niet aanvallen.',
      'combatFailureAttackTargetNotVisible': 'Het doel is niet zichtbaar.',
      'combatFailureAttackTargetOutOfBounds':
          'Het doel bevindt zich buiten de kaart.',
      'combatFailureAttackTargetNotFound': 'Daar is geen doel aanwezig.',
      'combatFailureAttackTargetNotEnemy': 'Dat doel is geen vijand.',
      'combatFailureAttackTargetProtectedByTreaty':
          'Een verdrag beschermt dat doel.',
      'combatFailureAttackTargetOutOfRange': 'Het doel is buiten bereik.',
      'combatFailureAttackCityHasNoHealth':
          'Die stad kan niet worden aangevallen.',
      'combatFailureTurnPlayerNotActive': 'Deze speler kan nu niet handelen.',
      'combatFailureStateRevisionOverflow':
          'De spelstatus kan niet verder worden gewijzigd.',
      'combatFailureUnitDefinitionMissing':
          'Deze eenheid heeft geen gevechtsdefinitie.',
      'other': 'De eenheidsactie kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'Nieuwe gebeurtenissen · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Overzicht van beurt $turn';
  }

  @override
  String completedTurnCount(int count) {
    return 'Vastgelegde gebeurtenissen · $count';
  }

  @override
  String get completedTurnEmpty =>
      'Geen gebeurtenissen vastgelegd voor deze beurt.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Terugtrekken voor het einde van beurt $turn';
  }

  @override
  String get turnActionForeignContact => 'Buitenlandse eenheid in zicht';

  @override
  String get turnActionAwaitingOrders => 'Wacht op orders';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'BEURT $turn',
      'progress': 'Klaar: $submitted van $required',
      'other': 'BEURT $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'Jouw beurt',
      'statusFinished': 'Beurt voltooid',
      'statusSubmitted': 'Beurt bevestigd',
      'statusWaiting': 'Wachten',
      'statusPendingAction': 'Actie vereist',
      'actionEnd': 'Beurt beëindigen',
      'actionSubmit': 'Beurt bevestigen',
      'actionSubmitting': 'Beurt bevestigen…',
      'actionEnding': 'Beurt wordt beëindigd',
      'outcomeConquest': 'Veroveringsoverwinning',
      'outcomeDomination': 'Dominantieoverwinning',
      'outcomeCultural': 'Culturele overwinning',
      'outcomeScore': 'Puntenoverwinning',
      'outcomeResignation': 'Partij geëindigd door opgave',
      'outcomeDraw': 'Gelijkspel',
      'outcomeOngoing': 'Partij bezig',
      'activityTitle': 'Activiteit',
      'activityArtifact': 'Artefactactiviteit',
      'activityCity': 'Stadsactiviteit',
      'activityResearch': 'Onderzoeksvoortgang',
      'activityObjective': 'Strategisch doel bijgewerkt',
      'activityOutcome': 'Partijresultaat bijgewerkt',
      'activityCombat': 'Gevechtsactiviteit',
      'activityDiplomacy': 'Diplomatieke activiteit',
      'activityUnit': 'Eenheidsactiviteit',
      'activityTurn': 'Beurt bijgewerkt',
      'activityWorker': 'Werkerstaak voltooid',
      'combatTitle': 'Gevecht',
      'combatLoading': 'Gevechtsvoorbeeld wordt geladen',
      'combatTarget': 'Doel',
      'combatDistance': 'Afstand',
      'combatOutgoing': 'Toegebrachte schade',
      'combatRetaliation': 'Schade door tegenaanval',
      'combatNone': 'Geen',
      'combatCapture': 'Stad innemen',
      'combatDestroy': 'Stad vernietigen',
      'combatConfirm': 'Aanval bevestigen',
      'combatExecuting': 'Gevecht wordt verwerkt',
      'combatResolved': 'Gevecht verwerkt',
      'combatAttackerHp': 'Gezondheid aanvaller',
      'combatDefenderHp': 'Gezondheid verdediger',
      'combatEventUnitAttacked': 'Eenheid aangevallen',
      'combatEventCityAttacked': 'Stad aangevallen',
      'combatEventCombatResolved': 'Gevecht verwerkt',
      'combatEventUnitGainedExperience': 'Eenheid heeft ervaring opgedaan',
      'combatEventUnitKilled': 'Eenheid verslagen',
      'combatEventUnitRetreated': 'Eenheid teruggetrokken',
      'combatEventCityCaptured': 'Stad ingenomen',
      'combatEventCityDestroyed': 'Stad vernietigd',
      'combatEventDiplomaticScoreChanged': 'Diplomatieke relatie gewijzigd',
      'other': 'Spelactiviteit',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'Het beurtverzoek kon niet worden voltooid.',
      'responseIncompatible':
          'Het beurtantwoord is niet compatibel met deze client.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'stale_revision':
          'De speltoestand is veranderd. Controleer die en probeer het opnieuw.',
      'match_finished': 'De partij is al afgelopen.',
      'turn_player_not_controlled':
          'Deze speler kan de huidige beurt niet beëindigen.',
      'turn_player_not_active': 'Deze speler is niet actief.',
      'turn_scope_invalid': 'Het bereik van de huidige beurt is ongeldig.',
      'turn_processor_unsupported':
          'Een vereiste beurtverwerking is niet beschikbaar.',
      'turn_number_overflow':
          'Het volgende beurtnummer overschrijdt de toegestane limiet.',
      'state_revision_overflow':
          'De spelrevisie kan niet verder worden verhoogd.',
      'other': 'De beurt kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Kaart wordt geladen';

  @override
  String get mapLoadingFailed => 'Kaart laden mislukt';

  @override
  String get mapUnavailable => 'Kaart niet beschikbaar';

  @override
  String get mapAdapterUnavailable =>
      'De native speladapter is niet beschikbaar op dit platform.';

  @override
  String get mapClientIncompatible =>
      'De native speladapter is niet compatibel met deze client.';

  @override
  String get mapLoadSuperseded =>
      'Een nieuwer kaartverzoek heeft dit verzoek vervangen.';

  @override
  String get mapLoadFailure => 'De kaart kon niet worden geladen.';

  @override
  String get movementRequestFailed =>
      'Het verplaatsingsverzoek kon niet worden voltooid.';

  @override
  String get movementResponseIncompatible =>
      'Het verplaatsingsantwoord is niet compatibel met deze client.';

  @override
  String get movementSessionUnavailable =>
      'De lokale spelsessie is niet beschikbaar.';

  @override
  String get moveRejectedStale =>
      'De speltoestand is veranderd. Controleer de nieuwste positie en probeer het opnieuw.';

  @override
  String get moveRejectedUnitUnavailable =>
      'Die eenheid is niet meer beschikbaar om te verplaatsen.';

  @override
  String get moveRejectedUnitBusy =>
      'Die eenheid is bezig en kan nu niet verplaatsen.';

  @override
  String get moveRejectedTargetUnavailable =>
      'Die bestemming is niet beschikbaar.';

  @override
  String get moveRejectedMovementInsufficient =>
      'De eenheid heeft niet genoeg bewegingspunten over.';

  @override
  String get moveRejectedPathUnavailable =>
      'Er is geen geldige route naar die bestemming beschikbaar.';

  @override
  String get moveRejectedInternal =>
      'De verplaatsing kon niet worden toegepast. Probeer het opnieuw.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get audioSettings => 'Audio';

  @override
  String get cameraSettings => 'Camera';

  @override
  String get cameraSensitivity => 'Zoomgevoeligheid';

  @override
  String get animationSettings => 'Animaties';

  @override
  String get showUnitMovementAnimations =>
      'Bewegingsanimaties van eenheden tonen';

  @override
  String get showUnitIdleAnimations => 'Rustanimaties van eenheden tonen';

  @override
  String get showRouteAnimations => 'Animaties van geplande routes tonen';

  @override
  String get showCombatAnimations => 'Gevechtsanimaties tonen';

  @override
  String get cinematicCamera => 'Filmische camera';

  @override
  String get smoothCameraMovement => 'Soepele camerabeweging';

  @override
  String get mapSettings => 'Kaart';

  @override
  String get mapGrid => 'Hexranden';

  @override
  String get mapGridDescription =>
      'Zwarte randen rond hexen op de kaart tonen.';

  @override
  String get mapResourceIcons => 'Grondstofpictogrammen';

  @override
  String get mapResourceIconsDescription =>
      'Beschikbare grondstoffen op hexen tonen.';

  @override
  String get mapTerrainIcons => 'Terreinpictogrammen';

  @override
  String get mapTerrainIconsDescription =>
      'De terreinkenmerken van elke hex tonen.';

  @override
  String get mapHeightBadges => 'Hoogtelabels';

  @override
  String get mapHeightBadgesDescription =>
      'De vastgelegde hoogte van verhoogde hexen tonen.';

  @override
  String get mapElevationWalls => 'Hoogtewanden';

  @override
  String get mapElevationWallsDescription =>
      'Diepte bij verhoogde hexen tonen, rekening houdend met hun buren.';

  @override
  String get accessibilitySettings => 'Toegankelijkheid';

  @override
  String get reducedMotion => 'Beweging verminderen';

  @override
  String get reducedMotionDescription =>
      'Niet-essentiële animaties en overgangen vermijden.';

  @override
  String get highContrast => 'Hoog contrast';

  @override
  String get highContrastDescription =>
      'Het contrast van de gebruikersinterface verhogen.';

  @override
  String get resetSettings => 'Standaardwaarden herstellen';

  @override
  String get objectivesTitle => 'Strategische doelen';

  @override
  String get openObjectives => 'Doelen openen';

  @override
  String get closeObjectives => 'Doelen sluiten';

  @override
  String get objectivesEmpty => 'Deze kaart heeft geen doelen.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Beheerst door $player\nVoortgang: $turns / $required';
  }

  @override
  String get objectiveControlUnknown => 'Geen bekende eigenaar';

  @override
  String get objectivesAuthoredRules =>
      'Beheers deze locaties gedurende het vereiste aantal beurten.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruïnes',
      'strategicPass': 'Strategische pas',
      'holySite': 'Heilige plaats',
      'legendaryResource': 'Legendarische grondstof',
      'other': 'Strategisch doel',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Partij afgelopen';

  @override
  String outcomeWinner(String playerId) {
    return 'Winnaar: $playerId';
  }

  @override
  String get outcomeNoWinner => 'Geen winnaar';

  @override
  String get outcomeFinalScore => 'Eindscore';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId: $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Stadsbalans',
      'sources': 'Opbrengstbronnen',
      'gross': 'Vóór aanpassingen',
      'net': 'Uiteindelijke opbrengst',
      'growth': 'Bevolkingsgroei',
      'storedFood': 'Opgeslagen voedsel',
      'growthCost': 'Voedsel nodig voor groei',
      'populationUpkeep': 'Bevolkingsonderhoud',
      'netFood': 'Voedseloverschot',
      'foodAfterBuildings': 'Voedsel na gebouwen',
      'stabilityFoodBonus': 'Voedselbonus door stabiliteit',
      'foodDeposit': 'Opgeslagen voedsel per beurt',
      'growthHalted': 'Groei gestopt',
      'noGrowthEstimate': 'Geen groei bij het huidige tempo',
      'estimateHint':
          'De schatting gaat uit van een gelijkblijvende voedselopslag per beurt.',
      'science': 'Wetenschap per beurt',
      'base': 'Basiswetenschap',
      'buildings': 'Gebouwen',
      'specialization': 'Specialisatie',
      'technology': 'Technologie',
      'capAdjustment': 'Aanpassing wetenschapslimiet',
      'artifacts': 'Artefacten',
      'wonders': 'Wonderen',
      'project': 'Actief project',
      'total': 'Totaal',
      'cohesion': 'Samenhang',
      'coreCity': 'Kernstad',
      'distance': 'Afstand tot de kern',
      'connected': 'Verbonden met de kernstad',
      'disconnected': 'Niet verbonden met de kernstad',
      'cohesionCost': 'Samenhangskosten',
      'projectProduction': 'Omgezette productie',
      'projectOutput': 'Projectopbrengst',
      'before': 'Basis',
      'adjustment': 'Effecten',
      'after': 'Netto',
      'growthStabilityShort': 'Lage stabiliteit',
      'growthFoodShort': 'Geen groei',
      'growthStabilityHint':
          'Door de lage stabiliteit wordt er geen voedsel opgeslagen. Verhoog de stabiliteit van het rijk om weer voorraden op te bouwen.',
      'growthFoodHint':
          'Er wordt geen voedsel opgeslagen. Wijs inwoners toe aan velden die meer voedsel opleveren.',
      'growthEstimateUnavailable': 'Geen groeiprognose beschikbaar',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'Stadscentrum',
      'population': 'Werk door bevolking',
      'worker': 'Werk door eenheden',
      'passiveImprovement': 'Passieve verbeteringen',
      'artifact': 'Artefacten',
      'buildings': 'Gebouwen',
      'wonders': 'Wonderen',
      'technology': 'Technologie',
      'specialization': 'Specialisatie',
      'technologyGoldBonus': 'Goudbonus door technologie',
      'wonderGoldBonus': 'Goudbonus door wonderen',
      'stability': 'Stabiliteitsaanpassing',
      'wonderProductionBonus': 'Productiebonus door wonderen',
      'populationUpkeep': 'Bevolkingsonderhoud',
      'wealthProject': 'Welvaartsproject',
      'roadConnection': 'Wegverbinding',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Groei over $turns beurten bij dit tempo',
      one: 'Groei over 1 beurt bij dit tempo',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Stad',
      'foundingTitle': 'Een stad stichten',
      'loading': 'Stadsgegevens worden geladen',
      'owner': 'Eigenaar',
      'unknownOwner': 'Onbekende eigenaar',
      'completedStructures': 'Gebouwen en wonderen',
      'noCompletedStructures': 'Geen voltooide gebouwen of wonderen.',
      'health': 'Gezondheid',
      'population': 'Bevolking',
      'territory': 'Gebied',
      'foundingSelection': 'Begingebied',
      'foundingConfirm': 'Stad stichten',
      'foundingCancel': 'Annuleren',
      'foundingLocked': 'Je kunt nu geen bevelen geven.',
      'foundingIncomplete': 'Kies eerst geldige stadstegels.',
      'executing': 'Stadsactie wordt toegepast',
      'cityYield': 'Opbrengst',
      'food': 'Voedsel',
      'production': 'Productie',
      'gold': 'Goud',
      'defense': 'Verdediging',
      'workedHexes': 'Bewerkte hexen',
      'workedHexSelect': 'Bewerkte hexen beheren',
      'workedHexHint':
          'Selecteer een gemarkeerde hex onder jouw controle op de kaart.',
      'expansion': 'Gewenste uitbreiding',
      'expansionSelect': 'Uitbreiding kiezen',
      'expansionHint': 'Selecteer een gemarkeerde uitbreidingshex op de kaart.',
      'managementCancel': 'Kaartselectie afronden',
      'pinned': 'Vastgezet',
      'automatic': 'Automatisch',
      'pinTiles':
          'Kies een tegel om die vast te zetten. Kies nogmaals om die los te maken.',
      'pinLimit': 'Maak eerst een tegel los om een andere toe te wijzen.',
      'noTiles': 'Er zijn nog geen tegels om toe te wijzen.',
      'finish': 'Klaar',
      'perTurn': 'Per beurt',
      'tilePinned': 'Veld vastgezet',
      'tileUnpinned': 'Veld losgemaakt',
      'outputUnchanged': 'Stadsopbrengst ongewijzigd',
      'currentTileOutput':
          'De cijfers op de velden tonen hun huidige bijdrage.',
      'other': 'Stad',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Het stadsverzoek kon niet worden voltooid.',
      'responseIncompatible':
          'Het stadsantwoord is niet compatibel met deze client.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'De speltoestand is veranderd. Controleer de stad en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'cityFounderNotFound': 'De stichtende eenheid is niet meer beschikbaar.',
      'cityFounderNotControlled':
          'Deze speler bestuurt de stichtende eenheid niet.',
      'cityFounderBusy': 'De stichtende eenheid is bezig.',
      'cityFounderInvalid': 'Die eenheid kan geen stad stichten.',
      'cityFounderNoSettlers': 'De stichtende eenheid heeft geen kolonisten.',
      'citySiteInvalid': 'Op die plaats kan geen stad worden gesticht.',
      'cityCenterOccupied': 'Het stadscentrum is bezet.',
      'cityCenterClaimed': 'Het stadscentrum is al opgeëist.',
      'cityCenterTooClose':
          'Het stadscentrum ligt te dicht bij een andere stad.',
      'cityControlledHexesInvalid':
          'Het geselecteerde begingebied is ongeldig.',
      'cityNotFound': 'Die stad is niet meer beschikbaar.',
      'cityNotControlled': 'Deze speler bestuurt die stad niet.',
      'workedHexUnavailable': 'Die bewerkte hex is niet beschikbaar.',
      'workedHexLimitReached':
          'De stad heeft haar limiet voor bewerkte hexen bereikt.',
      'cityExpansionHexUnavailable': 'Die uitbreidingshex is niet beschikbaar.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het stadsverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Werker',
      'loading': 'Werkeropties worden geladen',
      'empty': 'Er is momenteel geen werkeractie beschikbaar.',
      'executing': 'Werkeractie wordt toegepast',
      'buildCharges': 'Bouwacties',
      'progress': 'Voortgang',
      'assigned': 'Toegewezen hex',
      'openActions': 'Hex verbeteren',
      'closeActions': 'Selectie annuleren',
      'selectImprovement': 'Selecteren',
      'confirmImprovement': 'Verbetering bevestigen',
      'cancelJob': 'Bouw annuleren',
      'assign': 'Aan hex toewijzen',
      'cancelAssignment': 'Toewijzing annuleren',
      'buildRoad': 'Weg aanleggen',
      'automate': 'Automatiseren',
      'plannedWork': 'Gepland werk',
      'recommended': 'Aanbevolen',
      'selected': 'Geselecteerd',
      'blocked': 'Niet beschikbaar',
      'noChange': 'Geen wijziging in opbrengst',
      'other': 'Werker',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'Hier niet beschikbaar',
      'notControlled': 'Buiten het stadsgebied',
      'cityCenter': 'Stadscentrum',
      'alreadyImproved': 'Al verbeterd',
      'requiresResearch': 'Onderzoek vereist',
      'requiresTerrain': 'Ongeschikt terrein',
      'requiresRiver': 'Rivier vereist',
      'requiresResource': 'Benodigde grondstof ontbreekt',
      'other': 'Hier niet beschikbaar',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Mogelijke verliezen na terugtrekking';

  @override
  String get roadRepairImpact => 'Effect van de reparatie';

  @override
  String get roadImpactCities => 'Steden met een verbindingsbonus';

  @override
  String get roadImpactUnits => 'Eenheden met bevoorrading';

  @override
  String get roadImpactEstimate =>
      'De schatting is gebaseerd op zichtbare wegen en vijandelijke troepen. Er kunnen andere routes zijn.';

  @override
  String get roadImpactUnknown =>
      'De zichtbare wegen geven geen uitsluitsel over verliezen.';

  @override
  String roadDamageCount(int count) {
    return 'Beschadigde wegen · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Toon schade op $col, $row';
  }

  @override
  String get roadDamageHint =>
      'Een oranje onderbreking markeert een beschadigde weg. Stuur er een arbeider heen om de weg te repareren.';

  @override
  String get roadRepairFind => 'Reparaties plannen';

  @override
  String get roadRepairPriorityArmy => 'Leger';

  @override
  String get repairPriorityShortage => 'Tekorten';

  @override
  String get repairRelievesShortage => 'Helpt een tekort te verkleinen';

  @override
  String get roadRepairPriorityEconomy => 'Economie';

  @override
  String get roadRepairUnavailable =>
      'Geen veilige route naar de beschadigde locatie. Controleer het zicht en vijanden in de buurt.';

  @override
  String get roadRepairActive => 'Lopende reparaties';

  @override
  String get roadRepairStopped => 'Reparatie onderbroken';

  @override
  String get roadRepairConfirm => 'Arbeider sturen';

  @override
  String get roadRepairSafety =>
      'De arbeider verplaatst zich één vak per beurt en voert de reparatie uit in de beurt na aankomst. Bij gevaar stopt de opdracht.';

  @override
  String get roadRepairCities => 'Herstelde stadsbonussen';

  @override
  String get roadRepairNow => 'Deze beurt';

  @override
  String get roadRepairAllAssigned =>
      'Aan elke beschadigde locatie is al een arbeider toegewezen.';

  @override
  String get pillageImprovement => 'Verbetering plunderen';

  @override
  String get repairImprovement => 'Verbetering herstellen';

  @override
  String get pillageImprovementEffect =>
      'Tot het herstel verliest het vak zijn bonus en stopt eventuele winning. Het verlies van de stad hangt af van het gebruik van dit vak.';

  @override
  String get repairImprovementEffect =>
      'Herstel de bonus zonder een bouwlading te gebruiken. De winst van de stad hangt af van het gebruik van dit vak.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource per beurt';
  }

  @override
  String get improvementDamageStatus => 'Geplunderd';

  @override
  String get pillagedImprovement =>
      'Geplunderd. De bonus keert terug zodra een arbeider de verbetering herstelt.';

  @override
  String improvementDamageCount(int count) {
    return 'Beschadigde verbeteringen · $count';
  }

  @override
  String get improvementDamageHint =>
      'Stuur een arbeider naar het vak om de schade te herstellen.';

  @override
  String get pillageRoad => 'Weg plunderen';

  @override
  String get repairRoad => 'Weg herstellen';

  @override
  String get pillageRoadEffect =>
      'Tot de reparatie versnelt dit wegdeel de verplaatsing niet meer en stopt de aanvoer hier. De vijand kan via andere routes bevoorraad blijven. Tegelverbeteringen blijven intact.';

  @override
  String get repairRoadEffect =>
      'Dit wegdeel versnelt de verplaatsing weer. De bevoorrading kan hervatten als de route naar je stad vrij is.';

  @override
  String get workerRoadPlan => 'Weg naar een stad plannen';

  @override
  String get workerRoadChoose => 'Kies een bestemming';

  @override
  String get workerRoadConfirm => 'Bouw starten';

  @override
  String workerRoadSegments(int count) {
    return 'Nieuwe wegdelen · $count';
  }

  @override
  String get workerRoadSafety =>
      'De arbeider stopt bij gevaar. De bevoorrading wordt getoond voordat de kaartlimiet wordt toegepast.';

  @override
  String workerRoadActive(String city) {
    return 'Weg naar $city';
  }

  @override
  String get workerRoadHint =>
      'Begin in of naast je stad of op een aangesloten weg. Verken een veilige route naar een andere stad.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Het werkerverzoek kon niet worden voltooid.',
      'responseIncompatible':
          'Het werkerantwoord is niet compatibel met deze client.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'De speltoestand is veranderd. Controleer de werker en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'workerNotFound': 'De werker is niet meer beschikbaar.',
      'workerNotControlled': 'Deze speler bestuurt de werker niet.',
      'workerUnavailable': 'De werker is niet beschikbaar.',
      'workerNoMovementPoints': 'De werker heeft geen bewegingspunten.',
      'workerQueuedPathActive':
          'De werker heeft een actieve verplaatsingsopdracht.',
      'workerImprovementNotSelected': 'Selecteer eerst een verbetering.',
      'workerActionNotControlled':
          'Deze speler beheert de openstaande werkeractie niet.',
      'workerImprovementUnavailable': 'Die verbetering is niet beschikbaar.',
      'workerJobNotActive': 'De werker heeft geen actieve bouwopdracht.',
      'workerAssignmentUnavailable':
          'De werker kan hier niet worden toegewezen.',
      'workerAssignmentNotActive': 'De werker heeft geen actieve toewijzing.',
      'workerRoadUnavailable': 'Hier kan geen weg worden aangelegd.',
      'roadConstructionExistingRoad': 'Hier ligt al een weg.',
      'roadConstructionCity':
          'Op een stadscentrum kan geen weg worden aangelegd.',
      'roadConstructionEnemyTerritory':
          'In vijandelijk gebied kan geen weg worden aangelegd.',
      'roadConstructionImpassableTerrain':
          'Op dit terrein kan geen weg worden aangelegd.',
      'workerAutomationNotActive': 'Werkerautomatisering is niet actief.',
      'workerAutomationNoTarget':
          'Werkerautomatisering heeft geen doel gevonden.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het werkerverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'Eenmalige kosten';

  @override
  String productionOilUpkeep(int amount) {
    return 'Onderhoud · $amount olie/beurt';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Productie en grondstoffen',
      'loading': 'Productieopties worden geladen',
      'executing': 'Stadsproductie wordt bijgewerkt',
      'current': 'Huidige productie',
      'invested': 'Geïnvesteerd',
      'overflow': 'Overschot',
      'resources': 'Strategische grondstoffen',
      'buildings': 'Gebouwen',
      'units': 'Eenheden',
      'projects': 'Projecten',
      'wonders': 'Wereldwonderen',
      'specializations': 'Specialisaties',
      'rush': 'Productie versnellen',
      'cost': 'kosten',
      'requires': 'vereist',
      'empty': 'Er is momenteel geen optie beschikbaar.',
      'choose': 'Kies een productiedoel voor deze stad.',
      'ready': 'Klaar voor voltooiing',
      'spawnBlocked': 'Wachten op een vrij veld',
      'noEstimate': 'Geen tijdschatting',
      'continuous': 'Doorlopend project',
      'futureBuildings': 'Toekomstige gebouwen',
      'futureBuildingsHint': 'Ontgrendel deze gebouwen door onderzoek.',
      'completedBuildings': 'Voltooide gebouwen',
      'produce': 'Produceren',
      'inProgress': 'Bezig',
      'details': 'Details',
      'completed': 'Voltooid in deze stad',
      'search': 'Productie zoeken',
      'clearSearch': 'Zoekopdracht wissen',
      'noSearchResults': 'Geen overeenkomende productie',
      'other': 'Productie',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Het productieverzoek kon niet worden voltooid.',
      'responseIncompatible': 'Het productieantwoord is niet compatibel.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'De stad is veranderd. Controleer de productie en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'cityNotFound': 'De stad is niet meer beschikbaar.',
      'cityNotControlled': 'Deze speler bestuurt de stad niet.',
      'buildingNotAvailable': 'Dit gebouw is niet beschikbaar.',
      'unitProductionInvalidResourceOption': 'Die grondstofoptie is ongeldig.',
      'unitProductionNotAvailable': 'Deze eenheid is niet beschikbaar.',
      'unitProductionRequiresResource': 'Selecteer een grondstofoptie.',
      'unitProductionMissingStrategicResource':
          'Vereiste grondstoffen ontbreken.',
      'unitProductionRequiresCoast': 'Deze eenheid vereist een kuststad.',
      'unitSupplyLimitReached':
          'De bevoorradingslimiet voor eenheden is bereikt.',
      'wonderNotAvailable': 'Dit wereldwonder is niet beschikbaar.',
      'citySpecializationLocked': 'Deze specialisatie is vergrendeld.',
      'citySpecializationUnchanged': 'Deze specialisatie is al actief.',
      'citySpecializationMissingBuilding': 'Een vereist gebouw ontbreekt.',
      'productionQueueEmpty': 'De productiewachtrij is leeg.',
      'projectCannotBeRushed':
          'Een doorlopend project kan niet worden versneld.',
      'rushProductionUnavailable': 'Productie versnellen is niet beschikbaar.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het productieverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Wereldartefacten',
      'executing': 'Artefactactie wordt toegepast',
      'startExcavation': 'Opgraving starten',
      'storeInCity': 'In stad opslaan',
      'targetPlayer': 'Ontvangende speler',
      'onMap': 'Op de kaart bij',
      'carried': 'Gedragen door',
      'stored': 'Opgeslagen in',
      'excavation': 'Opgraving bij',
      'turnsRemaining': 'beurten resterend',
      'excavateStep': 'Opgraven',
      'carryStep': 'Dragen',
      'storeStep': 'Opslaan',
      'bonus': 'Bonus in de stad',
      'distinct': 'Unieke artefacten',
      'unknownUnit': 'Onbekende eenheid',
      'unknownCity': 'Onbekende stad',
      'trade': 'Artefact overdragen',
      'offeredGold': 'Goud meegeven',
      'other': 'Artefact',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Oude keizerskroon',
      'astronomersTablets': 'Tabletten van de astronoom',
      'prophetMask': 'Masker van de profeet',
      'heroSword': 'Zwaard van de held',
      'merchantsSeal': 'Zegel van de koopman',
      'firstPeoplesChronicle': 'Kroniek van het eerste volk',
      'templeReliquary': 'Tempelreliekschrijn',
      'queensMirror': 'Spiegel van de koningin',
      'other': 'Wereldartefact',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Het symbool van een verdwenen dynastie.',
      'astronomersTablets': 'Oude sterrenkaarten die in steen zijn gegraveerd.',
      'prophetMask': 'Een ceremonieel masker van de vroegere orakels.',
      'heroSword': 'Het wapen van een legendarische bevelhebber.',
      'merchantsSeal': 'Het teken van de eerste koopmansgilden.',
      'firstPeoplesChronicle':
          'Een kroniek van de oudste nederzettingen en grenzen.',
      'templeReliquary': 'Een heilig vat uit een verdwenen tempel.',
      'queensMirror': 'Een erfstuk van het koninklijk hof.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 verdediging',
      'astronomersTablets': '+1 wetenschap',
      'prophetMask': '+1 goud',
      'heroSword': '+2 XP voor hier opgeleide eenheden',
      'merchantsSeal': '+2 goud',
      'firstPeoplesChronicle': '+1 voedsel',
      'templeReliquary': '+1 voedsel en +1 verdediging',
      'queensMirror': '+1 goud',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' en $gold goud',
      zero: '',
    );
    return '$recipient ontvangt meteen ‘$artifact’$_temp0.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Gedragen door $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Opgeslagen in $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Het artefactverzoek kon niet worden voltooid.',
      'responseIncompatible': 'Het artefactantwoord is niet compatibel.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'De speltoestand is veranderd. Controleer het artefact en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'unitNotFound': 'De eenheid is niet meer beschikbaar.',
      'unitNotControlled': 'Deze speler bestuurt de eenheid niet.',
      'unitUnavailable': 'De eenheid is niet beschikbaar.',
      'unitAlreadyCarryingArtifact': 'De eenheid draagt al een artefact.',
      'artifactNotFound': 'Het artefact is niet meer beschikbaar.',
      'unitNotCarryingArtifact': 'De eenheid draagt geen artefact.',
      'cityNotFound': 'De stad is niet meer beschikbaar.',
      'cityNotControlled': 'Deze speler bestuurt de stad niet.',
      'unitNotInCity': 'De eenheid bevindt zich niet in die stad.',
      'cityArtifactSlotFull': 'De artefactplaats van de stad is vol.',
      'artifactTradeActorUnavailable':
          'Deze speler kan geen artefacten verhandelen.',
      'artifactTradeTargetInvalid': 'De ontvangende speler is ongeldig.',
      'artifactTradeGoldInvalid': 'Het goudaanbod is ongeldig.',
      'artifactTradeBlockedByWar': 'Oorlog blokkeert de artefacthandel.',
      'artifactTradeGoldUnavailable':
          'Het aangeboden goud is niet beschikbaar.',
      'offeredArtifactUnavailable':
          'Het aangeboden artefact is niet beschikbaar.',
      'targetArtifactSlotUnavailable':
          'De ontvanger heeft geen artefactplaats.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het artefactverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Actief onderzoek tonen';

  @override
  String get researchLocateSelection => 'Geselecteerde technologie tonen';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Aanbevelingen',
      'title': 'Onderzoek',
      'open': 'Onderzoek openen',
      'close': 'Onderzoek sluiten',
      'loading': 'Onderzoeksopties worden geladen',
      'retry': 'Opnieuw proberen',
      'selecting': 'Technologie wordt geselecteerd',
      'selectionRequired': 'Selecteer een technologie om door te gaan',
      'sciencePerTurn': 'Wetenschap per beurt',
      'overflow': 'Opgeslagen wetenschap',
      'active': 'Actieve technologie',
      'none': 'Geen',
      'cost': 'Kosten',
      'progress': 'Voortgang',
      'boost': 'Kostenkorting door impuls',
      'prerequisites': 'Vereisten',
      'blockedBy': 'Geblokkeerd door',
      'unlocks': 'Ontgrendelt',
      'choose': 'Selecteren',
      'tree': 'Technologieboom',
      'catalog': 'Onderzoekscatalogus',
      'backToTree': 'Terug naar de boom',
      'treeUnavailable': 'Het afhankelijkheidsdiagram is niet beschikbaar.',
      'other': 'Onderzoek',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Onderzocht',
      'active': 'Actief',
      'available': 'Beschikbaar',
      'lockedByPrerequisites': 'Vereisten nodig',
      'lockedByTechnology': 'Geblokkeerd door technologie',
      'other': 'Niet beschikbaar',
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
      'requestFailed': 'Het onderzoeksverzoek kon niet worden voltooid.',
      'responseIncompatible': 'Het onderzoeksantwoord is niet compatibel.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'Het onderzoek is veranderd. Controleer de opties en probeer het opnieuw.',
      'technologyPlayerNotControlled':
          'Deze speler kan geen onderzoek selecteren.',
      'technologyNotAvailable': 'Deze technologie is niet beschikbaar.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het onderzoeksverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatie',
      'open': 'Diplomatie openen',
      'close': 'Diplomatie sluiten',
      'noContacts': 'Geen contacten',
      'compose': 'Nieuwe actie',
      'target': 'Gesprekspartner',
      'action': 'Actie',
      'send': 'Verzenden',
      'invalid': 'Controleer de voorwaarden in het formulier.',
      'pending': 'Diplomatieke actie wordt verzonden',
      'relations': 'Relaties',
      'proposals': 'Voorstellen',
      'messages': 'Privéberichten',
      'agreements': 'Grondstoffenovereenkomsten',
      'accept': 'Accepteren',
      'reject': 'Afwijzen',
      'amount': 'Hoeveelheid',
      'goldPerTurn': 'Goud per beurt',
      'duration': 'Beurten',
      'resource': 'Grondstof',
      'offered': 'Aangeboden grondstof',
      'requested': 'Gevraagde grondstof',
      'topic': 'Onderwerp',
      'other': 'Diplomatie',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Het diplomatieverzoek kon niet worden voltooid.',
      'responseIncompatible': 'Het diplomatieantwoord is niet compatibel.',
      'sessionUnavailable': 'De lokale spelsessie is niet beschikbaar.',
      'staleRevision':
          'De diplomatieke situatie is veranderd. Controleer de huidige toestand en probeer het opnieuw.',
      'matchFinished': 'De partij is al afgelopen.',
      'diplomacyPlayerNotControlled':
          'Deze speler kan geen diplomatieke acties uitvoeren.',
      'diplomacyTargetNotDiscovered':
          'Deze gesprekspartner is niet beschikbaar.',
      'diplomacyProposalNotAllowed': 'Dit voorstel is niet toegestaan.',
      'diplomacyDuplicateProposal': 'Dit voorstel bestaat al.',
      'diplomacyProposalNotFound': 'Dit voorstel bestaat niet meer.',
      'diplomacyProposalPaymentUnavailable':
          'De betaling voor het voorstel is niet beschikbaar.',
      'diplomacyMessageCooldown':
          'Er is te kort geleden een vergelijkbaar bericht verzonden.',
      'diplomacyDuplicateMessage': 'Dit bericht bestaat al.',
      'diplomacyMessageNotFound': 'Dit bericht bestaat niet meer.',
      'diplomacyMessageUnavailable': 'Dit bericht kan nu niet worden gebruikt.',
      'diplomacyTruceActive': 'Er is een wapenstilstand actief.',
      'diplomacyWarAlreadyActive': 'Er is al oorlog.',
      'diplomacyInvalidGoldAmount': 'De hoeveelheid goud is ongeldig.',
      'diplomacyGoldGiftBlockedByRelation':
          'Deze relatie blokkeert goudgiften.',
      'diplomacyGoldUnavailable': 'Het vereiste goud is niet beschikbaar.',
      'diplomacyGoldGiftUnavailable': 'Deze goudgift is niet beschikbaar.',
      'invalidResourceTradeTarget':
          'De ontvanger van de grondstoffenhandel is ongeldig.',
      'invalidResourceTradeResource': 'De geselecteerde grondstof is ongeldig.',
      'invalidResourceTradeTerms':
          'De voorwaarden van de grondstoffenhandel zijn ongeldig.',
      'resourceTradeBlockedByWar': 'Oorlog blokkeert deze grondstoffenhandel.',
      'resourceTradeGoldUnavailable':
          'Het goud voor de handel is niet beschikbaar.',
      'resourceTradeAlreadyActive': 'Deze grondstoffenhandel is al actief.',
      'invalidResourceTradeAgreementId':
          'De identificatie van de overeenkomst is ongeldig.',
      'resourceTradeAgreementIdConflict':
          'De identificatie van de overeenkomst veroorzaakt een conflict.',
      'resourceTradeExportUnavailable':
          'De grondstofexport is niet beschikbaar.',
      'resourceTradeOfferUnavailable':
          'De aangeboden grondstof is niet beschikbaar.',
      'resourceTradeRequestUnavailable':
          'De gevraagde grondstof is niet beschikbaar.',
      'stateRevisionOverflow':
          'De speltoestand kan niet verder worden bijgewerkt.',
      'other': 'Het diplomatieverzoek kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Boerderij',
      'riverFarm': 'Rivierboerderij',
      'mine': 'Mijn',
      'lumberMill': 'Zagerij',
      'pasture': 'Weide',
      'camp': 'Kamp',
      'quarry': 'Steengroeve',
      'fishingBoats': 'Vissersboten',
      'orchard': 'Boomgaard',
      'plantation': 'Plantage',
      'vineyard': 'Wijngaard',
      'tradingPost': 'Handelspost',
      'prospectorCamp': 'Prospectiekamp',
      'horseRanch': 'Paardenfokkerij',
      'pearlDivers': 'Parelduikers',
      'coalShaft': 'Kolenschacht',
      'oilWell': 'Oliebron',
      'bauxiteMine': 'Bauxietmijn',
      'uraniumMine': 'Uraniummijn',
      'wheat': 'Tarwe',
      'fish': 'Vis',
      'deer': 'Hert',
      'sheep': 'Schaap',
      'rice': 'Rijst',
      'cow': 'Koe',
      'apple': 'Appel',
      'banana': 'Banaan',
      'citrus': 'Citrusvruchten',
      'gold': 'Goud',
      'silver': 'Zilver',
      'gems': 'Edelstenen',
      'silk': 'Zijde',
      'spices': 'Specerijen',
      'cotton': 'Katoen',
      'grapes': 'Druiven',
      'ivory': 'Ivoor',
      'pearls': 'Parels',
      'coffee': 'Koffie',
      'cocoa': 'Cacao',
      'tobacco': 'Tabak',
      'sugar': 'Suiker',
      'iron': 'IJzer',
      'coal': 'Steenkool',
      'oil': 'Olie',
      'aluminium': 'Aluminium',
      'uranium': 'Uranium',
      'horses': 'Paarden',
      'marble': 'Marmer',
      'commander': 'Commandant',
      'warrior': 'Krijger',
      'archer': 'Boogschutter',
      'settler': 'Kolonist',
      'worker': 'Werker',
      'merchant': 'Koopman',
      'scout': 'Verkenner',
      'spearman': 'Speerdrager',
      'cavalry': 'Cavalerie',
      'catapult': 'Katapult',
      'heavyInfantry': 'Zware infanterie',
      'fieldCannon': 'Veldkanon',
      'rifleman': 'Geweerschutter',
      'tank': 'Tank',
      'scoutShip': 'Verkenningsschip',
      'warship': 'Oorlogsschip',
      'reconPlane': 'Verkenningsvliegtuig',
      'building': 'Gebouw',
      'improvement': 'Verbetering',
      'resourceVisibility': 'Grondstofzichtbaarheid',
      'unit': 'Eenheid',
      'wonder': 'Wereldwonder',
      'friendly': 'Vriendelijk',
      'neutral': 'Neutraal',
      'hostile': 'Vijandig',
      'truce': 'Wapenstilstand',
      'war': 'Oorlog',
      'warning': 'Waarschuwing',
      'complaint': 'Klacht',
      'request': 'Verzoek',
      'praise': 'Lof',
      'threat': 'Dreiging',
      'cooperation': 'Samenwerking',
      'troopsNearCities': 'Troepen bij steden',
      'citiesTooClose': 'Steden te dichtbij',
      'blockedRoutes': 'Geblokkeerde routes',
      'withdrawScouts': 'Verkenners terugtrekken',
      'avoidEscalation': 'Escalatie vermijden',
      'commonEnemy': 'Gemeenschappelijke vijand',
      'expansionProvocation': 'Provocatie door uitbreiding',
      'peacefulPraise': 'Lof voor vreedzaam gedrag',
      'conciliatory': 'Verzoenend',
      'evasive': 'Ontwijkend',
      'aggressive': 'Agressief',
      'declareWar': 'Oorlog verklaren',
      'goldGift': 'Goudgift',
      'friendshipProposal': 'Vriendschapsvoorstel',
      'truceProposal': 'Wapenstilstandsvoorstel',
      'message': 'Bericht',
      'resourceTrade': 'Grondstoffenhandel',
      'resourceExchange': 'Grondstoffenruil',
      'granary': 'Graanschuur',
      'workshop': 'Werkplaats',
      'industry': 'Industrie',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Landbouw',
      'woodworking': 'Houtbewerking',
      'mining': 'Mijnbouw',
      'animalHusbandry': 'Veeteelt',
      'hunting': 'Jacht',
      'fishing': 'Visserij',
      'craftsmanship': 'Ambacht',
      'trade': 'Handel',
      'storage': 'Opslag',
      'waterEngineering': 'Waterbouw',
      'stoneworking': 'Steenbewerking',
      'militaryOrganization': 'Militaire organisatie',
      'advancedTrade': 'Geavanceerde handel',
      'construction': 'Bouwkunde',
      'navigation': 'Navigatie',
      'irrigation': 'Irrigatie',
      'banking': 'Bankwezen',
      'engineering': 'Techniek',
      'metallurgy': 'Metallurgie',
      'horsebackRiding': 'Paardrijden',
      'ironWorking': 'IJzerbewerking',
      'coalMining': 'Steenkoolwinning',
      'machinery': 'Machines',
      'administration': 'Bestuur',
      'logistics': 'Logistiek',
      'shipbuilding': 'Scheepsbouw',
      'tactics': 'Tactiek',
      'economy': 'Economie',
      'urbanization': 'Verstedelijking',
      'fortifications': 'Vestingwerken',
      'strategy': 'Strategie',
      'specialization': 'Specialisatie',
      'writing': 'Schrift',
      'mathematics': 'Wiskunde',
      'medicine': 'Geneeskunde',
      'civilService': 'Ambtenarenapparaat',
      'siegecraft': 'Belegeringstechniek',
      'cartography': 'Cartografie',
      'guilds': 'Gilden',
      'law': 'Recht',
      'education': 'Onderwijs',
      'urbanPlanning': 'Stedenbouw',
      'navalDoctrine': 'Marinedoctrine',
      'steel': 'Staal',
      'bureaucracy': 'Bureaucratie',
      'nationalism': 'Nationalisme',
      'scientificMethod': 'Wetenschappelijke methode',
      'steamPower': 'Stoomkracht',
      'electricity': 'Elektriciteit',
      'combustion': 'Verbranding',
      'flight': 'Luchtvaart',
      'massProduction': 'Massaproductie',
      'radio': 'Radio',
      'nuclearPhysics': 'Kernfysica',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Groei',
      'industry': 'Industrie',
      'commerce': 'Handel',
      'science': 'Wetenschap',
      'military': 'Militair',
      'wealth': 'Rijkdom',
      'research': 'Onderzoek',
      'granary': 'Graanschuur',
      'waterMill': 'Watermolen',
      'workshop': 'Werkplaats',
      'storehouse': 'Pakhuis',
      'housing': 'Woningen',
      'merchantHall': 'Koopmanshal',
      'stonemason': 'Steenhouwer',
      'barracks': 'Kazerne',
      'marketplace': 'Marktplaats',
      'port': 'Haven',
      'aqueduct': 'Aquaduct',
      'forge': 'Smidse',
      'stable': 'Stal',
      'bank': 'Bank',
      'buildersGuild': 'Bouwgilde',
      'factory': 'Fabriek',
      'lighthouse': 'Vuurtoren',
      'trainingGrounds': 'Oefenterrein',
      'townHall': 'Stadhuis',
      'monument': 'Monument',
      'archive': 'Archief',
      'academy': 'Academie',
      'university': 'Universiteit',
      'observatory': 'Observatorium',
      'laboratory': 'Laboratorium',
      'reactor': 'Reactor',
      'courthouse': 'Gerechtsgebouw',
      'court': 'Hof',
      'governorsOffice': 'Gouverneurskantoor',
      'surveyorsOffice': 'Landmeterskantoor',
      'planningOffice': 'Planningskantoor',
      'apothecary': 'Apotheek',
      'publicBaths': 'Openbare baden',
      'hospital': 'Ziekenhuis',
      'ministries': 'Ministeries',
      'walls': 'Stadsmuren',
      'armory': 'Wapenkamer',
      'siegeWorkshop': 'Belegeringswerkplaats',
      'citadel': 'Citadel',
      'warCollege': 'Krijgsacademie',
      'conscriptionOffice': 'Dienstplichtkantoor',
      'borderFort': 'Grensfort',
      'airfield': 'Vliegveld',
      'artisansGuild': 'Ambachtsgilde',
      'masterWorkshop': 'Meesterwerkplaats',
      'steelworks': 'Staalfabriek',
      'railDepot': 'Spoorwegdepot',
      'powerPlant': 'Elektriciteitscentrale',
      'assemblyPlant': 'Assemblagefabriek',
      'refinery': 'Raffinaderij',
      'mapRoom': 'Kaartenkamer',
      'shipyard': 'Scheepswerf',
      'dryDock': 'Droogdok',
      'navalAcademy': 'Marineacademie',
      'harborCustoms': 'Havendouane',
      'museum': 'Museum',
      'parliament': 'Parlement',
      'broadcastTower': 'Zendmast',
      'worldFairGrounds': 'Wereldtentoonstellingsterrein',
      'greatLibrary': 'Grote Bibliotheek',
      'hangingGardens': 'Hangende Tuinen',
      'greatWall': 'Grote Muur',
      'petra': 'Petra',
      'centralBank': 'Centrale Bank',
      'imperialUniversity': 'Keizerlijke Universiteit',
      'grandCathedral': 'Grote Kathedraal',
      'motherFactory': 'Moederfabriek',
      'nationalObservatory': 'Nationaal Observatorium',
      'svalbardSeedVault': 'Wereldzadenbank op Spitsbergen',
      'grandExposition': 'Grote Tentoonstelling',
      'other': 'Onbekende stadsinhoud',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Vriendschap',
      'truce': 'Wapenstilstand',
      'other': 'Onbekend voorstel',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Weg',
      'unitKilled': 'KO',
      'unitRetreated': 'Terugtocht',
      'artifactExcavationStarted': 'Opgraving',
      'artifactCarried': 'Artefact opgepakt',
      'artifactStored': 'Artefact opgeslagen',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'VOED',
      'production': 'PROD',
      'gold': 'GOUD',
      'defense': 'VERD',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement =>
      'Camera richten op bewegingen van mijn eenheden';

  @override
  String get followOwnUnitMovement =>
      'Bewegingen van mijn eenheden volgen met de camera';

  @override
  String get focusForeignUnitMovement =>
      'Camera richten op bewegingen van vijandelijke eenheden';

  @override
  String get followForeignUnitMovement =>
      'Bewegingen van vijandelijke eenheden volgen met de camera';

  @override
  String get gameSoundsLabel => 'Spelgeluiden';

  @override
  String get soundVolumeLabel => 'Geluidsvolume';

  @override
  String get gameMusicLabel => 'Spelmuziek';

  @override
  String get musicVolumeLabel => 'Muziekvolume';

  @override
  String get natureSoundsLabel => 'Natuurgeluiden';

  @override
  String get natureVolumeLabel => 'Volume van natuurgeluiden';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Ideale stadsplaats',
      'goodCitySite': 'Goede stadsplaats',
      'fertileField': 'Vruchtbaar veld',
      'fertilePlains': 'Vruchtbare vlakten',
      'richPlain': 'Rijke vlakte',
      'strategicBorderland': 'Strategisch grensland',
      'strategicField': 'Strategisch veld',
      'defensivePosition': 'Verdedigingspositie',
      'fertileForest': 'Vruchtbaar bos',
      'forestBackline': 'Bebost achterland',
      'forestForge': 'Industrieel bos',
      'wildLand': 'Wildernis',
      'richWilds': 'Rijke wildernis',
      'exoticBackline': 'Exotisch achterland',
      'difficultStrategicTerrain': 'Moeilijk strategisch terrein',
      'highGround': 'Hooggelegen terrein',
      'riverHills': 'Rivierheuvels',
      'industrialStronghold': 'Industrieel bolwerk',
      'richHills': 'Rijke heuvels',
      'barrenLand': 'Onvruchtbaar land',
      'oasis': 'Oase',
      'tradeOasis': 'Handelsoase',
      'desertDeposits': 'Woestijnafzettingen',
      'harshLand': 'Guur land',
      'coldPastures': 'Koude weiden',
      'resourceOutpost': 'Grondstoffenvoorpost',
      'hostileLand': 'Onherbergzaam land',
      'arcticDeposits': 'Arctische afzettingen',
      'coast': 'Kust',
      'fishingCoast': 'Visrijke kust',
      'richCoast': 'Rijke kust',
      'riverPort': 'Rivierhaven',
      'regionalPortHeart': 'Regionaal havenknooppunt',
      'openSea': 'Open zee',
      'naturalBarrier': 'Natuurlijke barrière',
      'promisingLand': 'Veelbelovend land',
      'weakLand': 'Weinig productief land',
      'ordinaryLand': 'Gewoon land',
      'mapTile': 'Kaarttegel',
      'other': 'Kaarttegel',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'Een waardevolle vestigingsplek waar voedsel, groei en uitbreidingspotentieel samenkomen.',
      'goodCitySite':
          'Degelijk terrein voor een stadscentrum met genoeg basiswaarde om vroege groei te ondersteunen.',
      'fertileField':
          'Grasland langs een rivier dat voedsel, bevolkingsgroei en verbeteringen door werkers bevordert.',
      'fertilePlains':
          'Open vlakten langs een rivier, nuttig voor een balans tussen voedsel en productie.',
      'richPlain':
          'Een waardevolle open tegel met luxegrondstoffen of handelswaarde die de moeite waard is om binnen de grenzen te brengen.',
      'strategicBorderland':
          'Goed land met strategische waarde, nuttig voor uitbreiding voordat rivalen het opeisen.',
      'strategicField':
          'Een vlaktetegel met strategische grondstoffen of invloed op de grenssituatie.',
      'defensivePosition':
          'Terrein dat de verdediging versterkt en helpt nabijgelegen toegangen te bewaken.',
      'fertileForest':
          'Een bos langs een rivier dat groeipotentieel met natuurlijke dekking combineert.',
      'forestBackline':
          'Een veiligere bostegel die groei of op jacht gerichte verbeteringen kan ondersteunen.',
      'forestForge':
          'Bos met industriële grondstoffen, veelbelovend voor productie zodra het is verbeterd.',
      'wildLand':
          'Dicht en lastig terrein, alleen nuttig met een duidelijk plan voor werkers of uitbreiding.',
      'richWilds':
          'Wild terrein met genoeg vruchtbaarheid of grondstoffen om zorgvuldige ontwikkeling te rechtvaardigen.',
      'exoticBackline':
          'Een jungle- of moerastegel met luxegrondstoffen voor latere uitbreiding en handel.',
      'difficultStrategicTerrain':
          'Lastig terrein met strategische grondstoffen: later krachtig, vroeg onhandig.',
      'highGround':
          'Heuvels die verdediging en kaartcontrole meer bevorderen dan snelle groei.',
      'riverHills':
          'Heuvels langs een rivier die verdediging met beter economisch potentieel combineren.',
      'industrialStronghold':
          'Heuvels met industriële grondstoffen, een sterk productiedoel voor een stad.',
      'richHills':
          'Heuvels met waardevolle grondstoffen, nuttig voor uitbreiding gericht op goud of productie.',
      'barrenLand':
          'Droog land met weinig directe waarde, tenzij latere technologie of grenzen het plan veranderen.',
      'oasis':
          'Woestijn met toegang tot een rivier, waardoor zwak land bruikbaar wordt voor groei.',
      'tradeOasis':
          'Een handelsplek in de woestijn die met de juiste verbetering waardevol kan worden.',
      'desertDeposits':
          'Slechte vestigingsgrond met een strategische afzetting die in latere tijdperken belangrijker wordt.',
      'harshLand':
          'Koud of ruig land met een beperkte vroege economie en trage ontwikkeling.',
      'coldPastures':
          'Koud terrein met genoeg weidewaarde om een grensstad te ondersteunen.',
      'resourceOutpost':
          'Afgelegen koud land dat vooral de moeite waard is vanwege de grondstof die het herbergt.',
      'hostileLand':
          'Onherbergzaam terrein met weinig vestigingswaarde en lage directe opbrengsten.',
      'arcticDeposits':
          'Besneeuwd grondstofgebied dat moeilijk bruikbaar is, maar strategisch belangrijk kan worden.',
      'coast':
          'Kustland dat toegang tot de zee en flexibele stadsgroei mogelijk maakt.',
      'fishingCoast':
          'Kust met voedselwaarde, een goede reden om dicht bij het water te werken of te vestigen.',
      'richCoast':
          'Luxegrondstoffen of handelswaarde aan de kust die de moeite waard zijn om binnen stadsgrenzen te brengen.',
      'riverPort':
          'Een riviermonding met handels- en verplaatsingswaarde voor een kuststad.',
      'regionalPortHeart':
          'Een sterk kustcentrum waar de waarde van rivier en grondstoffen samenkomt.',
      'openSea':
          'Water dat nuttig is voor schepen en verkenning, maar niet voor vestiging op land.',
      'naturalBarrier':
          'Onbegaanbaar terrein dat vooral beweging en verdediging beïnvloedt, in plaats van de economie.',
      'promisingLand':
          'Een doorgaans nuttige tegel met genoeg waarde om te inspecteren voordat je verdergaat.',
      'weakLand':
          'Terrein met lage opbrengsten dat vroeg in het spel zelden werkertijd verdient.',
      'ordinaryLand':
          'Een gewone tegel zonder uitgesproken sterke kant, nuttig als die in het stadsplan past.',
      'mapTile':
          'Een eenvoudige kaarttegel met te weinig informatie voor een duidelijk oordeel.',
      'other':
          'Een eenvoudige kaarttegel met te weinig informatie voor een duidelijk oordeel.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Goede ontwikkelingsplek',
      'defendHere': 'Goede verdedigingspositie',
      'exploitEconomy': 'De moeite waard om te benutten',
      'avoid': 'Zonder plan vermijden',
      'neutral': 'Inspecteren vóór verplaatsing',
      'other': 'Inspecteren vóór verplaatsing',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'Als het gebied vrij is van grenzen, overweeg dan hier een stad te stichten of een kolonist heen te sturen.',
      'defendHere':
          'Gebruik de positie om eenheden op te stellen, grenzen te beschermen of nabijgelegen steden te dekken.',
      'exploitEconomy':
          'Breng de tegel binnen je grenzen en wijs een werker toe zodra de stad ervan kan profiteren.',
      'avoid':
          'Sla de tegel vroeg over, tenzij een grondstof, route of militaire noodzaak de waarde verandert.',
      'neutral':
          'Verken naburige tegels en vergelijk grondstoffen voordat je een werker of kolonist inzet.',
      'other':
          'Verken naburige tegels en vergelijk grondstoffen voordat je een werker of kolonist inzet.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Hexinspectie',
      'close': 'Inspectie sluiten',
      'loading': 'Hex wordt geïnspecteerd…',
      'requestFailed':
          'De hex kon niet worden geïnspecteerd. Probeer het opnieuw.',
      'responseIncompatible':
          'Het antwoord op de hexinspectie is niet compatibel.',
      'sessionUnavailable': 'De spelsessie is niet beschikbaar.',
      'description': 'Beschrijving',
      'terrain': 'Terrein',
      'resources': 'Grondstoffen',
      'none': 'Geen',
      'height': 'Hoogte',
      'improvements': 'Mogelijke verbeteringen',
      'noImprovements': 'Geen passende verbeteringen.',
      'fromStart': 'Vanaf het begin beschikbaar',
      'unlocked': 'Technologie ontgrendeld',
      'locked': 'Technologie vereist',
      'riverBonus': 'Rivierbonus',
      'defenseBonus': 'Verdedigingsterrein',
      'outsideCity': 'Buiten de beheerde stadsgrenzen',
      'cityCenter': 'Stadscentrum',
      'alreadyImproved': 'Deze hex is al verbeterd',
      'objective': 'Kaartdoel',
      'other': 'Hexinspectie',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Bewerkt door $city';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns beurten',
      one: '1 beurt',
    );
    return 'Bouwtijd: $_temp0';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Oceaan',
      'coast': 'Kust',
      'lake': 'Meer',
      'plains': 'Vlakten',
      'grassland': 'Grasland',
      'desert': 'Woestijn',
      'tundra': 'Toendra',
      'snow': 'Sneeuw',
      'mountain': 'Berg',
      'hills': 'Heuvels',
      'wetlands': 'Moerasland',
      'jungle': 'Jungle',
      'forest': 'Bos',
      'river': 'Rivier',
      'other': 'Vlakten',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Gamepad';

  @override
  String get gamepadEnabled => 'Gamepadinvoer';

  @override
  String get gamepadDeadzone => 'Dode zone van gamepad';

  @override
  String get gamepadCameraSensitivity => 'Cameragevoeligheid van gamepad';

  @override
  String get gamepadInvertCameraY => 'Y-as van gamepadcamera omkeren';

  @override
  String get gamepadButtonBindings => 'Knoptoewijzingen';

  @override
  String get gamepadAxisBindings => 'Astoewijzingen';

  @override
  String get gamepadResetBindings => 'Toewijzingen herstellen';

  @override
  String get gamepadUnassigned => 'Niet toegewezen';

  @override
  String gamepadAssignedTo(String action) {
    return 'Toegewezen aan: $action';
  }

  @override
  String get gamepadActionConfirm => 'Bevestigen';

  @override
  String get gamepadActionCancel => 'Annuleren';

  @override
  String get gamepadActionMoveMode => 'Verplaatsingsmodus';

  @override
  String get gamepadActionInspect => 'Hex inspecteren';

  @override
  String get gamepadActionHudPrevious => 'Vorige interfacesectie';

  @override
  String get gamepadActionHudNext => 'Volgende interfacesectie';

  @override
  String get gamepadActionPrevious => 'Vorige openstaande actie';

  @override
  String get gamepadActionNext => 'Volgende openstaande actie';

  @override
  String get gamepadActionPrimary => 'Hoofdactie';

  @override
  String get gamepadActionUp => 'Richtingsknop omhoog';

  @override
  String get gamepadActionDown => 'Richtingsknop omlaag';

  @override
  String get gamepadActionLeft => 'Richtingsknop links';

  @override
  String get gamepadActionRight => 'Richtingsknop rechts';

  @override
  String get gamepadActionZoomIn => 'Inzoomen';

  @override
  String get gamepadActionZoomOut => 'Uitzoomen';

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
  String get gamepadControlLeftStickX => 'Linkerstick X';

  @override
  String get gamepadControlLeftStickY => 'Linkerstick Y';

  @override
  String get gamepadControlRightStickX => 'Rechterstick X';

  @override
  String get gamepadControlRightStickY => 'Rechterstick Y';

  @override
  String get gamepadControlLeftTrigger => 'Linkertrigger (LT)';

  @override
  String get gamepadControlRightTrigger => 'Rechtertrigger (RT)';

  @override
  String get keyboardSettings => 'Toetsenbord';

  @override
  String get keyboardScope =>
      'Kaartsneltoetsen werken wanneer de kaart toetsenbordfocus heeft. Klik op de kaart om de focus terug te geven.';

  @override
  String get keyboardPanKeys => 'W / A / S / D of pijltjestoetsen';

  @override
  String get keyboardPan => 'Camera verschuiven';

  @override
  String get keyboardSelect =>
      'De hex onder de aanwijzer of de huidige selectie selecteren';

  @override
  String get keyboardMove =>
      'Doelselectie voor verplaatsing van de geselecteerde eenheid omschakelen';

  @override
  String get keyboardInspect =>
      'De hex onder de aanwijzer, de geselecteerde hex of het midden van de weergave inspecteren';

  @override
  String get keyboardMapMode =>
      'Wisselen tussen grafische kaartweergave en tegelweergave';

  @override
  String get keyboardPending => 'Vorige / volgende openstaande beurtactie';

  @override
  String get keyboardSpace => 'Spatie';

  @override
  String get keyboardPrimary =>
      'Naar de volgende openstaande actie gaan; de beurt beëindigen als er geen acties meer zijn';

  @override
  String get keyboardCancel =>
      'Het actieve paneel sluiten of de huidige interactie annuleren';

  @override
  String get keyboardFocus =>
      'Het volgende / vorige bedieningselement focussen';

  @override
  String get textSize => 'Tekstgrootte';

  @override
  String get textSizeDescription =>
      'Wordt toegepast boven op de tekstgrootte van het systeem.';

  @override
  String get textScaleStandard => 'Standaard (100%)';

  @override
  String get textScaleLarge => 'Groot (115%)';

  @override
  String get textScaleExtraLarge => 'Extra groot (130%)';

  @override
  String get languageSettings => 'Taal';

  @override
  String get languageSystem => 'Systeemtaal';

  @override
  String get windowSettingsTitle => 'Venster';

  @override
  String get windowModeFullscreen => 'Volledig scherm';

  @override
  String get windowModeWindowed => 'In venster';

  @override
  String get windowSettingsBusy => 'Venstermodus wordt gewijzigd…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load':
          'De venstervoorkeuren konden niet worden geladen. De standaardmodus is aangevraagd.',
      'apply':
          'De venstermodus kon niet worden gewijzigd. Kies opnieuw een modus.',
      'save':
          'De venstervoorkeur kon niet worden opgeslagen. Kies opnieuw een modus.',
      'restore':
          'De vorige venstermodus kon niet worden hersteld. Kies opnieuw een modus.',
      'other': 'De vensterbewerking kon niet worden voltooid.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automatisering';

  @override
  String get advanceActions => 'Naar de volgende actie gaan';

  @override
  String get advanceActionsDescription =>
      'Na een actie de volgende eenheid, stad of onderzoek selecteren die je aandacht nodig heeft.';

  @override
  String get automaticEndTurn => 'Beurten automatisch beëindigen';

  @override
  String get automaticEndTurnDescription =>
      'Je beurt beëindigen wanneer er geen acties meer over zijn. Handmatige keuzes en geopende panelen pauzeren de automatisering.';

  @override
  String get performanceSettings => 'Prestatie';

  @override
  String get showFps => 'FPS tonen';

  @override
  String get showFpsDescription => 'Toon de beeldsnelheid in de hele app.';

  @override
  String get showMapZoom => 'Toon kaartzoom';

  @override
  String get showMapZoomDescription =>
      'Toon de huidige zoom wanneer de kaart geopend is.';

  @override
  String get aiSettings => 'AI';

  @override
  String get aiBatterySaver => 'AI-batterijbesparing';

  @override
  String get aiBatterySaverDescription =>
      'Vermindert tactisch zoekwerk tijdens lokale AI-beurten.';

  @override
  String get mapAppearanceSettings => 'Kaartweergave';

  @override
  String get mapMarkingsSettings => 'Kaartmarkeringen';

  @override
  String get preferredMapViewMode => 'Standaardkaartweergave';

  @override
  String get preferredMapViewModeDescription =>
      'Wordt gebruikt bij het openen van een spel of herhaling.';

  @override
  String get mapCitySites => 'Stadslocaties';

  @override
  String get mapCitySitesDescription =>
      'Toon mogelijke stadslocaties op verkend terrein.';

  @override
  String get mapCityGrowth => 'Stadsuitbreiding';

  @override
  String get mapCityGrowthDescription =>
      'Toon verkende velden buiten het grondgebied van bekende steden.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}T';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Ingeschakeld',
      'gold': 'Goud',
      'science': 'Wetenschap',
      'stability': 'Stabiliteit',
      'resources': 'Grondstoffen',
      'victory': 'Overwinning',
      'turn': 'Beurt',
      'close': 'Details sluiten',
      'treasury': 'Schatkist',
      'income': 'Inkomsten',
      'cityIncome': 'Stadsinkomsten',
      'projectIncome': 'Projectinkomsten',
      'upkeep': 'Eenheidsonderhoud',
      'netPerTurn': 'Per beurt',
      'freeUnits': 'Gratis eenheden',
      'paidUnits': 'Betaalde eenheden',
      'nextWorker': 'Onderhoud volgende werker',
      'activeResearch': 'Actief onderzoek',
      'overflow': 'Opgeslagen wetenschap',
      'sources': 'Bronnen',
      'baseOrder': 'Basisorde',
      'buildings': 'Gebouwen',
      'luxuries': 'Luxegoederen',
      'technologies': 'Technologieën',
      'artifacts': 'Artefacten',
      'wonders': 'Wereldwonderen',
      'cities': 'Steden',
      'population': 'Bevolking',
      'cohesion': 'Samenhang',
      'conqueredCities': 'Veroverde steden',
      'warWeariness': 'Oorlogsmoeheid',
      'hegemony': 'Hegemoniebelasting',
      'relativeStanding': 'Relatieve positie',
      'totalSources': 'Totaal bronnen',
      'totalCosts': 'Totale kosten',
      'stockpile': 'Voorraad',
      'output': 'Opbrengst per beurt',
      'empty': 'Geen bronnen',
      'score': 'Score',
      'conquest': 'Verovering',
      'domination': 'Dominantie',
      'culture': 'Cultuur',
      'holdTurns': 'Beurten behouden',
      'remainingTurns': 'Resterende beurten',
      'turnLimit': 'Beurtlimiet',
      'submitted': 'Bevestigd',
      'required': 'Vereiste bevestigingen',
      'content': 'Tevreden',
      'stable': 'Stabiel',
      'strained': 'Onder druk',
      'unrest': 'Onrust',
      'warning': 'Waarschuwing',
      'negativeBalance': 'De schatkist is negatief.',
      'deficitWithinThreeTurns':
          'Met het huidige inkomen wordt de schatkist binnen drie beurten negatief.',
      'shortage': 'Onvoldoende grondstoffen voor vrijgespeelde eenheden',
      'victoryCritical': 'Een overwinningsvoorwaarde nadert.',
      'leader': 'Leider',
      'noVictory': 'Geen overwinningsvoorwaarde',
      'goalCompact': 'Doel',
      'scoreCapCompact': 'LIMIET',
      'summary': 'Samenvatting',
      'projects': 'Projecten',
      'wealth': 'Rijkdom',
      'scienceTitle': 'Wetenschap en onderzoek',
      'scienceRate': 'Wetenschap / beurt',
      'band': 'Huidige toestand',
      'netStability': 'Nettostabiliteit',
      'costs': 'Kosten',
      'empireSize': 'Omvang van het rijk',
      'frontier': 'Grenscohesie',
      'hegemonyPressure': 'Hegemoniale druk',
      'other': 'Grondstoffen',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Automatisch opgeslagen spel';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Spelers',
      'active': 'Actief',
      'finished': 'Beurt beëindigd',
      'submitted': 'Bevestigd',
      'waiting': 'Wachten',
      'ended': 'Wedstrijd beëindigd',
      'privateStatus': 'Beurtstatus is privé',
      'noContact': 'Geen diplomatiek contact',
      'other': 'Spelers',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Voltooide onlinewedstrijden',
      'loading': 'Wedstrijdgeschiedenis laden',
      'empty': 'Nog geen voltooide wedstrijden.',
      'failed':
          'De geschiedenis kon niet worden geladen. Probeer te vernieuwen.',
      'refresh': 'Vernieuwen',
      'previous': 'Vorige pagina',
      'next': 'Volgende pagina',
      'turn': 'Laatste beurt',
      'won': 'Je hebt gewonnen',
      'lost': 'Je hebt verloren',
      'resigned': 'Je hebt opgegeven',
      'removed': 'Je bent uit de wedstrijd verwijderd',
      'other': 'Voltooide onlinewedstrijden',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Je profiel',
      'description':
          'Bij het wijzigen van je weergavenaam blijven je account en multiplayerwedstrijden behouden.',
      'save': 'Naam opslaan',
      'saved': 'Weergavenaam opgeslagen.',
      'taken': 'Deze weergavenaam is al in gebruik.',
      'changed': 'Het account is gewijzigd. Laad het profiel opnieuw.',
      'other': 'Je profiel',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Technologie ontdekt';

  @override
  String get showResearchDiscoveries => 'Technologische ontdekkingen tonen';

  @override
  String get researchDiscoverySuppress => 'Niet meer tonen';

  @override
  String get researchDiscoveryMinimize => 'Minimaliseer';

  @override
  String get researchDiscoveryRestore => 'Ontdekking herstellen';

  @override
  String get researchDiscoveryContinue => 'OK';

  @override
  String researchRecommendationRank(int rank) {
    return 'Aanbeveling $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Geschatte beurten: $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Actieve boost verlaagt de onderzoekskosten.',
      'workerYields':
          'Nieuwe tegelverbeteringen zetten grondstoffen snel om in opbrengst.',
      'unlocks': 'Nieuwe vrijgaven',
      'effects': 'Een permanente bonus geldt voor de hele economie.',
      'nearCompletion': 'Bijna voltooid',
      'other': 'Aanbevelingen',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Opent het basisgroeipad. Boerderijen en rivierboerderijen laten de bevolking sneller groeien en stabiliseren de eerste stad.',
      'woodworking':
          'Ontwikkelt de productiekant van de mijnbouw. Houtzagerijen zetten bossen om in productie zonder diep in de metallurgie te duiken.',
      'mining':
          'Opent het pad van industrie en infrastructuur. Mijnen zijn de eerste grote sprong voorwaarts in de stadsproductie.',
      'animalHusbandry':
          'Versterkt de groei via dierlijke hulpbronnen. Weilanden bouwen een voedseleconomie op en bereiden de weg voor paardrijden voor.',
      'hunting':
          'Opent de militaire en verkenningsafdeling. Biedt kampen en de eerste afstandseenheid voor stadsproductie.',
      'fishing':
          'Ontwikkelt steden aan het water. Vissersboten helpen kuststeden sneller te groeien en de weg naar de haven voor te bereiden.',
      'craftsmanship':
          'De eerste upgrade van de stadsproductie. De werkplaats zorgt ervoor dat latere gebouwen en eenheden de wachtrij niet te lang blokkeren.',
      'trade':
          'De eerste stap in de goudeconomie. De koopmanszaal geeft een stad een eenvoudige financiële beloning na het kiezen van een groeitak.',
      'storage':
          'Stabiliseert de groei van de stad. Opslag helpt het voedseltempo op peil te houden en vermindert het risico dat de ontwikkeling stagneert.',
      'waterEngineering':
          'Vergroot het watergroeipad. De watermolen beloont steden die rivieren beheersen.',
      'stoneworking':
          'Combineert productie en verdediging. Steengroeven en steenhouwers versterken steden in de infrastructuursector.',
      'militaryOrganization':
          'Bouwt de eerste militaire kern van een stad. Kazernes versterken de productie en verdediging voordat latere legerbonussen verschijnen.',
      'advancedTrade':
          'Ontwikkelt de economie na de handel. De markt is een sterker goudgebouw en bereidt de weg naar het bankwezen voor.',
      'construction':
          'Vergroot de volwassenheid van het territorium en de stad. Huisvesting vergroot de tegelcontrole en leidt tot administratie en engineering.',
      'navigation':
          'Opent een stadsuitbetaling voor de kust. De haven heeft toegang tot de kust/oceaan nodig en beloont steden aan het water met voedsel en goud.',
      'irrigation':
          'Gespecialiseerd in kweken op waterbasis. Het aquaduct biedt een sterke voedselbonus en extra territoriale controle.',
      'banking':
          'Gespecialiseerd in de handelsbranche. De bank verandert eerdere markten in sterke stadsinkomsten en ontsluit de bredere economie.',
      'engineering':
          'Specialisatie bouw. Het bouwersgilde versnelt de productie en verhoogt de gecontroleerde tegellimiet.',
      'metallurgy':
          'Een sterke industriële uitbetaling na steenbewerking. De smederij verhoogt de productie en bereidt de weg voor naar ijzer en steenkool.',
      'horsebackRiding':
          'Een technologie die groei en oorlog met elkaar verbindt. De stal ondersteunt steden die eerder investeerden in dieren en jacht.',
      'ironWorking':
          'Een industrieel hulpbronneneffect. Elke gecontroleerde ijzerbron verhoogt de stadsproductie.',
      'coalMining':
          'Een later industrieel hulpbronneneffect. Gecontroleerde steenkool verhoogt de stadsproductie en ondersteunt het fabriekspad.',
      'machinery':
          'Een late uitbetaling van de infrastructuur. De fabriek geeft een grote productieverhoging aan steden die de techniek zijn ingegaan.',
      'administration':
          'Verbindt infrastructuur met economie. Stadhuizen en monumenten versterken volwassen steden en leiden tot verstedelijking.',
      'logistics':
          'Versnelt de productie van eenheden. Dit is de belangrijkste technologie voor spelers die vaker legers uit steden willen inzetten.',
      'shipbuilding':
          'Ontwikkelt de deeltak kust/exploratie. De vuurtoren vereist toegang tot de kust en versterkt steden aan het water.',
      'tactics':
          'Specialisatie militaire stad. Oefenterreinen voegen defensie en productie voor militaire centra toe.',
      'economy':
          'Een systemische uitbetaling voor het bankwezen. Verhoogt het goud gegenereerd door stadseconomieën.',
      'urbanization':
          'De definitieve richting voor de groei van grote steden. Verhoogt de bevolkingslimiet zodra het bevolkingssysteem harde limieten gaat gebruiken.',
      'fortifications':
          'Versterkt de stadsverdediging. Geeft een defensieve bonus aan de stadseconomie, waarvan de volle betekenis toeneemt na uitbreiding van gevechten en belegeringen.',
      'strategy':
          'De laatste militaire richting. Versterkt de effectiviteit van het leger als uitbetaling in de late game na logistiek.',
      'specialization':
          'De uiteindelijke maatschappelijke/economische uitbetaling. Ontgrendelt stadsspecialisaties, voegt stadswetenschap toe en helpt bij het voltooien van late technologieën in langere wedstrijden.',
      'writing':
          'De eerste stap richting wetenschap, recht en bestuur. Het archief geeft een stad een permanente onderzoeksbasis.',
      'mathematics':
          'Verbindt wetenschap met territoriale planning. Het landmeterkantoor helpt steden hun grenzen effectiever te controleren.',
      'medicine':
          'Ontwikkelt de gezondheidszorg en groei op lange termijn in grote steden via apotheken, baden en ziekenhuizen.',
      'civilService':
          'Verbetert het beheer van een groot imperium en ontgrendelt rechtbanken die steden stabiliseren.',
      'siegecraft':
          'Opent een belegeringsoorlog. Katapulten en belegeringswerkplaatsen breken vestingsteden.',
      'cartography':
          'Ontwikkelt verkenning, kaarten en de kust. Geeft de kaartenkamer en de eerste verkenningsschepen.',
      'guilds':
          'Geeft productiesteden een podium tussen werkplaats en industrie.',
      'law': 'Introduceert orde, beleid en civiel bestuur via rechtbanken.',
      'education':
          'Bouwt het volledige wetenschapspad voor steden via academies en universiteiten.',
      'urbanPlanning':
          'Ontwikkelt grote steden en territoriale controle door middel van ruimtelijke planning.',
      'navalDoctrine':
          'Verandert havens in centra van vloten, scheepswerven en krachtprojectie op zee.',
      'steel':
          'Introduceert zware industrie en zware infanterie voor het latere front.',
      'bureaucracy':
          'Biedt na de regering een belangrijk maatschappelijk doel: kantoren, ministeries, musea en parlement.',
      'nationalism':
          'Combineert grensverdediging, mobilisatie en imperiumidentiteit.',
      'scientificMethod':
          'Bereidt late wetenschappelijke, laboratoria, observatoria en technologieprojecten voor.',
      'steamPower': 'Opent spoor-, zwaardere logistiek- en stoomindustrie.',
      'electricity': 'Introduceert stroom, infrastructuur en informatiebereik.',
      'combustion':
          'Geeft olie belang en ontgrendelt moderne frontlinie-eenheden.',
      'flight':
          'Introduceert luchtvaart, verkenning en krachtprojectie over het front.',
      'massProduction':
          'Ontwikkelt de uiteindelijke industriële productie, tanks en assemblagefabrieken.',
      'radio':
          'Versterkt de communicatie, zichtbaarheid en invloed van het imperium via zendmasten.',
      'nuclearPhysics':
          'Opent de reactor-, uranium- en late eindspelprojecten.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Overwinning';

  @override
  String get gameOutcomeDefeatTitle => 'Nederlaag';

  @override
  String get gameOutcomeDrawTitle => 'Gelijkspel';

  @override
  String get gameOutcomeCompleteTitle => 'Spel voorbij';

  @override
  String get gameOutcomeConditionConquest => 'Verovering';

  @override
  String get gameOutcomeConditionScore => 'Punten';

  @override
  String get gameOutcomeConditionScoreDraw => 'Gelijke eindscore';

  @override
  String get gameOutcomeConditionDomination => 'Overheersing';

  @override
  String get gameOutcomeConditionResignation => 'Opgave';

  @override
  String get gameOutcomeConquestNoWinner =>
      'Eén imperium blijft op de kaart staan.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner is het laatste imperium op de kaart.';
  }

  @override
  String get gameOutcomeScoreNoWinner =>
      'De beurtlimiet bepaalde het resultaat.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner wint op punten na de laatste beurt.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'De beurtlimiet is bereikt. Meerdere spelers delen de hoogste score.';

  @override
  String get gameOutcomeDominationNoWinner =>
      'De controle over de kaart is behouden.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner heeft het vereiste deel van de kaart lang genoeg in handen gehouden.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'De wedstrijd eindigde door opgave.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner wint nadat de andere rijken zich hebben teruggetrokken.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Winnaar';

  @override
  String get gameOutcomeConditionMetric => 'Voorwaarde';

  @override
  String get gameOutcomeEliminationMetric => 'Eliminatie';

  @override
  String get gameOutcomeMapControlMetric => 'Kaartcontrole';

  @override
  String get gameOutcomeHoldMetric => 'Vastgehouden';

  @override
  String get gameOutcomeThresholdMetric => 'Drempelwaarde';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required beurten';
  }

  @override
  String get returnToMenuAction => 'Terug naar menu';

  @override
  String get researchDetails => 'Details';

  @override
  String get gameOutcomeExhibition => 'Grote Erfgoedtentoonstelling';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner heeft de Grote Erfgoedtentoonstelling voltooid.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'De Grote Erfgoedtentoonstelling is afgelopen.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Overwinning',
      'defeat': 'Nederlaag',
      'draw': 'Gelijkspel',
      'complete': 'Partij afgelopen',
      'control': 'Kaartcontrole',
      'threshold': 'Vereiste controle',
      'other': 'Partij afgelopen',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'ruil',
      'importDirection': 'Importeert',
      'exportDirection': 'Exporteert',
      'title': 'Strategische economie',
      'healthy': 'De strategische aanvoer is stabiel.',
      'resources': 'Strategische grondstoffen',
      'alerts': 'Economische waarschuwingen',
      'allocations': 'Productietoewijzingen',
      'noAllocations': 'Er zijn geen strategische grondstoffen toegewezen.',
      'sources': 'Bronnen',
      'noSources': 'Geen actieve bronnen van strategische grondstoffen.',
      'agreements': 'Actieve overeenkomsten',
      'noAgreements': 'Geen actieve grondstoffenakkoorden.',
      'partners': 'Handelspartners',
      'noPartners':
          'Er is geen bekende beschaving beschikbaar voor grondstoffenhandel.',
      'openTrade': 'Handel openen',
      'goToCity': 'Naar stad',
      'stored': 'Voorraad',
      'allocated': 'Toegewezen',
      'controlled': 'Gecontroleerde stortingen',
      'available': 'Beschikbaar',
      'production': 'Binnenlandse productie',
      'imports': 'Invoer',
      'exports': 'Uitvoer',
      'tankDemand': 'Tankbrandstof / beurt',
      'fuelCoverage': 'Brandstofvoorraad',
      'sustained': 'Stabiel',
      'fuelShortfall': 'Tekort volgende beurt',
      'fuelForecast':
          'De prognose gaat uit van een gelijk aantal tanks, dezelfde olieproductie en dezelfde leveringen.',
      'fuelAdvice':
          'Als er na de handel te weinig olie is, verliest elke tank van jou die beurt 1 bewegingspunt.',
      'fuelRecovery':
          'Zorg voor voldoende olie uit eigen productie of import om de volgende beurt weer alle bewegingspunten te hebben.',
      'fuelLimited':
          'Elk van je tanks heeft deze beurt 1 bewegingspunt minder.',
      'inspectOil': 'Vindplaats tonen',
      'importOil': 'Over import onderhandelen',
      'net': 'Netto / beurt',
      'stockWarningDetail':
          'Nieuwe productie die deze grondstof vereist, is geblokkeerd.',
      'tradeWarningDetail':
          'Controleer de overeenkomst voordat de strategische stroom verandert.',
      'other': 'Strategische economie',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemen vereisen aandacht.',
      one: '1 probleem vereist aandacht.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Brandstoftekort voor tanks volgende beurt · $amount olie';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'Geen vrije $resourceName';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'Niet genoeg vrije $resourceName';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns beurten',
      one: '1 beurt',
    );
    return 'De overeenkomst voor $resourceName loopt af over $_temp0';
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
      other: '$remainingTurns beurten resterend',
      one: '1 beurt resterend',
    );
    return '$direction: $amount $resourceName/beurt · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn goud/beurt';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Nu te bouwen ($count)';
  }

  @override
  String get productionStabilityBuildings => 'Gebouwen voor meer stabiliteit';

  @override
  String get productionStabilityEmpty =>
      'Je kunt in deze stad nu geen gebouw bouwen dat de stabiliteit verhoogt.';

  @override
  String get productionShowFullCatalog => 'Volledige catalogus tonen';

  @override
  String get productionShowAllBuildings => 'Alle gebouwen tonen';

  @override
  String get productionComparisonTitle => 'Gebouwen vergelijken';

  @override
  String get productionComparisonReference => 'Vastgezet';

  @override
  String get productionComparisonCandidate => 'Geselecteerd';

  @override
  String get productionPinBuilding => 'Met een ander gebouw vergelijken';

  @override
  String get productionClearComparison => 'Vergelijking sluiten';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost productie';
  }

  @override
  String productionRate(int amount) {
    return '$amount productie / beurt';
  }

  @override
  String get cityProductionChangeTitle => 'Productie wijzigen?';

  @override
  String get cityProductionChangeWarning =>
      'Het huidige productiedoel wordt vervangen. Alle voortgang gaat over op het nieuwe doel.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Geeft vrij: $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Wijst toe: $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Daarna vrij: $resources';
  }

  @override
  String get cityProductionChangeAction => 'Productie wijzigen';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Versnel met $production · $gold goud';
  }

  @override
  String productionTreasury(int gold) {
    return 'Beschikbaar goud: $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Ongeveer $turns beurten',
      one: 'Ongeveer 1 beurt',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount goud / beurt';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount wetenschap / beurt';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Versterkt wetenschapssteden en bereidt de weg naar het hoger onderwijs voor.',
      'airfield':
          'Een militair vliegveld voor luchtvaart, verkenning en moderne krachtprojectie.',
      'apothecary':
          'Vroege stadsgezondheid die helpt bij het handhaven van een gestage groei.',
      'aqueduct':
          'Levert water, ondersteunt groei en verdere stadsuitbreiding.',
      'archive':
          'De eerste kennisopbouw, het organiseren van dossiers en het ondersteunen van onderzoek.',
      'armory': 'Een beter rekruterings- en uitrustingscentrum voor troepen.',
      'artisansGuild':
          'Een productiefase vóór de fabriek, gebaseerd op ambachten en workshops.',
      'assemblyPlant': 'Een eindspel industrieel gebouw voor massaproductie.',
      'bank':
          'Centraliseert de financiën en verhoogt de stadsinkomsten aanzienlijk.',
      'barracks': 'Biedt militaire infrastructuur en extra verdediging.',
      'borderFort':
          'Versterkt de verdediging en zichtbaarheid aan de grenzen van het imperium.',
      'broadcastTower':
          'Versterkt de invloed, zichtbaarheid en communicatie van het imperium.',
      'buildersGuild':
          'Verzamelt bouwspecialisten, waardoor de productie en territoriale groei worden versneld.',
      'citadel':
          'Late strategische verdediging voor steden aan belangrijke grenzen.',
      'conscriptionOffice':
          'Mobiliseert het leger en versnelt de voorbereiding van nieuwe troepen.',
      'court': 'Ontwikkelt wetten, stadsbeleid en civiele controle.',
      'courthouse':
          'Stabiliseert grote of veroverde steden door middel van juridisch bestuur.',
      'dryDock': 'Een late marinehaven voor grotere oorlogsschepen.',
      'factory':
          'Een industrieel gebouw uit de latere game dat een grote productiebonus toekent.',
      'forge':
          'Concentreert de metaalbewerking en verhoogt de productie aanzienlijk.',
      'governorsOffice': 'Versterkt stadsspecialisatie en territoriaal beheer.',
      'granary':
          'Een vroeg voedselgebouw dat de groei van de stad stabiliseert.',
      'harborCustoms':
          'Een havenkantoor dat de handel en kustcontrole versterkt.',
      'hospital':
          'Late bevolkingsinfrastructuur voor ontwikkeling op lange termijn.',
      'housing':
          'Breidt de leefruimte uit en geeft de stad controle over meer tegels.',
      'laboratory':
          'Ondersteuning voor late technologieprojecten en moderne wetenschap.',
      'lighthouse': 'Versterkt de kusteconomie door navigatie en handel.',
      'mapRoom': 'Ondersteunt verkenning, zichtbaarheid en expeditieplanning.',
      'marketplace':
          'Ontwikkelt stedelijke handel en verhoogt de goudinkomsten aanzienlijk.',
      'masterWorkshop':
          'Een gespecialiseerde werkplaats voor productiegerichte steden.',
      'merchantHall':
          'Organiseert de lokale handel en verhoogt de stadsinkomsten.',
      'ministries':
          'Een beperkt rijksgebouw dat het bestuur en het goud versterkt.',
      'monument':
          'Een symbool van het prestige van de stad, dat goud en verdediging biedt.',
      'museum':
          'Een prestigieus imperiumgebouw dat de invloed van de stad versterkt.',
      'navalAcademy':
          'Een marine-militaire academie voor gespecialiseerde havens.',
      'observatory':
          'Verbindt geografie met wetenschap en ondersteunt geavanceerd onderzoek.',
      'parliament': 'Een beperkt burgergebouw voor een volwassen staat.',
      'planningOffice':
          'Ontwikkelt de stad door middel van planning, productie en territoriale controle.',
      'port': 'Opent de stad voor zeehandel en kustvoedsel.',
      'powerPlant':
          'Late energie-infrastructuur voor sterke industriële productie.',
      'publicBaths': 'Verbeter de stabiliteit en groei in grotere steden.',
      'railDepot':
          'Een spoordepot dat de logistiek en mobiliteit tussen steden verbetert.',
      'reactor':
          'Een krachtig eindspelgebouw waarvoor uranium en een sterke infrastructuur nodig zijn.',
      'refinery': 'Verwerkt olie voor moderne legers en late projecten.',
      'shipyard': 'Ontwikkelt vloten en productie in havensteden.',
      'siegeWorkshop':
          'Produceert en onderhoudt de ondersteuningsbasis voor belegeringsmotoren.',
      'stable':
          'Ondersteunt de fokkerij en logistiek, door voedsel en productie toe te voegen.',
      'steelworks': 'Zware industrie op basis van ijzer of steenkool.',
      'stonemason': 'Versterkt de stadsconstructie en defensieve basis.',
      'storehouse':
          'Verbetert de oogstopslag en verhoogt het opgeslagen voedsel.',
      'surveyorsOffice':
          'Vereenvoudigt de grensplanning en vergroot het bereik van de stadscontrole.',
      'townHall':
          'Het stadsbestuurcentrum, dat de economie en territoriale controle versterkt.',
      'trainingGrounds':
          'Ontwikkelt militaire training en verbetert de stadsverdediging.',
      'university':
          'Een later wetenschappelijk gebouw voor grote, ontwikkelde steden.',
      'walls': 'Vroege stadsverdediging tegen de eerste aanvallen.',
      'warCollege':
          'Een militaire academie die de leger- en algemene coördinatie versterkt.',
      'waterMill':
          'Gebruikt gecontroleerde riviertegels om het stadsvoedsel te verhogen.',
      'workshop':
          'Een fundamenteel ambachtscentrum dat de stadsproductie verhoogt.',
      'worldFairGrounds':
          'Een vreedzaam prestigeproject voor een rijke, ontwikkelde stad.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'Een afstandseenheid die van verder weg aanvalt, maar slecht verdedigt in gevechten.',
      'catapult':
          'Een belegeringsmotor met een groter bereik, effectief tegen vestingwerken.',
      'cavalry':
          'Een mobiele aanvalseenheid die snel reageert op zwakke punten aan het front.',
      'commander':
          'Een generaal voert het bevel over een leger, leidt verkenningen en kan sneller handelen dan reguliere troepen.',
      'fieldCannon': 'Moderne veldartillerie voor afstandsbombardementen.',
      'heavyInfantry':
          'Duurzame frontlinie-infanterie met hoge verdediging en solide aanval.',
      'merchant':
          'Reist automatisch tussen je steden via een handelsroute en kan bezette bevriende stadscentra betreden.',
      'reconPlane':
          'Een verkenningsvliegtuig met groot zichtbereik en zeer hoge mobiliteit.',
      'rifleman': 'Moderne linie-infanterie, stabiel in aanval en verdediging.',
      'scout':
          'Een snelle verkenningseenheid voor het verkennen van de kaart en het detecteren van bedreigingen.',
      'scoutShip':
          'Een licht schip voor kustverkenning en het beschermen van vroege zeeroutes.',
      'settler':
          'Sticht nieuwe steden en breidt het rijk uit, maar heeft onderweg bescherming nodig.',
      'spearman':
          'Vroege defensieve infanterie, goed voor het dekken van steden en het tegenhouden van aanvallen.',
      'tank':
          'Een zware gepantserde eenheid met hoge sterkte en hoge mobiliteit.',
      'warrior':
          'Een basisgevechtseenheid voor stadsverdediging en melee-gevechten.',
      'warship':
          'Een sterk gevechtsschip voor zeecontrole en afstandsbombardementen.',
      'worker':
          'Verbetert tegels rond steden, waardoor voedsel, productie en goud toenemen.',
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
  String get cityProductionSortLabel => 'Sorteren';

  @override
  String get cityBuildingSortRecommended => 'Aanbevolen';

  @override
  String get cityBuildingSortFastestImpact => 'Snelste impact';

  @override
  String get cityBuildingSortBestReturn => 'Beste rendement';

  @override
  String get cityBuildingSortGrowth => 'Groei';

  @override
  String get cityBuildingSortIndustry => 'Industrie';

  @override
  String get cityBuildingSortScience => 'Wetenschap';

  @override
  String get cityBuildingSortDefenseMilitary => 'Defensie/militair';

  @override
  String get cityBuildingSortEconomy => 'Economie';

  @override
  String get technologyDetailsStatus => 'Status';

  @override
  String get technologyDetailsCost => 'Kosten';

  @override
  String get technologyDetailsProgress => 'Voortgang';

  @override
  String get technologyDetailsPrerequisites => 'Vereisten';

  @override
  String get technologyDetailsEffects => 'Effecten';

  @override
  String get technologyDetailsNoEffects => 'Geen passieve effecten';

  @override
  String commonListOr(String first, String last) {
    return '$first of $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'Geen';

  @override
  String get buildingDetailsYieldImpact => 'Impact van de stad';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Technologie: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Toegang tot de kust';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Bron: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield naar stadsrendement';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield per gecontroleerde riviertegel (max $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount door de stad gecontroleerde tegellimiet';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% voedsel dat na de beurt wordt bewaard';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value eten';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return '$value-productie';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return '$value goud';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return '$value-verdediging';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return '$value wetenschap';
  }

  @override
  String get buildingDetailsNoYieldChange => 'Geen wijziging van de middelen';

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
    return 'Verplaats $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Beurt overgeslagen',
      'other': 'Opdracht actief',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify': 'De eenheid houdt positie tot je de opdracht intrekt.',
      'cancelFirst': 'Annuleer eerst de huidige opdracht.',
      'noTarget': 'Geen doelen binnen bereik.',
      'waiting': 'Wacht tot de huidige actie is voltooid.',
      'other': 'Opdracht niet beschikbaar.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Productie',
      'economy': 'Economie',
      'buildings': 'Gebouwen',
      'artifacts': 'Artefacten',
      'objectives': 'Doelen',
      'tiles': 'Velden',
      'expand': 'Uitbreiden',
      'improve': 'Verbeter',
      'road': 'Weg',
      'assign': 'Toewijzen',
      'automate': 'Automatisch',
      'explore': 'Verken',
      'trade': 'Handel',
      'travel': 'Reis',
      'stop': 'Stoppen',
      'excavate': 'Graven',
      'store': 'Opslaan',
      'units': 'Eenheden',
      'undoSkip': 'Herstel',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'Meer';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return '$movement verplaatsen • HP $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Herstel · +$amount HP/beurt';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'De eenheid houdt positie en herstelt $amount HP per beurt tot ze volledig genezen is.';
  }

  @override
  String get endTurnSupplyRisk => 'Gewonde eenheden zonder bevoorrading';

  @override
  String get endTurnSupplyHelp =>
      'Zonder bevoorrading herstellen eenheden in een versterkte positie langzamer. Selecteer een eenheid om de route terug naar de bevoorrading te bekijken.';

  @override
  String get endTurnCombinedRisk => 'Voordat je de beurt beëindigt';

  @override
  String get supplyRecoveryTitle => 'Terug';

  @override
  String get supplyRecoveryPreview => 'Route naar bevoorrading tonen';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Beurten · $turns   Verplaatsingskosten · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Herstel in versterkte positie · +$here → +$there HP/beurt';
  }

  @override
  String get supplyRecoveryNone => 'Geen veilige route over zichtbare tegels.';

  @override
  String get supplyRecoveryBlocked =>
      'De eenheid kan niet bewegen of heeft al orders.';

  @override
  String get supplyRecoveryChanged =>
      'De route is gewijzigd. Selecteer de eenheid opnieuw.';

  @override
  String get supplyRecoveryHint =>
      'De eenheid controleert de route voor elke beurt en stopt als de weg onveilig wordt of de bestemming geen bevoorrading meer krijgt.';

  @override
  String get supplyReturnStopped => 'Terugkeer naar bevoorrading gestopt';

  @override
  String get supplyReturnStoppedHelp =>
      'Kies een eenheid om een andere route te bekijken. De eenheid wacht op je bevel.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Een deel van de route raakte uit zicht.',
      'occupied': 'Een vak op de route was bezet.',
      'blockade': 'Een blokkade sneed de terugweg af.',
      'threatenedRoad': 'Een weg op de route werd bedreigd.',
      'enemyRange':
          'Een deel van de route kwam binnen het aanvalsbereik van de vijand.',
      'supplyLost': 'De bestemming kreeg geen bevoorrading meer.',
      'routeUnavailable': 'De eenheid kon de route niet meer volgen.',
      'other': 'De eenheid kon de route niet meer volgen.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Andere route naar bevoorrading zoeken';

  @override
  String get supplyReturnGuard => 'Routecontrole bij elke beurt';

  @override
  String unitSupplyLost(int count) {
    return 'Bevoorrading verloren · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Bevoorrading hersteld · $count';
  }

  @override
  String get workerBypassPlan => 'Omweg plannen';

  @override
  String get workerRoadRoutes => 'Route plannen';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Omweg ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Opnieuw bevoorraad · $count eenheden';
  }

  @override
  String get workerBypassChange => 'Omweg wijzigen';

  @override
  String get workerBypassReplace => 'Nieuwe route bevestigen';

  @override
  String get workerBypassCurrent => 'Huidige route';

  @override
  String get workerBypassAlternative => 'Andere route';

  @override
  String get turnBypassTitle => 'Aanleg van omwegen';

  @override
  String get turnBypassHelp =>
      'Kies een arbeider om de weg te bekijken. Bij het sluiten blijven de huidige opdrachten behouden.';

  @override
  String get turnBypassStop => 'Aanleg stoppen';

  @override
  String get turnBypassStopConfirm =>
      'De aanleg van deze omweg stoppen? Voltooide stukken blijven liggen. De voortgang van het onvoltooide stuk gaat verloren.';

  @override
  String get turnBypassKeep => 'Verder bouwen';

  @override
  String get turnBypassPreview => 'Alternatief bekijken';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Een deel van de route raakte uit zicht.',
      'occupied': 'Een vak op de route was bezet.',
      'blockade': 'Een blokkade sneed de weg af.',
      'enemyRange': 'De route kwam binnen het aanvalsbereik van de vijand.',
      'anchorLost': 'De bevoorradende stad ging verloren.',
      'routeUnavailable': 'De arbeider kon de route niet meer volgen.',
      'displaced': 'De arbeider werd van de bouwplaats verdreven.',
      'other': 'De arbeider kon de route niet meer volgen.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Bouw omleiding gestopt · doel ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Bekijk route naar het oorspronkelijke doel';

  @override
  String get turnBypassUnavailable =>
      'Vanaf hier is geen veilige omleiding beschikbaar.';

  @override
  String get turnBypassNoMoves =>
      'De arbeider heeft bewegingspunten nodig voor een nieuwe route.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'De aanleg verloopt volgens plan.',
      'unsafe': 'De rest van de route is mogelijk onveilig.',
      'unneeded': 'De omweg verbetert de bevoorrading niet meer.',
      'betterRoute': 'Er is een betere omweg beschikbaar.',
      'interrupted': 'De aanleg is gestopt voordat de omweg af was.',
      'other':
          'De route kon niet worden gecontroleerd. Kies de arbeider om het opnieuw te proberen.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Aanleg van omweg';

  @override
  String get workerBypassConfirm => 'Omweg aanleggen';

  @override
  String get workerBypassSafety =>
      'De prognose gaat ervan uit dat eenheden en blokkades op hun plaats blijven. De arbeider stopt als de route onveilig wordt. De bevoorrading wordt getoond voordat de kaartlimiet wordt toegepast.';

  @override
  String get supplyBypassFind => 'Omweg zoeken';

  @override
  String get supplyBypassMore => 'Meer arbeiders controleren';

  @override
  String get supplyBypassWorkers => 'Kies een arbeider om de route te bekijken';

  @override
  String get supplyBypassUnavailable =>
      'Geen veilige omweg gevonden. Verken de omgeving van de blokkade en zet een arbeider bij een aangesloten weg.';

  @override
  String get supplyBypassChanged =>
      'De omweg kon niet worden gecontroleerd. Controleer het wegennet en probeer het opnieuw.';

  @override
  String get supplyBypassNoWorkers =>
      'Geen vrije arbeider met resterende bewegingspunten deze beurt.';

  @override
  String get supplyDisruptions => 'Verstoorde bevoorrading';

  @override
  String get supplyPathBlockades => 'Blokkades op deze route';

  @override
  String get supplyDispatch => 'Uitvalsweg van de stad';

  @override
  String get supplyOtherBlockades => 'Overige blokkades';

  @override
  String get supplyCutUnits => 'Afgesneden eenheden';

  @override
  String get supplyDisconnectedRoads => 'Afgesneden wegen';

  @override
  String get supplyThreatenedRoads => 'Bedreigde wegen';

  @override
  String get supplyClearHint =>
      'Hef de gemarkeerde blokkades op om deze route te herstellen of trek de eenheid terug naar bevoorraad gebied.';

  @override
  String get supplyThreatHint =>
      'Via deze wegen komen nog voorraden binnen. Bescherm ze tegen vijanden in de buurt.';

  @override
  String get supplyDetourHint =>
      'Hef de blokkade op om de weg te heropenen. Een omleiding kan afgesneden eenheden weer bevoorraden.';

  @override
  String get supplyMapTitle => 'Bevoorrading';

  @override
  String get supplyMapShow => 'Bevoorrading op de kaart tonen';

  @override
  String get supplyMapHide => 'Bevoorrading op de kaart verbergen';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Stad',
      'road': 'Weg',
      'blockade': 'Blokkade',
      'threat': 'Gevaar',
      'other': 'Bestemming',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Via de stad',
      'road': 'Via de weg',
      'none': 'Geen bevoorrading',
      'lost': 'Bevoorrading verloren',
      'restored': 'Bevoorrading hersteld',
      'other': 'Bevoorrading onbekend',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'Bevoorrading vanuit de stad',
      'road': 'Bevoorrading via de weg',
      'cut': 'Vijandelijke blokkade onderbreekt de bevoorrading',
      'noRoad':
          'Voor de bevoorrading is een eigen open weg naast het stadscentrum nodig',
      'outOfRange': 'Buiten bevoorradingsbereik',
      'other': 'Buiten bevoorradingsbereik',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Veld ($col, $row) · Afstand $distance · Bereik $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'In versterkte positie · +$amount HP/beurt';
  }

  @override
  String get unitDetailsMovement => 'Beweging';

  @override
  String get unitDetailsCombat => 'Gevecht';

  @override
  String get unitDetailsPace => 'Tempo';

  @override
  String get visualCurrentLabel => 'Nu';

  @override
  String get visualAfterLabel => 'Na verandering';

  @override
  String get eventCombatStatAttack => 'aanval';

  @override
  String get eventCombatStatDefense => 'verdediging';

  @override
  String get eventCombatStatHp => 'PK';

  @override
  String get eventCombatStatRange => 'bereik';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Opgeslagen voedsel per beurt',
      'tileLimit': 'Limiet gecontroleerde tegels',
      'base': 'Basis',
      'effective': 'Met technologie',
      'upkeep': 'Basisonderhoud / beurt',
      'supplyUsed': 'Gebruikte bevoorrading (zonder deze wachtrij)',
      'supplyCost': 'Bevoorradingskosten',
      'resourceOptions': 'Alternatieven voor strategische grondstoffen',
      'riverApplications': 'Meegetelde riviertegels',
      'movement': 'Bewegingspunten / beurt',
      'other': 'Basis',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'Geen controle',
      'contested': 'Betwist',
      'holding': 'In bezit',
      'completed': 'Voltooid',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Niet-onthulde deelnemer';

  @override
  String diplomacyRelationScore(int score) {
    return 'Relaties: $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Relatieverandering: $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Verloopt in beurt $turn';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Aangemaakt: beurt $created · Verloopt: beurt $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Contacten',
      'replies': 'Te beantwoorden',
      'wars': 'In oorlog',
      'treaties': 'Verdragen',
      'trade': 'Handelsakkoorden',
      'search': 'Contact zoeken',
      'clear': 'Zoekopdracht wissen',
      'empty': 'Geen overeenkomende contacten',
      'back': 'Terug naar de onderhandelingen',
      'due': 'Openstaande antwoorden',
      'next': 'Eerstvolgende afloop',
      'free': 'Geen betaling in goud',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Oorlog beëindigt de onderlinge handel en wist jullie voorstellen en berichten. Gezamenlijke contacten kunnen zich tegen je keren.',
      'gift': 'Het goud wordt direct overgedragen.',
      'friendship': 'Bij aanvaarding worden de betrekkingen vriendschappelijk.',
      'truce':
          'Bij aanvaarding begint een tijdelijke wapenstilstand en betaal je het aangeboden goud.',
      'message':
          'De andere partij kan antwoorden. Het antwoord kan de betrekkingen veranderen.',
      'needConflict': 'Een wapenstilstand vereist vijandigheid of oorlog.',
      'needPeace':
          'Vriendschap vereist neutrale of vijandige betrekkingen of een wapenstilstand.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return 'Oorlog verklaren aan $name?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'Als je aanvaardt, ontvang je $gold goud.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'Als de andere partij aanvaardt, betaal je $gold goud.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutraal';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'Er gaat een tijdelijk bestand in. Beide partijen annuleren geplande aanvallen op elkaar.',
      'friendship':
          'De betrekkingen worden vriendschappelijk. Beide partijen annuleren geplande aanvallen op elkaar.',
      'decline':
          'De betrekkingen verslechteren. Er wordt geen goud overgedragen.',
      'conciliatory': 'De betrekkingen verbeteren aanzienlijk.',
      'neutral': 'De betrekkingen verbeteren licht.',
      'evasive': 'De betrekkingen verslechteren.',
      'aggressive': 'De betrekkingen verslechteren sterk.',
      'withdrawal':
          'Met een verzoenend antwoord beloof je al je eenheden meer dan 2 vakken van de steden van de afzender te houden. Een gebroken belofte schaadt de betrekkingen.',
      'later': 'Je kunt tot de deadline antwoorden via Diplomatie.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Eenheden per beurt: $amount · Goud per beurt: $gold · Resterende beurten: $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'Wacht op antwoord';

  @override
  String get cityStoredArtifacts => 'Opgeslagen artefacten';

  @override
  String get cityArtifactContribution =>
      'Bijdrage van artefacten aan deze stad';

  @override
  String get commonEmpire => 'Empire';

  @override
  String get globalHudCloseEmpire => 'Sluit imperium';

  @override
  String get unitsSection => 'Eenheden';

  @override
  String get commonCities => 'Steden';

  @override
  String get empireReturn => 'Terug naar het rijk';

  @override
  String get empirePriorities => 'Prioriteiten';

  @override
  String get empireNoPriorities => 'Dit overzicht bevat geen dringende zaken.';

  @override
  String get empireMorePriorities => 'Meer prioriteiten';

  @override
  String get empireFewerPriorities => 'Minder tonen';

  @override
  String get empireCommitments => 'Verplichtingen';

  @override
  String get saferRouteFind => 'Zoek een veiligere route';

  @override
  String get saferRouteTitle => 'Routes vergelijken';

  @override
  String get saferRouteCurrent => 'Huidig bevel';

  @override
  String get saferRouteProposed => 'Voorgestelde route';

  @override
  String get saferRouteChanged =>
      'De bestemming verandert. De eenheid stopt op de nieuwe bestemming.';

  @override
  String get saferRouteSame =>
      'De route verandert. De bestemming blijft hetzelfde.';

  @override
  String get saferRouteTrade =>
      'De handelsroute gaat voortaan naar een andere stad.';

  @override
  String get saferRouteLower => 'Geen bekende risico’s bij de geplande stops';

  @override
  String get saferRouteNone =>
      'Geen veiligere route gevonden naar zichtbare tegels in de buurt. Het bevel blijft ongewijzigd.';

  @override
  String get saferRouteMerchantNone =>
      'Er is geen veilige rechtstreekse route naar een andere stad. Het bevel van de handelaar blijft ongewijzigd.';

  @override
  String get saferRouteConfirm => 'Bevel wijzigen';

  @override
  String get saferRouteBack => 'Terug';

  @override
  String get saferRouteInfo =>
      'Vergelijk de resterende reistijd en de bewegingskosten. De beoordeling houdt rekening met zichtbare dreigingen en actieve beloften.';

  @override
  String get saferRouteChangeTarget => 'Bestemming wijzigen';

  @override
  String get saferRouteMapKey => 'Huidige en voorgestelde bestemming';

  @override
  String get routePrioritySafety => 'Veiligheid';

  @override
  String get routePrioritySpeed => 'Snelheid';

  @override
  String get routePriorityCost => 'Bewegingskosten';

  @override
  String get routePriorityLabel => 'Prioriteit';

  @override
  String get routePriorityHint =>
      'Veiligere routes hebben minder stops in of naast terugtrekzones of net buiten het bereik van de vijand.';

  @override
  String routeNearDanger(int count) {
    return 'Stops dicht bij gevaar · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Tegels tot de oorspronkelijke bestemming · $count';
  }

  @override
  String get routeSameTarget => 'Dezelfde bestemming';

  @override
  String routeSelected(int number) {
    return 'Gekozen route $number';
  }

  @override
  String get routeRecommended => 'Aanbevolen';

  @override
  String routeAlternatives(int count) {
    return 'Alternatieven · $count';
  }

  @override
  String get routeShowMap => 'Op kaart bekijken';

  @override
  String get routeMapAdd => 'Route toevoegen';

  @override
  String get routeMapRemove => 'Tweede route verwijderen';

  @override
  String routeMapSwap(int number) {
    return 'Route $number kiezen';
  }

  @override
  String routeMapNumber(int number) {
    return 'Route $number';
  }

  @override
  String get routeMapShared => 'Gedeeld traject';

  @override
  String get routeMapEqual => 'Zelfde reistijd';

  @override
  String get routeMapClear => 'Geen bekend gevaar';

  @override
  String get routeMapNearby => 'Gevaar in de buurt';

  @override
  String get routeMapBoth => 'Beide routes';

  @override
  String get routeMapNextComparison => 'Volgende route om te vergelijken';

  @override
  String get routeMapPreviousComparison => 'Vorige route om te vergelijken';

  @override
  String get routeMapBack => 'Vergelijken';

  @override
  String get routeMapThreat => 'Vijandelijk bereik';

  @override
  String get routeMapWithdrawal => 'Terugtrekzone';

  @override
  String get routeMapAll => 'Hele route';

  @override
  String routeMapStop(int number, int total) {
    return 'Stop $number van $total';
  }

  @override
  String get routeMapNext => 'Volgende stop';

  @override
  String get routeMapPrevious => 'Vorige stop';

  @override
  String get routeMapNextRoute => 'Volgende route';

  @override
  String get routeMapPreviousRoute => 'Vorige route';

  @override
  String get routeMapMerchant => 'Alleen de stad van bestemming is bekend.';

  @override
  String get routeMapTurns => 'De getallen tonen de beurten van aankomst.';

  @override
  String get routeMapDestination => 'Bestemming';

  @override
  String get routeTimeline => 'Tijdlijn';

  @override
  String get routeTimelineEvents => 'Belangrijke gebeurtenissen';

  @override
  String get routeTimelineDanger => 'Eerste gevaar';

  @override
  String get routeTimelineClear => 'Buiten gevaar';

  @override
  String get routeTimelineDeadline => 'Deadline voor terugtrekking';

  @override
  String get routeTimelineArrival => 'Aankomst';

  @override
  String get routeTimelineDeparture => 'Terugtrekzone verlaten';

  @override
  String get routeTimelinePast => 'Verstreken beurt';

  @override
  String get routeTimelinePlay => 'Simulatie afspelen';

  @override
  String get routeTimelinePause => 'Simulatie pauzeren';

  @override
  String get routeTimelineRestart => 'Simulatie opnieuw afspelen';

  @override
  String get routeTimelineNext => 'Volgende beurt';

  @override
  String get routeTimelinePrevious => 'Vorige beurt';

  @override
  String get routeTimelineBack => 'Terug naar routes';

  @override
  String routeTimelineTurn(int turn) {
    return 'Einde van beurt $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Buiten gevaar in beurt $turn';
  }

  @override
  String get routeTimelineAvoided => 'Vermijdt de terugtrekzone';

  @override
  String get routeTimelineOutside => 'Buiten bekend gevaar';

  @override
  String routeTimelineMargin(String duration) {
    return 'Speling · $duration';
  }

  @override
  String get routeTimelineTight => 'Geen speling';

  @override
  String routeTimelineLate(String duration) {
    return 'Vertraging · $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · deadline in beurt $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Vak ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Routes in gevaar';

  @override
  String get turnRouteRiskHelp =>
      'Een geplande stop kan een eenheid binnen vijandelijk bereik brengen of een belofte tot terugtrekking in gevaar brengen. Selecteer een eenheid om de route op de kaart te bekijken.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · geplande stop in beurt $turn · terugtrekken uiterlijk in beurt $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · aankomst op de bestemming in beurt $turn · terugtrekken uiterlijk in beurt $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Houd je eenheden meer dan 2 tegels van deze steden verwijderd om de betrekkingen te beschermen. Selecteer een eenheid om deze op de kaart te zien.';

  @override
  String get endTurnAnyway => 'Toch beëindigen';

  @override
  String get endTurnPlannedStop => 'Geplande stop';

  @override
  String get empireWithdrawalRisk => 'Belofte in gevaar';

  @override
  String get empireWithdrawalRule =>
      'Houd al je eenheden vanaf de aangegeven beurt meer dan 2 vakken van de steden van de andere partij. Waarschuwingen gelden alleen voor zichtbare steden.';

  @override
  String get empireWithdrawalClear =>
      'Geen eenheden bij zichtbare steden waarvoor een belofte geldt.';

  @override
  String get empirePromiseActive => 'Van kracht';

  @override
  String get empireByPartner => 'Per partner';

  @override
  String get empireExposure => 'Binnen vijandelijk bereik';

  @override
  String get empireExposureHint =>
      'Deze velden liggen binnen het aanvalsbereik van zichtbare vijanden. Kies een stad of eenheid om die op de kaart te bekijken.';

  @override
  String get empireTreasuryNegative => 'Negatief schatkistsaldo';

  @override
  String get empireTreasuryRisk => 'Verwacht tekort binnen 3 beurten';

  @override
  String get empireResourceShortage => 'Grondstoffentekorten';

  @override
  String get empireStatsTitle => 'Empire-status';

  @override
  String get empireStatsSubtitle =>
      'Een snelle lezing van paraatheid, compositie en stadsgroei';

  @override
  String get empireStatsReadinessTitle => 'Eenheid gereed';

  @override
  String get empireStatsUnitCompositionTitle => 'Samenstelling van de eenheid';

  @override
  String get empireStatsCityComparisonTitle => 'Vergelijking van steden';

  @override
  String get empireStatsOrders => 'Met bevelen';

  @override
  String get empireStatsNoMovement => 'Geen beweging';

  @override
  String get empireStatsAveragePopulation => 'Gem. knal.';

  @override
  String get empireStatsTotalBuildings => 'Gebouwen';

  @override
  String get empireStatsStoredArtifacts => 'Artefacten';

  @override
  String get empireStatsTerritory => 'Grondgebied';

  @override
  String get empireStatsCitiesProducing => 'Productie';

  @override
  String get empireStatsOther => 'Ander';

  @override
  String get empireStatsEmptyUnits => 'Geen eenheden om te analyseren';

  @override
  String get empireStatsEmptyCities => 'Geen steden om te analyseren';

  @override
  String get empireStatsMetricPopulation => 'Knal.';

  @override
  String get empireStatsMetricProduction => 'Prod.';

  @override
  String get empireStatsMetricFood => 'Voedsel';

  @override
  String get empireStatsMetricGold => 'Goud';

  @override
  String get empireUnitsEmptyTitle => 'Geen eenheden';

  @override
  String get empireUnitsEmptyBody =>
      'Nieuwe eenheden zullen hier verschijnen na stadsproductie of evenementenrekrutering.';

  @override
  String get empireCitiesEmptyTitle => 'Geen steden';

  @override
  String get empireCitiesEmptyBody =>
      'Vind je eerste stad met een kolonist om productie-, wetenschaps- en imperiumgrenzen te ontgrendelen.';

  @override
  String get empireShowUnitTooltip => 'Toon eenheid op de kaart';

  @override
  String get empireShowCityTooltip => 'Toon stad op de kaart';

  @override
  String get empireNoFoodDeposit => 'Geen extra voedselopslag';

  @override
  String get empireChooseProduction => 'Productie kiezen';

  @override
  String get empireCityGrowth => 'Groei (voedsel/beurt)';

  @override
  String get empireSearchUnits => 'Zoek op naam of type';

  @override
  String get empireNoMatchingUnits => 'Geen eenheden gevonden';

  @override
  String get empireAllUnits => 'Alle eenheden';

  @override
  String get empireUnitStatus => 'Eenheidsstatus';

  @override
  String get empireGoldSources => 'Inkomsten en uitgaven';

  @override
  String get empireRoadNetwork => 'Wegennet';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold goud/beurt · +$supply bevoorrading';
  }

  @override
  String get empireRoadIsolated => 'Geen verbinding';

  @override
  String empireRoadBlockades(int count) {
    return 'Blokkades · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Toon blokkade op $col, $row';
  }

  @override
  String get empireRoadLegend =>
      'Verbind je steden met je eigen wegen. Gouden lijnen geven het netwerk aan en rode strepen vijandelijke blokkades. Elke stad krijgt de bonus één keer. De bevoorrading wordt getoond voordat de kaartlimiet wordt toegepast.';

  @override
  String get empireGoldBalance => 'Goud per beurt';

  @override
  String get empireReviewCities => 'Steden om te controleren';

  @override
  String get empireNoCityIssues => 'Geen steden om te controleren.';

  @override
  String get empireNoProductionOutput => 'Geen productie per beurt';

  @override
  String get empireGoldNet => 'Saldo';

  @override
  String get empireStabilityResearch => 'Onderzoek voor meer stabiliteit';

  @override
  String get empireStabilityTruce => 'Wapenstilstand bespreken';

  @override
  String get empireStabilityCityChoice =>
      'Kies een stad om te zien wat je kunt bouwen.';

  @override
  String get empireStabilityApplied =>
      'Stabiliteit voor de huidige stadsopbrengsten';

  @override
  String get empireStabilityAdvice => 'Hoe je de stabiliteit op peil houdt';

  @override
  String get empireStabilityForecast => 'Verwachte stabiliteit';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content': 'Op dit niveau zou elke stad meer voedsel opslaan.',
      'stable': 'Dit niveau verandert de stadsopbrengsten niet.',
      'strained':
          'Op dit niveau zouden steden minder goud verdienen en geen voedsel meer opslaan.',
      'unrest':
          'Op dit niveau zouden steden minder goud verdienen, minder produceren en geen voedsel meer opslaan.',
      'other': 'Het effect van dit niveau op de stadsopbrengsten is onbekend.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Overweeg een wapenstilstand. De oorlogsmoeheid daalt zodra alle oorlogen voorbij zijn.',
      'peace': 'In vredestijd daalt de oorlogsmoeheid elke beurt vanzelf.',
      'frontier':
          'Sticht steden dicht bij je kernstad. Houd het grondgebied van elke stad aaneengesloten.',
      'conqueredCities':
          'Veroverde steden kosten extra stabiliteit. Versterk de orde voor je volgende verovering.',
      'empireSize':
          'Elke extra stad kost stabiliteit. Ontwikkel je huidige steden voordat je uitbreidt.',
      'population':
          'Grote steden kosten stabiliteit. Kies gebouwen die de orde versterken.',
      'hegemonyPressure':
          'Je beheerst een groot deel van het land. Stel verdere uitbreiding uit.',
      'relativeStanding':
          'Je bezit meer land dan bij een gelijke verdeling. Versterk de orde om dit te compenseren.',
      'buildings': 'Bouw zo mogelijk een stadhuis of een monument.',
      'luxuries':
          'Claim een tegel met een nieuw soort luxegoed. Elke soort telt maar één keer.',
      'research': 'Ga na of je Recht of Bestuur kunt onderzoeken.',
      'other': 'Bekijk wat de stabiliteit het meest verlaagt.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Stad zoeken';

  @override
  String get empireNoMatchingCities => 'Geen steden gevonden';

  @override
  String get empireSortAscending => 'Oplopend sorteren';

  @override
  String get empireSortDescending => 'Aflopend sorteren';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Imperiumoverzicht laden',
      'failed': 'Het imperiumoverzicht kon niet worden geladen.',
      'ready': 'Gereed',
      'population': 'Bevolking',
      'science': 'Wetenschap',
      'defense': 'Verdediging',
      'producing': 'In productie',
      'idle': 'Inactief',
      'readyUnits': 'Beschikbare eenheden',
      'idleCities': 'Steden zonder productie',
      'fortified': 'Verschanst',
      'autoExploring': 'Automatisch verkennen',
      'autoWorking': 'Automatisch werken',
      'building': 'Bouw',
      'working': 'Veldwerk',
      'enRoute': 'Onderweg',
      'founding': 'Stad stichten',
      'excavating': 'Opgraving',
      'other': 'Empire',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Relatiegeschiedenis',
      'loading': 'Relatiegeschiedenis laden',
      'retry': 'Opnieuw proberen',
      'empty': 'Geen wijzigingen vastgelegd.',
      'earlier': 'Eerdere wijzigingen',
      'changes': 'Wijzigingen tonen',
      'score': 'Score',
      'other': 'Relatiegeschiedenis',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Vastgelegde aanpassing',
      'unitAttack': 'Aanval op een eenheid',
      'cityAttack': 'Aanval op een stad',
      'declarationOfWar': 'Oorlogsverklaring',
      'warmongerPenalty': 'Straf voor oorlogszucht',
      'proposalAccepted': 'Voorstel geaccepteerd',
      'proposalRejected': 'Voorstel afgewezen',
      'messageResponse': 'Antwoord op bericht',
      'commonEnemyCooperation':
          'Samenwerking tegen een gemeenschappelijke vijand',
      'goldGift': 'Goudgeschenk',
      'promiseBroken': 'Gebroken belofte',
      'other': 'Vastgelegde aanpassing',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Beurt $turn · wijziging $delta · score $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Beurten $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatiek verzoek',
      'minimize': 'Minimaliseren',
      'later': 'Later',
      'expired': 'Antwoordtermijn verstreken',
      'other': 'Diplomatiek verzoek',
    });
    return '$_temp0';
  }

  @override
  String diplomacyNoticeCount(int count) {
    return 'Diplomatie ($count)';
  }

  @override
  String diplomacyEventText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatiek nieuws',
      'contact': 'Je hebt contact gelegd met deze beschaving.',
      'accepted': 'Voorstel aanvaard',
      'rejected': 'Voorstel afgewezen',
      'expired': 'Voorstel verlopen',
      'promiseBroken': 'Belofte gebroken',
      'close': 'Sluiten',
      'truceExpired': 'Wapenstilstand verlopen',
      'other': 'Diplomatiek nieuws',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Deadline van de belofte: beurt $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Ontvangen: beurt $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Je volgende doel',
      'threat': 'Territoriale druk',
      'other': 'Je volgende doel',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'Geen actief overwinningsdoel.',
      'conquest': 'Versla de resterende tegenstanders.',
      'expandTerritory': 'Extra begaanbare velden om te beheersen: $remaining.',
      'holdTerritory':
          'Resterende opeenvolgende beurten van controle: $remaining.',
      'collectArtifacts':
          'Extra verschillende soorten artefacten om op te slaan: $remaining.',
      'holdArtifacts':
          'Resterende opeenvolgende beurten om de verzameling te behouden: $remaining.',
      'awaitScore': 'Beurten tot de puntentelling: $remaining.',
      'ready': 'De drempel en vereiste duur zijn bereikt.',
      'other': 'Geen actief overwinningsdoel.',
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
          '$player nadert de controledrempel. Ontbrekende velden: $hexes.',
      'holding':
          '$player houdt de controledrempel vast. Doorbreek de controle binnen $turns beurten.',
      'imminent':
          '$player dreigt binnenkort door dominantie te winnen. Resterende beurten van controle: $turns.',
      'other': '$player nadert de controledrempel. Ontbrekende velden: $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Handelsaanbiedingen laden',
      'retry': 'Opnieuw proberen',
      'war': 'Handel is niet beschikbaar tijdens oorlog.',
      'noPurchases': 'Geen grondstoffen beschikbaar om te kopen.',
      'noExchanges': 'Geen grondstoffenruil beschikbaar.',
      'exchange': 'Grondstoffenruil',
      'other': 'Grondstoffenruil',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return 'Bied $offered voor $requested';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'Deze partner biedt momenteel geen $resourceName aan. Kies een andere partner of grondstof.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Maximale betaling: $gold goud per beurt';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Je selectie',
      'resources': 'Grondstoffen en doelen',
      'menu': 'Spelmenu',
      'orders': 'Eenheidsbevelen',
      'research': 'Onderzoek',
      'city': 'Steden en productie',
      'nextAction': 'Volgende actie',
      'endTurn': 'Beurt beëindigen',
      'other': 'Je selectie',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Selecteer een eenheid of stad om de acties te zien. Houd een vak ingedrukt of gebruik Inspecteren om tussen eenheden, stad en terrein te kiezen.',
      'resources':
          'Open een grondstof in de bovenbalk om de uitsplitsing te bekijken. Het doelenpaneel toont de overwinningsvoorwaarden en je huidige voortgang.',
      'menu':
          'In het menu linksboven kun je een lokaal spel opslaan en diplomatie, kaartlagen en instellingen openen. Met de pictogrammen links open je doelen, onderzoek en je rijk.',
      'orders':
          'Kies een vak om de route te bekijken. Kies het nogmaals of bevestig de verplaatsing om te vertrekken. Sluit het voorbeeld met Annuleren of Esc.',
      'research':
          'Open onderzoek om technologieën, vereisten en aanbevelingen te bekijken. Kies een beschikbare technologie wanneer een onderzoekskeuze nodig is.',
      'city':
          'Selecteer een eigen stad om de economie en productie te bekijken. Controleer beschikbare projecten en hun kosten voordat je bevestigt.',
      'nextAction':
          'Met de beurtknop ga je naar de volgende eenheid, stad of onderzoekskeuze. Kies de teller om alle openstaande acties te bekijken.',
      'endTurn':
          'Gebruik de beurtknop zodra je klaar bent. Deze beëindigt je beurt of dient bevelen in voor gelijktijdige verwerking. Met de hulpknop open je deze gids opnieuw.',
      'other':
          'Selecteer een eigen eenheid of stad. Het selectiepaneel toont details en beschikbare acties.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Gids voor de eerste beurt openen',
      'minimize': 'Gids minimaliseren',
      'previous': 'Vorige',
      'next': 'Volgende',
      'done': 'Afronden',
      'skip': 'Gids overslaan',
      'disable': 'Gids uitschakelen',
      'other': 'Gids voor de eerste beurt openen',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Weg',
      'title': 'Activiteitenlog',
      'close': 'Logboek sluiten',
      'loading': 'Activiteit laden…',
      'failed': 'Activiteit kon niet worden geladen.',
      'empty': 'Geen vastgelegde activiteit in deze categorie.',
      'earlier': 'Eerdere activiteit',
      'all': 'Alles',
      'combat': 'Gevecht',
      'city': 'Steden',
      'diplomacy': 'Diplomatie',
      'technology': 'Technologie',
      'artifactExcavationStarted': 'Opgraving gestart',
      'artifactCarried': 'Artefact opgepakt',
      'artifactStored': 'Artefact opgeslagen',
      'other': 'Overig',
      'timeline': 'Activiteit per beurt',
      'details': 'Details',
      'focus': 'Vastgelegde locatie tonen',
      'truncated': 'Alleen de meest recente activiteit wordt bewaard.',
      'partial':
          'Eerdere activiteit is niet beschikbaar voor deze opgeslagen partij.',
      'production': 'Teruggegeven productie',
      'delta': 'Relatieverandering',
      'score': 'Relatiescore',
      'expires': 'Verloopt in beurt',
      'net': 'Stabiliteitssaldo',
      'holdTurns': 'Beurten behouden',
      'requiredHoldTurns': 'Vereiste beurten',
      'victoryPoints': 'Overwinningspunten',
      'goldPerTurn': 'Goud per beurt',
      'controlPercent': 'Gebiedscontrole (%)',
      'requiredControlPercent': 'Vereiste controle (%)',
      'unknownPlayer': 'Onbekende deelnemer',
      'accepted': 'Geaccepteerd',
      'rejected': 'Afgewezen',
      'combatResolved': 'Gevecht beslist',
      'unitKilled': 'Eenheid verslagen',
      'unitRetreated': 'Eenheid teruggetrokken',
      'cityFounded': 'Stad gesticht',
      'cityBuiltBuilding': 'Gebouw voltooid',
      'cityProducedUnit': 'Eenheid geproduceerd',
      'cityBuiltWonder': 'Wonder voltooid',
      'wonderProductionRefunded': 'Wonderproductie teruggegeven',
      'cityClaimedHex': 'Stad uitgebreid',
      'cityCaptured': 'Stad veroverd',
      'cityDestroyed': 'Stad vernietigd',
      'workerCompletedJob': 'Werkopdracht voltooid',
      'technologyResearched': 'Technologie ontdekt',
      'diplomaticScoreChanged': 'Diplomatieke relaties veranderd',
      'diplomaticProposalSent': 'Diplomatiek voorstel verzonden',
      'diplomaticProposalResponded': 'Diplomatiek voorstel beantwoord',
      'diplomaticProposalExpired': 'Diplomatiek voorstel verlopen',
      'diplomaticMessageSent': 'Diplomatiek bericht verzonden',
      'diplomaticMessageResponded': 'Diplomatiek bericht beantwoord',
      'diplomaticPromiseBroken': 'Diplomatieke belofte gebroken',
      'diplomaticRelationChanged': 'Diplomatieke status veranderd',
      'stabilityBandChanged': 'Stabiliteit veranderd',
      'mapObjectiveSecured': 'Kaartdoel veiliggesteld',
      'dominationThresholdReached': 'Drempel voor overheersing bereikt',
      'matchEnded': 'Partij beëindigd',
      'allPlayersSubmitted': 'Alle beurten ingediend',
      'playerTimedOut': 'Beurttijd verstreken',
      'playerKicked': 'Deelnemer verwijderd',
      'playerResigned': 'Deelnemer heeft opgegeven',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Beurt $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Snel spelen',
      'publicBrowse': 'Openbare spellen bekijken',
      'publicHost': 'Openbaar spel maken',
      'privateHost': 'Privéspel maken',
      'privateJoin': 'Deelnemen aan privéspel',
      'other': 'Snel spelen',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Multiplayermodus',
      'name': 'Spelnaam',
      'publicEmpty': 'Er zijn geen openbare spellen beschikbaar.',
      'publicTitle': 'Openbare spellen',
      'more': 'Meer spellen',
      'code': 'Uitnodigingscode',
      'joinPrivate': 'Deelnemen via uitnodiging',
      'copy': 'Uitnodiging kopiëren',
      'copied': 'Uitnodiging gekopieerd.',
      'copyFailed': 'De uitnodiging kon niet worden gekopieerd.',
      'inviteIntro': 'Deel deze code met je vrienden.',
      'quickWait':
          'Wachten op spelers. Het spel begint automatisch zodra iedereen verbonden is.',
      'quickJoin': 'Spel zoeken',
      'quickPreferred':
          'Je voorkeursbeschaving wordt gekozen als die beschikbaar is.',
      'unnamed': 'Openbaar spel',
      'privateDenied':
          'De uitnodiging is ongeldig of deze lobby is niet meer beschikbaar.',
      'full': 'De lobby is vol. Vernieuw de lijst.',
      'other': 'Openbare spellen',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return '$occupied / $total spelers';
  }

  @override
  String get onlineReferenceHelp =>
      'Onlineverwijzing: meld je aan met hetzelfde account en dezelfde server om verder te spelen of de herhaling te bekijken.';

  @override
  String get onlineReferenceCompleted =>
      'De verwijzing naar de onlinewedstrijd is klaar.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Meld je aan met het juiste account en de juiste server voordat je deze verwijzing importeert.';

  @override
  String get turnActionButtonLabel => 'Actie';

  @override
  String get endTurnButtonLabel => 'Einde beurt';

  @override
  String get waitingTurnButtonLabel => 'Wachten';

  @override
  String get waitingForPlayersTooltip => 'Wachten op andere spelers';

  @override
  String submitTurnTooltip(int turn) {
    return 'Gereedheid indienen bij beurt $turn';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'Einde beurt $turn';
  }

  @override
  String get nextActionTooltip => 'Ga naar de volgende actie';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Ga naar de volgende actie ($count links)';
  }

  @override
  String get turnActionListTooltip => 'Kies een actie uit de lijst';

  @override
  String get turnActionUnitKind => 'Eenheid';

  @override
  String get turnActionCityProductionKind => 'Stad';

  @override
  String get turnActionResearchKind => 'Onderzoek';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return '$cityName-productie';
  }

  @override
  String get turnActionResearchLabel => 'Kies voor onderzoek';

  @override
  String get turnWorkLoadingTooltip => 'Beurtacties laden';

  @override
  String get bottomToolbarResolvingTurn => 'De beurt oplossen';

  @override
  String get armyTitle => 'Leger';

  @override
  String get armyEmpty => 'Dit leger heeft geen troepen.';

  @override
  String get armyUndisclosed =>
      'De samenstelling van het leger is niet onthuld.';

  @override
  String get armyUnknownTroop => 'Onbekende troep';

  @override
  String get armyClose => 'Terug naar eenheid';

  @override
  String armyDetachTroop(String troop) {
    return '$troop afsplitsen';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop: $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Handelsroute',
      'travelTitle': 'Reis naar een stad',
      'routeInstruction':
          'Kies de doelstad op de kaart of hieronder. De handelaar keert na aankomst automatisch terug naar de beginstad.',
      'travelInstruction':
          'Kies de doelstad op de kaart of hieronder. Deze reis eindigt in het stadscentrum.',
      'cancelRoute': 'Routekeuze annuleren',
      'cancelTravel': 'Reiskeuze annuleren',
      'empty': 'Geen bereikbare doelsteden.',
      'cancelRouteOrder': 'Handelsroute annuleren',
      'cancelTravelOrder': 'Huidige reis annuleren',
      'sortName': 'Stadsnaam',
      'sortTime': 'Reistijd',
      'sortCost': 'Bewegingskosten',
      'other': 'Handelaar',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'Deze eenheid is aan het werk.',
      'fortified': 'Annuleer eerst de versterking.',
      'routeConflict': 'Annuleer eerst de huidige handelsroute.',
      'merchantNotInCity': 'Begin de route in het centrum van een eigen stad.',
      'noDestination': 'Er is geen andere doelstad.',
      'noPath': 'Geen pad naar een doelstad.',
      'matchFinished': 'De wedstrijd is afgelopen.',
      'turnPlayerNotActive': 'Wacht op je beurt.',
      'stateRevisionOverflow': 'Deze actie is niet beschikbaar.',
      'other': 'Deze actie is niet beschikbaar.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points bewegingspunten';
  }

  @override
  String merchantDestinationCostCompact(String points) {
    return '$points BP';
  }

  @override
  String merchantDestinationEta(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns beurten',
      one: '1 beurt',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'Nieuw voorstel';

  @override
  String get diplomacyIncomingMessageTitle => 'Nieuw bericht';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'Van: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Beschaving tegengekomen';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'De beschaving van $civilizationName is aan de horizon verschenen. Een nieuwe buur, rivaal of toekomstige bondgenoot maakt nu deel uit van jouw wereld.';
  }

  @override
  String get diplomacyNoticeOk => 'OK';

  @override
  String get diplomacyHideEncounters => 'Ontmoetingen in dit spel verbergen';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Casimir III de Grote',
      'ukraine': 'Jaroslav de Wijze',
      'germany': 'Otto von Bismarck',
      'france': 'Napoleon Bonaparte',
      'unitedKingdom': 'Koningin Victoria',
      'italy': 'Julius Caesar',
      'spain': 'Isabella I',
      'netherlands': 'Willem van Oranje',
      'sweden': 'Gustaaf Adolf',
      'russia': 'Catharina de Grote',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong de Grote',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Hendrik de Zeevaarder',
      'india': 'Ashoka',
      'brazil': 'Pedro II',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juárez',
      'turkey': 'Suleiman de Grote',
      'saudiArabia': 'Ibn Saud',
      'egypt': 'Hatshepsut',
      'greece': 'Perikles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyProposalOffer(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'truce': 'Wapenstilstandsvoorstel',
      'friendship': 'Vriendschapsvoorstel',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities':
          'Er zijn te veel troepen in de buurt van mijn steden geplaatst.',
      'citiesTooClose': 'Jullie stichten steden te dicht bij mijn grenzen.',
      'blockedRoutes': 'Jouw eenheden blokkeren mijn routes.',
      'withdrawScouts':
          'Trek alstublieft uw verkenners terug uit mijn territorium.',
      'avoidEscalation':
          'Onze beschavingen moeten verdere escalatie vermijden.',
      'commonEnemy': 'Een gemeenschappelijke vijand bedreigt ons allebei.',
      'expansionProvocation': 'Uw expansie wordt gezien als een provocatie.',
      'peacefulPraise':
          'Wij waarderen de vreedzame betrekkingen tussen onze volkeren.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beurten',
      one: '1 beurt',
      zero: '0 beurten',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Klaar';

  @override
  String get turnEtaNoProgress => 'geen vooruitgang';

  @override
  String get technologyUnlockEffect => 'Effect';

  @override
  String get technologyButtonResearched => 'ONDERZOCHT';

  @override
  String get technologyButtonActive => 'ACTIEF';

  @override
  String get technologyButtonResearch => 'ONDERZOEKEN';

  @override
  String get technologyButtonLocked => 'GESLOTEN';

  @override
  String get technologyTreeTitle => 'TECHNOLOGIEBOOM';

  @override
  String get technologyRecommendationsTitle => 'Aanbevolen onderzoek';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Boom weergeven ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Waarom nu';

  @override
  String get technologyFullTreeTitle => 'Volledige technologieboom';

  @override
  String get technologyRecommendationsBackAction => 'Aanbevelingen';

  @override
  String get technologyPrerequisitesNone => 'Geen';

  @override
  String get technologyStateCompleted => 'Voltooid';

  @override
  String get technologyStateInProgress => 'In uitvoering';

  @override
  String get technologyStateAvailable => 'Beschikbaar';

  @override
  String get technologyDetailsUnlocks => 'Ontgrendelt';

  @override
  String get technologyUnlockFieldImprovementCategory => 'Veldverbetering';

  @override
  String technologyBlockedBy(String technology) {
    return 'Geblokkeerd door: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Vereist: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Gebouw';

  @override
  String get productionCategoryUnit => 'Eenheid';

  @override
  String get productionCategoryWonder => 'Wonder';

  @override
  String get technologyUnlocksNone => 'Geen directe ontgrendelingen';

  @override
  String get objectivesMenuClosePrefix => 'Doelstellingen sluiten';

  @override
  String get objectivesMenuOpenPrefix => 'Doelstellingen';

  @override
  String objectivesMenuTooltip(
    String prefix,
    String descriptor,
    String title,
    String progress,
    String count,
  ) {
    return '$prefix: $descriptor $title ($progress, $count)';
  }

  @override
  String objectivesMenuCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doelen',
      one: '1 doel',
    );
    return '$_temp0';
  }

  @override
  String get objectivesMenuBadgeScore => 'PTS';

  @override
  String get objectivesMenuBadgeDomination => 'DOM';

  @override
  String get objectivesMenuDescriptorDomination => 'overheersing';

  @override
  String get objectivesMenuDescriptorDominationThreat =>
      'overheersingsdreiging';

  @override
  String get objectivesMenuDescriptorScoreLead => 'verdediging leiden';

  @override
  String get objectivesMenuDescriptorScorePressure => 'druk scoren';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'actieve doelstelling';

  @override
  String get objectivesPanelTitle => 'DOELSTELLINGEN';

  @override
  String get objectiveMicroTooltipLabel => 'Waarom';

  @override
  String get objectiveOverviewGuidanceLabel => 'ACTIEF DOEL';

  @override
  String get objectiveOverviewStrategicLabel => 'DRINGEND';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'SCOREDRUK';

  @override
  String get objectiveOverviewScoreProtectLabel => 'VERDEDIG LEID';

  @override
  String get objectiveOverviewDominationHoldLabel => 'OVERHEERSING';

  @override
  String get objectiveOverviewDominationThreatLabel => 'DOMINATIE BEDREIGING';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Topprioriteit: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Voortgang $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Fundering';

  @override
  String get objectivePhaseExpansion => 'Uitbreiding';

  @override
  String get objectivePhasePressure => 'Druk';

  @override
  String get objectivePhaseEndgame => 'Eindspel';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ wetenschappelijk tempo',
      'foundCapital': '+ productiebasis',
      'exploreNearby': '+ betere beslissingen',
      'queueWorker': '+ veldontwikkeling',
      'improveFirstHex': '+ sterkere economie',
      'foundSecondCity': '+ imperiumschaal',
      'buildFirstBuilding': '+ blijvend stadsvoordeel',
      'improveThreeHexes': '+ stabiel inkomen',
      'foundThirdCity': '+ kaartschaal',
      'exploreRegion': '+ strategisch plan',
      'buildCombatForce': '+ grensbeveiliging',
      'raiseStability': '+ gestage groei',
      'holdDomination': '+ kaartoverwinning',
      'breakDominationHold': '+ aftellen gestopt',
      'holdScoreLead': '+ scorelimiet-overwinning',
      'overtakeScoreLeader': '+ scorelimietkans',
      'secureMapObjective': '+ doelbeloningen',
      'breakMapObjectiveHold': '+ doel ontzegd',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'Onderzoek leidt elke volgende wending in de richting van een specifiek ontwikkelingspad.',
      'foundCapital':
          'Het kapitaal ontsluit productie, groei en territoriaal bereik.',
      'exploreNearby':
          'Vroegtijdig scouten helpt bij het kiezen van locaties in de stad en het vermijden van blinde bewegingen.',
      'queueWorker':
          'Een arbeider verandert goede tegels in een gestage groei van grondstoffen.',
      'improveFirstHex':
          'De eerste verbetering laat zien welk deel van de stadseconomie het snelst zou moeten groeien.',
      'foundSecondCity':
          'Een tweede stad verhoogt het productietempo zonder op één hoofdstad te wachten.',
      'buildFirstBuilding':
          'Gebouwen blijven in de stad en schalen over vele beurten heen.',
      'improveThreeHexes':
          'Drie verbeteringen creëren een stabiele basis voor legers, onderzoek of uitbreiding.',
      'foundThirdCity':
          'Een derde stad geeft je een tweede ontwikkelingsfront en elke beurt meer beslissingen.',
      'exploreRegion':
          'Een bredere kaart onthult rivalen, strategische hulpbronnen en veilige grenzen.',
      'buildCombatForce':
          'Een stabiel scherm beschermt kolonisten, arbeiders en ontwikkelde steden.',
      'raiseStability':
          'Rijken onder druk of in onrust verliezen stadsgroei en een deel van hun opbrengsten tot de stabiliteit herstelt.',
      'holdDomination':
          'Dominantie beëindigt het spel vóór de scorelimiet als je het vereiste kaartpercentage gedurende opeenvolgende beurten vasthoudt.',
      'breakDominationHold':
          'Als een rivaal onder de controledrempel valt, wordt zijn hold-beurt teruggezet naar nul.',
      'holdScoreLead':
          'De scorelimiet beslist de wedstrijd wanneer de beurtlimiet verstreken is, dus de puntenvoorsprong moet tot het einde duren.',
      'overtakeScoreLeader':
          'Bouw steden, bevolking, technologieën, eenheden en verbeteringen; als de scores gelijk zijn, eindigt de scorelimiet in een gelijkspel.',
      'secureMapObjective':
          'Kaartdoelen gebruiken driehoekige markers en geven overwinningspunten of goud pas na opeenvolgende controle.',
      'breakMapObjectiveHold':
          'Een eigen eenheid op het doel betwist de controle en reset de voortgang van de rivaal.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Kies voor onderzoek';

  @override
  String get objectiveChooseResearchHint =>
      'Bepaal uw ontwikkelingsrichting voordat de eerste beurt eindigt.';

  @override
  String get objectiveFoundCapitalTitle => 'Je eerste stad gevonden';

  @override
  String get objectiveFoundCapitalHint =>
      'Je kolonist moet goed terrein snel in een hoofdstad veranderen.';

  @override
  String get objectiveExploreNearbyTitle => 'Verken nabijgelegen land';

  @override
  String get objectiveExploreNearbyHint =>
      'Je krijger moet nabijgelegen hulpbronnen en stadslocaties onthullen.';

  @override
  String get objectiveQueueWorkerTitle => 'Zet een medewerker in de wachtrij';

  @override
  String get objectiveQueueWorkerHint =>
      'Een arbeider verandert voedsel en productie op de kaart in een echt voordeel.';

  @override
  String get objectiveImproveFirstHexTitle => 'Verbeter je eerste tegel';

  @override
  String get objectiveImproveFirstHexHint =>
      'De eerste verbetering zou voedsel, productie of goud moeten ondersteunen.';

  @override
  String get objectiveFoundSecondCityTitle => 'Ik heb een tweede stad gevonden';

  @override
  String get objectiveFoundSecondCityHint =>
      'Een tweede nederzetting opent uitbreiding zonder de kaart te overspoelen met eenheden.';

  @override
  String get objectiveBuildFirstBuildingTitle => 'Bouw je eerste gebouw';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'Het eerste gebouw moet voedsel, productie of goud versterken.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Verbeter drie tegels';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Verschillende verbeteringen maken van een startkamp een economie.';

  @override
  String get objectiveFoundThirdCityTitle => 'Ik heb een derde stad gevonden';

  @override
  String get objectiveFoundThirdCityHint =>
      'Een derde nederzetting creëert een echt imperium en een tweede uitbreidingsrichting.';

  @override
  String get objectiveExploreRegionTitle => 'Verken de regio';

  @override
  String get objectiveExploreRegionHint =>
      'Een bredere kaart onthult hulpbronnen, rivalen en plaatsen die de moeite waard zijn om te verdedigen.';

  @override
  String get objectiveBuildCombatForceTitle => 'Bouw een verdedigingsmacht';

  @override
  String get objectiveBuildCombatForceHint =>
      'Met verschillende troepen kun je expansie- en drukrivalen beschermen.';

  @override
  String get objectiveRaiseStabilityTitle => 'Herstel de stabiliteit';

  @override
  String get objectiveRaiseStabilityHint =>
      'Je rijk staat onder druk. Bouw ordegebouwen, ontsluit luxegoederen of consolideer voordat er onrust uitbreekt.';

  @override
  String get objectiveHoldDominationTitle => 'Houd de dominantie vast';

  @override
  String get objectiveHoldDominationHint =>
      'U bevindt zich boven de kaartdrempel. Houd de controle totdat het aftellen eindigt.';

  @override
  String get objectiveBreakDominationHoldTitle =>
      'Doorbreek de dominantie van een rivaal';

  @override
  String get objectiveBreakDominationHoldHint =>
      'Een rivaal bevindt zich boven de kaartdrempel. Verover territorium voordat ze het doel in handen hebben.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Houd de leiding vast';

  @override
  String get objectiveHoldScoreLeadHint =>
      'De beurtlimiet is dichtbij. Bescherm je score en voorkom dat je je voorsprong verliest in de laatste beurten.';

  @override
  String get objectiveOvertakeScoreLeaderTitle => 'Vang de scoreleider';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'De beurtlimiet is dichtbij. Je hebt een snelle scoregroei of een zwakkere leider nodig.';

  @override
  String get objectiveSecureMapObjectiveTitle => 'Stel het kaartdoel veilig';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Houd een eenheid op dit veld of beheer het vanuit een stad gedurende het vereiste aantal beurten.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle =>
      'Doorbreek de controle van je rivaal';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Ga naar het gemarkeerde veld voordat je rivaal de beloning krijgt.';

  @override
  String get helpPopupsTitle => 'Hints';

  @override
  String get autoTurnHintTitle => 'Beurten automatisch beëindigen';

  @override
  String get autoTurnHintBody =>
      'Automatisch beurten beëindigen verstuurt de beurt wanneer er geen belangrijke acties meer over zijn. Automatisch acties afronden kun je apart regelen in de kaartopties.';

  @override
  String get autoTurnHintEnableAction => 'Inschakelen';

  @override
  String get autoTurnHintDisableAction => 'Uitzetten';

  @override
  String get autoTurnHintStatusOn => 'Ingeschakeld';

  @override
  String get autoTurnHintStatusOff => 'Gehandicapt';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Snelle schakelaar voor automatische draaistroom.';

  @override
  String get firstTurnTutorialPopupTitle => 'Handleiding';

  @override
  String get firstTurnTutorialPopupSubtitle => 'Gids voor de eerste beurt';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Boerderij',
      'riverFarm': 'Rivier boerderij',
      'mine': 'De mijne',
      'lumberMill': 'Houtzagerij',
      'pasture': 'Weiland',
      'camp': 'Kamp',
      'quarry': 'Groeve',
      'fishingBoats': 'Vissersboten',
      'orchard': 'Boomgaard',
      'plantation': 'Plantage',
      'vineyard': 'Wijngaard',
      'tradingPost': 'Handelspost',
      'prospectorCamp': 'Goudzoeker kamp',
      'horseRanch': 'Paardenranch',
      'pearlDivers': 'Parel duikers',
      'coalShaft': 'Kolenschacht',
      'oilWell': 'Oliebron',
      'bauxiteMine': 'Bauxietmijn',
      'uraniumMine': 'Uraniummijn',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Bewegingsmodus';

  @override
  String get cityProductionAvailableLabel => 'Beschikbaar';

  @override
  String get cityProductionAvailableUnitLabel => 'Beschikbaar';

  @override
  String cityProductionCostShort(int production) {
    return '$production-artikelnr.';
  }

  @override
  String cityProductionPaceShort(int production) {
    return '$production prod./beurt';
  }

  @override
  String get productionButtonLocked => 'GESLOTEN';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep goud/draai';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'terrein',
      'fortification': 'versterking',
      'technology': 'technologie',
      'counter': 'type tegenstander',
      'troopComposition': 'troepensamenstelling',
      'veterancy': 'ervaring',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => 'Waarom deze voorspelling?';

  @override
  String get combatPreviewNoSourcesLine =>
      'Er zijn geen aanpassingen van toepassing: de statistieken van de basiseenheid en het gevechtsresultaat bepalen deze voorspelling.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return '$movement tegels/beurt';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Open het werkerspaneel via de onderste werkbalk. Kies een verbetering voor dit veld en bevestig de bouw.';

  @override
  String get modeBannerAttackTargetingTitle => 'Aanval';

  @override
  String get technologyEraFoundation => 'Fundering';

  @override
  String get technologyEraSettlement => 'Schikking';

  @override
  String get technologyEraExpansion => 'Uitbreiding';

  @override
  String get technologyEraSpecialization => 'Specialisatie';

  @override
  String get technologyEraIndustry => 'Industrie';

  @override
  String get technologyEraStrategy => 'Strategie';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return '+$production-productie voor elke gecontroleerde hulpbron: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent goud in de stadseconomie';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount stadsverdediging';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent eenheidsproductie in steden';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return '+$percent legersterkte';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount max. stadsgebied';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount wetenschap per stad';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Heb $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Controle $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'tarwe',
      'fish': 'vis',
      'deer': 'hert',
      'sheep': 'schaap',
      'rice': 'rijst',
      'cow': 'vee',
      'apple': 'appels',
      'banana': 'bananen',
      'citrus': 'citrus',
      'gold': 'goud',
      'silver': 'zilver',
      'gems': 'edelstenen',
      'silk': 'zijde',
      'spices': 'specerijen',
      'cotton': 'katoen',
      'grapes': 'druiven',
      'ivory': 'ivoor',
      'pearls': 'parels',
      'coffee': 'koffie',
      'cocoa': 'cacao',
      'tobacco': 'tabak',
      'sugar': 'suiker',
      'iron': 'ijzer',
      'coal': 'kolen',
      'oil': 'olie',
      'aluminium': 'aluminium',
      'uranium': 'uranium',
      'horses': 'paarden',
      'marble': 'marmer',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Heb ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Controle: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return '$value-aanval';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return '$value-verdediging';
  }

  @override
  String get technologyEffectNoArmyStatsBonus => 'Geen legerstatistiekenbonus';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts voor legers';
  }

  @override
  String get technologyDetailsBoosts => 'Verhoogt';

  @override
  String get technologyDetailsNoBoosts => 'Geen boosts';

  @override
  String get technologyBoostActiveBest =>
      'De best beschikbare boost is actief.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (-$discount kosten)';
  }

  @override
  String get firstTurnMovementTip => 'Kies een vak om je route te plannen.';
}
