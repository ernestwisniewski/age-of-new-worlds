// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AonwLocalizationsDe extends AonwLocalizations {
  AonwLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get foundingChooseTiles =>
      'Wähle die markierten Felder auf der Karte.';

  @override
  String get foundingReady => 'Du kannst die Stadt jetzt gründen.';

  @override
  String get foundingTileList => 'Feldliste';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Hier',
      'north': 'Norden',
      'northEast': 'Nordosten',
      'east': 'Osten',
      'southEast': 'Südosten',
      'south': 'Süden',
      'southWest': 'Südwesten',
      'west': 'Westen',
      'northWest': 'Nordwesten',
      'other': 'Hier',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Angriff';

  @override
  String get combatCancelAttack => 'Angriff abbrechen';

  @override
  String get combatAttackInstructionEmpty =>
      'Wähle einen markierten Gegner oder sein Hex-Feld, um die Kampfprognose zu sehen.';

  @override
  String get combatAttackInstructionSelected =>
      'Prüfe die Kampfprognose und bestätige den Angriff.';

  @override
  String get combatPreviewBody =>
      'Schaden und Vergeltung werden als Bereiche angegeben. Bestätige den Angriffsbefehl.';

  @override
  String get combatForecastTitle => 'Kampfprognose';

  @override
  String get combatAttackerLabel => 'Angreifer';

  @override
  String get combatDefenderLabel => 'Verteidiger';

  @override
  String researchUnlockSource(String technology) {
    return 'Freigeschaltet durch: $technology';
  }

  @override
  String get moveTargeting => 'Bewegen';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Hauptmenü';

  @override
  String get mainMenuWelcome =>
      'Willkommen in Age of New Worlds. Gründe Städte, führe Kommandanten, entdecke neue Länder und schreibe die Geschichte deiner Zivilisation.';

  @override
  String get mainMenuSynopsisTitle => 'Bauen · Forschen · Befehlen';

  @override
  String get mainMenuWhatsNew => 'Neuigkeiten';

  @override
  String get singlePlayer => 'Einzelspieler';

  @override
  String get singlePlayerSublabel => 'Gegen den Computer spielen';

  @override
  String get multiplayerSublabel => 'Online spielen';

  @override
  String get hotseat => 'Hotseat';

  @override
  String get hotseatSublabel => 'Mehrere Spieler an einem Gerät';

  @override
  String get hotseatUnavailable =>
      'Die Hotseat-Einrichtung ist noch nicht verfügbar.';

  @override
  String get hotseatHandoffTitle => 'Gib das Gerät weiter';

  @override
  String hotseatHandoffBody(String name) {
    return 'Gib das Gerät an $name. Die Karte bleibt bis zur Bestätigung verborgen.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Als $name fortfahren';
  }

  @override
  String get hotseatHandoffSwitching => 'Der nächste Spieler wird vorbereitet';

  @override
  String get hotseatHandoffFailure =>
      'Die Sitzung des nächsten lokalen Spielers konnte nicht sicher geöffnet werden.';

  @override
  String get loadGame => 'Spiel laden';

  @override
  String get loadGameSublabel => 'Spielstände und Wiederholungen';

  @override
  String get exitGame => 'Beenden';

  @override
  String get instructions => 'Handbuch';

  @override
  String get creditsTitle => 'Mitwirkende';

  @override
  String creditsCreatedBy(String name) {
    return 'Erstellt von $name';
  }

  @override
  String get devlogLinkLabel => 'Entwicklungstagebuch: ernest.dev';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackDescription =>
      'Teile Ideen, melde Probleme und verfolge die Entwicklung mit der Community von Age of New Worlds.';

  @override
  String get openFeedback => 'r/aonw öffnen';

  @override
  String get externalLinkUnavailable =>
      'Externe Links sind auf dieser Plattform nicht verfügbar.';

  @override
  String get serverUpdateSoon =>
      'Eine neue Version ist fertig und wird bald auf dieser Plattform verfügbar sein. Sieh in Kürze erneut im Store oder Launcher nach.';

  @override
  String get continueGame => 'Fortsetzen';

  @override
  String get resumingGame => 'Spiel wird fortgesetzt';

  @override
  String get newGame => 'Neues Spiel';

  @override
  String get multiplayerTitle => 'Mehrspieler';

  @override
  String get multiplayerUnavailable =>
      'Mehrspieler ist in dieser Version nicht verfügbar.';

  @override
  String get loadingMultiplayer =>
      'Verbindung zum Mehrspielermodus wird hergestellt';

  @override
  String get multiplayerAuthenticationTitle => 'AoNW-Konto';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get displayNameLabel => 'Anzeigename';

  @override
  String get invalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get invalidPassword => 'Verwende mindestens 12 Zeichen.';

  @override
  String get invalidDisplayName => 'Gib einen Anzeigenamen ein.';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get createNewAccount => 'Neues Konto erstellen';

  @override
  String get useExistingAccount => 'Vorhandenes Konto verwenden';

  @override
  String get multiplayerLobbyTitle => 'Spiellobby';

  @override
  String signedInAccount(String userId) {
    return 'Konto: $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Online-Spiel erstellen';

  @override
  String get multiplayerSetupIntro =>
      'Wähle deine Zivilisation und Karte, bevor du den vom Server verwalteten Warteraum öffnest.';

  @override
  String get multiplayerTurnModeDescription =>
      'Alle Spieler handeln in einer gemeinsamen Runde. Die Spielengine wertet sie nach allen erforderlichen Bestätigungen oder nach Ablauf der serverseitigen Frist aus.';

  @override
  String get continueToLobby => 'Weiter zur Lobby';

  @override
  String get createMultiplayerMatch => 'Partie erstellen';

  @override
  String get joinMultiplayerMatch => 'Partie beitreten';

  @override
  String get matchIdLabel => 'Partie-ID';

  @override
  String get playerSeatLabel => 'Spielerplatz';

  @override
  String get playerSeatOne => 'Spieler eins';

  @override
  String get playerSeatTwo => 'Spieler zwei';

  @override
  String playerSeatNumber(int number) {
    return 'Spieler $number';
  }

  @override
  String get refreshMatches => 'Partien aktualisieren';

  @override
  String get yourMatches => 'Deine Partien';

  @override
  String get noMultiplayerMatches => 'Du bist noch keiner Partie beigetreten.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Revision $revision · Ereignisposition $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'Warteraum',
      'running': 'läuft',
      'finished': 'beendet',
      'abandoned': 'abgebrochen',
      'other': 'unbekannt',
    });
    return 'Status: $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Warteraum der Partie';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Bereit',
      'connected': 'Verbunden',
      'connecting': 'Verbindung wird hergestellt',
      'reconnecting': 'Verbindung wird wiederhergestellt',
      'offline': 'Offline',
      'open': 'Freier Platz',
      'other': 'Offline',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Bereit';

  @override
  String get multiplayerNotReady => 'Nicht bereit';

  @override
  String get multiplayerSeatOpen => 'Freier Spielerplatz';

  @override
  String get multiplayerHumanSeat => 'Mensch';

  @override
  String get multiplayerAiSeat => 'Computer';

  @override
  String get multiplayerHost => 'Gastgeber';

  @override
  String get multiplayerCurrentPlayer => 'Du';

  @override
  String get markReady => 'Bereitschaft bestätigen';

  @override
  String get markNotReady => 'Bereitschaft zurücknehmen';

  @override
  String get waitingForPlayers =>
      'Alle menschlichen Spieler müssen verbunden und bereit sein, bevor das Spiel beginnt.';

  @override
  String get refreshMatch => 'Partie aktualisieren';

  @override
  String get leaveMultiplayerMatch => 'Partie verlassen';

  @override
  String get multiplayerResignTitle => 'Diese Partie aufgeben?';

  @override
  String get multiplayerResignBody =>
      'Deine Teilnahme endet sofort. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get multiplayerResignConfirm => 'Aufgeben';

  @override
  String get multiplayerMatchTitle => 'Online-Partie';

  @override
  String get multiplayerParticipants => 'Teilnehmer';

  @override
  String get multiplayerRemoveParticipant => 'Entfernen';

  @override
  String get multiplayerRemoveParticipantTitle => 'Teilnehmer entfernen?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return '$name aus dieser Partie entfernen? Eine erneute Verbindung ist danach nicht mehr möglich.';
  }

  @override
  String get cancelDialog => 'Abbrechen';

  @override
  String matchIdentifier(String matchId) {
    return 'Partie: $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Spieler: $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Runde $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Bestätigt: $submitted von $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Sichtbare Einheiten: $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'wird hergestellt',
      'ready': 'online',
      'reconnecting': 'wird wiederhergestellt',
      'resyncing': 'wird synchronisiert',
      'failed': 'offline',
      'closed': 'geschlossen',
      'other': 'nicht verfügbar',
    });
    return 'Verbindung: $_temp0';
  }

  @override
  String get submitTurn => 'Runde bestätigen';

  @override
  String get reconnect => 'Erneut verbinden';

  @override
  String get backToLobby => 'Zurück zur Lobby';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required':
          'Aktualisiere den Client, bevor du eine Verbindung herstellst.',
      'authentication_required': 'Melde dich erneut an, um fortzufahren.',
      'invalid_authentication_response': 'Die Anmeldeantwort war ungültig.',
      'authentication_identity_changed':
          'Die Kontoidentität hat sich während der Aktualisierung geändert.',
      'connection_interrupted':
          'Die Verbindung wurde unterbrochen. Verbinde dich erneut, um die Partie zu synchronisieren.',
      'invalid_server_response':
          'Die Serverantwort hat die Prüfung nicht bestanden.',
      'invalid_command_sequence': 'Die Befehlsfolge war nicht lückenlos.',
      'invalid_resync_sequence':
          'Der synchronisierte Zustand ist auf einen älteren Stand zurückgefallen.',
      'invalid_match_lifecycle':
          'Die Antwort zum Verlauf der Partie war widersprüchlich.',
      'match_not_found': 'Die Partie wurde nicht gefunden.',
      'match_not_started': 'Der Gastgeber hat die Partie noch nicht gestartet.',
      'match_already_started': 'Die Partie hat bereits begonnen.',
      'host_required': 'Nur der Gastgeber kann diese Aktion ausführen.',
      'lobby_not_ready':
          'Alle menschlichen Spieler müssen verbunden und bereit sein, bevor das Spiel beginnt.',
      'participant_not_claimable':
          'Computergesteuerte Plätze können nicht übernommen werden.',
      'participant_not_active': 'Dieser Teilnehmer ist nicht mehr aktiv.',
      'invalid_kick_target': 'Der Gastgeber kann sich nicht selbst entfernen.',
      'player_seat_taken': 'Dieser Spielerplatz ist bereits belegt.',
      'other': 'Die Mehrspieler-Anfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'Spielanleitung';

  @override
  String get helpIntroduction =>
      'Baue Runde für Runde eine Zivilisation auf. Die Spielengine setzt alle Regeln um; diese Anleitung erklärt die Entscheidungen, die dir im Client zur Verfügung stehen.';

  @override
  String get helpObjectiveTitle => 'Verfolge dein Ziel';

  @override
  String get helpObjectiveBody =>
      'Erweitere dein Reich, entwickle Städte und erfülle die Szenarioziele vor deinem Gegner. Öffne die strategischen Ziele auf der Karte, um die festgelegten Aufgaben anzusehen.';

  @override
  String get helpMapTitle => 'Erkunde und befehlige';

  @override
  String get helpMapBody =>
      'Wähle ein sichtbares Hexfeld, um es zu untersuchen. Wähle deine Einheit, ein hervorgehobenes Ziel und bestätige die Route. Tastatur, Gamepad und Touchsteuerung verwenden dieselben Befehle.';

  @override
  String get helpDevelopmentTitle => 'Entwickle deine Zivilisation';

  @override
  String get helpDevelopmentBody =>
      'Nutze die Bereiche für Städte, Forschung, Produktion, Arbeiter, Logistik, Artefakte und Diplomatie, sobald ihre Aktionen verfügbar werden.';

  @override
  String get helpTurnTitle => 'Beende die Runde bewusst';

  @override
  String get helpTurnBody =>
      'Schließe deine Aktionen ab und beende dann die Runde. Der Computer führt seine von der Spielengine geprüfte Runde aus, bevor du wieder an der Reihe bist.';

  @override
  String get helpSaveReplayTitle => 'Speichern und nachverfolgen';

  @override
  String get helpSaveReplayBody =>
      'Speichere auf der Karte. Fortsetzen öffnet den letzten gültigen Spielstand. Eine Wiederholung zeigt den Verlauf der bestätigten Befehle, ohne das Spiel zu verändern.';

  @override
  String get startOnboarding => 'Geführte Einführung starten';

  @override
  String get onboardingTitle => 'Geführte Einführung';

  @override
  String onboardingProgress(int step, int count) {
    return 'Schritt $step von $count';
  }

  @override
  String get onboardingExploreTitle => 'Lies die Karte';

  @override
  String get onboardingExploreBody =>
      'Die Karte zeigt nur Informationen, die dein Spieler sehen darf. Wähle Hexfelder, um Gelände, Städte und Einheiten zu untersuchen. Verschiebe oder zoome anschließend die Ansicht, um deine nächste Aktion zu planen.';

  @override
  String get onboardingCommandTitle => 'Gib genaue Befehle';

  @override
  String get onboardingCommandBody =>
      'Die Spielengine liefert die verfügbaren Ziele und Aktionen. Wähle eine Möglichkeit, prüfe die Vorschau und bestätige sie. Abgelehnte oder veraltete Befehle verändern die Partie niemals.';

  @override
  String get onboardingDevelopTitle => 'Baue einen langfristigen Vorteil auf';

  @override
  String get onboardingDevelopBody =>
      'Städte, Produktion, Forschung, Arbeiter, Logistik, Artefakte und Diplomatie prägen deine Strategie. Ihre Bereiche zeigen nur Aktionen, die die Spielengine derzeit erlaubt.';

  @override
  String get onboardingContinueTitle => 'Setze dein Spiel sicher fort';

  @override
  String get onboardingContinueBody =>
      'Speichere den bestätigten Spielstand, bevor du das Spiel verlässt. Fortsetzen prüft ihn in einer neuen Sitzung der Spielengine. Eine Wiederholung zeigt denselben Verlauf, ohne ihn zu verändern.';

  @override
  String get previousOnboardingStep => 'Zurück';

  @override
  String get nextOnboardingStep => 'Weiter';

  @override
  String get skipOnboarding => 'Überspringen';

  @override
  String get finishOnboarding => 'Spiel erstellen';

  @override
  String get newGameTitle => 'Lokales Spiel erstellen';

  @override
  String get singlePlayerSetupTitle => 'Gegen den Computer spielen';

  @override
  String get singlePlayerSetupIntro =>
      'Wähle deine Zivilisation und richte dein Spiel ein.';

  @override
  String get hotseatSetupTitle => 'Im Hotseat-Modus spielen';

  @override
  String get hotseatSetupIntro =>
      'Teilt euch ein Gerät. Die Ansicht jedes menschlichen Spielers bleibt verborgen, bis der nächste Spieler die Übergabe bestätigt.';

  @override
  String get chooseCivilizationTitle => 'Zivilisation wählen';

  @override
  String get gameSetupTitle => 'Spieleinstellungen';

  @override
  String get gamePaceTitle => 'Spieltempo';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 Min.',
      'normal90': '≈ 90 Min.',
      'long120': '≈ 120 Min.',
      'unlimited': 'Unbegrenzt',
      'other': 'Unbekannt',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Rundenmodus';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Traditionell',
      'simultaneous': 'Gleichzeitig',
      'other': 'Unbekannt',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Die Zivilisationen führen ihre Runden nacheinander aus und werten sie aus.';

  @override
  String get turnModeSimultaneousDescription =>
      'Du und der Computer handeln in einer gemeinsamen Runde, bevor die Spielengine deren gemeinsame Phasen auswertet.';

  @override
  String get opponentsTitle => 'Gegner';

  @override
  String get opponentControlLabel => 'Gegnersteuerung';

  @override
  String opponentNumberLabel(int number) {
    return 'Gegner $number';
  }

  @override
  String get humanOpponent => 'Menschlicher Spieler';

  @override
  String get aiOpponent => 'Computer';

  @override
  String get mapSetupTitle => 'Karte';

  @override
  String get mapSetupBody =>
      'Eine kompakte, gestaltete Karte mit 7 × 7 Feldern für eine Partie mit zwei Zivilisationen.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players Zivilisationen';
  }

  @override
  String get victoryPathsTitle => 'Wege zum Sieg';

  @override
  String get victoryPathsBody =>
      'Eroberung, Vorherrschaft, Kultur und Punkte werden von der Spielengine ausgewertet.';

  @override
  String get settlementToEmpireTitle => 'Von der Siedlung zum Reich';

  @override
  String get settlementToEmpireBody =>
      'Erkunde, gründe Städte, forsche, stelle Armeen auf und verschaffe dir dauerhafte Vorteile.';

  @override
  String get continueToSummary => 'Weiter zur Übersicht';

  @override
  String get gameSummaryTitle => 'Die Expedition ist bereit';

  @override
  String get gameSummaryIntro =>
      'Prüfe alle lokalen Teilnehmer, bevor du die Partie erstellst.';

  @override
  String get summaryModeLabel => 'Modus';

  @override
  String get summaryTurnModeLabel => 'Runden';

  @override
  String get summaryCivilizationLabel => 'Deine Zivilisation';

  @override
  String get summaryOpponentLabel => 'Gegner';

  @override
  String get summaryMapLabel => 'Karte';

  @override
  String get summaryFogLabel => 'Nebel des Krieges';

  @override
  String get summaryAiLabel => 'Computerprofil';

  @override
  String get changeSetup => 'Einstellungen ändern';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Einzelspieler',
      'hotseat': 'Hotseat',
      'other': 'Lokales Spiel',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Mensch',
      'ai': 'Computer',
      'other': 'Unbekannt',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Aktiviert',
      'disabled': 'Deaktiviert',
      'other': 'Unbekannt',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Spieler 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Spieler $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Computer $number';
  }

  @override
  String get scenarioLabel => 'Karte';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Einstieg',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Lokale Karte',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Dein Land';

  @override
  String get aiCountryLabel => 'Land der KI';

  @override
  String get aiDifficultyLabel => 'KI-Schwierigkeit';

  @override
  String get aiPersonaLabel => 'KI-Persönlichkeit';

  @override
  String get fogOfWarLabel => 'Nebel des Krieges';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get startingGame => 'Spiel wird gestartet';

  @override
  String get localGameStartFailed =>
      'Das lokale Spiel konnte nicht gestartet werden.';

  @override
  String get saveGame => 'Spiel speichern';

  @override
  String get savingGame => 'Spiel wird gespeichert';

  @override
  String get gameSaved => 'Spiel gespeichert';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Speichern ist für diese Sitzung nicht verfügbar.',
      'exportFailed': 'Das Spiel konnte nicht exportiert werden.',
      'writeFailed': 'Die Spielstandsdatei konnte nicht gespeichert werden.',
      'other': 'Das Spiel konnte nicht gespeichert werden.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Spielstände sind auf dieser Plattform nicht verfügbar.',
      'missing': 'Es wurde kein Spielstand gefunden.',
      'unreadable': 'Der Spielstand konnte nicht gelesen werden.',
      'incompatible':
          'Der Spielstand ist ungültig oder mit dem aktuellen Spiel nicht kompatibel.',
      'other': 'Der Spielstand konnte nicht fortgesetzt werden.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Spiel laden';

  @override
  String get loadGameEmpty => 'Es wurden keine Spielstände gefunden.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Einzelspieler · $scenario';
  }

  @override
  String get importSave => 'Spielstand importieren';

  @override
  String get exportSave => 'Exportieren';

  @override
  String get saveTransferUnavailable =>
      'Der Import und Export von Spielständen ist auf dieser Plattform nicht verfügbar.';

  @override
  String saveImportCompleted(String map) {
    return '$map wurde als separater Spielstand importiert.';
  }

  @override
  String saveExportCompleted(String map) {
    return '$map wurde exportiert.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Die Übertragung von Spielständen ist auf dieser Plattform nicht verfügbar.',
      'unreadable':
          'Die gewählte Spielstandsdatei konnte nicht gelesen werden.',
      'tooLarge':
          'Die gewählte Spielstandsdatei überschreitet die Grenze von 16 MiB.',
      'incompatible':
          'Der gewählte Spielstand ist ungültig oder passt nicht zu einer installierten Karte, einem Regelwerk oder der Version der Spielengine.',
      'missing': 'Der gewählte Spielstand existiert nicht mehr.',
      'writeFailed':
          'Der importierte Spielstand konnte nicht gespeichert werden.',
      'exportFailed': 'Die Spielstandsdatei konnte nicht exportiert werden.',
      'other':
          'Die Übertragung des Spielstands konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Wiederholung';

  @override
  String get loadingReplay => 'Wiederholung wird geladen';

  @override
  String get replayUnavailable =>
      'Die Wiedergabe von Wiederholungen ist nicht verfügbar.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Die Wiedergabe von Wiederholungen ist auf dieser Plattform nicht verfügbar.',
      'missing':
          'Es wurde keine Wiederholung gefunden. Speichere zuerst ein lokales Spiel.',
      'unreadable': 'Die Wiederholungsdatei konnte nicht gelesen werden.',
      'incompatible':
          'Die Wiederholung ist ungültig oder mit dem aktuellen Spiel nicht kompatibel.',
      'seekFailed':
          'Der gewünschte Schritt der Wiederholung konnte nicht geladen werden.',
      'other': 'Die Wiederholung konnte nicht geöffnet werden.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Karte der Wiederholung';

  @override
  String get replayControls => 'Wiedergabesteuerung';

  @override
  String get playReplay => 'Wiederholung abspielen';

  @override
  String get pauseReplay => 'Wiederholung pausieren';

  @override
  String get saveAndExit => 'Speichern und beenden';

  @override
  String get exitWithoutSaving => 'Ohne Speichern beenden';

  @override
  String get unsavedGameWarning =>
      'Beim Beenden ohne Speichern gehen alle Änderungen seit dem letzten Spielstand verloren.';

  @override
  String get gameMenuTitle => 'Spielmenü';

  @override
  String get mapLayersTitle => 'Kartenebenen';

  @override
  String get backToMenu => 'Zurück zum Hauptmenü';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position von $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return 'Geschwindigkeit $value×';
  }

  @override
  String get aiTurnRunning => 'Der Computer ist am Zug.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed':
          'Die Runde des Computers konnte nicht abgeschlossen werden.',
      'responseIncompatible':
          'Die Antwort auf die Computerrunde ist mit diesem Client nicht kompatibel.',
      'incomplete':
          'Der Computer hat seine Runde nicht innerhalb der sicheren Befehlsgrenze abgeschlossen.',
      'other': 'Die Runde des Computers konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Spieler';

  @override
  String get defaultAiName => 'Computer';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Polen',
      'ukraine': 'Ukraine',
      'germany': 'Deutschland',
      'france': 'Frankreich',
      'unitedKingdom': 'Vereinigtes Königreich',
      'italy': 'Italien',
      'spain': 'Spanien',
      'netherlands': 'Niederlande',
      'sweden': 'Schweden',
      'russia': 'Russland',
      'unitedStates': 'Vereinigte Staaten',
      'canada': 'Kanada',
      'china': 'China',
      'korea': 'Korea',
      'japan': 'Japan',
      'portugal': 'Portugal',
      'india': 'Indien',
      'brazil': 'Brasilien',
      'indonesia': 'Indonesien',
      'mexico': 'Mexiko',
      'turkey': 'Türkei',
      'saudiArabia': 'Saudi-Arabien',
      'egypt': 'Ägypten',
      'greece': 'Griechenland',
      'other': 'Unbekanntes Land',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Leicht',
      'normal': 'Normal',
      'hard': 'Schwer',
      'veryHard': 'Sehr schwer',
      'other': 'Unbekannte Schwierigkeit',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Ausgewogen',
      'aggressive': 'Aggressiv',
      'expansive': 'Expansiv',
      'economic': 'Wirtschaftlich',
      'scientific': 'Wissenschaftlich',
      'other': 'Unbekannte Persönlichkeit',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Unbekannte Seite';

  @override
  String get pageUnavailable => 'Seite nicht verfügbar';

  @override
  String unknownRouteMessage(String location) {
    return 'Unbekannte Seite: $location';
  }

  @override
  String get missingRouteLocation => '(fehlt)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Karte $mapId, $cols mal $rows Hexfelder';
  }

  @override
  String get mapInputHint =>
      'Verschiebe die Kamera mit WASD oder den Pfeiltasten. Wähle mit Eingabe aus, aktiviere mit M den Bewegungsmodus, untersuche mit I und wechsle mit R die Kartenansicht. Mit den eckigen Klammern wechselst du zwischen offenen Aktionen. Die Leertaste öffnet die nächste Aktion oder beendet die Runde. Mit Tab wechselst du zwischen Bedienelementen. Halte ein Feld gedrückt, um ein Objekt zu wählen. Führe eine Bewegung aus der Vorschau mit Bestätigen aus; nutze dafür Tab und Eingabe.';

  @override
  String locationOption(int index) {
    return 'Ziel $index';
  }

  @override
  String get tileDetails => 'Felddetails';

  @override
  String get unexploredTile => 'Unerkundetes Feld';

  @override
  String get turnNextUnit => 'Nächste Einheit';

  @override
  String get turnChooseProduction => 'Produktion wählen';

  @override
  String get turnSelectUnit => 'Einheit wählen';

  @override
  String get artifactOnMap => 'Auf der Karte';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns Runden verbleibend',
      one: '1 Runde verbleibend',
    );
    return 'Ausgrabung · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Erforderliche Halterunden: $holdTurns · Siegpunkte: $victoryPoints · Gold pro Runde: $goldPerTurn';
  }

  @override
  String get noHexSelected => 'Kein Hexfeld ausgewählt';

  @override
  String get mapViewModeTooltip => 'Kartenansicht wechseln';

  @override
  String get mapViewGraphicUnavailable =>
      'Die grafische Ansicht ist für diese Karte nicht verfügbar.';

  @override
  String get mapViewModeGraphic => 'Grafisch';

  @override
  String get mapViewModeTiles => 'Kacheln';

  @override
  String get selectionTerrain => 'Gelände';

  @override
  String unitLabel(String unitId) {
    return 'Einheit $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Rückzugsfelder · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Rückzugsfeld · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Rückzugsroute mit den geringsten Bewegungskosten anzeigen';

  @override
  String get withdrawalPreviewNext => 'Nächste Rückzugsroute anzeigen';

  @override
  String get withdrawalPreviewFocus => 'Karte auf das Rückzugsfeld zentrieren';

  @override
  String get withdrawalNoTile => 'Diese Runde kein Rückzugsfeld';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'Kein freies, sichtbares Feld in Reichweite',
      'promise': 'Felder zu nah an Städten mit Rückzugsversprechen',
      'threat': 'Alle Felder liegen in Reichweite sichtbarer Feinde',
      'mixed': 'Felder liegen zu nah an Städten oder in feindlicher Reichweite',
      'other': 'Kein sicheres Feld in Reichweite',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Längere Route suchen';

  @override
  String get withdrawalFindingRoute => 'Routen werden geprüft…';

  @override
  String get withdrawalNoRoute =>
      'Keine Route zu sichtbaren Feldern in der Nähe gefunden';

  @override
  String get withdrawalRouteFailed =>
      'Routenprüfung fehlgeschlagen. Versuche es erneut.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Routenvorschlag · geringes Risiko',
      'tight': 'Routenvorschlag · knappe Frist',
      'high': 'Routenvorschlag · hohes Risiko',
      'other': 'Routenvorschlag',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · Gebiet verlassen in Runde $exitTurn · Frist in Runde $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Halt in feindlicher Reichweite in Runde $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Vergleicht bis zu acht Ziele in der Nähe. Das Risiko eines gebrochenen Versprechens hängt von geplanten Stopps und sichtbaren Städten ab. Bis zur Ankunft kann sich die Lage ändern.';

  @override
  String get withdrawalTileHelp =>
      'Wähle ein in dieser Runde erreichbares Feld außerhalb der Reichweite sichtbarer Feinde und mehr als 2 Felder von sichtbaren Städten entfernt, für die deine Versprechen gelten.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Ziel nahe $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Halt nahe $city in Runde $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'Halte ab Runde $turn mehr als 2 Felder Abstand.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Wegkosten $totalCost · $remaining übrig';
  }

  @override
  String get confirmMove => 'Bewegung bestätigen';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns Runden',
      one: '1 Runde',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Wähle ein Ziel. Die Markierungen zeigen die Reichweite in dieser Runde.';

  @override
  String get movingUnit => 'Einheit wird bewegt';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Einheitenaktionen',
      'fortify': 'Befestigen',
      'skip': 'Aussetzen',
      'cancel': 'Aktion abbrechen',
      'executing': 'Einheitenaktion wird ausgeführt',
      'logisticsTitle': 'Logistik',
      'logisticsLoading': 'Logistikoptionen werden geladen',
      'logisticsEmpty': 'Derzeit sind keine Logistikaktionen verfügbar.',
      'autoExplore': 'Automatisch erkunden',
      'merchantRoute': 'Handelsroute zuweisen',
      'merchantTravel': 'Zur Stadt bewegen',
      'detachTroop': 'Trupp abtrennen',
      'heal': 'Heilen',
      'stopHealing': 'Heilung stoppen',
      'stopFortifying': 'Befestigen stoppen',
      'cancelAutoExplore': 'Erkundung abbrechen',
      'cancelAutoWork': 'Auto-Arbeit abbrechen',
      'cancelExcavation': 'Artefaktausgrabung abbrechen',
      'cancelAttack': 'Angriff abbrechen',
      'cancelWorkerBuild': 'Verbesserung abbrechen',
      'endWorkerAssignment': 'Arbeit beenden',
      'cancelTradeRouteSelection': 'Handelsroutenauswahl abbrechen',
      'cancelMerchantMoveToCity': 'Weg zur Stadt abbrechen',
      'cancelCommanderMerge': 'Truppenzusammenführung abbrechen',
      'cancelMove': 'Bewegung abbrechen',
      'other': 'Einheitenaktion',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed':
          'Die Anfrage für die Einheitenaktion konnte nicht abgeschlossen werden.',
      'responseIncompatible':
          'Die Antwort auf die Einheitenaktion ist mit diesem Client nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'stale':
          'Der Spielzustand hat sich geändert. Prüfe die Einheit und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'unitUnavailable': 'Diese Einheit kann keine Befehle mehr empfangen.',
      'unitBusy':
          'Diese Einheit ist beschäftigt und kann die Aktion gerade nicht ausführen.',
      'internal':
          'Die Einheitenaktion konnte nicht angewendet werden. Versuche es erneut.',
      'logisticsRequestFailed':
          'Die Logistikanfrage konnte nicht abgeschlossen werden.',
      'logisticsResponseIncompatible':
          'Die Logistikantwort ist mit diesem Client nicht kompatibel.',
      'logisticsOptionUnavailable':
          'Diese Logistikoption ist nicht mehr verfügbar.',
      'combatFailureRequestFailed':
          'Die Kampfanfrage konnte nicht abgeschlossen werden.',
      'combatFailureResponseIncompatible':
          'Die Kampfantwort ist mit diesem Client nicht kompatibel.',
      'combatFailureSessionUnavailable':
          'Die lokale Spielsitzung ist nicht verfügbar.',
      'combatFailureTargetUnavailable':
          'Für dieses Ziel ist keine Angriffsvorschau verfügbar.',
      'combatFailureStaleRevision':
          'Der Spielzustand hat sich geändert. Prüfe ihn und versuche es erneut.',
      'combatFailureMatchFinished': 'Die Partie ist bereits beendet.',
      'combatFailureAttackerNotFound':
          'Die angreifende Einheit ist nicht mehr verfügbar.',
      'combatFailureAttackerNotControlled':
          'Dieser Spieler kontrolliert die angreifende Einheit nicht.',
      'combatFailureAttackerUnavailable':
          'Die angreifende Einheit ist nicht verfügbar.',
      'combatFailureAttackerExhausted':
          'Die angreifende Einheit ist erschöpft.',
      'combatFailureAttackerOutOfBounds':
          'Die angreifende Einheit befindet sich außerhalb der Karte.',
      'combatFailureAttackerCannotAttack':
          'Diese Einheit kann nicht angreifen.',
      'combatFailureAttackTargetNotVisible': 'Das Ziel ist nicht sichtbar.',
      'combatFailureAttackTargetOutOfBounds':
          'Das Ziel befindet sich außerhalb der Karte.',
      'combatFailureAttackTargetNotFound': 'Dort befindet sich kein Ziel.',
      'combatFailureAttackTargetNotEnemy': 'Dieses Ziel ist kein Feind.',
      'combatFailureAttackTargetProtectedByTreaty':
          'Ein Vertrag schützt dieses Ziel.',
      'combatFailureAttackTargetOutOfRange': 'Das Ziel ist außer Reichweite.',
      'combatFailureAttackCityHasNoHealth':
          'Diese Stadt kann nicht angegriffen werden.',
      'combatFailureTurnPlayerNotActive':
          'Dieser Spieler kann jetzt nicht handeln.',
      'combatFailureStateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'combatFailureUnitDefinitionMissing':
          'Für diese Einheit ist kein Kampf definiert.',
      'other': 'Die Einheitenaktion konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'Neue Ereignisse · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Rückblick auf Runde $turn';
  }

  @override
  String completedTurnCount(int count) {
    return 'Erfasste Ereignisse · $count';
  }

  @override
  String get completedTurnEmpty =>
      'Für diese Runde wurden keine Ereignisse erfasst.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Rückzug bis Runde $turn';
  }

  @override
  String get turnActionForeignContact => 'Fremde Einheit in Sicht';

  @override
  String get turnActionAwaitingOrders => 'Wartet auf Befehle';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'RUNDE $turn',
      'progress': 'Bereit: $submitted von $required',
      'other': 'RUNDE $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'Du bist am Zug',
      'statusFinished': 'Runde beendet',
      'statusSubmitted': 'Runde bestätigt',
      'statusWaiting': 'Warten',
      'statusPendingAction': 'Aktion erforderlich',
      'actionEnd': 'Runde beenden',
      'actionSubmit': 'Zug bestätigen',
      'actionSubmitting': 'Zug wird bestätigt',
      'actionEnding': 'Runde wird beendet',
      'outcomeConquest': 'Eroberungssieg',
      'outcomeDomination': 'Vorherrschaftssieg',
      'outcomeCultural': 'Kultursieg',
      'outcomeScore': 'Punktesieg',
      'outcomeResignation': 'Partie durch Aufgabe beendet',
      'outcomeDraw': 'Unentschieden',
      'outcomeOngoing': 'Partie läuft',
      'activityTitle': 'Aktivität',
      'activityArtifact': 'Artefaktaktivität',
      'activityCity': 'Stadtaktivität',
      'activityResearch': 'Forschungsfortschritt',
      'activityObjective': 'Strategisches Ziel aktualisiert',
      'activityOutcome': 'Spielergebnis aktualisiert',
      'activityCombat': 'Kampfaktivität',
      'activityDiplomacy': 'Diplomatische Aktivität',
      'activityUnit': 'Einheitenaktivität',
      'activityTurn': 'Runde aktualisiert',
      'activityWorker': 'Arbeiterauftrag abgeschlossen',
      'combatTitle': 'Kampf',
      'combatLoading': 'Kampfvorschau wird geladen',
      'combatTarget': 'Ziel',
      'combatDistance': 'Entfernung',
      'combatOutgoing': 'Verursachter Schaden',
      'combatRetaliation': 'Vergeltungsschaden',
      'combatNone': 'Keine',
      'combatCapture': 'Stadt einnehmen',
      'combatDestroy': 'Stadt zerstören',
      'combatConfirm': 'Angriff bestätigen',
      'combatExecuting': 'Kampf wird ausgewertet',
      'combatResolved': 'Kampf ausgewertet',
      'combatAttackerHp': 'Gesundheit des Angreifers',
      'combatDefenderHp': 'Gesundheit des Verteidigers',
      'combatEventUnitAttacked': 'Einheit angegriffen',
      'combatEventCityAttacked': 'Stadt angegriffen',
      'combatEventCombatResolved': 'Kampf ausgewertet',
      'combatEventUnitGainedExperience': 'Einheit hat Erfahrung gesammelt',
      'combatEventUnitKilled': 'Einheit besiegt',
      'combatEventUnitRetreated': 'Einheit zurückgezogen',
      'combatEventCityCaptured': 'Stadt eingenommen',
      'combatEventCityDestroyed': 'Stadt zerstört',
      'combatEventDiplomaticScoreChanged': 'Diplomatische Beziehung geändert',
      'other': 'Spielaktivität',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'Die Rundenanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible':
          'Die Rundenantwort ist mit diesem Client nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'stale_revision':
          'Der Spielzustand hat sich geändert. Prüfe ihn und versuche es erneut.',
      'match_finished': 'Die Partie ist bereits beendet.',
      'turn_player_not_controlled':
          'Dieser Spieler kann die aktuelle Runde nicht beenden.',
      'turn_player_not_active': 'Dieser Spieler ist nicht aktiv.',
      'turn_scope_invalid':
          'Der Geltungsbereich der aktuellen Runde ist ungültig.',
      'turn_processor_unsupported':
          'Ein erforderlicher Rundenschritt ist nicht verfügbar.',
      'turn_number_overflow':
          'Die nächste Rundennummer überschreitet die zulässige Grenze.',
      'state_revision_overflow':
          'Die Spielrevision kann nicht weiter erhöht werden.',
      'other': 'Die Runde konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Karte wird geladen';

  @override
  String get mapLoadingFailed => 'Laden der Karte fehlgeschlagen';

  @override
  String get mapUnavailable => 'Karte nicht verfügbar';

  @override
  String get mapAdapterUnavailable =>
      'Der native Spieladapter ist auf dieser Plattform nicht verfügbar.';

  @override
  String get mapClientIncompatible =>
      'Der native Spieladapter ist mit diesem Client nicht kompatibel.';

  @override
  String get mapLoadSuperseded =>
      'Eine neuere Kartenanfrage hat diese ersetzt.';

  @override
  String get mapLoadFailure => 'Die Karte konnte nicht geladen werden.';

  @override
  String get movementRequestFailed =>
      'Die Bewegungsanfrage konnte nicht abgeschlossen werden.';

  @override
  String get movementResponseIncompatible =>
      'Die Bewegungsantwort ist mit diesem Client nicht kompatibel.';

  @override
  String get movementSessionUnavailable =>
      'Die lokale Spielsitzung ist nicht verfügbar.';

  @override
  String get moveRejectedStale =>
      'Der Spielzustand hat sich geändert. Prüfe die aktuelle Position und versuche es erneut.';

  @override
  String get moveRejectedUnitUnavailable =>
      'Diese Einheit steht nicht mehr für eine Bewegung zur Verfügung.';

  @override
  String get moveRejectedUnitBusy =>
      'Diese Einheit ist beschäftigt und kann sich gerade nicht bewegen.';

  @override
  String get moveRejectedTargetUnavailable =>
      'Dieses Ziel ist nicht verfügbar.';

  @override
  String get moveRejectedMovementInsufficient =>
      'Die Einheit hat nicht genügend Bewegungspunkte übrig.';

  @override
  String get moveRejectedPathUnavailable =>
      'Es gibt keine gültige Route zu diesem Ziel.';

  @override
  String get moveRejectedInternal =>
      'Die Bewegung konnte nicht angewendet werden. Versuche es erneut.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get audioSettings => 'Audio';

  @override
  String get cameraSettings => 'Kamera';

  @override
  String get cameraSensitivity => 'Zoomempfindlichkeit';

  @override
  String get animationSettings => 'Animationen';

  @override
  String get showUnitMovementAnimations =>
      'Bewegungsanimationen der Einheiten anzeigen';

  @override
  String get showUnitIdleAnimations => 'Ruheanimationen der Einheiten anzeigen';

  @override
  String get showRouteAnimations => 'Animationen geplanter Routen anzeigen';

  @override
  String get showCombatAnimations => 'Kampfanimationen anzeigen';

  @override
  String get cinematicCamera => 'Filmische Kamera';

  @override
  String get smoothCameraMovement => 'Weiche Kamerabewegung';

  @override
  String get mapSettings => 'Karte';

  @override
  String get mapGrid => 'Hexfeldränder';

  @override
  String get mapGridDescription =>
      'Schwarze Ränder um die Hexfelder der Karte anzeigen.';

  @override
  String get mapResourceIcons => 'Ressourcensymbole';

  @override
  String get mapResourceIconsDescription =>
      'Auf Hexfeldern verfügbare Ressourcen anzeigen.';

  @override
  String get mapTerrainIcons => 'Geländesymbole';

  @override
  String get mapTerrainIconsDescription =>
      'Die Geländemerkmale jedes Hexfelds anzeigen.';

  @override
  String get mapHeightBadges => 'Höhenangaben';

  @override
  String get mapHeightBadgesDescription =>
      'Die festgelegte Höhe erhöhter Hexfelder anzeigen.';

  @override
  String get mapElevationWalls => 'Höhenwände';

  @override
  String get mapElevationWallsDescription =>
      'Die Tiefe erhöhter Hexfelder unter Berücksichtigung ihrer Nachbarn anzeigen.';

  @override
  String get accessibilitySettings => 'Barrierefreiheit';

  @override
  String get reducedMotion => 'Bewegungen reduzieren';

  @override
  String get reducedMotionDescription =>
      'Unwesentliche Animationen und Übergänge vermeiden.';

  @override
  String get highContrast => 'Hoher Kontrast';

  @override
  String get highContrastDescription =>
      'Den Kontrast der Benutzeroberfläche erhöhen.';

  @override
  String get resetSettings => 'Standardwerte wiederherstellen';

  @override
  String get objectivesTitle => 'Strategische Ziele';

  @override
  String get openObjectives => 'Ziele öffnen';

  @override
  String get closeObjectives => 'Ziele schließen';

  @override
  String get objectivesEmpty => 'Diese Karte hat keine Ziele.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Kontrolliert von $player\nGehaltene Runden: $turns / $required';
  }

  @override
  String get objectiveControlUnknown =>
      'Keine bekannte kontrollierende Zivilisation';

  @override
  String get objectivesAuthoredRules =>
      'Kontrolliere diese Orte für die erforderliche Anzahl an Runden.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruinen',
      'strategicPass': 'Strategischer Pass',
      'holySite': 'Heilige Stätte',
      'legendaryResource': 'Legendäre Ressource',
      'other': 'Strategisches Ziel',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Partie beendet';

  @override
  String outcomeWinner(String playerId) {
    return 'Sieger: $playerId';
  }

  @override
  String get outcomeNoWinner => 'Kein Sieger';

  @override
  String get outcomeFinalScore => 'Endstand';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId: $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Stadtbilanz',
      'sources': 'Ertragsquellen',
      'gross': 'Vor Anpassungen',
      'net': 'Endgültiger Ertrag',
      'growth': 'Bevölkerungswachstum',
      'storedFood': 'Gespeicherte Nahrung',
      'growthCost': 'Nahrung für Wachstum',
      'populationUpkeep': 'Bevölkerungsunterhalt',
      'netFood': 'Nahrungsüberschuss',
      'foodAfterBuildings': 'Nahrung nach Gebäuden',
      'stabilityFoodBonus': 'Nahrungsbonus durch Stabilität',
      'foodDeposit': 'Gespeicherte Nahrung pro Runde',
      'growthHalted': 'Wachstum angehalten',
      'noGrowthEstimate': 'Kein Wachstum bei aktueller Rate',
      'estimateHint':
          'Die Schätzung setzt eine gleichbleibende Nahrungseinlagerung voraus.',
      'science': 'Wissenschaft pro Runde',
      'base': 'Grundwissenschaft',
      'buildings': 'Gebäude',
      'specialization': 'Spezialisierung',
      'technology': 'Technologie',
      'capAdjustment': 'Korrektur der Wissenschaftsgrenze',
      'artifacts': 'Artefakte',
      'wonders': 'Wunder',
      'project': 'Aktives Projekt',
      'total': 'Gesamt',
      'cohesion': 'Zusammenhalt',
      'coreCity': 'Kernstadt',
      'distance': 'Entfernung zum Kern',
      'connected': 'Mit der Kernstadt verbunden',
      'disconnected': 'Von der Kernstadt getrennt',
      'cohesionCost': 'Zusammenhaltskosten',
      'projectProduction': 'Umgewandelte Produktion',
      'projectOutput': 'Projektertrag',
      'before': 'Basis',
      'adjustment': 'Effekte',
      'after': 'Netto',
      'growthStabilityShort': 'Geringe Stabilität',
      'growthFoodShort': 'Kein Wachstum',
      'growthStabilityHint':
          'Bei geringer Stabilität wird keine Nahrung eingelagert. Erhöhe die Stabilität des Reichs, um wieder Vorräte anzulegen.',
      'growthFoodHint':
          'Es wird keine Nahrung eingelagert. Weise den Einwohnern Felder mit höheren Nahrungserträgen zu.',
      'growthEstimateUnavailable': 'Keine Wachstumsprognose verfügbar',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'Stadtzentrum',
      'population': 'Bevölkerungsarbeit',
      'worker': 'Einheitenarbeit',
      'passiveImprovement': 'Passive Modernisierungen',
      'artifact': 'Artefakte',
      'buildings': 'Gebäude',
      'wonders': 'Wunder',
      'technology': 'Technologie',
      'specialization': 'Spezialisierung',
      'technologyGoldBonus': 'Goldbonus durch Technologie',
      'wonderGoldBonus': 'Goldbonus durch Wunder',
      'stability': 'Stabilitätsanpassung',
      'wonderProductionBonus': 'Produktionsbonus durch Wunder',
      'populationUpkeep': 'Bevölkerungsunterhalt',
      'wealthProject': 'Wohlstandsprojekt',
      'roadConnection': 'Straßenverbindung',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Wachstum in $turns Runden bei dieser Rate',
      one: 'Wachstum in 1 Runde bei dieser Rate',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Stadt',
      'foundingTitle': 'Stadt gründen',
      'loading': 'Stadtdetails werden geladen',
      'owner': 'Besitzer',
      'unknownOwner': 'Unbekannter Besitzer',
      'completedStructures': 'Gebäude und Wunder',
      'noCompletedStructures': 'Keine fertiggestellten Gebäude oder Wunder.',
      'health': 'Gesundheit',
      'population': 'Bevölkerung',
      'territory': 'Gebiet',
      'foundingSelection': 'Anfangsgebiet',
      'foundingConfirm': 'Stadt gründen',
      'foundingCancel': 'Abbrechen',
      'foundingLocked': 'Du kannst jetzt keine Befehle erteilen.',
      'foundingIncomplete': 'Wähle zuerst gültige Stadtfelder.',
      'executing': 'Stadtaktion wird angewendet',
      'cityYield': 'Ertrag',
      'food': 'Nahrung',
      'production': 'Produktion',
      'gold': 'Gold',
      'defense': 'Verteidigung',
      'workedHexes': 'Bewirtschaftete Hexfelder',
      'workedHexSelect': 'Bewirtschaftete Hexfelder verwalten',
      'workedHexHint':
          'Wähle ein hervorgehobenes, kontrolliertes Hexfeld auf der Karte.',
      'expansion': 'Bevorzugte Erweiterung',
      'expansionSelect': 'Erweiterung wählen',
      'expansionHint':
          'Wähle ein hervorgehobenes Erweiterungsfeld auf der Karte.',
      'managementCancel': 'Kartenauswahl beenden',
      'pinned': 'Fixiert',
      'automatic': 'Automatisch',
      'pinTiles':
          'Wähle ein Feld zum Fixieren. Wähle es erneut, um es zu lösen.',
      'pinLimit': 'Löse zuerst ein Feld, um ein anderes zu fixieren.',
      'noTiles': 'Noch keine Felder verfügbar.',
      'finish': 'Fertig',
      'perTurn': 'Pro Runde',
      'tilePinned': 'Feld angeheftet',
      'tileUnpinned': 'Feld gelöst',
      'outputUnchanged': 'Stadterträge unverändert',
      'currentTileOutput':
          'Die Zahlen auf den Feldern zeigen ihren aktuellen Beitrag zum Stadtertrag.',
      'other': 'Stadt',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Die Stadtanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible':
          'Die Stadtantwort ist mit diesem Client nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Der Spielzustand hat sich geändert. Prüfe die Stadt und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'cityFounderNotFound': 'Die Gründungseinheit ist nicht mehr verfügbar.',
      'cityFounderNotControlled':
          'Dieser Spieler kontrolliert die Gründungseinheit nicht.',
      'cityFounderBusy': 'Die Gründungseinheit ist beschäftigt.',
      'cityFounderInvalid': 'Diese Einheit kann keine Stadt gründen.',
      'cityFounderNoSettlers': 'Die Gründungseinheit hat keine Siedler.',
      'citySiteInvalid':
          'An diesem Standort kann keine Stadt gegründet werden.',
      'cityCenterOccupied': 'Das Stadtzentrum ist besetzt.',
      'cityCenterClaimed': 'Das Stadtzentrum ist bereits beansprucht.',
      'cityCenterTooClose':
          'Das Stadtzentrum liegt zu nahe an einer anderen Stadt.',
      'cityControlledHexesInvalid':
          'Das ausgewählte Anfangsgebiet ist ungültig.',
      'cityNotFound': 'Diese Stadt ist nicht mehr verfügbar.',
      'cityNotControlled': 'Dieser Spieler kontrolliert diese Stadt nicht.',
      'workedHexUnavailable':
          'Dieses bewirtschaftete Hexfeld ist nicht verfügbar.',
      'workedHexLimitReached':
          'Die Stadt hat ihre Grenze für bewirtschaftete Hexfelder erreicht.',
      'cityExpansionHexUnavailable':
          'Dieses Erweiterungsfeld ist nicht verfügbar.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Stadtanfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Arbeiter',
      'loading': 'Arbeiteroptionen werden geladen',
      'empty': 'Derzeit ist keine Arbeiteraktion verfügbar.',
      'executing': 'Arbeiteraktion wird angewendet',
      'buildCharges': 'Bauaktionen',
      'progress': 'Fortschritt',
      'assigned': 'Zugewiesenes Hexfeld',
      'openActions': 'Hexfeld verbessern',
      'closeActions': 'Auswahl abbrechen',
      'selectImprovement': 'Auswählen',
      'confirmImprovement': 'Verbesserung bestätigen',
      'cancelJob': 'Bau abbrechen',
      'assign': 'Hexfeld zuweisen',
      'cancelAssignment': 'Zuweisung aufheben',
      'buildRoad': 'Straße bauen',
      'automate': 'Automatisieren',
      'plannedWork': 'Geplante Arbeit',
      'recommended': 'Empfohlen',
      'selected': 'Ausgewählt',
      'blocked': 'Nicht verfügbar',
      'noChange': 'Keine Ertragsänderung',
      'other': 'Arbeiter',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'Hier nicht verfügbar',
      'notControlled': 'Außerhalb des Stadtgebiets',
      'cityCenter': 'Stadtzentrum',
      'alreadyImproved': 'Bereits ausgebaut',
      'requiresResearch': 'Forschung erforderlich',
      'requiresTerrain': 'Ungeeignetes Gelände',
      'requiresRiver': 'Fluss erforderlich',
      'requiresResource': 'Benötigter Rohstoff fehlt',
      'other': 'Hier nicht verfügbar',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Mögliche Verluste nach dem Abzug';

  @override
  String get roadRepairImpact => 'Durch die Reparatur wiederhergestellt';

  @override
  String get roadImpactCities => 'Städte mit Verbindungsbonus';

  @override
  String get roadImpactUnits => 'Versorgte Einheiten';

  @override
  String get roadImpactEstimate =>
      'Die Schätzung berücksichtigt nur sichtbare Straßen und feindliche Truppen. Es kann weitere Routen geben.';

  @override
  String get roadImpactUnknown =>
      'Anhand der sichtbaren Straßen lassen sich keine Verluste bestätigen.';

  @override
  String roadDamageCount(int count) {
    return 'Beschädigte Straßen · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Schaden auf Feld $col, $row anzeigen';
  }

  @override
  String get roadDamageHint =>
      'Eine orangefarbene Lücke markiert eine beschädigte Straße. Schicke einen Arbeiter zur Reparatur dorthin.';

  @override
  String get roadRepairFind => 'Reparaturen planen';

  @override
  String get roadRepairPriorityArmy => 'Militär';

  @override
  String get repairPriorityShortage => 'Engpässe';

  @override
  String get repairRelievesShortage => 'Hilft bei einem Engpass';

  @override
  String get roadRepairPriorityEconomy => 'Wirtschaft';

  @override
  String get roadRepairUnavailable =>
      'Kein sicherer Weg zur Schadstelle. Prüfe die Sicht und die Gegner in der Nähe.';

  @override
  String get roadRepairActive => 'Laufende Reparaturen';

  @override
  String get roadRepairStopped => 'Reparatur unterbrochen';

  @override
  String get roadRepairConfirm => 'Arbeiter schicken';

  @override
  String get roadRepairSafety =>
      'Der Arbeiter zieht ein Feld pro Runde und führt die Reparatur in der Runde nach seiner Ankunft aus. Bei Gefahr bricht er den Auftrag ab.';

  @override
  String get roadRepairCities => 'Wiederhergestellte Stadtboni';

  @override
  String get roadRepairNow => 'Diese Runde';

  @override
  String get roadRepairAllAssigned =>
      'Jeder Schadstelle ist bereits ein Arbeiter zugewiesen.';

  @override
  String get pillageImprovement => 'Ausbau plündern';

  @override
  String get repairImprovement => 'Ausbau reparieren';

  @override
  String get pillageImprovementEffect =>
      'Bis zur Reparatur verliert das Feld seinen Bonus. Eine laufende Förderung endet. Der Verlust der Stadt hängt von der Nutzung des Feldes ab.';

  @override
  String get repairImprovementEffect =>
      'Der Feldbonus wird ohne Verbrauch einer Bauladung wiederhergestellt. Der Gewinn der Stadt hängt von der Nutzung des Feldes ab.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource pro Runde';
  }

  @override
  String get improvementDamageStatus => 'Geplündert';

  @override
  String get pillagedImprovement =>
      'Geplündert. Der Feldbonus kehrt zurück, sobald ein Arbeiter den Ausbau repariert.';

  @override
  String improvementDamageCount(int count) {
    return 'Beschädigte Ausbauten · $count';
  }

  @override
  String get improvementDamageHint =>
      'Schicke einen Arbeiter zur Reparatur auf das Feld.';

  @override
  String get pillageRoad => 'Straße plündern';

  @override
  String get repairRoad => 'Straße reparieren';

  @override
  String get pillageRoadEffect =>
      'Bis zur Reparatur entfällt hier der Bewegungsvorteil und der Nachschub fällt aus. Der Gegner kann über andere Routen versorgt bleiben. Feldverbesserungen bleiben erhalten.';

  @override
  String get repairRoadEffect =>
      'Dieser Abschnitt beschleunigt die Bewegung wieder. Bei einer offenen Verbindung zu deiner Stadt kann der Nachschub zurückkehren.';

  @override
  String get workerRoadPlan => 'Straße zur Stadt planen';

  @override
  String get workerRoadChoose => 'Ziel wählen';

  @override
  String get workerRoadConfirm => 'Bau beginnen';

  @override
  String workerRoadSegments(int count) {
    return 'Neue Abschnitte · $count';
  }

  @override
  String get workerRoadSafety =>
      'Bei Gefahr hält der Bautrupp an. Die Versorgung wird vor Anwendung des Kartenlimits angezeigt.';

  @override
  String workerRoadActive(String city) {
    return 'Straße nach $city';
  }

  @override
  String get workerRoadHint =>
      'Beginne in oder neben deiner Stadt oder auf einer angeschlossenen Straße. Erkunde einen sicheren Weg zur nächsten Stadt.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Die Arbeiteranfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible':
          'Die Arbeiterantwort ist mit diesem Client nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Der Spielzustand hat sich geändert. Prüfe den Arbeiter und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'workerNotFound': 'Der Arbeiter ist nicht mehr verfügbar.',
      'workerNotControlled': 'Dieser Spieler kontrolliert den Arbeiter nicht.',
      'workerUnavailable': 'Der Arbeiter ist nicht verfügbar.',
      'workerNoMovementPoints': 'Der Arbeiter hat keine Bewegungspunkte.',
      'workerQueuedPathActive':
          'Der Arbeiter hat einen aktiven Bewegungsbefehl.',
      'workerImprovementNotSelected': 'Wähle zuerst eine Verbesserung.',
      'workerActionNotControlled':
          'Die ausstehende Arbeiteraktion wird nicht von diesem Spieler kontrolliert.',
      'workerImprovementUnavailable': 'Diese Verbesserung ist nicht verfügbar.',
      'workerJobNotActive': 'Der Arbeiter hat keinen laufenden Bauauftrag.',
      'workerAssignmentUnavailable':
          'Der Arbeiter kann hier nicht zugewiesen werden.',
      'workerAssignmentNotActive': 'Der Arbeiter hat keine aktive Zuweisung.',
      'workerRoadUnavailable': 'Hier kann keine Straße gebaut werden.',
      'roadConstructionExistingRoad': 'Hier existiert bereits eine Straße.',
      'roadConstructionCity':
          'Auf einem Stadtzentrum kann keine Straße gebaut werden.',
      'roadConstructionEnemyTerritory':
          'In feindlichem Gebiet kann keine Straße gebaut werden.',
      'roadConstructionImpassableTerrain':
          'Auf diesem Gelände kann keine Straße gebaut werden.',
      'workerAutomationNotActive':
          'Die Arbeiterautomatisierung ist nicht aktiv.',
      'workerAutomationNoTarget':
          'Die Arbeiterautomatisierung hat kein Ziel gefunden.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Arbeiteranfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'Einmalige Kosten';

  @override
  String productionOilUpkeep(int amount) {
    return 'Unterhalt · $amount Öl/Zug';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Produktion und Ressourcen',
      'loading': 'Produktionsoptionen werden geladen',
      'executing': 'Stadtproduktion wird aktualisiert',
      'current': 'Aktuelle Produktion',
      'invested': 'Investiert',
      'overflow': 'Überschuss',
      'resources': 'Strategische Ressourcen',
      'buildings': 'Gebäude',
      'units': 'Einheiten',
      'projects': 'Projekte',
      'wonders': 'Wunder',
      'specializations': 'Spezialisierungen',
      'rush': 'Produktion beschleunigen',
      'cost': 'Kosten',
      'requires': 'benötigt',
      'empty': 'Derzeit ist keine Option verfügbar.',
      'choose': 'Wähle ein Produktionsziel für diese Stadt.',
      'ready': 'Bereit zum Abschluss',
      'spawnBlocked': 'Warten auf ein freies Feld',
      'noEstimate': 'Keine Zeitabschätzung',
      'continuous': 'Dauerprojekt',
      'futureBuildings': 'Künftige Gebäude',
      'futureBuildingsHint': 'Schalte diese Gebäude durch Forschung frei.',
      'completedBuildings': 'Fertiggestellte Gebäude',
      'produce': 'Produzieren',
      'inProgress': 'In Arbeit',
      'details': 'Details',
      'completed': 'In dieser Stadt fertiggestellt',
      'search': 'Produktion suchen',
      'clearSearch': 'Suche löschen',
      'noSearchResults': 'Keine passende Produktion',
      'other': 'Produktion',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed':
          'Die Produktionsanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible': 'Die Produktionsantwort ist nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Die Stadt hat sich geändert. Prüfe die Produktion und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'cityNotFound': 'Die Stadt ist nicht mehr verfügbar.',
      'cityNotControlled': 'Dieser Spieler kontrolliert die Stadt nicht.',
      'buildingNotAvailable': 'Dieses Gebäude ist nicht verfügbar.',
      'unitProductionInvalidResourceOption':
          'Diese Ressourcenoption ist ungültig.',
      'unitProductionNotAvailable': 'Diese Einheit ist nicht verfügbar.',
      'unitProductionRequiresResource': 'Wähle eine Ressourcenoption.',
      'unitProductionMissingStrategicResource':
          'Erforderliche Ressourcen fehlen.',
      'unitProductionRequiresCoast': 'Diese Einheit benötigt eine Küstenstadt.',
      'unitSupplyLimitReached':
          'Die Versorgungsgrenze für Einheiten ist erreicht.',
      'wonderNotAvailable': 'Dieses Wunder ist nicht verfügbar.',
      'citySpecializationLocked': 'Diese Spezialisierung ist gesperrt.',
      'citySpecializationUnchanged': 'Diese Spezialisierung ist bereits aktiv.',
      'citySpecializationMissingBuilding': 'Ein erforderliches Gebäude fehlt.',
      'productionQueueEmpty': 'Die Produktionswarteschlange ist leer.',
      'projectCannotBeRushed':
          'Ein fortlaufendes Projekt kann nicht beschleunigt werden.',
      'rushProductionUnavailable':
          'Die Produktionsbeschleunigung ist nicht verfügbar.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Produktionsanfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Weltartefakte',
      'executing': 'Artefaktaktion wird angewendet',
      'startExcavation': 'Ausgrabung starten',
      'storeInCity': 'In Stadt lagern',
      'targetPlayer': 'Zielspieler',
      'onMap': 'Auf der Karte bei',
      'carried': 'Getragen von',
      'stored': 'Gelagert in',
      'excavation': 'Ausgrabung bei',
      'turnsRemaining': 'Runden verbleibend',
      'excavateStep': 'Ausgraben',
      'carryStep': 'Tragen',
      'storeStep': 'Einlagern',
      'bonus': 'Bonus in der Stadt',
      'distinct': 'Verschiedene Artefakte',
      'unknownUnit': 'Unbekannte Einheit',
      'unknownCity': 'Unbekannte Stadt',
      'trade': 'Artefakt übertragen',
      'offeredGold': 'Gold mitgeben',
      'other': 'Artefakt',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Antike Kaiserkrone',
      'astronomersTablets': 'Tafeln des Astronomen',
      'prophetMask': 'Maske des Propheten',
      'heroSword': 'Schwert des Helden',
      'merchantsSeal': 'Siegel des Händlers',
      'firstPeoplesChronicle': 'Chronik der ersten Völker',
      'templeReliquary': 'Tempelreliquiar',
      'queensMirror': 'Spiegel der Königin',
      'other': 'Weltartefakt',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown':
          'Das Herrschaftszeichen einer vergessenen Dynastie.',
      'astronomersTablets': 'In Stein gemeißelte Sternkarten aus der Antike.',
      'prophetMask': 'Eine Zeremonialmaske der alten Orakel.',
      'heroSword': 'Die Klinge eines legendären Feldherrn.',
      'merchantsSeal': 'Das Zeichen der ersten Handelsgilden.',
      'firstPeoplesChronicle':
          'Eine Chronik der ältesten Siedlungen und Grenzen.',
      'templeReliquary': 'Ein heiliges Gefäß aus einem verschollenen Tempel.',
      'queensMirror': 'Ein am Königshof über Generationen vererbter Schatz.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 Verteidigung',
      'astronomersTablets': '+1 Wissenschaft',
      'prophetMask': '+1 Gold',
      'heroSword': '+2 EP für hier ausgebildete Einheiten',
      'merchantsSeal': '+2 Gold',
      'firstPeoplesChronicle': '+1 Nahrung',
      'templeReliquary': '+1 Nahrung und +1 Verteidigung',
      'queensMirror': '+1 Gold',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' und $gold Gold',
      zero: '',
    );
    return '$recipient erhält sofort „$artifact“$_temp0.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Getragen von $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Gelagert in $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Die Artefaktanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible': 'Die Artefaktantwort ist nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Der Spielzustand hat sich geändert. Prüfe das Artefakt und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'unitNotFound': 'Die Einheit ist nicht mehr verfügbar.',
      'unitNotControlled': 'Dieser Spieler kontrolliert die Einheit nicht.',
      'unitUnavailable': 'Die Einheit ist nicht verfügbar.',
      'unitAlreadyCarryingArtifact': 'Die Einheit trägt bereits ein Artefakt.',
      'artifactNotFound': 'Das Artefakt ist nicht mehr verfügbar.',
      'unitNotCarryingArtifact': 'Die Einheit trägt kein Artefakt.',
      'cityNotFound': 'Die Stadt ist nicht mehr verfügbar.',
      'cityNotControlled': 'Dieser Spieler kontrolliert die Stadt nicht.',
      'unitNotInCity': 'Die Einheit befindet sich nicht in dieser Stadt.',
      'cityArtifactSlotFull': 'Der Artefaktplatz der Stadt ist belegt.',
      'artifactTradeActorUnavailable':
          'Dieser Spieler kann keine Artefakte handeln.',
      'artifactTradeTargetInvalid': 'Der Zielspieler ist ungültig.',
      'artifactTradeGoldInvalid': 'Das Goldangebot ist ungültig.',
      'artifactTradeBlockedByWar': 'Krieg verhindert den Artefakthandel.',
      'artifactTradeGoldUnavailable':
          'Das angebotene Gold ist nicht verfügbar.',
      'offeredArtifactUnavailable':
          'Das angebotene Artefakt ist nicht verfügbar.',
      'targetArtifactSlotUnavailable':
          'Der Empfänger hat keinen freien Artefaktplatz.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Artefaktanfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Aktive Forschung anzeigen';

  @override
  String get researchLocateSelection => 'Ausgewählte Technologie anzeigen';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Empfehlungen',
      'title': 'Forschung',
      'open': 'Forschung öffnen',
      'close': 'Forschung schließen',
      'loading': 'Forschungsoptionen werden geladen',
      'retry': 'Erneut versuchen',
      'selecting': 'Technologie wird ausgewählt',
      'selectionRequired': 'Wähle eine Technologie, um fortzufahren',
      'sciencePerTurn': 'Wissenschaft pro Runde',
      'overflow': 'Gespeicherte Wissenschaft',
      'active': 'Aktive Technologie',
      'none': 'Keine',
      'cost': 'Kosten',
      'progress': 'Fortschritt',
      'boost': 'Kostenreduktion durch Förderung',
      'prerequisites': 'Voraussetzungen',
      'blockedBy': 'Gesperrt durch',
      'unlocks': 'Schaltet frei',
      'choose': 'Auswählen',
      'tree': 'Technologiebaum',
      'catalog': 'Forschungskatalog',
      'backToTree': 'Zurück zum Baum',
      'treeUnavailable': 'Das Abhängigkeitsdiagramm ist nicht verfügbar.',
      'other': 'Forschung',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Erforscht',
      'active': 'Aktiv',
      'available': 'Verfügbar',
      'lockedByPrerequisites': 'Voraussetzungen erforderlich',
      'lockedByTechnology': 'Durch Technologie gesperrt',
      'other': 'Nicht verfügbar',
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
      'requestFailed':
          'Die Forschungsanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible': 'Die Forschungsantwort ist nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Die Forschung hat sich geändert. Prüfe die Optionen und versuche es erneut.',
      'technologyPlayerNotControlled':
          'Dieser Spieler kann keine Forschung auswählen.',
      'technologyNotAvailable': 'Diese Technologie ist nicht verfügbar.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Forschungsanfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatie',
      'open': 'Diplomatie öffnen',
      'close': 'Diplomatie schließen',
      'noContacts': 'Keine Kontakte',
      'compose': 'Neue Aktion',
      'target': 'Gegenüber',
      'action': 'Aktion',
      'send': 'Senden',
      'invalid': 'Prüfe die Bedingungen im Formular.',
      'pending': 'Diplomatische Aktion wird gesendet',
      'relations': 'Beziehungen',
      'proposals': 'Vorschläge',
      'messages': 'Private Nachrichten',
      'agreements': 'Ressourcenabkommen',
      'accept': 'Annehmen',
      'reject': 'Ablehnen',
      'amount': 'Menge',
      'goldPerTurn': 'Gold pro Runde',
      'duration': 'Runden',
      'resource': 'Ressource',
      'offered': 'Angebotene Ressource',
      'requested': 'Gewünschte Ressource',
      'topic': 'Thema',
      'other': 'Diplomatie',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed':
          'Die Diplomatieanfrage konnte nicht abgeschlossen werden.',
      'responseIncompatible': 'Die Diplomatieantwort ist nicht kompatibel.',
      'sessionUnavailable': 'Die lokale Spielsitzung ist nicht verfügbar.',
      'staleRevision':
          'Die diplomatische Lage hat sich geändert. Prüfe den aktuellen Stand und versuche es erneut.',
      'matchFinished': 'Die Partie ist bereits beendet.',
      'diplomacyPlayerNotControlled':
          'Dieser Spieler kann keine diplomatischen Aktionen ausführen.',
      'diplomacyTargetNotDiscovered': 'Dieses Gegenüber ist nicht verfügbar.',
      'diplomacyProposalNotAllowed': 'Dieser Vorschlag ist nicht erlaubt.',
      'diplomacyDuplicateProposal': 'Dieser Vorschlag existiert bereits.',
      'diplomacyProposalNotFound': 'Dieser Vorschlag existiert nicht mehr.',
      'diplomacyProposalPaymentUnavailable':
          'Die Zahlung für den Vorschlag ist nicht verfügbar.',
      'diplomacyMessageCooldown':
          'Eine ähnliche Nachricht wurde erst vor Kurzem gesendet.',
      'diplomacyDuplicateMessage': 'Diese Nachricht existiert bereits.',
      'diplomacyMessageNotFound': 'Diese Nachricht existiert nicht mehr.',
      'diplomacyMessageUnavailable':
          'Diese Nachricht kann derzeit nicht verwendet werden.',
      'diplomacyTruceActive': 'Ein Waffenstillstand ist aktiv.',
      'diplomacyWarAlreadyActive': 'Es herrscht bereits Krieg.',
      'diplomacyInvalidGoldAmount': 'Die Goldmenge ist ungültig.',
      'diplomacyGoldGiftBlockedByRelation':
          'Diese Beziehung verhindert Goldgeschenke.',
      'diplomacyGoldUnavailable': 'Das benötigte Gold ist nicht verfügbar.',
      'diplomacyGoldGiftUnavailable':
          'Dieses Goldgeschenk ist nicht verfügbar.',
      'invalidResourceTradeTarget':
          'Der Handelspartner für den Ressourcenhandel ist ungültig.',
      'invalidResourceTradeResource': 'Die gewählte Ressource ist ungültig.',
      'invalidResourceTradeTerms':
          'Die Bedingungen des Ressourcenhandels sind ungültig.',
      'resourceTradeBlockedByWar': 'Krieg verhindert diesen Ressourcenhandel.',
      'resourceTradeGoldUnavailable':
          'Das Gold für den Handel ist nicht verfügbar.',
      'resourceTradeAlreadyActive':
          'Dieser Ressourcenhandel ist bereits aktiv.',
      'invalidResourceTradeAgreementId':
          'Die Kennung des Abkommens ist ungültig.',
      'resourceTradeAgreementIdConflict':
          'Die Kennung des Abkommens steht im Konflikt.',
      'resourceTradeExportUnavailable':
          'Der Ressourcenexport ist nicht verfügbar.',
      'resourceTradeOfferUnavailable':
          'Die angebotene Ressource ist nicht verfügbar.',
      'resourceTradeRequestUnavailable':
          'Die gewünschte Ressource ist nicht verfügbar.',
      'stateRevisionOverflow':
          'Der Spielzustand kann nicht weiter fortgeschrieben werden.',
      'other': 'Die Diplomatieanfrage konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Bauernhof',
      'riverFarm': 'Flussbauernhof',
      'mine': 'Mine',
      'lumberMill': 'Sägewerk',
      'pasture': 'Weide',
      'camp': 'Lager',
      'quarry': 'Steinbruch',
      'fishingBoats': 'Fischerboote',
      'orchard': 'Obstgarten',
      'plantation': 'Plantage',
      'vineyard': 'Weinberg',
      'tradingPost': 'Handelsposten',
      'prospectorCamp': 'Prospektorenlager',
      'horseRanch': 'Pferdezucht',
      'pearlDivers': 'Perlentaucher',
      'coalShaft': 'Kohleschacht',
      'oilWell': 'Ölquelle',
      'bauxiteMine': 'Bauxitmine',
      'uraniumMine': 'Uranmine',
      'wheat': 'Weizen',
      'fish': 'Fisch',
      'deer': 'Hirsch',
      'sheep': 'Schaf',
      'rice': 'Reis',
      'cow': 'Kuh',
      'apple': 'Apfel',
      'banana': 'Banane',
      'citrus': 'Zitrusfrüchte',
      'gold': 'Gold',
      'silver': 'Silber',
      'gems': 'Edelsteine',
      'silk': 'Seide',
      'spices': 'Gewürze',
      'cotton': 'Baumwolle',
      'grapes': 'Trauben',
      'ivory': 'Elfenbein',
      'pearls': 'Perlen',
      'coffee': 'Kaffee',
      'cocoa': 'Kakao',
      'tobacco': 'Tabak',
      'sugar': 'Zucker',
      'iron': 'Eisen',
      'coal': 'Kohle',
      'oil': 'Öl',
      'aluminium': 'Aluminium',
      'uranium': 'Uran',
      'horses': 'Pferde',
      'marble': 'Marmor',
      'commander': 'Kommandant',
      'warrior': 'Krieger',
      'archer': 'Bogenschütze',
      'settler': 'Siedler',
      'worker': 'Arbeiter',
      'merchant': 'Händler',
      'scout': 'Späher',
      'spearman': 'Speerträger',
      'cavalry': 'Kavallerie',
      'catapult': 'Katapult',
      'heavyInfantry': 'Schwere Infanterie',
      'fieldCannon': 'Feldkanone',
      'rifleman': 'Schütze',
      'tank': 'Panzer',
      'scoutShip': 'Erkundungsschiff',
      'warship': 'Kriegsschiff',
      'reconPlane': 'Aufklärungsflugzeug',
      'building': 'Gebäude',
      'improvement': 'Verbesserung',
      'resourceVisibility': 'Ressourcensichtbarkeit',
      'unit': 'Einheit',
      'wonder': 'Wunder',
      'friendly': 'Freundlich',
      'neutral': 'Neutral',
      'hostile': 'Feindselig',
      'truce': 'Waffenstillstand',
      'war': 'Krieg',
      'warning': 'Warnung',
      'complaint': 'Beschwerde',
      'request': 'Bitte',
      'praise': 'Lob',
      'threat': 'Drohung',
      'cooperation': 'Zusammenarbeit',
      'troopsNearCities': 'Truppen nahe Städten',
      'citiesTooClose': 'Städte zu nahe',
      'blockedRoutes': 'Blockierte Routen',
      'withdrawScouts': 'Späher zurückziehen',
      'avoidEscalation': 'Eskalation vermeiden',
      'commonEnemy': 'Gemeinsamer Feind',
      'expansionProvocation': 'Provokation durch Expansion',
      'peacefulPraise': 'Lob für friedliches Verhalten',
      'conciliatory': 'Versöhnlich',
      'evasive': 'Ausweichend',
      'aggressive': 'Aggressiv',
      'declareWar': 'Krieg erklären',
      'goldGift': 'Goldgeschenk',
      'friendshipProposal': 'Freundschaftsvorschlag',
      'truceProposal': 'Waffenstillstandsvorschlag',
      'message': 'Nachricht',
      'resourceTrade': 'Ressourcenhandel',
      'resourceExchange': 'Ressourcentausch',
      'granary': 'Kornspeicher',
      'workshop': 'Werkstatt',
      'industry': 'Industrie',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Landwirtschaft',
      'woodworking': 'Holzverarbeitung',
      'mining': 'Bergbau',
      'animalHusbandry': 'Viehzucht',
      'hunting': 'Jagd',
      'fishing': 'Fischerei',
      'craftsmanship': 'Handwerk',
      'trade': 'Handel',
      'storage': 'Lagerhaltung',
      'waterEngineering': 'Wasserbau',
      'stoneworking': 'Steinbearbeitung',
      'militaryOrganization': 'Militärorganisation',
      'advancedTrade': 'Fortgeschrittener Handel',
      'construction': 'Bauwesen',
      'navigation': 'Navigation',
      'irrigation': 'Bewässerung',
      'banking': 'Bankwesen',
      'engineering': 'Ingenieurwesen',
      'metallurgy': 'Metallurgie',
      'horsebackRiding': 'Reitkunst',
      'ironWorking': 'Eisenverarbeitung',
      'coalMining': 'Kohlebergbau',
      'machinery': 'Maschinenbau',
      'administration': 'Verwaltung',
      'logistics': 'Logistik',
      'shipbuilding': 'Schiffbau',
      'tactics': 'Taktik',
      'economy': 'Wirtschaft',
      'urbanization': 'Urbanisierung',
      'fortifications': 'Befestigungen',
      'strategy': 'Strategie',
      'specialization': 'Spezialisierung',
      'writing': 'Schrift',
      'mathematics': 'Mathematik',
      'medicine': 'Medizin',
      'civilService': 'Öffentlicher Dienst',
      'siegecraft': 'Belagerungstechnik',
      'cartography': 'Kartografie',
      'guilds': 'Zünfte',
      'law': 'Recht',
      'education': 'Bildung',
      'urbanPlanning': 'Stadtplanung',
      'navalDoctrine': 'Marinedoktrin',
      'steel': 'Stahl',
      'bureaucracy': 'Bürokratie',
      'nationalism': 'Nationalismus',
      'scientificMethod': 'Wissenschaftliche Methode',
      'steamPower': 'Dampfkraft',
      'electricity': 'Elektrizität',
      'combustion': 'Verbrennung',
      'flight': 'Luftfahrt',
      'massProduction': 'Massenproduktion',
      'radio': 'Funk',
      'nuclearPhysics': 'Kernphysik',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Wachstum',
      'industry': 'Industrie',
      'commerce': 'Handel',
      'science': 'Wissenschaft',
      'military': 'Militär',
      'wealth': 'Wohlstand',
      'research': 'Forschung',
      'granary': 'Kornspeicher',
      'waterMill': 'Wassermühle',
      'workshop': 'Werkstatt',
      'storehouse': 'Lagerhaus',
      'housing': 'Wohnhäuser',
      'merchantHall': 'Handelshalle',
      'stonemason': 'Steinmetz',
      'barracks': 'Kaserne',
      'marketplace': 'Marktplatz',
      'port': 'Hafen',
      'aqueduct': 'Aquädukt',
      'forge': 'Schmiede',
      'stable': 'Stall',
      'bank': 'Bank',
      'buildersGuild': 'Bauzunft',
      'factory': 'Fabrik',
      'lighthouse': 'Leuchtturm',
      'trainingGrounds': 'Übungsplatz',
      'townHall': 'Rathaus',
      'monument': 'Monument',
      'archive': 'Archiv',
      'academy': 'Akademie',
      'university': 'Universität',
      'observatory': 'Observatorium',
      'laboratory': 'Labor',
      'reactor': 'Reaktor',
      'courthouse': 'Gerichtsgebäude',
      'court': 'Hof',
      'governorsOffice': 'Statthalteramt',
      'surveyorsOffice': 'Vermessungsamt',
      'planningOffice': 'Planungsamt',
      'apothecary': 'Apotheke',
      'publicBaths': 'Öffentliche Bäder',
      'hospital': 'Krankenhaus',
      'ministries': 'Ministerien',
      'walls': 'Stadtmauern',
      'armory': 'Waffenkammer',
      'siegeWorkshop': 'Belagerungswerkstatt',
      'citadel': 'Zitadelle',
      'warCollege': 'Kriegsakademie',
      'conscriptionOffice': 'Wehramt',
      'borderFort': 'Grenzfort',
      'airfield': 'Flugplatz',
      'artisansGuild': 'Handwerkszunft',
      'masterWorkshop': 'Meisterwerkstatt',
      'steelworks': 'Stahlwerk',
      'railDepot': 'Bahndepot',
      'powerPlant': 'Kraftwerk',
      'assemblyPlant': 'Montagewerk',
      'refinery': 'Raffinerie',
      'mapRoom': 'Kartensaal',
      'shipyard': 'Werft',
      'dryDock': 'Trockendock',
      'navalAcademy': 'Marineakademie',
      'harborCustoms': 'Hafenzollamt',
      'museum': 'Museum',
      'parliament': 'Parlament',
      'broadcastTower': 'Sendeturm',
      'worldFairGrounds': 'Weltausstellungsgelände',
      'greatLibrary': 'Große Bibliothek',
      'hangingGardens': 'Hängende Gärten',
      'greatWall': 'Große Mauer',
      'petra': 'Petra',
      'centralBank': 'Zentralbank',
      'imperialUniversity': 'Kaiserliche Universität',
      'grandCathedral': 'Große Kathedrale',
      'motherFactory': 'Stammfabrik',
      'nationalObservatory': 'Nationales Observatorium',
      'svalbardSeedVault': 'Saatguttresor auf Spitzbergen',
      'grandExposition': 'Große Ausstellung',
      'other': 'Unbekannter Stadtinhalt',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Freundschaft',
      'truce': 'Waffenstillstand',
      'other': 'Unbekannter Vorschlag',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Straße',
      'unitKilled': 'KO',
      'unitRetreated': 'Rückzug',
      'artifactExcavationStarted': 'Ausgrabung',
      'artifactCarried': 'Artefakt aufgenommen',
      'artifactStored': 'Artefakt eingelagert',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'NAHR',
      'production': 'PROD',
      'gold': 'GOLD',
      'defense': 'VERT',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement =>
      'Kamera auf Bewegungen meiner Einheiten richten';

  @override
  String get followOwnUnitMovement =>
      'Bewegungen meiner Einheiten mit der Kamera verfolgen';

  @override
  String get focusForeignUnitMovement =>
      'Kamera auf Bewegungen feindlicher Einheiten richten';

  @override
  String get followForeignUnitMovement =>
      'Bewegungen feindlicher Einheiten mit der Kamera verfolgen';

  @override
  String get gameSoundsLabel => 'Spielgeräusche';

  @override
  String get soundVolumeLabel => 'Geräuschlautstärke';

  @override
  String get gameMusicLabel => 'Spielmusik';

  @override
  String get musicVolumeLabel => 'Musiklautstärke';

  @override
  String get natureSoundsLabel => 'Naturgeräusche';

  @override
  String get natureVolumeLabel => 'Lautstärke der Naturgeräusche';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Idealer Stadtstandort',
      'goodCitySite': 'Guter Stadtstandort',
      'fertileField': 'Fruchtbares Feld',
      'fertilePlains': 'Fruchtbare Ebenen',
      'richPlain': 'Ertragreiche Ebene',
      'strategicBorderland': 'Strategisches Grenzland',
      'strategicField': 'Strategisches Feld',
      'defensivePosition': 'Verteidigungsstellung',
      'fertileForest': 'Fruchtbarer Wald',
      'forestBackline': 'Bewaldetes Hinterland',
      'forestForge': 'Industriewald',
      'wildLand': 'Wildnis',
      'richWilds': 'Ertragreiche Wildnis',
      'exoticBackline': 'Exotisches Hinterland',
      'difficultStrategicTerrain': 'Schwieriges strategisches Gelände',
      'highGround': 'Anhöhe',
      'riverHills': 'Flusshügel',
      'industrialStronghold': 'Industriestützpunkt',
      'richHills': 'Ertragreiche Hügel',
      'barrenLand': 'Ödland',
      'oasis': 'Oase',
      'tradeOasis': 'Handelsoase',
      'desertDeposits': 'Wüstenvorkommen',
      'harshLand': 'Raues Land',
      'coldPastures': 'Kalte Weiden',
      'resourceOutpost': 'Ressourcenaußenposten',
      'hostileLand': 'Unwirtliches Land',
      'arcticDeposits': 'Arktische Vorkommen',
      'coast': 'Küste',
      'fishingCoast': 'Fischreiche Küste',
      'richCoast': 'Ertragreiche Küste',
      'riverPort': 'Flusshafen',
      'regionalPortHeart': 'Regionales Hafenzentrum',
      'openSea': 'Offenes Meer',
      'naturalBarrier': 'Natürliche Barriere',
      'promisingLand': 'Vielversprechendes Land',
      'weakLand': 'Ertragsarmes Land',
      'ordinaryLand': 'Gewöhnliches Land',
      'mapTile': 'Kartenfeld',
      'other': 'Kartenfeld',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'Ein wertvoller Siedlungsstandort, der Nahrung, Wachstum und Expansionspotenzial vereint.',
      'goodCitySite':
          'Solides Gelände für ein Stadtzentrum mit genügend Grundwert für frühes Wachstum.',
      'fertileField':
          'Flussversorgtes Grasland, das Nahrung, Bevölkerungswachstum und Arbeiterverbesserungen begünstigt.',
      'fertilePlains':
          'Offene Ebenen an einem Fluss, geeignet für ein Gleichgewicht aus Nahrung und Produktion.',
      'richPlain':
          'Ein wertvolles offenes Feld mit Luxusressourcen oder Handelswert, das sich innerhalb der Grenzen lohnt.',
      'strategicBorderland':
          'Gutes Land mit strategischem Wert, das du vor deinen Rivalen beanspruchen solltest.',
      'strategicField':
          'Ein Ebenenfeld mit strategischen Ressourcen oder Einfluss auf die Grenzlage.',
      'defensivePosition':
          'Gelände, das die Verteidigung stärkt und hilft, benachbarte Zugänge zu halten.',
      'fertileForest':
          'Ein Wald an einem Fluss, der Wachstumspotenzial mit natürlicher Deckung verbindet.',
      'forestBackline':
          'Ein sichereres Waldfeld, das Wachstum oder jagdbezogene Verbesserungen unterstützen kann.',
      'forestForge':
          'Ein Wald mit industriellen Ressourcen, der nach der Verbesserung gute Produktion verspricht.',
      'wildLand':
          'Dichtes, schwieriges Gelände, das nur mit einem klaren Arbeiter- oder Expansionsplan sinnvoll ist.',
      'richWilds':
          'Wildes Gelände mit genügend Fruchtbarkeit oder Ressourcen für eine überlegte Erschließung.',
      'exoticBackline':
          'Ein Dschungel- oder Feuchtgebietsfeld mit Luxusressourcen für spätere Expansion und Handel.',
      'difficultStrategicTerrain':
          'Schwieriges Gelände mit strategischen Ressourcen, später mächtig, anfangs umständlich.',
      'highGround':
          'Hügel, die Verteidigung und Kartenkontrolle stärker begünstigen als schnelles Wachstum.',
      'riverHills':
          'Hügel neben einem Fluss, die Verteidigung mit besserem wirtschaftlichem Potenzial verbinden.',
      'industrialStronghold':
          'Hügel mit industriellen Ressourcen, ein starkes Produktionsziel für eine Stadt.',
      'richHills':
          'Hügel mit wertvollen Ressourcen, geeignet für eine auf Gold oder Produktion ausgerichtete Expansion.',
      'barrenLand':
          'Trockenes Land mit geringem unmittelbarem Nutzen, sofern spätere Technologien oder Grenzen den Plan nicht ändern.',
      'oasis':
          'Wüste mit Flusszugang, der schwaches Land zu einem nutzbaren Wachstumsfeld macht.',
      'tradeOasis':
          'Ein Handelsstandort in der Wüste, der mit der richtigen Verbesserung wertvoll werden kann.',
      'desertDeposits':
          'Schlechter Siedlungsboden mit einem strategischen Vorkommen, das in späteren Epochen wichtiger wird.',
      'harshLand':
          'Kaltes oder raues Land mit begrenzter früher Wirtschaft und langsamer Entwicklung.',
      'coldPastures':
          'Kaltes Gelände mit genügend Weidewert, um eine Grenzstadt zu unterstützen.',
      'resourceOutpost':
          'Entlegenes kaltes Land, das sich vor allem wegen seiner geschützten Ressource lohnt.',
      'hostileLand':
          'Unwirtlicher Boden mit geringem Siedlungswert und wenigen unmittelbaren Erträgen.',
      'arcticDeposits':
          'Schneebedecktes Ressourcenland, das schwer nutzbar ist, aber strategisch wichtig werden kann.',
      'coast':
          'Küstenland, das Zugang zur See und vielseitiges Stadtwachstum ermöglicht.',
      'fishingCoast':
          'Eine nahrungsreiche Küste, ein guter Grund, am Wasser zu wirtschaften oder zu siedeln.',
      'richCoast':
          'Luxusressourcen oder Handelswert an der Küste, die sich innerhalb der Stadtgrenzen lohnen.',
      'riverPort':
          'Eine Flussmündung mit Handels- und Bewegungsvorteilen für eine Küstenstadt.',
      'regionalPortHeart':
          'Ein starkes Küstenzentrum, in dem Fluss- und Ressourcenwert zusammenkommen.',
      'openSea':
          'Wasser, das für Schiffe und Erkundung nützlich ist, aber nicht für Landsiedlungen.',
      'naturalBarrier':
          'Unpassierbares Gelände, das Bewegung und Verteidigung statt Wirtschaft prägt.',
      'promisingLand':
          'Ein allgemein nützliches Feld, das eine Untersuchung vor dem Weiterziehen verdient.',
      'weakLand':
          'Ertragsarmes Gelände, das frühe Arbeiterzeit selten rechtfertigt.',
      'ordinaryLand':
          'Ein gewöhnliches Feld ohne besondere Stärke, das nützlich ist, wenn es zum Stadtplan passt.',
      'mapTile':
          'Ein einfaches Kartenfeld, zu dem nicht genügend Informationen für eine klare Einschätzung vorliegen.',
      'other':
          'Ein einfaches Kartenfeld, zu dem nicht genügend Informationen für eine klare Einschätzung vorliegen.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Guter Entwicklungsstandort',
      'defendHere': 'Gute Verteidigungsstellung',
      'exploitEconomy': 'Erschließung lohnt sich',
      'avoid': 'Ohne Plan meiden',
      'neutral': 'Vor der Bewegung untersuchen',
      'other': 'Vor der Bewegung untersuchen',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'Wenn die Grenzen frei sind, erwäge hier eine Stadt zu gründen oder einen Siedler hierher zu schicken.',
      'defendHere':
          'Nutze die Stellung für Einheiten, zum Grenzschutz oder zur Deckung benachbarter Städte.',
      'exploitEconomy':
          'Nimm das Feld in deine Grenzen auf und weise einen Arbeiter zu, sobald die Stadt davon profitieren kann.',
      'avoid':
          'Meide es anfangs, sofern nicht eine Ressource, Route oder militärische Notwendigkeit seinen Wert verändert.',
      'neutral':
          'Erkunde benachbarte Felder und vergleiche Ressourcen, bevor du einen Arbeiter oder Siedler einsetzt.',
      'other':
          'Erkunde benachbarte Felder und vergleiche Ressourcen, bevor du einen Arbeiter oder Siedler einsetzt.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Hexfeld untersuchen',
      'close': 'Untersuchung schließen',
      'loading': 'Hexfeld wird untersucht…',
      'requestFailed':
          'Das Hexfeld konnte nicht untersucht werden. Versuche es erneut.',
      'responseIncompatible':
          'Die Antwort auf die Hexfelduntersuchung ist nicht kompatibel.',
      'sessionUnavailable': 'Die Spielsitzung ist nicht verfügbar.',
      'description': 'Beschreibung',
      'terrain': 'Gelände',
      'resources': 'Ressourcen',
      'none': 'Keine',
      'height': 'Höhe',
      'improvements': 'Mögliche Verbesserungen',
      'noImprovements': 'Keine passenden Verbesserungen.',
      'fromStart': 'Von Anfang an verfügbar',
      'unlocked': 'Technologie freigeschaltet',
      'locked': 'Technologie erforderlich',
      'riverBonus': 'Flussbonus',
      'defenseBonus': 'Verteidigungsgelände',
      'outsideCity': 'Außerhalb kontrollierter Stadtgrenzen',
      'cityCenter': 'Stadtzentrum',
      'alreadyImproved': 'Dieses Hexfeld ist bereits verbessert',
      'objective': 'Kartenziel',
      'other': 'Hexfeld untersuchen',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Wird von $city bewirtschaftet';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns Runden',
      one: '1 Runde',
    );
    return 'Bauzeit: $_temp0';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Ozean',
      'coast': 'Küste',
      'lake': 'See',
      'plains': 'Ebene',
      'grassland': 'Grasland',
      'desert': 'Wüste',
      'tundra': 'Tundra',
      'snow': 'Schnee',
      'mountain': 'Gebirge',
      'hills': 'Hügel',
      'wetlands': 'Feuchtgebiet',
      'jungle': 'Dschungel',
      'forest': 'Wald',
      'river': 'Fluss',
      'other': 'Ebene',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Gamepad';

  @override
  String get gamepadEnabled => 'Gamepad-Eingabe';

  @override
  String get gamepadDeadzone => 'Gamepad-Totzone';

  @override
  String get gamepadCameraSensitivity => 'Kameraempfindlichkeit des Gamepads';

  @override
  String get gamepadInvertCameraY => 'Y-Achse der Gamepad-Kamera umkehren';

  @override
  String get gamepadButtonBindings => 'Tastenbelegung';

  @override
  String get gamepadAxisBindings => 'Achsenbelegung';

  @override
  String get gamepadResetBindings => 'Belegung zurücksetzen';

  @override
  String get gamepadUnassigned => 'Nicht belegt';

  @override
  String gamepadAssignedTo(String action) {
    return 'Belegt mit: $action';
  }

  @override
  String get gamepadActionConfirm => 'Bestätigen';

  @override
  String get gamepadActionCancel => 'Abbrechen';

  @override
  String get gamepadActionMoveMode => 'Bewegungsmodus';

  @override
  String get gamepadActionInspect => 'Hexfeld untersuchen';

  @override
  String get gamepadActionHudPrevious => 'Vorheriger Oberflächenbereich';

  @override
  String get gamepadActionHudNext => 'Nächster Oberflächenbereich';

  @override
  String get gamepadActionPrevious => 'Vorherige offene Aktion';

  @override
  String get gamepadActionNext => 'Nächste offene Aktion';

  @override
  String get gamepadActionPrimary => 'Hauptaktion';

  @override
  String get gamepadActionUp => 'Steuerkreuz oben';

  @override
  String get gamepadActionDown => 'Steuerkreuz unten';

  @override
  String get gamepadActionLeft => 'Steuerkreuz links';

  @override
  String get gamepadActionRight => 'Steuerkreuz rechts';

  @override
  String get gamepadActionZoomIn => 'Vergrößern';

  @override
  String get gamepadActionZoomOut => 'Verkleinern';

  @override
  String get gamepadActionCursorX => 'Cursor X';

  @override
  String get gamepadActionCursorY => 'Cursor Y';

  @override
  String get gamepadActionCameraX => 'Kamera X';

  @override
  String get gamepadActionCameraY => 'Kamera Y';

  @override
  String get gamepadControlHome => 'Home';

  @override
  String get gamepadControlTouchpad => 'Touchpad';

  @override
  String get gamepadControlLeftStickX => 'Linker Stick X';

  @override
  String get gamepadControlLeftStickY => 'Linker Stick Y';

  @override
  String get gamepadControlRightStickX => 'Rechter Stick X';

  @override
  String get gamepadControlRightStickY => 'Rechter Stick Y';

  @override
  String get gamepadControlLeftTrigger => 'Linker Trigger (LT)';

  @override
  String get gamepadControlRightTrigger => 'Rechter Trigger (RT)';

  @override
  String get keyboardSettings => 'Tastatur';

  @override
  String get keyboardScope =>
      'Kartenkürzel funktionieren, wenn die Karte den Tastaturfokus hat. Klicke auf die Karte, um ihr den Fokus zurückzugeben.';

  @override
  String get keyboardPanKeys => 'W / A / S / D oder Pfeiltasten';

  @override
  String get keyboardPan => 'Kamera verschieben';

  @override
  String get keyboardSelect =>
      'Hexfeld unter dem Mauszeiger oder die aktuelle Auswahl auswählen';

  @override
  String get keyboardMove =>
      'Zielauswahl für die Bewegung der ausgewählten Einheit umschalten';

  @override
  String get keyboardInspect =>
      'Hexfeld unter dem Mauszeiger, ausgewähltes Hexfeld oder die Mitte der Ansicht untersuchen';

  @override
  String get keyboardMapMode =>
      'Zwischen grafischer Ansicht und Kachelansicht wechseln';

  @override
  String get keyboardPending => 'Vorherige / nächste offene Rundenaktion';

  @override
  String get keyboardSpace => 'Leertaste';

  @override
  String get keyboardPrimary =>
      'Zur nächsten offenen Aktion wechseln; die Runde beenden, wenn keine mehr offen ist';

  @override
  String get keyboardCancel =>
      'Aktiven Bereich schließen oder die aktuelle Interaktion abbrechen';

  @override
  String get keyboardFocus => 'Nächstes / vorheriges Bedienelement fokussieren';

  @override
  String get textSize => 'Textgröße';

  @override
  String get textSizeDescription =>
      'Wird zusätzlich zur Textgröße des Systems angewendet.';

  @override
  String get textScaleStandard => 'Standard (100%)';

  @override
  String get textScaleLarge => 'Groß (115%)';

  @override
  String get textScaleExtraLarge => 'Sehr groß (130%)';

  @override
  String get languageSettings => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get windowSettingsTitle => 'Fenster';

  @override
  String get windowModeFullscreen => 'Vollbild';

  @override
  String get windowModeWindowed => 'Im Fenster';

  @override
  String get windowSettingsBusy => 'Fenstermodus wird geändert…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load':
          'Die Fenstereinstellungen konnten nicht geladen werden. Der Standardmodus wurde angefordert.',
      'apply':
          'Der Fenstermodus konnte nicht geändert werden. Wähle erneut einen Modus.',
      'save':
          'Die Fenstereinstellung konnte nicht gespeichert werden. Wähle erneut einen Modus.',
      'restore':
          'Der vorherige Fenstermodus konnte nicht wiederhergestellt werden. Wähle erneut einen Modus.',
      'other': 'Der Fenstervorgang konnte nicht abgeschlossen werden.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automatisierung';

  @override
  String get advanceActions => 'Zur nächsten Aktion wechseln';

  @override
  String get advanceActionsDescription =>
      'Nach einer Aktion die nächste Einheit, Stadt oder Forschung auswählen, die deine Aufmerksamkeit benötigt.';

  @override
  String get automaticEndTurn => 'Züge automatisch beenden';

  @override
  String get automaticEndTurnDescription =>
      'Deinen Zug beenden, wenn keine Aktionen mehr ausstehen. Manuelle Entscheidungen und geöffnete Fenster pausieren die Automatisierung.';

  @override
  String get performanceSettings => 'Leistung';

  @override
  String get showFps => 'FPS anzeigen';

  @override
  String get showFpsDescription => 'Die Bildrate in der gesamten App anzeigen.';

  @override
  String get showMapZoom => 'Kartenzoom anzeigen';

  @override
  String get showMapZoomDescription =>
      'Den aktuellen Zoom bei geöffneter Karte anzeigen.';

  @override
  String get aiSettings => 'KI';

  @override
  String get aiBatterySaver => 'KI-Akkusparmodus';

  @override
  String get aiBatterySaverDescription =>
      'Reduziert die taktische Suche während lokaler KI-Züge.';

  @override
  String get mapAppearanceSettings => 'Kartendarstellung';

  @override
  String get mapMarkingsSettings => 'Kartenmarkierungen';

  @override
  String get preferredMapViewMode => 'Standard-Kartenansicht';

  @override
  String get preferredMapViewModeDescription =>
      'Wird beim Öffnen eines Spiels oder einer Wiederholung verwendet.';

  @override
  String get mapCitySites => 'Stadtstandorte';

  @override
  String get mapCitySitesDescription =>
      'Mögliche Stadtstandorte auf erkundetem Gelände anzeigen.';

  @override
  String get mapCityGrowth => 'Stadtwachstum';

  @override
  String get mapCityGrowthDescription =>
      'Erkundete Felder außerhalb bekannter Stadtgebiete anzeigen.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}Z';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Aktiviert',
      'gold': 'Gold',
      'science': 'Wissenschaft',
      'stability': 'Stabilität',
      'resources': 'Ressourcen',
      'victory': 'Sieg',
      'turn': 'Runde',
      'close': 'Details schließen',
      'treasury': 'Staatskasse',
      'income': 'Einkommen',
      'cityIncome': 'Stadteinkommen',
      'projectIncome': 'Projekteinkommen',
      'upkeep': 'Einheitenunterhalt',
      'netPerTurn': 'Pro Runde',
      'freeUnits': 'Kostenlose Einheiten',
      'paidUnits': 'Unterhaltspflichtige Einheiten',
      'nextWorker': 'Unterhalt des nächsten Arbeiters',
      'activeResearch': 'Aktive Forschung',
      'overflow': 'Gespeicherte Wissenschaft',
      'sources': 'Quellen',
      'baseOrder': 'Grundordnung',
      'buildings': 'Gebäude',
      'luxuries': 'Luxusgüter',
      'technologies': 'Technologien',
      'artifacts': 'Artefakte',
      'wonders': 'Wunder',
      'cities': 'Städte',
      'population': 'Bevölkerung',
      'cohesion': 'Zusammenhalt',
      'conqueredCities': 'Eroberte Städte',
      'warWeariness': 'Kriegsmüdigkeit',
      'hegemony': 'Hegemoniesteuer',
      'relativeStanding': 'Relative Stellung',
      'totalSources': 'Quellen gesamt',
      'totalCosts': 'Kosten gesamt',
      'stockpile': 'Vorrat',
      'output': 'Ertrag pro Runde',
      'empty': 'Keine Quellen',
      'score': 'Punktzahl',
      'conquest': 'Eroberung',
      'domination': 'Vorherrschaft',
      'culture': 'Kultur',
      'holdTurns': 'Gehaltene Runden',
      'remainingTurns': 'Verbleibende Runden',
      'turnLimit': 'Rundenlimit',
      'submitted': 'Bestätigt',
      'required': 'Erforderliche Bestätigungen',
      'content': 'Zufrieden',
      'stable': 'Stabil',
      'strained': 'Überlastet',
      'unrest': 'Unruhen',
      'warning': 'Warnung',
      'negativeBalance': 'Die Staatskasse ist im Minus.',
      'deficitWithinThreeTurns':
          'Bei den aktuellen Einnahmen wird die Staatskasse innerhalb von drei Runden negativ.',
      'shortage': 'Nicht genug Ressourcen für freigeschaltete Einheiten',
      'victoryCritical': 'Eine Siegbedingung nähert sich der Erfüllung.',
      'leader': 'Führender',
      'noVictory': 'Keine Siegbedingung',
      'goalCompact': 'Ziel',
      'scoreCapCompact': 'LIMIT',
      'summary': 'Zusammenfassung',
      'projects': 'Projekte',
      'wealth': 'Wohlstand',
      'scienceTitle': 'Wissenschaft und Forschung',
      'scienceRate': 'Wissenschaft / Zug',
      'band': 'Aktueller Zustand',
      'netStability': 'Nettostabilität',
      'costs': 'Kosten',
      'empireSize': 'Reichsgröße',
      'frontier': 'Grenzkohäsion',
      'hegemonyPressure': 'Hegemonialer Druck',
      'other': 'Ressourcen',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Automatischer Spielstand';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Spieler',
      'active': 'Aktiv',
      'finished': 'Zug beendet',
      'submitted': 'Bestätigt',
      'waiting': 'Warten',
      'ended': 'Partie beendet',
      'privateStatus': 'Zugstatus ist privat',
      'noContact': 'Kein diplomatischer Kontakt',
      'other': 'Spieler',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Abgeschlossene Online-Partien',
      'loading': 'Spielverlauf wird geladen',
      'empty': 'Noch keine abgeschlossenen Partien.',
      'failed':
          'Der Spielverlauf konnte nicht geladen werden. Bitte aktualisieren.',
      'refresh': 'Aktualisieren',
      'previous': 'Vorherige Seite',
      'next': 'Nächste Seite',
      'turn': 'Letzte Runde',
      'won': 'Du hast gewonnen',
      'lost': 'Du hast verloren',
      'resigned': 'Du hast aufgegeben',
      'removed': 'Du wurdest aus der Partie entfernt',
      'other': 'Abgeschlossene Online-Partien',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Dein Profil',
      'description':
          'Beim Ändern des Anzeigenamens bleiben dein Konto und deine Mehrspielerpartien erhalten.',
      'save': 'Namen speichern',
      'saved': 'Anzeigename gespeichert.',
      'taken': 'Dieser Anzeigename ist bereits vergeben.',
      'changed': 'Das Konto hat sich geändert. Lade das Profil erneut.',
      'other': 'Dein Profil',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Technologie entdeckt';

  @override
  String get showResearchDiscoveries => 'Technologische Entdeckungen anzeigen';

  @override
  String get researchDiscoverySuppress => 'Nicht erneut anzeigen';

  @override
  String get researchDiscoveryMinimize => 'Minimieren';

  @override
  String get researchDiscoveryRestore => 'Entdeckung wieder anzeigen';

  @override
  String get researchDiscoveryContinue => 'OK';

  @override
  String researchRecommendationRank(int rank) {
    return 'Empfehlung $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Geschätzte Runden: $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Aktiver Boost senkt die Forschungskosten.',
      'workerYields':
          'Neue Feldverbesserungen verwandeln Ressourcen schnell in Ertrag.',
      'unlocks': 'Neue Freischaltungen',
      'effects': 'Ein dauerhafter Bonus gilt für die gesamte Wirtschaft.',
      'nearCompletion': 'Bald abgeschlossen',
      'other': 'Empfehlungen',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Öffnet den grundlegenden Wachstumspfad. Bauernhöfe und Flussbauernhöfe lassen die Bevölkerung schneller wachsen und stabilisieren die erste Stadt.',
      'woodworking':
          'Entwickelt die Produktionsseite des Bergbaus. Sägewerke verwandeln Wälder in Produktion, ohne tief in die Metallurgie einzusteigen.',
      'mining':
          'Öffnet den Pfad von Industrie und Infrastruktur. Minen sind der erste große Sprung in der Stadtproduktion.',
      'animalHusbandry':
          'Stärkt Wachstum durch Tierressourcen. Weiden bauen eine Nahrungswirtschaft auf und bereiten den Weg zur Reitkunst.',
      'hunting':
          'Öffnet den Militär- und Erkundungszweig. Bietet Lager und die erste Fernkampfeinheit für Stadtproduktion.',
      'fishing':
          'Entwickelt Städte am Wasser. Fischerboote helfen Küstenstädten, schneller zu wachsen, und bereiten den Weg zum Hafen.',
      'craftsmanship':
          'Die erste Aufwertung der Stadtproduktion. Die Werkstatt verhindert, dass spätere Gebäude und Einheiten die Warteschlange zu lange blockieren.',
      'trade':
          'Der erste Schritt in der Goldwirtschaft. Die Kaufmannshalle gibt einer Stadt nach der Wahl eines Wachstumspfads einen einfachen finanziellen Nutzen.',
      'storage':
          'Stabilisiert Stadtwachstum. Lagerung hilft, das Nahrungstempo zu halten und das Risiko von Entwicklungsstillständen zu senken.',
      'waterEngineering':
          'Erweitert den wasserbasierten Wachstumspfad. Die Wassermühle belohnt Städte, die Flüsse kontrollieren.',
      'stoneworking':
          'Verbindet Produktion und Verteidigung. Steinbrüche und der Steinmetz stärken Städte im Infrastrukturzweig.',
      'militaryOrganization':
          'Baut den ersten militärischen Kern einer Stadt auf. Kasernen stärken Produktion und Verteidigung, bevor spätere Armeeboni erscheinen.',
      'advancedTrade':
          'Entwickelt die Wirtschaft nach dem Handel. Der Marktplatz ist ein stärkeres Goldgebäude und bereitet den Weg zum Bankwesen.',
      'construction':
          'Erweitert Gebiet und Stadtreife. Wohnraum erhöht die Feldkontrolle und führt zu Verwaltung und Ingenieurwesen.',
      'navigation':
          'Öffnet einen Stadtnutzen für die Küste. Der Hafen erfordert Küsten-/Ozeanzugang und belohnt Uferstädte mit Nahrung und Gold.',
      'irrigation':
          'Spezialisiert wasserbasiertes Wachstum. Das Aquädukt gewährt einen starken Nahrungsbonus und zusätzliche territoriale Kontrolle.',
      'banking':
          'Spezialisiert den Handelszweig. Die Bank macht frühere Märkte zu starkem Stadteinkommen und schaltet die breitere Wirtschaft frei.',
      'engineering':
          'Spezialisierung im Bauwesen. Die Baumeistergilde beschleunigt Produktion und erhöht das Limit kontrollierter Felder.',
      'metallurgy':
          'Ein starker industrieller Ertrag nach Steinbearbeitung. Die Schmiede erhöht Produktion und bereitet den Weg zu Eisen und Kohle.',
      'horsebackRiding':
          'Eine Technologie, die Wachstum und Krieg verbindet. Der Stall unterstützt Städte, die zuvor in Tiere und Jagd investiert haben.',
      'ironWorking':
          'Ein Effekt industrieller Ressourcen. Jede kontrollierte Eisenressource erhöht die Stadtproduktion.',
      'coalMining':
          'Ein späterer Effekt industrieller Ressourcen. Kontrollierte Kohle erhöht die Stadtproduktion und unterstützt den Fabrikpfad.',
      'machinery':
          'Ein später Infrastrukturertrag. Die Fabrik gibt Städten, die Ingenieurwesen erreicht haben, einen großen Produktionszuwachs.',
      'administration':
          'Verbindet Infrastruktur mit Wirtschaft. Rathäuser und Monumente stärken reife Städte und führen zur Urbanisierung.',
      'logistics':
          'Beschleunigt Einheitsproduktion. Dies ist die Haupttechnologie für Spieler, die häufiger Armeen aus Städten aufstellen wollen.',
      'shipbuilding':
          'Entwickelt den Küsten-/Erkundungsunterzweig. Der Leuchtturm benötigt Küstenzugang und stärkt Uferstädte.',
      'tactics':
          'Militärische Stadtspezialisierung. Übungsplätze fügen Verteidigung und Produktion für Militärzentren hinzu.',
      'economy':
          'Ein systemischer Ertrag für Bankwesen. Erhöht das von Stadtwirtschaften erzeugte Gold.',
      'urbanization':
          'Die finale Richtung für Großstadtwachstum. Erhöht das Bevölkerungslimit, sobald das Bevölkerungssystem harte Grenzen nutzt.',
      'fortifications':
          'Stärkt die Stadtverteidigung. Gewährt der Stadtwirtschaft einen Verteidigungsbonus, dessen volle Bedeutung mit Kampf- und Belagerungserweiterung wächst.',
      'strategy':
          'Die finale militärische Richtung. Stärkt die Armeewirksamkeit als später Ertrag nach Logistik.',
      'specialization':
          'Der finale zivile/wirtschaftliche Ertrag. Schaltet Stadtspezialisierungen frei, fügt Stadtwissenschaft hinzu und hilft, späte Technologien in längeren Partien abzuschließen.',
      'writing':
          'Der erste Schritt zu Wissenschaft, Recht und Verwaltung. Das Archiv gibt einer Stadt eine dauerhafte Forschungsbasis.',
      'mathematics':
          'Verbindet Wissenschaft mit Gebietsplanung. Das Vermessungsbüro hilft Städten, Grenzen wirksamer zu kontrollieren.',
      'medicine':
          'Entwickelt Gesundheit und langfristiges Wachstum in großen Städten durch Apotheken, Bäder und Krankenhäuser.',
      'civilService':
          'Verbessert die Verwaltung eines großen Imperiums und schaltet Gerichte frei, die Städte stabilisieren.',
      'siegecraft':
          'Öffnet die Belagerungskriegsführung. Katapulte und Belagerungswerkstätten brechen Festungsstädte.',
      'cartography':
          'Entwickelt Erkundung, Karten und die Küste. Gewährt den Kartenraum und die ersten Spähschiffe.',
      'guilds':
          'Gibt Produktionsstädten eine Stufe zwischen Werkstatt und Industrie.',
      'law': 'Führt Ordnung, Politik und zivile Verwaltung durch Gerichte ein.',
      'education':
          'Baut den vollständigen Wissenschaftspfad für Städte über Akademien und Universitäten auf.',
      'urbanPlanning':
          'Entwickelt große Städte und territoriale Kontrolle durch räumliche Planung.',
      'navalDoctrine':
          'Macht Häfen zu Zentren für Flotten, Werften und Machtprojektion auf See.',
      'steel':
          'Führt Schwerindustrie und schwere Infanterie für die spätere Front ein.',
      'bureaucracy':
          'Bietet nach Verwaltung ein großes ziviles Ziel: Büros, Ministerien, Museen und Parlament.',
      'nationalism':
          'Kombiniert Grenzverteidigung, Mobilisierung und Imperiumsidentität.',
      'scientificMethod':
          'Bereitet späte Wissenschaft, Labore, Observatorien und Technologieprojekte vor.',
      'steamPower': 'Öffnet Bahn, schwerere Logistik und Dampfindustrie.',
      'electricity':
          'Führt Strom, Infrastruktur und Informationsreichweite ein.',
      'combustion':
          'Gibt Öl Bedeutung und schaltet moderne Fronteinheiten frei.',
      'flight':
          'Führt Luftfahrt, Aufklärung und Machtprojektion über die Front ein.',
      'massProduction':
          'Entwickelt finale Industrieproduktion, Panzer und Montagewerke.',
      'radio':
          'Stärkt Imperiumskommunikation, Sicht und Einfluss durch Sendetürme.',
      'nuclearPhysics': 'Öffnet Reaktor, Uran und späte Endspielprojekte.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Sieg';

  @override
  String get gameOutcomeDefeatTitle => 'Niederlage';

  @override
  String get gameOutcomeDrawTitle => 'Unentschieden';

  @override
  String get gameOutcomeCompleteTitle => 'Spiel vorbei';

  @override
  String get gameOutcomeConditionConquest => 'Eroberung';

  @override
  String get gameOutcomeConditionScore => 'Punktzahl';

  @override
  String get gameOutcomeConditionScoreDraw => 'Punkte-Unentschieden';

  @override
  String get gameOutcomeConditionDomination => 'Dominanz';

  @override
  String get gameOutcomeConditionResignation => 'Aufgabe';

  @override
  String get gameOutcomeConquestNoWinner =>
      'Ein Imperium bleibt auf der Karte.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner ist das letzte Imperium auf der Karte.';
  }

  @override
  String get gameOutcomeScoreNoWinner =>
      'Das Zuglimit hat das Ergebnis entschieden.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner gewinnt nach Erreichen des Zuglimits.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'Zuglimit erreicht. Die höchste Punktzahl ist gleichauf.';

  @override
  String get gameOutcomeDominationNoWinner => 'Kartenkontrolle wurde gehalten.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner hält territoriale Dominanz.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'Die Partie endete durch Aufgabe.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner gewinnt, nachdem die anderen Reiche aufgegeben haben.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Gewinner';

  @override
  String get gameOutcomeConditionMetric => 'Bedingung';

  @override
  String get gameOutcomeEliminationMetric => 'Ausschaltung';

  @override
  String get gameOutcomeMapControlMetric => 'Kartenkontrolle';

  @override
  String get gameOutcomeHoldMetric => 'Halten';

  @override
  String get gameOutcomeThresholdMetric => 'Schwelle';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required Züge';
  }

  @override
  String get returnToMenuAction => 'Zurück zum Menü';

  @override
  String get researchDetails => 'Details';

  @override
  String get gameOutcomeExhibition => 'Große Kulturerbe-Ausstellung';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner hat die Große Kulturerbe-Ausstellung abgeschlossen.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'Die Große Kulturerbe-Ausstellung ist zu Ende.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Sieg',
      'defeat': 'Niederlage',
      'draw': 'Unentschieden',
      'complete': 'Partie beendet',
      'control': 'Kartenkontrolle',
      'threshold': 'Erforderliche Kontrolle',
      'other': 'Partie beendet',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'Tausch',
      'importDirection': 'Importiert',
      'exportDirection': 'Exportiert',
      'title': 'Strategische Wirtschaft',
      'healthy': 'Die strategische Versorgung ist stabil.',
      'resources': 'Strategische Ressourcen',
      'alerts': 'Wirtschaftswarnungen',
      'allocations': 'Produktionszuweisungen',
      'noAllocations': 'Keine strategischen Ressourcen sind zugewiesen.',
      'sources': 'Quellen',
      'noSources': 'Keine aktiven Quellen strategischer Ressourcen.',
      'agreements': 'Aktive Abkommen',
      'noAgreements': 'Keine aktiven Ressourcenabkommen.',
      'partners': 'Handelspartner',
      'noPartners':
          'Keine bekannte Zivilisation ist für den Ressourcenhandel verfügbar.',
      'openTrade': 'Handel öffnen',
      'goToCity': 'Zur Stadt',
      'stored': 'Vorrat',
      'allocated': 'Zugewiesen',
      'controlled': 'Kontrollierte Vorkommen',
      'available': 'Verfügbar',
      'production': 'Inlandsproduktion',
      'imports': 'Importe',
      'exports': 'Exporte',
      'tankDemand': 'Treibstoff pro Zug',
      'fuelCoverage': 'Treibstoffvorrat',
      'sustained': 'Stabil',
      'fuelShortfall': 'Fehlmenge im nächsten Zug',
      'fuelForecast':
          'Die Prognose geht von gleichbleibender Panzerzahl, Ölförderung und Liefermenge aus.',
      'fuelAdvice':
          'Fehlt nach dem Handel Öl, verlieren alle deine Panzer für diesen Zug je 1 Bewegungspunkt.',
      'fuelRecovery':
          'Sichere dir durch Förderung oder Importe genug Öl, damit deine Panzer im nächsten Zug wieder die volle Reichweite haben.',
      'fuelLimited':
          'Alle deine Panzer haben in diesem Zug je 1 Bewegungspunkt weniger.',
      'inspectOil': 'Vorkommen zeigen',
      'importOil': 'Import verhandeln',
      'net': 'Netto / Zug',
      'stockWarningDetail':
          'Neue Produktionen, die diese Ressource benötigen, sind blockiert.',
      'tradeWarningDetail':
          'Prüfe das Abkommen, bevor sich der strategische Fluss ändert.',
      'other': 'Strategische Wirtschaft',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Probleme erfordern Aufmerksamkeit.',
      one: '1 Problem erfordert Aufmerksamkeit.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Fehlender Treibstoff für Panzer im nächsten Zug · $amount Öl';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'Kein freies $resourceName';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'Nicht genug freies $resourceName';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns Zügen',
      one: '1 Zug',
    );
    return 'Das $resourceName-Abkommen läuft in $_temp0 aus';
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
      other: '$remainingTurns Züge verbleibend',
      one: '1 Zug verbleibend',
    );
    return '$direction: $amount $resourceName/Zug · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn Gold/Zug';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Jetzt baubar ($count)';
  }

  @override
  String get productionStabilityBuildings => 'Gebäude für mehr Stabilität';

  @override
  String get productionStabilityEmpty =>
      'In dieser Stadt kannst du derzeit kein Gebäude errichten, das die Stabilität erhöht.';

  @override
  String get productionShowFullCatalog => 'Gesamten Katalog anzeigen';

  @override
  String get productionShowAllBuildings => 'Alle Gebäude anzeigen';

  @override
  String get productionComparisonTitle => 'Gebäudevergleich';

  @override
  String get productionComparisonReference => 'Angeheftet';

  @override
  String get productionComparisonCandidate => 'Ausgewählt';

  @override
  String get productionPinBuilding => 'Mit anderem Gebäude vergleichen';

  @override
  String get productionClearComparison => 'Vergleich beenden';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost Produktion';
  }

  @override
  String productionRate(int amount) {
    return '$amount Produktion / Runde';
  }

  @override
  String get cityProductionChangeTitle => 'Produktion ändern?';

  @override
  String get cityProductionChangeWarning =>
      'Das aktuelle Produktionsziel wird ersetzt. Der gesamte bisherige Fortschritt wird auf das neue Ziel übertragen.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Freigabe: $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Zuweisung: $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Danach frei: $resources';
  }

  @override
  String get cityProductionChangeAction => 'Produktion ändern';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Um $production beschleunigen · $gold Gold';
  }

  @override
  String productionTreasury(int gold) {
    return 'Verfügbares Gold: $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Etwa $turns Runden',
      one: 'Etwa 1 Runde',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount Gold / Runde';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount Wissenschaft / Runde';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Stärkt Wissenschaftsstädte und bereitet den Weg zu höherer Bildung.',
      'airfield':
          'Ein militärisches Flugfeld für Luftfahrt, Aufklärung und moderne Machtprojektion.',
      'apothecary': 'Frühe Stadtgesundheit, die stetiges Wachstum unterstützt.',
      'aqueduct':
          'Leitet Wasser heran und unterstützt Wachstum sowie weitere Stadterweiterung.',
      'archive':
          'Das erste Wissensgebäude, das Aufzeichnungen organisiert und Forschung unterstützt.',
      'armory':
          'Ein besseres Rekrutierungs- und Ausrüstungszentrum für Truppen.',
      'artisansGuild':
          'Eine Produktionsstufe vor der Fabrik, basierend auf Handwerk und Werkstätten.',
      'assemblyPlant': 'Ein Endspiel-Industriegebäude für Massenproduktion.',
      'bank': 'Zentralisiert Finanzen und erhöht das Stadteinkommen deutlich.',
      'barracks':
          'Bietet militärische Infrastruktur und zusätzliche Verteidigung.',
      'borderFort': 'Stärkt Verteidigung und Sicht an Imperiumsgrenzen.',
      'broadcastTower': 'Stärkt Imperiumseinfluss, Sicht und Kommunikation.',
      'buildersGuild':
          'Versammelt Bauspezialisten und beschleunigt Produktion und territoriales Wachstum.',
      'citadel':
          'Späte strategische Verteidigung für Städte an wichtigen Grenzen.',
      'conscriptionOffice':
          'Mobilisiert die Armee und beschleunigt die Vorbereitung neuer Truppen.',
      'court': 'Entwickelt Recht, Stadtpolitik und zivile Kontrolle.',
      'courthouse':
          'Stabilisiert große oder eroberte Städte durch Rechtsverwaltung.',
      'dryDock': 'Ein später Marinehafen für größere Kriegsschiffe.',
      'factory':
          'Ein Industriegebäude für das spätere Spiel, das einen großen Produktionsbonus gewährt.',
      'forge': 'Bündelt Metallverarbeitung und erhöht die Produktion stark.',
      'governorsOffice': 'Stärkt Stadtspezialisierung und Gebietsverwaltung.',
      'granary':
          'Ein frühes Nahrungsgebäude, das das Stadtwachstum stabilisiert.',
      'harborCustoms': 'Ein Hafenamt, das Handel und Küstenkontrolle stärkt.',
      'hospital':
          'Späte Bevölkerungsinfrastruktur für langfristige Entwicklung.',
      'housing':
          'Erweitert den Wohnraum und lässt die Stadt mehr Felder kontrollieren.',
      'laboratory':
          'Unterstützung für späte Technologieprojekte und moderne Wissenschaft.',
      'lighthouse': 'Stärkt die Küstenwirtschaft durch Navigation und Handel.',
      'mapRoom': 'Unterstützt Erkundung, Sicht und Expeditionsplanung.',
      'marketplace':
          'Entwickelt städtischen Handel und erhöht das Goldeinkommen stark.',
      'masterWorkshop':
          'Eine spezialisierte Werkstatt für produktionsorientierte Städte.',
      'merchantHall':
          'Organisiert lokalen Handel und erhöht das Stadteinkommen.',
      'ministries':
          'Ein begrenztes Imperiumsgebäude, das Verwaltung und Gold stärkt.',
      'monument':
          'Ein Symbol städtischen Prestiges, das Gold und Verteidigung bietet.',
      'museum':
          'Ein prestigeträchtiges Imperiumsgebäude, das den Stadteinfluss stärkt.',
      'navalAcademy': 'Eine Marineakademie für spezialisierte Häfen.',
      'observatory':
          'Verbindet Geografie mit Wissenschaft und unterstützt fortgeschrittene Forschung.',
      'parliament': 'Ein begrenztes Zivilgebäude für einen reifen Staat.',
      'planningOffice':
          'Entwickelt die Stadt durch Planung, Produktion und territoriale Kontrolle.',
      'port': 'Öffnet die Stadt für Seehandel und Küstennahrung.',
      'powerPlant':
          'Späte Energieinfrastruktur für starke Industrieproduktion.',
      'publicBaths': 'Verbessern Stabilität und Wachstum in größeren Städten.',
      'railDepot':
          'Ein Bahndepot, das Logistik und Mobilität zwischen Städten verbessert.',
      'reactor':
          'Ein mächtiges Endspielgebäude, das Uran und starke Infrastruktur erfordert.',
      'refinery': 'Verarbeitet Öl für moderne Armeen und späte Projekte.',
      'shipyard': 'Entwickelt Flotten und Produktion in Hafenstädten.',
      'siegeWorkshop':
          'Produziert und unterhält die Unterstützungsbasis für Belagerungsmaschinen.',
      'stable':
          'Unterstützt Zucht und Logistik und fügt Nahrung sowie Produktion hinzu.',
      'steelworks': 'Schwerindustrie auf Grundlage von Eisen oder Kohle.',
      'stonemason': 'Stärkt Stadtbau und Verteidigungsbasis.',
      'storehouse':
          'Verbessert die Lagerung der Ernte und erhöht gespeicherte Nahrung.',
      'surveyorsOffice':
          'Erleichtert Grenzplanung und erhöht die Kontrollreichweite der Stadt.',
      'townHall':
          'Das Verwaltungszentrum der Stadt stärkt Wirtschaft und territoriale Kontrolle.',
      'trainingGrounds':
          'Entwickelt militärische Ausbildung und verbessert die Stadtverteidigung.',
      'university':
          'Ein späteres Wissenschaftsgebäude für große, entwickelte Städte.',
      'walls': 'Frühe Stadtverteidigung gegen die ersten Angriffe.',
      'warCollege':
          'Eine Militärakademie, die Armee und Koordination der Generäle stärkt.',
      'waterMill':
          'Nutzt kontrollierte Flussfelder, um die Stadtnahrung zu erhöhen.',
      'workshop':
          'Ein einfaches Handwerkszentrum, das die Stadtproduktion steigert.',
      'worldFairGrounds':
          'Ein friedliches Prestigeprojekt für eine reiche, entwickelte Stadt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'Eine Fernkampfeinheit, die aus größerer Entfernung angreift, sich im Nahkampf aber schlecht verteidigt.',
      'catapult':
          'Eine Belagerungsmaschine mit größerer Reichweite, effektiv gegen Befestigungen.',
      'cavalry':
          'Eine mobile Angriffseinheit, die schnell auf Schwachpunkte an der Front reagiert.',
      'commander':
          'Ein General befehligt eine Armee, führt Aufklärung an und kann schneller handeln als reguläre Truppen.',
      'fieldCannon': 'Moderne Feldartillerie für Fernbeschuss.',
      'heavyInfantry':
          'Robuste Frontinfanterie mit hoher Verteidigung und solidem Angriff.',
      'merchant':
          'Reist automatisch zwischen deinen Städten auf einer Handelsroute und kann besetzte befreundete Stadtzentren betreten.',
      'reconPlane':
          'Ein Aufklärungsflugzeug mit großer Sichtweite und sehr hoher Mobilität.',
      'rifleman':
          'Eine moderne Linieninfanterie, zuverlässig in Angriff und Verteidigung.',
      'scout':
          'Eine schnelle Aufklärungseinheit zum Erkunden der Karte und Erkennen von Bedrohungen.',
      'scoutShip':
          'Ein leichtes Schiff für Küstenaufklärung und den Schutz früher Seewege.',
      'settler':
          'Gründet neue Städte und erweitert das Imperium, braucht unterwegs aber Schutz.',
      'spearman':
          'Frühe Verteidigungsinfanterie, gut zum Abdecken von Städten und Stoppen von Angriffen.',
      'tank':
          'Eine schwere gepanzerte Einheit mit hoher Stärke und hoher Mobilität.',
      'warrior':
          'Eine grundlegende Kampfeinheit für Stadtverteidigung und Nahkampf.',
      'warship': 'Ein starkes Kampfschiff für Seekontrolle und Fernbeschuss.',
      'worker':
          'Verbessert Felder rund um Städte und erhöht Nahrung, Produktion und Gold.',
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
  String get cityProductionSortLabel => 'Sortieren';

  @override
  String get cityBuildingSortRecommended => 'Empfohlen';

  @override
  String get cityBuildingSortFastestImpact => 'Schnellste Wirkung';

  @override
  String get cityBuildingSortBestReturn => 'Beste Rendite';

  @override
  String get cityBuildingSortGrowth => 'Wachstum';

  @override
  String get cityBuildingSortIndustry => 'Industrie';

  @override
  String get cityBuildingSortScience => 'Wissenschaft';

  @override
  String get cityBuildingSortDefenseMilitary => 'Verteidigung / Militär';

  @override
  String get cityBuildingSortEconomy => 'Wirtschaft';

  @override
  String get technologyDetailsStatus => 'Status';

  @override
  String get technologyDetailsCost => 'Kosten';

  @override
  String get technologyDetailsProgress => 'Fortschritt';

  @override
  String get technologyDetailsPrerequisites => 'Voraussetzungen';

  @override
  String get technologyDetailsEffects => 'Effekte';

  @override
  String get technologyDetailsNoEffects => 'Keine passiven Effekte';

  @override
  String commonListOr(String first, String last) {
    return '$first oder $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'Keine';

  @override
  String get buildingDetailsYieldImpact => 'Stadtauswirkung';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Technologie: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Küstenzugang';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Ressource: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield zum Stadtertrag';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield pro kontrolliertem Flussfeld (max. $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount Limit kontrollierter Stadtfelder';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% Nahrung nach dem Zug gespeichert';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value Nahrung';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return '$value Produktion';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return '$value Gold';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return '$value Verteidigung';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return '$value Wissenschaft';
  }

  @override
  String get buildingDetailsNoYieldChange => 'Keine Ressourcenänderung';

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
    return 'Bewegung $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Runde ausgesetzt',
      'other': 'Auftrag aktiv',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify':
          'Die Einheit hält die Stellung, bis der Befehl aufgehoben wird.',
      'cancelFirst': 'Brich zuerst den aktuellen Befehl ab.',
      'noTarget': 'Keine Ziele in Reichweite.',
      'waiting': 'Warte, bis die laufende Aktion abgeschlossen ist.',
      'other': 'Befehl nicht verfügbar.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Produktion',
      'economy': 'Wirtschaft',
      'buildings': 'Gebäude',
      'artifacts': 'Artefakte',
      'objectives': 'Ziele',
      'tiles': 'Felder',
      'expand': 'Erweitern',
      'improve': 'Ausbauen',
      'road': 'Straße',
      'assign': 'Zuweisen',
      'automate': 'Automatik',
      'explore': 'Erkunden',
      'trade': 'Handel',
      'travel': 'Reisen',
      'stop': 'Stoppen',
      'excavate': 'Graben',
      'store': 'Lagern',
      'units': 'Einheiten',
      'undoSkip': 'Zurück',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'Mehr';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return 'Bewegung $movement • LP $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Heilung · +$amount LP/Runde';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'Die Einheit hält die Stellung und heilt jede Runde $amount LP bis zur vollen Gesundheit.';
  }

  @override
  String get endTurnSupplyRisk => 'Verwundete Einheiten ohne Versorgung';

  @override
  String get endTurnSupplyHelp =>
      'Ohne Versorgung heilen befestigte Einheiten langsamer. Wähle eine Einheit, um den Rückweg zur Versorgung zu prüfen.';

  @override
  String get endTurnCombinedRisk => 'Vor dem Rundenende';

  @override
  String get supplyRecoveryTitle => 'Nachschub';

  @override
  String get supplyRecoveryPreview => 'Rückweg zur Versorgung anzeigen';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Runden · $turns   Bewegungskosten · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Heilung bei Befestigung · +$here → +$there LP/Runde';
  }

  @override
  String get supplyRecoveryNone => 'Kein sicherer Weg über sichtbare Felder.';

  @override
  String get supplyRecoveryBlocked =>
      'Die Einheit kann sich nicht bewegen oder hat bereits Befehle.';

  @override
  String get supplyRecoveryChanged =>
      'Die Route hat sich geändert. Wähle die Einheit erneut aus.';

  @override
  String get supplyRecoveryHint =>
      'Vor jeder Bewegung prüft die Einheit die Route. Sie hält an, wenn der Weg unsicher wird oder das Ziel die Versorgung verliert.';

  @override
  String get supplyReturnStopped => 'Rückkehr zur Versorgung gestoppt';

  @override
  String get supplyReturnStoppedHelp =>
      'Wähle eine Einheit, um eine andere Route zu prüfen. Sie wartet auf deinen Befehl.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Ein Teil der Route war nicht mehr einsehbar.',
      'occupied': 'Ein Feld auf der Route war besetzt.',
      'blockade': 'Eine Blockade versperrte den Rückweg.',
      'threatenedRoad': 'Ein Straßenabschnitt auf der Route war bedroht.',
      'enemyRange':
          'Ein Teil der Route geriet in feindliche Angriffsreichweite.',
      'supplyLost': 'Das Ziel wurde nicht mehr versorgt.',
      'routeUnavailable': 'Die Einheit konnte der Route nicht mehr folgen.',
      'other': 'Die Einheit konnte der Route nicht mehr folgen.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Andere Route zur Versorgung suchen';

  @override
  String get supplyReturnGuard => 'Routenprüfung in jeder Runde';

  @override
  String unitSupplyLost(int count) {
    return 'Versorgung verloren · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Wieder versorgt · $count';
  }

  @override
  String get workerBypassPlan => 'Umgehung planen';

  @override
  String get workerRoadRoutes => 'Route planen';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Umgehung ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Wieder versorgte Einheiten · $count';
  }

  @override
  String get workerBypassChange => 'Umgehung ändern';

  @override
  String get workerBypassReplace => 'Neue Route bestätigen';

  @override
  String get workerBypassCurrent => 'Aktuelle Route';

  @override
  String get workerBypassAlternative => 'Alternative Route';

  @override
  String get turnBypassTitle => 'Bau von Umgehungen';

  @override
  String get turnBypassHelp =>
      'Wähle einen Bautrupp, um die Straße zu prüfen. Beim Schließen bleiben alle Aufträge bestehen.';

  @override
  String get turnBypassStop => 'Bau abbrechen';

  @override
  String get turnBypassStopConfirm =>
      'Bau der Umgehung abbrechen? Fertige Abschnitte bleiben erhalten. Der Fortschritt am unfertigen Abschnitt geht verloren.';

  @override
  String get turnBypassKeep => 'Weiterbauen';

  @override
  String get turnBypassPreview => 'Alternative anzeigen';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Ein Teil der Route war nicht mehr einsehbar.',
      'occupied': 'Ein Feld der Route war besetzt.',
      'blockade': 'Eine Blockade unterbrach die Straße.',
      'enemyRange': 'Die Route geriet in feindliche Angriffsreichweite.',
      'anchorLost': 'Die versorgende Stadt ging verloren.',
      'routeUnavailable': 'Der Bautrupp konnte der Route nicht mehr folgen.',
      'displaced': 'Der Bautrupp wurde von der Baustelle verdrängt.',
      'other': 'Der Bautrupp konnte der Route nicht mehr folgen.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Umgehungsbau gestoppt · Ziel ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Route zum bisherigen Ziel ansehen';

  @override
  String get turnBypassUnavailable =>
      'Von hier aus gibt es keine sichere Umgehung.';

  @override
  String get turnBypassNoMoves =>
      'Der Bautrupp braucht Bewegungspunkte für eine neue Route.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'Der Bau läuft nach Plan.',
      'unsafe': 'Die restliche Route könnte gefährlich sein.',
      'unneeded': 'Die Umgehung verbessert die Versorgung nicht mehr.',
      'betterRoute': 'Eine bessere Umgehung ist verfügbar.',
      'interrupted':
          'Der Bau wurde vor Fertigstellung der Umgehung unterbrochen.',
      'other':
          'Die Route konnte nicht geprüft werden. Wähle den Bautrupp für einen neuen Versuch.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Bau der Umgehung';

  @override
  String get workerBypassConfirm => 'Umgehung bauen';

  @override
  String get workerBypassSafety =>
      'Die Prognose setzt voraus, dass Einheiten und Blockaden an Ort und Stelle bleiben. Bei Gefahr stoppt der Arbeiter den Bau. Die Versorgung wird vor Anwendung des Kartenlimits angezeigt.';

  @override
  String get supplyBypassFind => 'Umgehung suchen';

  @override
  String get supplyBypassMore => 'Weitere Bautrupps prüfen';

  @override
  String get supplyBypassWorkers => 'Arbeiter für die Routenvorschau wählen';

  @override
  String get supplyBypassUnavailable =>
      'Keine sichere Umgehung gefunden. Erkunde das Gebiet um die Blockade und platziere einen Arbeiter in der Nähe einer angebundenen Straße.';

  @override
  String get supplyBypassChanged =>
      'Die Umgehung konnte nicht bestätigt werden. Prüfe das Straßennetz und versuche es erneut.';

  @override
  String get supplyBypassNoWorkers =>
      'Kein freier Arbeiter mit übrigen Bewegungspunkten in dieser Runde.';

  @override
  String get supplyDisruptions => 'Versorgungsstörungen';

  @override
  String get supplyPathBlockades => 'Blockaden auf dieser Route';

  @override
  String get supplyDispatch => 'Zufahrtsstraße der Stadt';

  @override
  String get supplyOtherBlockades => 'Weitere Blockaden';

  @override
  String get supplyCutUnits => 'Abgeschnittene Einheiten';

  @override
  String get supplyDisconnectedRoads => 'Abgetrennte Straßen';

  @override
  String get supplyThreatenedRoads => 'Gefährdete Straßen';

  @override
  String get supplyClearHint =>
      'Hebe die markierten Blockaden auf, um die Route zu öffnen, oder ziehe die Einheit ins Versorgungsgebiet zurück.';

  @override
  String get supplyThreatHint =>
      'Über diese Straßen kommt noch Nachschub. Schütze sie vor Feinden in der Nähe.';

  @override
  String get supplyDetourHint =>
      'Hebe die Blockade auf, um die Straße zu öffnen. Eine Umgehung kann abgeschnittene Einheiten wieder versorgen.';

  @override
  String get supplyMapTitle => 'Versorgung';

  @override
  String get supplyMapShow => 'Versorgung auf der Karte anzeigen';

  @override
  String get supplyMapHide => 'Versorgung auf der Karte ausblenden';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Stadt',
      'road': 'Straße',
      'blockade': 'Blockade',
      'threat': 'Gefahr',
      'other': 'Ziel',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Stadtversorgung',
      'road': 'Straßenversorgung',
      'none': 'Unversorgt',
      'lost': 'Versorgung verloren',
      'restored': 'Wieder versorgt',
      'other': 'Versorgung unbekannt',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'Versorgung aus der Stadt',
      'road': 'Versorgung über die Straße',
      'cut': 'Feindliche Blockade unterbricht die Versorgung',
      'noRoad':
          'Zur Versorgung ist eine eigene freie Straße direkt am Stadtzentrum nötig',
      'outOfRange': 'Außerhalb der Versorgungsreichweite',
      'other': 'Außerhalb der Versorgungsreichweite',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Feld ($col, $row) · Entfernung $distance · Reichweite $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'Bei Befestigung · +$amount LP/Runde';
  }

  @override
  String get unitDetailsMovement => 'Bewegung';

  @override
  String get unitDetailsCombat => 'Kampf';

  @override
  String get unitDetailsPace => 'Tempo';

  @override
  String get visualCurrentLabel => 'Jetzt';

  @override
  String get visualAfterLabel => 'Nach Änderung';

  @override
  String get eventCombatStatAttack => 'Angriff';

  @override
  String get eventCombatStatDefense => 'Verteidigung';

  @override
  String get eventCombatStatHp => 'LP';

  @override
  String get eventCombatStatRange => 'Reichweite';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Gespeicherte Nahrung pro Runde',
      'tileLimit': 'Limit kontrollierter Felder',
      'base': 'Basis',
      'effective': 'Mit Technologie',
      'upkeep': 'Grundunterhalt / Runde',
      'supplyUsed': 'Genutzte Versorgung (ohne diese Warteschlange)',
      'supplyCost': 'Versorgungskosten',
      'resourceOptions': 'Strategische Ressourcenalternativen',
      'riverApplications': 'Berücksichtigte Flussfelder',
      'movement': 'Bewegungspunkte / Runde',
      'other': 'Basis',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'Keine Kontrolle',
      'contested': 'Umkämpft',
      'holding': 'Wird gehalten',
      'completed': 'Abgeschlossen',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Unbekannter Teilnehmer';

  @override
  String diplomacyRelationScore(int score) {
    return 'Beziehung: $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Beziehungsänderung: $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Läuft in Runde $turn ab';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Erstellt: Runde $created · Ablauf: Runde $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Kontakte',
      'replies': 'Antwort nötig',
      'wars': 'Im Krieg',
      'treaties': 'Verträge',
      'trade': 'Handelsabkommen',
      'search': 'Kontakt suchen',
      'clear': 'Suche löschen',
      'empty': 'Keine passenden Kontakte',
      'back': 'Zurück zu den Verhandlungen',
      'due': 'Offene Antworten',
      'next': 'Nächster Ablauf',
      'free': 'Keine Goldzahlung',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Ein Krieg beendet euren Handel und löscht eure Vorschläge und Nachrichten. Gemeinsame Kontakte könnten sich gegen dich wenden.',
      'gift': 'Das Gold wird sofort übertragen.',
      'friendship': 'Bei Annahme werden die Beziehungen freundschaftlich.',
      'truce':
          'Bei Annahme beginnt ein befristeter Waffenstillstand und du zahlst das angebotene Gold.',
      'message':
          'Die andere Seite kann antworten. Ihre Antwort kann die Beziehungen ändern.',
      'needConflict':
          'Ein Waffenstillstand setzt Feindseligkeit oder Krieg voraus.',
      'needPeace':
          'Freundschaft setzt neutrale oder feindselige Beziehungen oder einen Waffenstillstand voraus.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return '$name den Krieg erklären?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'Bei Annahme erhältst du $gold Gold.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'Nimmt die andere Seite an, zahlst du $gold Gold.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutral';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'Ein befristeter Waffenstillstand beginnt. Beide Seiten sagen geplante Angriffe aufeinander ab.',
      'friendship':
          'Die Beziehungen werden freundlich. Beide Seiten sagen geplante Angriffe aufeinander ab.',
      'decline': 'Die Beziehungen verschlechtern sich. Es fließt kein Gold.',
      'conciliatory': 'Die Beziehungen verbessern sich deutlich.',
      'neutral': 'Die Beziehungen verbessern sich leicht.',
      'evasive': 'Die Beziehungen verschlechtern sich.',
      'aggressive': 'Die Beziehungen verschlechtern sich stark.',
      'withdrawal':
          'Mit einer versöhnlichen Antwort versprichst du, alle Einheiten mehr als 2 Felder von den Städten des Absenders fernzuhalten. Ein Bruch schadet den Beziehungen.',
      'later': 'Du kannst bis zum Fristende unter Diplomatie antworten.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Ressourceneinheiten pro Runde: $amount · Gold pro Runde: $gold · Verbleibende Runden: $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'Antwort ausstehend';

  @override
  String get cityStoredArtifacts => 'Gelagerte Artefakte';

  @override
  String get cityArtifactContribution =>
      'Beitrag der Artefakte zu dieser Stadt';

  @override
  String get commonEmpire => 'Imperium';

  @override
  String get globalHudCloseEmpire => 'Imperium schließen';

  @override
  String get unitsSection => 'Einheiten';

  @override
  String get commonCities => 'Städte';

  @override
  String get empireReturn => 'Zurück zum Reich';

  @override
  String get empirePriorities => 'Prioritäten';

  @override
  String get empireNoPriorities =>
      'In diesem Bericht gibt es nichts Dringendes.';

  @override
  String get empireMorePriorities => 'Weitere Prioritäten';

  @override
  String get empireFewerPriorities => 'Weniger anzeigen';

  @override
  String get empireCommitments => 'Verpflichtungen';

  @override
  String get saferRouteFind => 'Sicherere Route suchen';

  @override
  String get saferRouteTitle => 'Routen vergleichen';

  @override
  String get saferRouteCurrent => 'Aktueller Befehl';

  @override
  String get saferRouteProposed => 'Routenvorschlag';

  @override
  String get saferRouteChanged =>
      'Das Ziel ändert sich. Die Einheit hält am neuen Ziel an.';

  @override
  String get saferRouteSame => 'Die Route ändert sich. Das Ziel bleibt gleich.';

  @override
  String get saferRouteTrade =>
      'Die Handelsroute führt künftig zu einer anderen Stadt.';

  @override
  String get saferRouteLower =>
      'Keine bekannten Gefahren an den geplanten Haltepunkten';

  @override
  String get saferRouteNone =>
      'Keine sicherere Route zu sichtbaren Feldern in der Nähe gefunden. Der Befehl bleibt unverändert.';

  @override
  String get saferRouteMerchantNone =>
      'Keine sichere Direktverbindung zu einer anderen Stadt verfügbar. Der Befehl des Händlers bleibt unverändert.';

  @override
  String get saferRouteConfirm => 'Befehl ändern';

  @override
  String get saferRouteBack => 'Zurück';

  @override
  String get saferRouteInfo =>
      'Vergleiche die verbleibende Reisezeit und die Bewegungskosten. Die Bewertung berücksichtigt sichtbare Gefahren und aktive Zusagen.';

  @override
  String get saferRouteChangeTarget => 'Ziel ändern';

  @override
  String get saferRouteMapKey => 'Aktuelles und vorgeschlagenes Ziel';

  @override
  String get routePrioritySafety => 'Sicherheit';

  @override
  String get routePrioritySpeed => 'Tempo';

  @override
  String get routePriorityCost => 'Bewegungskosten';

  @override
  String get routePriorityLabel => 'Priorität';

  @override
  String get routePriorityHint =>
      'Sicherere Routen haben weniger Halte in oder direkt neben Rückzugszonen oder knapp außerhalb der feindlichen Reichweite.';

  @override
  String routeNearDanger(int count) {
    return 'Halte nahe Gefahrenzonen · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Felder zum ursprünglichen Ziel · $count';
  }

  @override
  String get routeSameTarget => 'Gleiches Ziel';

  @override
  String routeSelected(int number) {
    return 'Gewählte Route $number';
  }

  @override
  String get routeRecommended => 'Empfohlen';

  @override
  String routeAlternatives(int count) {
    return 'Alternativen · $count';
  }

  @override
  String get routeShowMap => 'Kartenvorschau';

  @override
  String get routeMapAdd => 'Route hinzufügen';

  @override
  String get routeMapRemove => 'Zweite Route entfernen';

  @override
  String routeMapSwap(int number) {
    return 'Route $number auswählen';
  }

  @override
  String routeMapNumber(int number) {
    return 'Route $number';
  }

  @override
  String get routeMapShared => 'Gemeinsamer Abschnitt';

  @override
  String get routeMapEqual => 'Gleiche Dauer';

  @override
  String get routeMapClear => 'Keine bekannte Gefahr';

  @override
  String get routeMapNearby => 'Gefahr in der Nähe';

  @override
  String get routeMapBoth => 'Beide Routen';

  @override
  String get routeMapNextComparison => 'Nächste Vergleichsroute';

  @override
  String get routeMapPreviousComparison => 'Vorherige Vergleichsroute';

  @override
  String get routeMapBack => 'Vergleichen';

  @override
  String get routeMapThreat => 'Feindliche Reichweite';

  @override
  String get routeMapWithdrawal => 'Rückzugszone';

  @override
  String get routeMapAll => 'Gesamte Route';

  @override
  String routeMapStop(int number, int total) {
    return 'Halt $number von $total';
  }

  @override
  String get routeMapNext => 'Nächster Halt';

  @override
  String get routeMapPrevious => 'Vorheriger Halt';

  @override
  String get routeMapNextRoute => 'Nächste Route';

  @override
  String get routeMapPreviousRoute => 'Vorherige Route';

  @override
  String get routeMapMerchant => 'Nur die Zielstadt ist bekannt.';

  @override
  String get routeMapTurns => 'Die Zahlen zeigen die Ankunftsrunden an.';

  @override
  String get routeMapDestination => 'Ziel';

  @override
  String get routeTimeline => 'Zeitleiste';

  @override
  String get routeTimelineEvents => 'Wichtige Ereignisse';

  @override
  String get routeTimelineDanger => 'Erste Gefahr';

  @override
  String get routeTimelineClear => 'Außer Gefahr';

  @override
  String get routeTimelineDeadline => 'Rückzugsfrist';

  @override
  String get routeTimelineArrival => 'Ankunft';

  @override
  String get routeTimelineDeparture => 'Verlassen der Rückzugszone';

  @override
  String get routeTimelinePast => 'Vergangene Runde';

  @override
  String get routeTimelinePlay => 'Simulation starten';

  @override
  String get routeTimelinePause => 'Simulation pausieren';

  @override
  String get routeTimelineRestart => 'Simulation wiederholen';

  @override
  String get routeTimelineNext => 'Nächste Runde';

  @override
  String get routeTimelinePrevious => 'Vorherige Runde';

  @override
  String get routeTimelineBack => 'Zurück zu den Routen';

  @override
  String routeTimelineTurn(int turn) {
    return 'Ende von Runde $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Außer Gefahr ab Runde $turn';
  }

  @override
  String get routeTimelineAvoided => 'Meidet die Rückzugszone';

  @override
  String get routeTimelineOutside => 'Keine bekannte Gefahr';

  @override
  String routeTimelineMargin(String duration) {
    return 'Puffer · $duration';
  }

  @override
  String get routeTimelineTight => 'Kein Zeitpuffer';

  @override
  String routeTimelineLate(String duration) {
    return 'Verspätung · $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · Frist in Runde $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Feld ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Gefährdete Routen';

  @override
  String get turnRouteRiskHelp =>
      'Ein geplanter Halt könnte eine Einheit in feindliche Reichweite bringen oder ein Rückzugsversprechen verletzen. Wähle eine Einheit, um ihre Route auf der Karte zu prüfen.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · geplanter Halt in Runde $turn · Rückzug bis Runde $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · Ankunft am Ziel in Runde $turn · Rückzug bis Runde $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Halte deine Einheiten mehr als 2 Felder von diesen Städten entfernt, um die Beziehungen zu wahren. Wähle eine Einheit, um sie auf der Karte zu sehen.';

  @override
  String get endTurnAnyway => 'Trotzdem beenden';

  @override
  String get endTurnPlannedStop => 'Geplanter Halt';

  @override
  String get empireWithdrawalRisk => 'Versprechen gefährdet';

  @override
  String get empireWithdrawalRule =>
      'Halte ab der angegebenen Runde mit allen Einheiten mehr als 2 Felder Abstand zu den Städten der Gegenseite. Warnungen berücksichtigen nur sichtbare Städte.';

  @override
  String get empireWithdrawalClear =>
      'Keine Einheiten in der Nähe sichtbarer Städte, für die ein Versprechen gilt.';

  @override
  String get empirePromiseActive => 'In Kraft';

  @override
  String get empireByPartner => 'Nach Partner';

  @override
  String get empireExposure => 'In Feindreichweite';

  @override
  String get empireExposureHint =>
      'Diese Felder liegen in Angriffsreichweite sichtbarer Feinde. Wähle eine Stadt oder Einheit aus, um sie auf der Karte zu sehen.';

  @override
  String get empireTreasuryNegative => 'Staatskasse im Minus';

  @override
  String get empireTreasuryRisk => 'Defizit in den nächsten 3 Runden erwartet';

  @override
  String get empireResourceShortage => 'Rohstoffmangel';

  @override
  String get empireStatsTitle => 'Imperiumsstatus';

  @override
  String get empireStatsSubtitle =>
      'Ein schneller Überblick über Bereitschaft, Zusammensetzung und Stadtwachstum';

  @override
  String get empireStatsReadinessTitle => 'Einheitsbereitschaft';

  @override
  String get empireStatsUnitCompositionTitle => 'Einheitszusammensetzung';

  @override
  String get empireStatsCityComparisonTitle => 'Stadtvergleich';

  @override
  String get empireStatsOrders => 'Mit Befehlen';

  @override
  String get empireStatsNoMovement => 'Keine Bewegung';

  @override
  String get empireStatsAveragePopulation => 'Ø Bev.';

  @override
  String get empireStatsTotalBuildings => 'Gebäude';

  @override
  String get empireStatsStoredArtifacts => 'Artefakte';

  @override
  String get empireStatsTerritory => 'Gebiet';

  @override
  String get empireStatsCitiesProducing => 'Produktion';

  @override
  String get empireStatsOther => 'Sonstiges';

  @override
  String get empireStatsEmptyUnits => 'Keine Einheiten zur Analyse';

  @override
  String get empireStatsEmptyCities => 'Keine Städte zur Analyse';

  @override
  String get empireStatsMetricPopulation => 'Bev.';

  @override
  String get empireStatsMetricProduction => 'Prod.';

  @override
  String get empireStatsMetricFood => 'Nahrung';

  @override
  String get empireStatsMetricGold => 'Gold';

  @override
  String get empireUnitsEmptyTitle => 'Keine Einheiten';

  @override
  String get empireUnitsEmptyBody =>
      'Neue Einheiten erscheinen hier nach Stadtproduktion oder Ereignisrekrutierung.';

  @override
  String get empireCitiesEmptyTitle => 'Keine Städte';

  @override
  String get empireCitiesEmptyBody =>
      'Gründe deine erste Stadt mit einem Siedler, um Produktion, Wissenschaft und Imperiumsgrenzen freizuschalten.';

  @override
  String get empireShowUnitTooltip => 'Einheit auf der Karte anzeigen';

  @override
  String get empireShowCityTooltip => 'Stadt auf der Karte anzeigen';

  @override
  String get empireNoFoodDeposit => 'Kein Nahrungsvorratszuwachs';

  @override
  String get empireChooseProduction => 'Produktion wählen';

  @override
  String get empireCityGrowth => 'Wachstum (Nahrung/Runde)';

  @override
  String get empireSearchUnits => 'Name oder Einheitentyp suchen';

  @override
  String get empireNoMatchingUnits => 'Keine passenden Einheiten';

  @override
  String get empireAllUnits => 'Alle Einheiten';

  @override
  String get empireUnitStatus => 'Einheitenstatus';

  @override
  String get empireGoldSources => 'Einnahmen und Ausgaben';

  @override
  String get empireRoadNetwork => 'Straßennetz';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold Gold/Runde · +$supply Versorgung';
  }

  @override
  String get empireRoadIsolated => 'Keine Verbindung';

  @override
  String empireRoadBlockades(int count) {
    return 'Blockaden · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Blockade bei $col, $row anzeigen';
  }

  @override
  String get empireRoadLegend =>
      'Verbinde deine Städte mit eigenen Straßen. Goldene Linien zeigen das Netz, rote Balken feindliche Blockaden. Jede Stadt erhält den Bonus einmal. Die Versorgung wird vor Anwendung des Kartenlimits angezeigt.';

  @override
  String get empireGoldBalance => 'Gold pro Runde';

  @override
  String get empireReviewCities => 'Städte prüfen';

  @override
  String get empireNoCityIssues => 'Keine Städte zu prüfen.';

  @override
  String get empireNoProductionOutput => 'Keine Produktion pro Runde';

  @override
  String get empireGoldNet => 'Bilanz';

  @override
  String get empireStabilityResearch => 'Forschung für mehr Stabilität';

  @override
  String get empireStabilityTruce => 'Waffenstillstand verhandeln';

  @override
  String get empireStabilityCityChoice =>
      'Wähle eine Stadt, um zu sehen, was du bauen kannst.';

  @override
  String get empireStabilityApplied =>
      'Stabilität für die aktuellen Stadterträge';

  @override
  String get empireStabilityAdvice => 'Wie du die Stabilität sicherst';

  @override
  String get empireStabilityForecast => 'Stabilitätsprognose';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content': 'Auf dieser Stufe würde jede Stadt mehr Nahrung einlagern.',
      'stable': 'Diese Stufe verändert die Stadterträge nicht.',
      'strained':
          'Auf dieser Stufe würden Städte weniger Gold erwirtschaften und keine Nahrung mehr einlagern.',
      'unrest':
          'Auf dieser Stufe würden Städte weniger Gold erwirtschaften, weniger produzieren und keine Nahrung mehr einlagern.',
      'other': 'Die Wirkung dieser Stufe auf die Stadterträge ist unbekannt.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Erwäge einen Waffenstillstand. Die Kriegsmüdigkeit sinkt, sobald alle Kriege enden.',
      'peace':
          'In Friedenszeiten sinkt die Kriegsmüdigkeit jede Runde von selbst.',
      'frontier':
          'Gründe Städte nahe der Kernstadt. Halte das Gebiet jeder Stadt zusammenhängend.',
      'conqueredCities':
          'Eroberte Städte kosten zusätzlich Stabilität. Stärke die Ordnung vor der nächsten Eroberung.',
      'empireSize':
          'Jede weitere Stadt kostet Stabilität. Baue vor der Expansion bestehende Städte aus.',
      'population':
          'Große Städte kosten Stabilität. Errichte Gebäude, die die Ordnung stärken.',
      'hegemonyPressure':
          'Du kontrollierst einen großen Teil des Landes. Warte mit der weiteren Expansion.',
      'relativeStanding':
          'Ein überdurchschnittlicher Landanteil kostet Stabilität. Stärke zum Ausgleich die Ordnung.',
      'buildings': 'Baue ein Rathaus oder ein Monument, falls verfügbar.',
      'luxuries':
          'Sichere dir ein Feld mit einem neuen Luxusgut. Jede Art zählt nur einmal.',
      'research': 'Prüfe, ob du Recht oder Verwaltung erforschen kannst.',
      'other': 'Prüfe, was die Stabilität am stärksten senkt.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Stadt suchen';

  @override
  String get empireNoMatchingCities => 'Keine passenden Städte';

  @override
  String get empireSortAscending => 'Aufsteigend sortieren';

  @override
  String get empireSortDescending => 'Absteigend sortieren';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Imperiumsübersicht wird geladen',
      'failed': 'Die Imperiumsübersicht konnte nicht geladen werden.',
      'ready': 'Bereit',
      'population': 'Bevölkerung',
      'science': 'Wissenschaft',
      'defense': 'Verteidigung',
      'producing': 'Produziert',
      'idle': 'Inaktiv',
      'readyUnits': 'Bereite Einheiten',
      'idleCities': 'Städte ohne Produktion',
      'fortified': 'Verschanzt',
      'autoExploring': 'Automatische Erkundung',
      'autoWorking': 'Automatische Arbeit',
      'building': 'Bau',
      'working': 'Feldarbeit',
      'enRoute': 'Unterwegs',
      'founding': 'Stadtgründung',
      'excavating': 'Ausgrabung',
      'other': 'Imperium',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Beziehungsverlauf',
      'loading': 'Beziehungsverlauf wird geladen',
      'retry': 'Erneut versuchen',
      'empty': 'Keine Änderungen aufgezeichnet.',
      'earlier': 'Frühere Änderungen',
      'changes': 'Änderungen anzeigen',
      'score': 'Wert',
      'other': 'Beziehungsverlauf',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Erfasste Anpassung',
      'unitAttack': 'Angriff auf eine Einheit',
      'cityAttack': 'Angriff auf eine Stadt',
      'declarationOfWar': 'Kriegserklärung',
      'warmongerPenalty': 'Kriegstreiberstrafe',
      'proposalAccepted': 'Vorschlag angenommen',
      'proposalRejected': 'Vorschlag abgelehnt',
      'messageResponse': 'Antwort auf eine Nachricht',
      'commonEnemyCooperation': 'Zusammenarbeit gegen einen gemeinsamen Feind',
      'goldGift': 'Goldgeschenk',
      'promiseBroken': 'Gebrochenes Versprechen',
      'other': 'Erfasste Anpassung',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Runde $turn · Änderung $delta · Wert $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Runden $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatische Anfrage',
      'minimize': 'Minimieren',
      'later': 'Später',
      'expired': 'Antwortfrist abgelaufen',
      'other': 'Diplomatische Anfrage',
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
      'title': 'Diplomatische Nachrichten',
      'contact': 'Du hast Kontakt mit dieser Zivilisation aufgenommen.',
      'accepted': 'Vorschlag angenommen',
      'rejected': 'Vorschlag abgelehnt',
      'expired': 'Vorschlag abgelaufen',
      'promiseBroken': 'Versprechen gebrochen',
      'close': 'Schließen',
      'truceExpired': 'Waffenstillstand abgelaufen',
      'other': 'Diplomatische Nachrichten',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Frist des Versprechens: Runde $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Erhalten: Runde $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Dein nächstes Ziel',
      'threat': 'Territorialer Druck',
      'other': 'Dein nächstes Ziel',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'Kein aktives Siegesziel.',
      'conquest': 'Besiege die verbleibenden Gegner.',
      'expandTerritory':
          'Zusätzlich zu kontrollierende begehbare Felder: $remaining.',
      'holdTerritory':
          'Verbleibende aufeinanderfolgende Halterunden: $remaining.',
      'collectArtifacts':
          'Zusätzlich einzulagernde verschiedene Artefakttypen: $remaining.',
      'holdArtifacts': 'Verbleibende Halterunden für die Sammlung: $remaining.',
      'awaitScore': 'Runden bis zur Punktewertung: $remaining.',
      'ready': 'Schwelle und erforderliche Haltedauer sind erreicht.',
      'other': 'Kein aktives Siegesziel.',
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
          '$player nähert sich der Kontrollschwelle. Fehlende Felder: $hexes.',
      'holding':
          '$player hält die Kontrollschwelle. Unterbrich die Kontrolle innerhalb von $turns Runden.',
      'imminent':
          '$player steht vor einem Dominanzsieg. Verbleibende Halterunden: $turns.',
      'other':
          '$player nähert sich der Kontrollschwelle. Fehlende Felder: $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Handelsangebote werden geladen',
      'retry': 'Erneut versuchen',
      'war': 'Während eines Krieges ist kein Handel möglich.',
      'noPurchases': 'Keine Ressourcen zum Kauf verfügbar.',
      'noExchanges': 'Kein Ressourcentausch verfügbar.',
      'exchange': 'Ressourcentausch',
      'other': 'Ressourcentausch',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return '$offered gegen $requested anbieten';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'Dieser Handelspartner bietet derzeit kein $resourceName an. Wähle einen anderen Partner oder eine andere Ressource.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Maximale Zahlung: $gold Gold pro Runde';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Deine Auswahl',
      'resources': 'Ressourcen und Ziele',
      'menu': 'Spielmenü',
      'orders': 'Einheitenbefehle',
      'research': 'Forschung',
      'city': 'Städte und Produktion',
      'nextAction': 'Nächste Aktion',
      'endTurn': 'Zug beenden',
      'other': 'Deine Auswahl',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Wähle eine Einheit oder Stadt, um ihre Aktionen zu sehen. Halte ein Feld gedrückt oder nutze Untersuchen, um zwischen Einheiten, Stadt und Gelände zu wählen.',
      'resources':
          'Öffne eine Ressource in der oberen Leiste, um ihre Aufschlüsselung zu sehen. Das Zielfenster zeigt Siegbedingungen und aktuellen Fortschritt.',
      'menu':
          'Im Menü oben links kannst du lokale Spiele speichern und Diplomatie, Kartenebenen und Einstellungen öffnen. Die Symbole links zeigen Ziele, Forschung und Reichsübersicht.',
      'orders':
          'Wähle ein Feld für die Routenvorschau. Wähle dasselbe Feld erneut oder bestätige die Bewegung. Mit Abbrechen oder Esc schließt du die Vorschau.',
      'research':
          'Öffne die Forschung, um Technologien, Voraussetzungen und Empfehlungen zu prüfen. Wähle eine verfügbare Technologie, wenn eine Forschungsentscheidung ansteht.',
      'city':
          'Wähle eine eigene Stadt aus, um Wirtschaft und Produktion zu prüfen. Sieh dir verfügbare Projekte und ihre Kosten vor der Bestätigung an.',
      'nextAction':
          'Mit der Zugschaltfläche gelangst du zur nächsten Einheit, Stadt oder Forschungsauswahl. Wähle den Zähler, um alle offenen Aktionen zu sehen.',
      'endTurn':
          'Nutze die Zugschaltfläche, wenn du bereit bist. Sie beendet deinen Zug oder reicht Befehle zur gleichzeitigen Auswertung ein. Die Hilfe öffnet diese Anleitung erneut.',
      'other':
          'Wähle eine eigene Einheit oder Stadt aus. Das Auswahlfenster zeigt Details und verfügbare Aktionen.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Anleitung für den ersten Zug öffnen',
      'minimize': 'Anleitung minimieren',
      'previous': 'Zurück',
      'next': 'Weiter',
      'done': 'Abschließen',
      'skip': 'Anleitung überspringen',
      'disable': 'Anleitung ausschalten',
      'other': 'Anleitung für den ersten Zug öffnen',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Straße',
      'title': 'Ereignisprotokoll',
      'close': 'Protokoll schließen',
      'loading': 'Ereignisse werden geladen…',
      'failed': 'Ereignisse konnten nicht geladen werden.',
      'empty': 'Keine aufgezeichneten Ereignisse in dieser Kategorie.',
      'earlier': 'Frühere Ereignisse',
      'all': 'Alle',
      'combat': 'Kampf',
      'city': 'Städte',
      'diplomacy': 'Diplomatie',
      'technology': 'Technologie',
      'artifactExcavationStarted': 'Ausgrabung begonnen',
      'artifactCarried': 'Artefakt aufgenommen',
      'artifactStored': 'Artefakt eingelagert',
      'other': 'Sonstige',
      'timeline': 'Ereignisse pro Runde',
      'details': 'Details',
      'focus': 'Aufgezeichneten Ort anzeigen',
      'truncated': 'Nur die neuesten Ereignisse werden aufbewahrt.',
      'partial':
          'Frühere Ereignisse sind für diesen Spielstand nicht verfügbar.',
      'production': 'Erstattete Produktion',
      'delta': 'Beziehungsänderung',
      'score': 'Beziehungswert',
      'expires': 'Läuft ab in Runde',
      'net': 'Stabilitätsbilanz',
      'holdTurns': 'Gehaltene Runden',
      'requiredHoldTurns': 'Erforderliche Runden',
      'victoryPoints': 'Siegpunkte',
      'goldPerTurn': 'Gold pro Runde',
      'controlPercent': 'Gebietskontrolle (%)',
      'requiredControlPercent': 'Erforderliche Kontrolle (%)',
      'unknownPlayer': 'Unbekannter Teilnehmer',
      'accepted': 'Angenommen',
      'rejected': 'Abgelehnt',
      'combatResolved': 'Kampf entschieden',
      'unitKilled': 'Einheit besiegt',
      'unitRetreated': 'Einheit zurückgezogen',
      'cityFounded': 'Stadt gegründet',
      'cityBuiltBuilding': 'Gebäude fertiggestellt',
      'cityProducedUnit': 'Einheit ausgebildet',
      'cityBuiltWonder': 'Wunder fertiggestellt',
      'wonderProductionRefunded': 'Wunderproduktion erstattet',
      'cityClaimedHex': 'Stadt erweitert',
      'cityCaptured': 'Stadt erobert',
      'cityDestroyed': 'Stadt zerstört',
      'workerCompletedJob': 'Arbeiterauftrag abgeschlossen',
      'technologyResearched': 'Technologie entdeckt',
      'diplomaticScoreChanged': 'Diplomatische Beziehungen geändert',
      'diplomaticProposalSent': 'Diplomatisches Angebot gesendet',
      'diplomaticProposalResponded': 'Diplomatisches Angebot beantwortet',
      'diplomaticProposalExpired': 'Diplomatisches Angebot abgelaufen',
      'diplomaticMessageSent': 'Diplomatische Nachricht gesendet',
      'diplomaticMessageResponded': 'Diplomatische Nachricht beantwortet',
      'diplomaticPromiseBroken': 'Diplomatisches Versprechen gebrochen',
      'diplomaticRelationChanged': 'Diplomatischer Status geändert',
      'stabilityBandChanged': 'Stabilität geändert',
      'mapObjectiveSecured': 'Kartenziel gesichert',
      'dominationThresholdReached': 'Vorherrschaftsschwelle erreicht',
      'matchEnded': 'Partie beendet',
      'allPlayersSubmitted': 'Alle Runden abgegeben',
      'playerTimedOut': 'Rundenzeit abgelaufen',
      'playerKicked': 'Teilnehmer entfernt',
      'playerResigned': 'Teilnehmer hat aufgegeben',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Runde $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Schnelles Spiel',
      'publicBrowse': 'Öffentliche Spiele suchen',
      'publicHost': 'Öffentliches Spiel erstellen',
      'privateHost': 'Privates Spiel erstellen',
      'privateJoin': 'Privatem Spiel beitreten',
      'other': 'Schnelles Spiel',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Mehrspielermodus',
      'name': 'Spielname',
      'publicEmpty': 'Keine öffentlichen Spiele verfügbar.',
      'publicTitle': 'Öffentliche Spiele',
      'more': 'Weitere Spiele',
      'code': 'Einladungscode',
      'joinPrivate': 'Mit Einladung beitreten',
      'copy': 'Einladung kopieren',
      'copied': 'Einladung kopiert.',
      'copyFailed': 'Die Einladung konnte nicht kopiert werden.',
      'inviteIntro': 'Teile diesen Code mit deinen Freunden.',
      'quickWait':
          'Warten auf Spieler. Das Spiel startet automatisch, sobald alle verbunden sind.',
      'quickJoin': 'Spiel finden',
      'quickPreferred':
          'Deine bevorzugte Zivilisation wird gewählt, wenn sie verfügbar ist.',
      'unnamed': 'Öffentliches Spiel',
      'privateDenied':
          'Die Einladung ist ungültig oder die Lobby ist nicht mehr verfügbar.',
      'full': 'Die Lobby ist voll. Aktualisiere die Liste.',
      'other': 'Öffentliche Spiele',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return '$occupied / $total Spieler';
  }

  @override
  String get onlineReferenceHelp =>
      'Online-Verweis: Melde dich mit demselben Konto und Server an, um fortzusetzen oder die Wiederholung anzusehen.';

  @override
  String get onlineReferenceCompleted =>
      'Der Verweis auf das Online-Spiel ist bereit.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Melde dich vor dem Import mit dem passenden Konto und Server an.';

  @override
  String get turnActionButtonLabel => 'Aktion';

  @override
  String get endTurnButtonLabel => 'Zug beenden';

  @override
  String get waitingTurnButtonLabel => 'Warten';

  @override
  String get waitingForPlayersTooltip => 'Warte auf andere Spieler';

  @override
  String submitTurnTooltip(int turn) {
    return 'Bereitschaft in Zug $turn senden';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'Zug $turn beenden';
  }

  @override
  String get nextActionTooltip => 'Zur nächsten Aktion gehen';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Zur nächsten Aktion gehen ($count übrig)';
  }

  @override
  String get turnActionListTooltip => 'Eine Aktion aus der Liste wählen';

  @override
  String get turnActionUnitKind => 'Einheit';

  @override
  String get turnActionCityProductionKind => 'Stadt';

  @override
  String get turnActionResearchKind => 'Forschung';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return 'Produktion von $cityName';
  }

  @override
  String get turnActionResearchLabel => 'Forschung wählen';

  @override
  String get turnWorkLoadingTooltip => 'Zugaktionen werden geladen';

  @override
  String get bottomToolbarResolvingTurn => 'Zug wird ausgewertet';

  @override
  String get armyTitle => 'Armee';

  @override
  String get armyEmpty => 'Diese Armee hat keine Truppen.';

  @override
  String get armyUndisclosed => 'Die Zusammensetzung der Armee ist unbekannt.';

  @override
  String get armyUnknownTroop => 'Unbekannte Truppe';

  @override
  String get armyClose => 'Zur Einheit zurück';

  @override
  String armyDetachTroop(String troop) {
    return '$troop abtrennen';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop: $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Handelsroute',
      'travelTitle': 'Reise zu einer Stadt',
      'routeInstruction':
          'Wähle die Zielstadt auf der Karte oder unten. Nach der Ankunft kehrt der Händler automatisch zur Ausgangsstadt zurück.',
      'travelInstruction':
          'Wähle die Zielstadt auf der Karte oder unten. Diese Reise endet in ihrem Zentrum.',
      'cancelRoute': 'Routenauswahl abbrechen',
      'cancelTravel': 'Reiseauswahl abbrechen',
      'empty': 'Keine erreichbaren Zielstädte.',
      'cancelRouteOrder': 'Handelsroute abbrechen',
      'cancelTravelOrder': 'Aktuelle Reise abbrechen',
      'sortName': 'Stadtname',
      'sortTime': 'Reisezeit',
      'sortCost': 'Bewegungskosten',
      'other': 'Händler',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'Diese Einheit arbeitet.',
      'fortified': 'Zuerst die Befestigung aufheben.',
      'routeConflict': 'Zuerst die aktuelle Handelsroute abbrechen.',
      'merchantNotInCity': 'Beginne die Route im Zentrum einer eigenen Stadt.',
      'noDestination': 'Keine andere Zielstadt verfügbar.',
      'noPath': 'Kein Weg zu einer Zielstadt.',
      'matchFinished': 'Das Spiel ist beendet.',
      'turnPlayerNotActive': 'Warte auf deinen Zug.',
      'stateRevisionOverflow': 'Diese Aktion ist nicht verfügbar.',
      'other': 'Diese Aktion ist nicht verfügbar.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points Bewegungspunkte';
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
      other: '$turns Runden',
      one: '1 Runde',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'Neuer Vorschlag';

  @override
  String get diplomacyIncomingMessageTitle => 'Neue Depesche';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'Von: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Zivilisation begegnet';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'Die Zivilisation $civilizationName ist am Horizont erschienen. Ein neuer Nachbar, Rivale oder künftiger Verbündeter ist nun Teil deiner Welt.';
  }

  @override
  String get diplomacyNoticeOk => 'OK';

  @override
  String get diplomacyHideEncounters =>
      'Begegnungen in diesem Spiel ausblenden';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Kasimir III. der Große',
      'ukraine': 'Jaroslaw der Weise',
      'germany': 'Otto von Bismarck',
      'france': 'Napoleon Bonaparte',
      'unitedKingdom': 'Königin Victoria',
      'italy': 'Julius Cäsar',
      'spain': 'Isabella I.',
      'netherlands': 'Wilhelm von Oranien',
      'sweden': 'Gustav II. Adolf',
      'russia': 'Katharina die Große',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong der Große',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Heinrich der Seefahrer',
      'india': 'Ashoka',
      'brazil': 'Pedro II.',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juarez',
      'turkey': 'Suleiman der Prächtige',
      'saudiArabia': 'Ibn Saud',
      'egypt': 'Hatschepsut',
      'greece': 'Perikles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyProposalOffer(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'truce': 'Waffenstillstandsvorschlag',
      'friendship': 'Freundschaftsvorschlag',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities': 'Zu viele Truppen stehen nahe bei meinen Städten.',
      'citiesTooClose': 'Du gründest Städte zu nahe an meinen Grenzen.',
      'blockedRoutes': 'Deine Einheiten blockieren meine Routen.',
      'withdrawScouts': 'Bitte ziehe deine Späher aus meinem Gebiet zurück.',
      'avoidEscalation':
          'Unsere Zivilisationen sollten eine weitere Eskalation vermeiden.',
      'commonEnemy': 'Ein gemeinsamer Feind bedroht uns beide.',
      'expansionProvocation': 'Deine Expansion wird als Provokation gesehen.',
      'peacefulPraise':
          'Wir schätzen die friedlichen Beziehungen zwischen unseren Völkern.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge',
      one: '1 Zug',
      zero: '0 Züge',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Bereit';

  @override
  String get turnEtaNoProgress => 'kein Fortschritt';

  @override
  String get technologyUnlockEffect => 'Effekt';

  @override
  String get technologyButtonResearched => 'ERFORSCHT';

  @override
  String get technologyButtonActive => 'AKTIV';

  @override
  String get technologyButtonResearch => 'ERFORSCHEN';

  @override
  String get technologyButtonLocked => 'GESPERRT';

  @override
  String get technologyTreeTitle => 'TECHNOLOGIEBAUM';

  @override
  String get technologyRecommendationsTitle => 'Empfohlene Forschung';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Baum anzeigen ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Warum jetzt';

  @override
  String get technologyFullTreeTitle => 'Vollständiger Technologiebaum';

  @override
  String get technologyRecommendationsBackAction => 'Empfehlungen';

  @override
  String get technologyPrerequisitesNone => 'Keine';

  @override
  String get technologyStateCompleted => 'Abgeschlossen';

  @override
  String get technologyStateInProgress => 'In Arbeit';

  @override
  String get technologyStateAvailable => 'Verfügbar';

  @override
  String get technologyDetailsUnlocks => 'Schaltet frei';

  @override
  String get technologyUnlockFieldImprovementCategory => 'Feldverbesserung';

  @override
  String technologyBlockedBy(String technology) {
    return 'Blockiert durch: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Benötigt: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Gebäude';

  @override
  String get productionCategoryUnit => 'Einheit';

  @override
  String get productionCategoryWonder => 'Wunder';

  @override
  String get technologyUnlocksNone => 'Keine direkten Freischaltungen';

  @override
  String get objectivesMenuClosePrefix => 'Ziele schließen';

  @override
  String get objectivesMenuOpenPrefix => 'Ziele';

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
      other: '$count Ziele',
      one: '1 Ziel',
    );
    return '$_temp0';
  }

  @override
  String get objectivesMenuBadgeScore => 'PTS';

  @override
  String get objectivesMenuBadgeDomination => 'DOM';

  @override
  String get objectivesMenuDescriptorDomination => 'Dominanz';

  @override
  String get objectivesMenuDescriptorDominationThreat => 'Dominanzbedrohung';

  @override
  String get objectivesMenuDescriptorScoreLead => 'Führung verteidigen';

  @override
  String get objectivesMenuDescriptorScorePressure => 'Punktedruck';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'aktives Ziel';

  @override
  String get objectivesPanelTitle => 'ZIELE';

  @override
  String get objectiveMicroTooltipLabel => 'Warum';

  @override
  String get objectiveOverviewGuidanceLabel => 'AKTIVES ZIEL';

  @override
  String get objectiveOverviewStrategicLabel => 'DRINGEND';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'PUNKTEDRUCK';

  @override
  String get objectiveOverviewScoreProtectLabel => 'FÜHRUNG VERTEIDIGEN';

  @override
  String get objectiveOverviewDominationHoldLabel => 'DOMINANZ';

  @override
  String get objectiveOverviewDominationThreatLabel => 'DOMINANZBEDROHUNG';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Höchste Priorität: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Fortschritt $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Fundament';

  @override
  String get objectivePhaseExpansion => 'Expansion';

  @override
  String get objectivePhasePressure => 'Druck';

  @override
  String get objectivePhaseEndgame => 'Endspiel';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ Wissenschaftstempo',
      'foundCapital': '+ Produktionsbasis',
      'exploreNearby': '+ bessere Entscheidungen',
      'queueWorker': '+ Feldentwicklung',
      'improveFirstHex': '+ stärkere Wirtschaft',
      'foundSecondCity': '+ Imperiumsgröße',
      'buildFirstBuilding': '+ dauerhafter Stadtvorteil',
      'improveThreeHexes': '+ stabiles Einkommen',
      'foundThirdCity': '+ Kartenmaßstab',
      'exploreRegion': '+ strategischer Plan',
      'buildCombatForce': '+ Grenzsicherheit',
      'raiseStability': '+ stetiges Wachstum',
      'holdDomination': '+ Kartensieg',
      'breakDominationHold': '+ Countdown gestoppt',
      'holdScoreLead': '+ Punktelimit-Sieg',
      'overtakeScoreLeader': '+ Chance auf Punktelimit',
      'secureMapObjective': '+ Zielbelohnungen',
      'breakMapObjectiveHold': '+ Ziel verweigert',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'Forschung richtet jeden folgenden Zug auf einen bestimmten Entwicklungspfad aus.',
      'foundCapital':
          'Die Hauptstadt schaltet Produktion, Wachstum und territoriale Reichweite frei.',
      'exploreNearby':
          'Frühe Erkundung hilft bei der Wahl von Stadtstandorten und vermeidet blinde Züge.',
      'queueWorker':
          'Ein Arbeiter verwandelt gute Felder in stetiges Ressourcenwachstum.',
      'improveFirstHex':
          'Die erste Verbesserung zeigt, welcher Teil der Stadtwirtschaft am schnellsten wachsen sollte.',
      'foundSecondCity':
          'Eine zweite Stadt erhöht das Produktionstempo, ohne auf eine einzige Hauptstadt warten zu müssen.',
      'buildFirstBuilding':
          'Gebäude bleiben in der Stadt und skalieren über viele Züge.',
      'improveThreeHexes':
          'Drei Verbesserungen schaffen eine stabile Basis für Armeen, Forschung oder Expansion.',
      'foundThirdCity':
          'Eine dritte Stadt gibt dir eine zweite Entwicklungsfront und mehr Entscheidungen in jedem Zug.',
      'exploreRegion':
          'Eine weitere Karte enthüllt Rivalen, strategische Ressourcen und sichere Grenzen.',
      'buildCombatForce':
          'Ein stabiler Schutzschirm schützt Siedler, Arbeiter und entwickelte Städte.',
      'raiseStability':
          'Überlastete und unruhige Reiche verlieren Stadtwachstum und einen Teil ihrer Erträge, bis sich die Stabilität erholt.',
      'holdDomination':
          'Dominanz beendet das Spiel vor dem Punktelimit, wenn du den erforderlichen Kartenanteil über aufeinanderfolgende Züge hältst.',
      'breakDominationHold':
          'Wenn ein Rivale unter die Kontrollschwelle fällt, werden seine Haltezüge auf null zurückgesetzt.',
      'holdScoreLead':
          'Das Punktelimit entscheidet die Partie, wenn das Zuglimit überschritten wird; daher muss die Punktführung bis zum Ende halten.',
      'overtakeScoreLeader':
          'Baue Städte, Bevölkerung, Technologien, Einheiten und Verbesserungen; bei Gleichstand endet das Punktelimit unentschieden.',
      'secureMapObjective':
          'Kartenziele nutzen Dreiecksmarker und geben Siegpunkte oder Gold erst nach aufeinanderfolgender Kontrolle.',
      'breakMapObjectiveHold':
          'Eine eigene Einheit auf dem Ziel bestreitet die Kontrolle und setzt den Fortschritt des Rivalen zurück.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Forschung wählen';

  @override
  String get objectiveChooseResearchHint =>
      'Lege deine Entwicklungsrichtung fest, bevor der erste Zug endet.';

  @override
  String get objectiveFoundCapitalTitle => 'Gründe deine erste Stadt';

  @override
  String get objectiveFoundCapitalHint =>
      'Dein Siedler sollte gutes Gelände schnell in eine Hauptstadt verwandeln.';

  @override
  String get objectiveExploreNearbyTitle => 'Nahegelegenes Land erkunden';

  @override
  String get objectiveExploreNearbyHint =>
      'Dein Krieger sollte nahe Ressourcen und Stadtstandorte aufdecken.';

  @override
  String get objectiveQueueWorkerTitle => 'Arbeiter einreihen';

  @override
  String get objectiveQueueWorkerHint =>
      'Ein Arbeiter verwandelt Nahrung und Produktion auf der Karte in einen echten Vorteil.';

  @override
  String get objectiveImproveFirstHexTitle => 'Verbessere dein erstes Feld';

  @override
  String get objectiveImproveFirstHexHint =>
      'Die erste Verbesserung sollte Nahrung, Produktion oder Gold unterstützen.';

  @override
  String get objectiveFoundSecondCityTitle => 'Gründe eine zweite Stadt';

  @override
  String get objectiveFoundSecondCityHint =>
      'Eine zweite Siedlung eröffnet Expansion, ohne die Karte mit Einheiten zu überfluten.';

  @override
  String get objectiveBuildFirstBuildingTitle => 'Baue dein erstes Gebäude';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'Das erste Gebäude sollte Nahrung, Produktion oder Gold stärken.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Verbessere drei Felder';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Mehrere Verbesserungen verwandeln ein Startlager in eine Wirtschaft.';

  @override
  String get objectiveFoundThirdCityTitle => 'Gründe eine dritte Stadt';

  @override
  String get objectiveFoundThirdCityHint =>
      'Eine dritte Siedlung schafft ein echtes Imperium und eine zweite Expansionsrichtung.';

  @override
  String get objectiveExploreRegionTitle => 'Region erkunden';

  @override
  String get objectiveExploreRegionHint =>
      'Eine weitere Karte enthüllt Ressourcen, Rivalen und verteidigungswerte Orte.';

  @override
  String get objectiveBuildCombatForceTitle => 'Defensive Streitmacht aufbauen';

  @override
  String get objectiveBuildCombatForceHint =>
      'Mehrere Truppen lassen dich Expansion schützen und Rivalen unter Druck setzen.';

  @override
  String get objectiveRaiseStabilityTitle => 'Stabilität wiederherstellen';

  @override
  String get objectiveRaiseStabilityHint =>
      'Dein Reich ist überlastet. Errichte Ordnungsgebäude, erschließe Luxusgüter oder konsolidiere dich, bevor Unruhen ausbrechen.';

  @override
  String get objectiveHoldDominationTitle => 'Dominanz halten';

  @override
  String get objectiveHoldDominationHint =>
      'Du liegst über der Kartenschwelle. Behalte die Kontrolle, bis der Countdown endet.';

  @override
  String get objectiveBreakDominationHoldTitle =>
      'Dominanz eines Rivalen brechen';

  @override
  String get objectiveBreakDominationHoldHint =>
      'Ein Rivale liegt über der Kartenschwelle. Nimm Gebiet ein, bevor er das Ziel hält.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Führung halten';

  @override
  String get objectiveHoldScoreLeadHint =>
      'Das Zuglimit ist nahe. Schütze deine Punktzahl und verliere deinen Vorsprung in den letzten Zügen nicht.';

  @override
  String get objectiveOvertakeScoreLeaderTitle => 'Punkteführer einholen';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'Das Zuglimit ist nahe. Du brauchst schnelles Punktewachstum oder einen schwächeren Führenden.';

  @override
  String get objectiveSecureMapObjectiveTitle => 'Kartenziel sichern';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Halte eine Einheit auf diesem Feld oder kontrolliere es mit einer Stadt für die nötige Rundenzahl.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle =>
      'Gegnerische Kontrolle unterbrechen';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Ziehe auf das markierte Feld, bevor dein Gegner die Belohnung erhält.';

  @override
  String get helpPopupsTitle => 'Hinweise';

  @override
  String get autoTurnHintTitle => 'Züge automatisch beenden';

  @override
  String get autoTurnHintBody =>
      'Das automatische Beenden von Zügen schickt den Zug ab, wenn keine wichtigen Aktionen mehr übrig sind. Das automatische Abschließen von Aktionen kannst du separat in den Kartenoptionen steuern.';

  @override
  String get autoTurnHintEnableAction => 'Aktivieren';

  @override
  String get autoTurnHintDisableAction => 'Deaktivieren';

  @override
  String get autoTurnHintStatusOn => 'Aktiviert';

  @override
  String get autoTurnHintStatusOff => 'Deaktiviert';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Schneller Schalter für automatischen Zugablauf.';

  @override
  String get firstTurnTutorialPopupTitle => 'Tutorial';

  @override
  String get firstTurnTutorialPopupSubtitle => 'Anleitung für den ersten Zug';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Bauernhof',
      'riverFarm': 'Flussbauernhof',
      'mine': 'Mine',
      'lumberMill': 'Sägewerk',
      'pasture': 'Weide',
      'camp': 'Lager',
      'quarry': 'Steinbruch',
      'fishingBoats': 'Fischerboote',
      'orchard': 'Obstgarten',
      'plantation': 'Plantage',
      'vineyard': 'Weinberg',
      'tradingPost': 'Handelsposten',
      'prospectorCamp': 'Prospektorenlager',
      'horseRanch': 'Pferderanch',
      'pearlDivers': 'Perlentaucher',
      'coalShaft': 'Kohleschacht',
      'oilWell': 'Ölquelle',
      'bauxiteMine': 'Bauxitmine',
      'uraniumMine': 'Uranmine',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Bewegungsmodus';

  @override
  String get cityProductionAvailableLabel => 'Verfügbar';

  @override
  String get cityProductionAvailableUnitLabel => 'Verfügbar';

  @override
  String cityProductionCostShort(int production) {
    return '$production Prod.';
  }

  @override
  String cityProductionPaceShort(int production) {
    return '$production Prod./Zug';
  }

  @override
  String get productionButtonLocked => 'GESPERRT';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep Gold/Zug';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'Gelände',
      'fortification': 'Befestigung',
      'technology': 'Technologie',
      'counter': 'Gegnertyp',
      'troopComposition': 'Truppenzusammensetzung',
      'veterancy': 'Erfahrung',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => 'Warum diese Prognose?';

  @override
  String get combatPreviewNoSourcesLine =>
      'Keine Modifikatoren gelten: Basiswerte der Einheit und das Kampfergebnis entscheiden diese Prognose.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return '$movement Felder/Zug';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Öffne das Arbeiterfenster über die untere Leiste. Wähle eine Verbesserung für dieses Feld und bestätige den Bau.';

  @override
  String get modeBannerAttackTargetingTitle => 'Angriff';

  @override
  String get technologyEraFoundation => 'Fundament';

  @override
  String get technologyEraSettlement => 'Siedlung';

  @override
  String get technologyEraExpansion => 'Expansion';

  @override
  String get technologyEraSpecialization => 'Spezialisierung';

  @override
  String get technologyEraIndustry => 'Industrie';

  @override
  String get technologyEraStrategy => 'Strategie';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return '+$production Produktion für jede kontrollierte Ressource: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent Gold in der Stadtwirtschaft';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount Stadtverteidigung';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent Einheitsproduktion in Städten';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return '+$percent Armeestärke';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount max. Stadtgebiet';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount Wissenschaft pro Stadt';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Habe $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Kontrolliere $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'Weizen',
      'fish': 'Fisch',
      'deer': 'Wild',
      'sheep': 'Schafe',
      'rice': 'Reis',
      'cow': 'Rinder',
      'apple': 'Äpfel',
      'banana': 'Bananen',
      'citrus': 'Zitrusfrüchte',
      'gold': 'Gold',
      'silver': 'Silber',
      'gems': 'Edelsteine',
      'silk': 'Seide',
      'spices': 'Gewürze',
      'cotton': 'Baumwolle',
      'grapes': 'Trauben',
      'ivory': 'Elfenbein',
      'pearls': 'Perlen',
      'coffee': 'Kaffee',
      'cocoa': 'Kakao',
      'tobacco': 'Tabak',
      'sugar': 'Zucker',
      'iron': 'Eisen',
      'coal': 'Kohle',
      'oil': 'Öl',
      'aluminium': 'Aluminium',
      'uranium': 'Uran',
      'horses': 'Pferde',
      'marble': 'Marmor',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Habe ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Kontrolliere: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return '$value Angriff';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return '$value Verteidigung';
  }

  @override
  String get technologyEffectNoArmyStatsBonus => 'Kein Armeewert-Bonus';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts für Armeen';
  }

  @override
  String get technologyDetailsBoosts => 'Boosts';

  @override
  String get technologyDetailsNoBoosts => 'Keine Boosts';

  @override
  String get technologyBoostActiveBest =>
      'Der beste verfügbare Boost ist aktiv.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (-$discount Kosten)';
  }

  @override
  String get firstTurnMovementTip => 'Wähle ein Feld, um den Zug zu planen.';
}
