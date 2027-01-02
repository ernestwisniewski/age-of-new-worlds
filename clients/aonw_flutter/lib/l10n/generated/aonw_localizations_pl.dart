// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AonwLocalizationsPl extends AonwLocalizations {
  AonwLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get foundingChooseTiles => 'Wybierz podświetlone pola na mapie.';

  @override
  String get foundingReady => 'Możesz już założyć miasto.';

  @override
  String get foundingTileList => 'Lista pól';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Tutaj',
      'north': 'Północ',
      'northEast': 'Północny wschód',
      'east': 'Wschód',
      'southEast': 'Południowy wschód',
      'south': 'Południe',
      'southWest': 'Południowy zachód',
      'west': 'Zachód',
      'northWest': 'Północny zachód',
      'other': 'Tutaj',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Atak';

  @override
  String get combatCancelAttack => 'Przerwij atak';

  @override
  String get combatAttackInstructionEmpty =>
      'Wskaż podświetlonego wroga lub jego heks, aby zobaczyć prognozę walki.';

  @override
  String get combatAttackInstructionSelected =>
      'Sprawdź prognozę walki i potwierdź atak.';

  @override
  String get combatPreviewBody =>
      'Obrażenia i odwet podano jako przedziały. Potwierdź, aby wydać rozkaz ataku.';

  @override
  String get combatForecastTitle => 'Prognoza walki';

  @override
  String get combatAttackerLabel => 'Atakujący';

  @override
  String get combatDefenderLabel => 'Obrońca';

  @override
  String researchUnlockSource(String technology) {
    return 'Odblokowywane przez: $technology';
  }

  @override
  String get moveTargeting => 'Ruch';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Menu główne';

  @override
  String get mainMenuWelcome =>
      'Witaj w Erze Nowych Światów. Buduj miasta, prowadź dowódców, odkrywaj nowe krainy i zapisuj historię swojej cywilizacji.';

  @override
  String get mainMenuSynopsisTitle => 'Buduj · Badaj · Dowódź';

  @override
  String get mainMenuWhatsNew => 'Co nowego';

  @override
  String get singlePlayer => 'Gra jednoosobowa';

  @override
  String get singlePlayerSublabel => 'Rozgrywka przeciw komputerowi';

  @override
  String get multiplayerSublabel => 'Rozgrywka online';

  @override
  String get hotseat => 'Hotseat';

  @override
  String get hotseatSublabel => 'Gracze przy jednym urządzeniu';

  @override
  String get hotseatUnavailable =>
      'Konfiguracja hotseat nie jest jeszcze dostępna.';

  @override
  String get hotseatHandoffTitle => 'Przekaż urządzenie';

  @override
  String hotseatHandoffBody(String name) {
    return 'Przekaż urządzenie graczowi $name. Jego mapa pozostanie ukryta do potwierdzenia.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Kontynuuj jako $name';
  }

  @override
  String get hotseatHandoffSwitching => 'Przygotowywanie następnego gracza';

  @override
  String get hotseatHandoffFailure =>
      'Nie udało się bezpiecznie otworzyć widoku następnego gracza.';

  @override
  String get loadGame => 'Wczytaj grę';

  @override
  String get loadGameSublabel => 'Zapisy i powtórki';

  @override
  String get exitGame => 'Wyjdź';

  @override
  String get instructions => 'Instrukcja';

  @override
  String get creditsTitle => 'Autorzy';

  @override
  String creditsCreatedBy(String name) {
    return 'Autor: $name';
  }

  @override
  String get devlogLinkLabel => 'Dziennik twórcy: ernest.dev';

  @override
  String get feedbackTitle => 'Opinie';

  @override
  String get feedbackDescription =>
      'Podziel się pomysłami, zgłoś problem i obserwuj rozwój Age of New Worlds razem ze społecznością.';

  @override
  String get openFeedback => 'Otwórz r/aonw';

  @override
  String get externalLinkUnavailable =>
      'Odnośniki zewnętrzne są niedostępne na tej platformie.';

  @override
  String get serverUpdateSoon =>
      'Nowsza wersja gry jest już gotowa i pojawi się na tej platformie wkrótce. Sprawdź sklep albo launcher za chwilę.';

  @override
  String get continueGame => 'Kontynuuj';

  @override
  String get resumingGame => 'Wznawianie gry';

  @override
  String get newGame => 'Nowa gra';

  @override
  String get multiplayerTitle => 'Gra wieloosobowa';

  @override
  String get multiplayerUnavailable =>
      'Gra wieloosobowa jest niedostępna w tej wersji.';

  @override
  String get loadingMultiplayer => 'Łączenie z grą wieloosobową';

  @override
  String get multiplayerAuthenticationTitle => 'Konto AoNW';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Hasło';

  @override
  String get displayNameLabel => 'Nazwa gracza';

  @override
  String get invalidEmail => 'Podaj prawidłowy adres e-mail.';

  @override
  String get invalidPassword => 'Użyj co najmniej 12 znaków.';

  @override
  String get invalidDisplayName => 'Podaj nazwę gracza.';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get createAccount => 'Utwórz konto';

  @override
  String get createNewAccount => 'Utwórz nowe konto';

  @override
  String get useExistingAccount => 'Użyj istniejącego konta';

  @override
  String get multiplayerLobbyTitle => 'Poczekalnia';

  @override
  String signedInAccount(String userId) {
    return 'Konto: $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Utwórz grę online';

  @override
  String get multiplayerSetupIntro =>
      'Wybierz cywilizację i mapę przed otwarciem autorytatywnej poczekalni.';

  @override
  String get multiplayerTurnModeDescription =>
      'Wszyscy gracze działają w ramach jednej wspólnej tury. Silnik rozlicza ją po zatwierdzeniu przez wymaganych graczy albo po autorytatywnym limicie czasu.';

  @override
  String get continueToLobby => 'Przejdź do poczekalni';

  @override
  String get createMultiplayerMatch => 'Utwórz rozgrywkę';

  @override
  String get joinMultiplayerMatch => 'Dołącz do rozgrywki';

  @override
  String get matchIdLabel => 'Identyfikator rozgrywki';

  @override
  String get playerSeatLabel => 'Miejsce gracza';

  @override
  String get playerSeatOne => 'Gracz pierwszy';

  @override
  String get playerSeatTwo => 'Gracz drugi';

  @override
  String playerSeatNumber(int number) {
    return 'Gracz $number';
  }

  @override
  String get refreshMatches => 'Odśwież rozgrywki';

  @override
  String get yourMatches => 'Twoje rozgrywki';

  @override
  String get noMultiplayerMatches =>
      'Nie dołączono jeszcze do żadnej rozgrywki.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Rewizja $revision · pozycja zdarzeń $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'poczekalnia',
      'running': 'w toku',
      'finished': 'zakończona',
      'abandoned': 'porzucona',
      'other': 'nieznany',
    });
    return 'Status: $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Poczekalnia rozgrywki';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Gotowy',
      'connected': 'Połączony',
      'connecting': 'Łączenie',
      'reconnecting': 'Ponowne łączenie',
      'offline': 'Offline',
      'open': 'Wolne miejsce',
      'other': 'Offline',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Gotowy';

  @override
  String get multiplayerNotReady => 'Niegotowy';

  @override
  String get multiplayerSeatOpen => 'Wolne miejsce gracza';

  @override
  String get multiplayerHumanSeat => 'Człowiek';

  @override
  String get multiplayerAiSeat => 'Komputer';

  @override
  String get multiplayerHost => 'Host';

  @override
  String get multiplayerCurrentPlayer => 'Ty';

  @override
  String get markReady => 'Zgłoś gotowość';

  @override
  String get markNotReady => 'Wycofaj gotowość';

  @override
  String get waitingForPlayers =>
      'Każdy gracz musi być połączony i gotowy przed rozpoczęciem meczu.';

  @override
  String get refreshMatch => 'Odśwież rozgrywkę';

  @override
  String get leaveMultiplayerMatch => 'Opuść rozgrywkę';

  @override
  String get multiplayerResignTitle => 'Poddać tę rozgrywkę?';

  @override
  String get multiplayerResignBody =>
      'Twój udział zakończy się natychmiast i tej operacji nie można cofnąć.';

  @override
  String get multiplayerResignConfirm => 'Poddaj rozgrywkę';

  @override
  String get multiplayerMatchTitle => 'Rozgrywka online';

  @override
  String get multiplayerParticipants => 'Uczestnicy';

  @override
  String get multiplayerRemoveParticipant => 'Usuń';

  @override
  String get multiplayerRemoveParticipantTitle => 'Usunąć uczestnika?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return 'Usunąć gracza $name z tej rozgrywki? Nie będzie mógł ponownie się połączyć.';
  }

  @override
  String get cancelDialog => 'Anuluj';

  @override
  String matchIdentifier(String matchId) {
    return 'Rozgrywka: $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Gracz: $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Tura $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Zatwierdzono $submitted z $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Widoczne jednostki: $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'łączenie',
      'ready': 'online',
      'reconnecting': 'ponowne łączenie',
      'resyncing': 'synchronizacja',
      'failed': 'offline',
      'closed': 'zamknięte',
      'other': 'niedostępne',
    });
    return 'Połączenie: $_temp0';
  }

  @override
  String get submitTurn => 'Zatwierdź turę';

  @override
  String get reconnect => 'Połącz ponownie';

  @override
  String get backToLobby => 'Wróć do poczekalni';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required': 'Zaktualizuj klienta przed połączeniem.',
      'authentication_required': 'Zaloguj się ponownie.',
      'invalid_authentication_response':
          'Odpowiedź uwierzytelniania była nieprawidłowa.',
      'authentication_identity_changed':
          'Podczas odświeżania zmieniła się tożsamość konta.',
      'connection_interrupted':
          'Połączenie zostało przerwane. Połącz się ponownie, aby zsynchronizować rozgrywkę.',
      'invalid_server_response': 'Odpowiedź serwera nie przeszła walidacji.',
      'invalid_command_sequence': 'Sekwencja polecenia nie była ciągła.',
      'invalid_resync_sequence': 'Zsynchronizowany stan cofnął rozgrywkę.',
      'invalid_match_lifecycle':
          'Odpowiedź cyklu życia rozgrywki była niespójna.',
      'match_not_found': 'Nie znaleziono rozgrywki.',
      'match_not_started': 'Host nie rozpoczął jeszcze rozgrywki.',
      'match_already_started': 'Rozgrywka została już rozpoczęta.',
      'host_required': 'Tylko host może wykonać tę akcję.',
      'lobby_not_ready':
          'Każdy gracz musi być połączony i gotowy przed rozpoczęciem meczu.',
      'participant_not_claimable':
          'Nie można zająć miejsca sterowanego przez komputer.',
      'participant_not_active': 'Ten uczestnik nie jest już aktywny.',
      'invalid_kick_target': 'Host nie może usunąć samego siebie.',
      'player_seat_taken': 'To miejsce gracza jest już zajęte.',
      'other': 'Nie udało się wykonać żądania gry wieloosobowej.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'Jak grać';

  @override
  String get helpIntroduction =>
      'Rozwijaj cywilizację tura po turze. Silnik rozstrzyga wszystkie zasady, a ten przewodnik wyjaśnia decyzje dostępne w kliencie.';

  @override
  String get helpObjectiveTitle => 'Realizuj cel';

  @override
  String get helpObjectiveBody =>
      'Rozwijaj terytorium i miasta oraz ukończ cele scenariusza przed przeciwnikiem. Na mapie otwórz Cele strategiczne, aby sprawdzić zaprojektowane zadania.';

  @override
  String get helpMapTitle => 'Odkrywaj i dowódź';

  @override
  String get helpMapBody =>
      'Wybierz widoczny heks, aby go sprawdzić. Wybierz swoją jednostkę, wskaż podświetlony cel i potwierdź trasę. Klawiatura, gamepad i dotyk korzystają z tych samych poleceń.';

  @override
  String get helpDevelopmentTitle => 'Rozwijaj cywilizację';

  @override
  String get helpDevelopmentBody =>
      'Korzystaj z paneli miasta, badań, produkcji, robotników, logistyki, artefaktów i dyplomacji, gdy ich akcje staną się dostępne.';

  @override
  String get helpTurnTitle => 'Kończ turę świadomie';

  @override
  String get helpTurnBody =>
      'Zakończ swoje działania, a następnie turę. Komputer wykonuje swoją autorytatywną turę, zanim sterowanie wróci do ciebie.';

  @override
  String get helpSaveReplayTitle => 'Zapisuj i analizuj';

  @override
  String get helpSaveReplayBody =>
      'Zapisuj grę z mapy. Kontynuuj otwiera ostatni poprawny zapis, a Powtórka pokazuje autorytatywną historię poleceń bez zmieniania gry.';

  @override
  String get startOnboarding => 'Rozpocznij przewodnik';

  @override
  String get onboardingTitle => 'Przewodnik po grze';

  @override
  String onboardingProgress(int step, int count) {
    return 'Krok $step z $count';
  }

  @override
  String get onboardingExploreTitle => 'Czytaj mapę';

  @override
  String get onboardingExploreBody =>
      'Mapa pokazuje tylko informacje widoczne dla twojego gracza. Wybieraj heksy, aby sprawdzać teren, miasta i jednostki, a potem przesuwaj lub przybliżaj widok, planując kolejną akcję.';

  @override
  String get onboardingCommandTitle => 'Wydawaj precyzyjne polecenia';

  @override
  String get onboardingCommandBody =>
      'Dostępne cele i akcje pochodzą z silnika gry. Wybierz akcję, sprawdź podgląd i ją potwierdź; odrzucone lub nieaktualne polecenia nigdy nie zmieniają rozgrywki.';

  @override
  String get onboardingDevelopTitle => 'Buduj długoterminową przewagę';

  @override
  String get onboardingDevelopBody =>
      'Miasta, produkcja, badania, robotnicy, logistyka, artefakty i dyplomacja kształtują strategię. Ich panele pokazują wyłącznie akcje aktualnie dozwolone przez silnik.';

  @override
  String get onboardingContinueTitle => 'Wracaj do gry bez obaw';

  @override
  String get onboardingContinueBody =>
      'Przed wyjściem zapisz autorytatywny stan gry. Kontynuuj waliduje go w nowej sesji silnika, a Powtórka pozwala tylko odczytywać tę samą historię.';

  @override
  String get previousOnboardingStep => 'Wstecz';

  @override
  String get nextOnboardingStep => 'Dalej';

  @override
  String get skipOnboarding => 'Pomiń';

  @override
  String get finishOnboarding => 'Utwórz grę';

  @override
  String get newGameTitle => 'Utwórz grę lokalną';

  @override
  String get singlePlayerSetupTitle => 'Graj z komputerem';

  @override
  String get singlePlayerSetupIntro => 'Wybierz cywilizację i ustaw rozgrywkę.';

  @override
  String get hotseatSetupTitle => 'Graj w trybie hotseat';

  @override
  String get hotseatSetupIntro =>
      'Korzystajcie z jednego urządzenia. Widok każdego człowieka pozostaje ukryty do potwierdzenia przekazania tury.';

  @override
  String get chooseCivilizationTitle => 'Wybierz cywilizację';

  @override
  String get gameSetupTitle => 'Ustawienie rozgrywki';

  @override
  String get gamePaceTitle => 'Tempo gry';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 min',
      'normal90': '≈ 90 min',
      'long120': '≈ 120 min',
      'unlimited': 'Bez limitu',
      'other': 'Nieznane',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Tryb tur';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Tradycyjne',
      'simultaneous': 'Symultaniczne',
      'other': 'Nieznane',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Cywilizacje wykonują i rozliczają swoje tury kolejno.';

  @override
  String get turnModeSimultaneousDescription =>
      'Gracz i komputer działają w ramach tej samej tury, zanim silnik rozliczy jej wspólne fazy.';

  @override
  String get opponentsTitle => 'Przeciwnicy';

  @override
  String get opponentControlLabel => 'Sterowanie przeciwnikiem';

  @override
  String opponentNumberLabel(int number) {
    return 'Przeciwnik $number';
  }

  @override
  String get humanOpponent => 'Żywy gracz';

  @override
  String get aiOpponent => 'Komputer';

  @override
  String get mapSetupTitle => 'Mapa';

  @override
  String get mapSetupBody =>
      'Kompaktowa, ręcznie przygotowana mapa 7 × 7 do skupionego pojedynku dwóch cywilizacji.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players cywilizacje';
  }

  @override
  String get victoryPathsTitle => 'Drogi do zwycięstwa';

  @override
  String get victoryPathsBody =>
      'Podbój, dominacja, kultura i punkty są rozstrzygane przez silnik gry.';

  @override
  String get settlementToEmpireTitle => 'Od osady do imperium';

  @override
  String get settlementToEmpireBody =>
      'Eksploruj, zakładaj miasta, prowadź badania, twórz armie i buduj trwałą przewagę.';

  @override
  String get continueToSummary => 'Przejdź do podsumowania';

  @override
  String get gameSummaryTitle => 'Wyprawa gotowa';

  @override
  String get gameSummaryIntro =>
      'Sprawdź wszystkich lokalnych uczestników przed utworzeniem rozgrywki.';

  @override
  String get summaryModeLabel => 'Tryb';

  @override
  String get summaryTurnModeLabel => 'Tury';

  @override
  String get summaryCivilizationLabel => 'Twoja cywilizacja';

  @override
  String get summaryOpponentLabel => 'Przeciwnik';

  @override
  String get summaryMapLabel => 'Mapa';

  @override
  String get summaryFogLabel => 'Mgła wojny';

  @override
  String get summaryAiLabel => 'Profil komputera';

  @override
  String get changeSetup => 'Zmień ustawienia';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Gra jednoosobowa',
      'hotseat': 'Hotseat',
      'other': 'Gra lokalna',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Człowiek',
      'ai': 'Komputer',
      'other': 'Nieznane',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Włączona',
      'disabled': 'Wyłączona',
      'other': 'Nieznane',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Gracz 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Gracz $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Komputer $number';
  }

  @override
  String get scenarioLabel => 'Mapa';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Startowa',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Mapa lokalna',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Twój kraj';

  @override
  String get aiCountryLabel => 'Kraj AI';

  @override
  String get aiDifficultyLabel => 'Poziom trudności AI';

  @override
  String get aiPersonaLabel => 'Osobowość AI';

  @override
  String get fogOfWarLabel => 'Mgła wojny';

  @override
  String get startGame => 'Rozpocznij grę';

  @override
  String get startingGame => 'Uruchamianie gry';

  @override
  String get localGameStartFailed => 'Nie udało się uruchomić gry lokalnej.';

  @override
  String get saveGame => 'Zapisz grę';

  @override
  String get savingGame => 'Zapisywanie gry';

  @override
  String get gameSaved => 'Gra została zapisana';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Zapisywanie jest niedostępne dla tej sesji.',
      'exportFailed': 'Nie udało się wyeksportować stanu gry.',
      'writeFailed': 'Nie udało się zapisać pliku gry.',
      'other': 'Nie udało się zapisać gry.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Zapisane gry są niedostępne na tej platformie.',
      'missing': 'Nie znaleziono zapisanej gry.',
      'unreadable': 'Nie udało się odczytać zapisanej gry.',
      'incompatible':
          'Zapisana gra jest nieprawidłowa lub niezgodna z bieżącą grą.',
      'other': 'Nie udało się wznowić gry.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Wczytaj grę';

  @override
  String get loadGameEmpty => 'Nie znaleziono zapisanych gier.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Gra jednoosobowa · $scenario';
  }

  @override
  String get importSave => 'Importuj zapis';

  @override
  String get exportSave => 'Eksportuj';

  @override
  String get saveTransferUnavailable =>
      'Import i eksport zapisów są niedostępne na tej platformie.';

  @override
  String saveImportCompleted(String map) {
    return 'Zaimportowano mapę $map jako osobny zapis gry.';
  }

  @override
  String saveExportCompleted(String map) {
    return 'Wyeksportowano mapę $map.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Transfer zapisów jest niedostępny na tej platformie.',
      'unreadable': 'Nie udało się odczytać wybranego pliku zapisu.',
      'tooLarge': 'Wybrany plik zapisu przekracza limit 16 MiB.',
      'incompatible':
          'Wybrany zapis jest nieprawidłowy albo nie pasuje do zainstalowanej mapy, rulesetu lub wersji silnika.',
      'missing': 'Wybrany zapis gry już nie istnieje.',
      'writeFailed': 'Nie udało się zachować zaimportowanego zapisu.',
      'exportFailed': 'Nie udało się wyeksportować pliku zapisu.',
      'other': 'Nie udało się ukończyć transferu zapisu.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Powtórka';

  @override
  String get loadingReplay => 'Wczytywanie powtórki';

  @override
  String get replayUnavailable => 'Odtwarzanie powtórki jest niedostępne.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'Odtwarzanie powtórek jest niedostępne na tej platformie.',
      'missing': 'Nie znaleziono powtórki. Najpierw zapisz grę lokalną.',
      'unreadable': 'Nie udało się odczytać pliku powtórki.',
      'incompatible':
          'Powtórka jest nieprawidłowa lub niezgodna z bieżącą grą.',
      'seekFailed': 'Nie udało się wczytać wybranej klatki powtórki.',
      'other': 'Nie udało się otworzyć powtórki.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Mapa powtórki';

  @override
  String get replayControls => 'Sterowanie powtórką';

  @override
  String get playReplay => 'Odtwórz powtórkę';

  @override
  String get pauseReplay => 'Wstrzymaj powtórkę';

  @override
  String get saveAndExit => 'Zapisz i wyjdź';

  @override
  String get exitWithoutSaving => 'Wyjdź bez zapisywania';

  @override
  String get unsavedGameWarning =>
      'Jeśli wyjdziesz bez zapisywania, utracisz zmiany od ostatniego zapisu.';

  @override
  String get gameMenuTitle => 'Menu gry';

  @override
  String get mapLayersTitle => 'Warstwy mapy';

  @override
  String get backToMenu => 'Wróć do menu głównego';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position z $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return 'Szybkość $value×';
  }

  @override
  String get aiTurnRunning => 'Komputer wykonuje swoją turę.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed': 'Nie udało się ukończyć tury komputera.',
      'responseIncompatible':
          'Odpowiedź tury komputera jest niezgodna z tym klientem.',
      'incomplete': 'Komputer nie ukończył tury w bezpiecznym limicie komend.',
      'other': 'Nie udało się ukończyć tury komputera.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Gracz';

  @override
  String get defaultAiName => 'Komputer';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Polska',
      'ukraine': 'Ukraina',
      'germany': 'Niemcy',
      'france': 'Francja',
      'unitedKingdom': 'Wielka Brytania',
      'italy': 'Włochy',
      'spain': 'Hiszpania',
      'netherlands': 'Holandia',
      'sweden': 'Szwecja',
      'russia': 'Rosja',
      'unitedStates': 'Stany Zjednoczone',
      'canada': 'Kanada',
      'china': 'Chiny',
      'korea': 'Korea',
      'japan': 'Japonia',
      'portugal': 'Portugalia',
      'india': 'Indie',
      'brazil': 'Brazylia',
      'indonesia': 'Indonezja',
      'mexico': 'Meksyk',
      'turkey': 'Turcja',
      'saudiArabia': 'Arabia Saudyjska',
      'egypt': 'Egipt',
      'greece': 'Grecja',
      'other': 'Nieznany kraj',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Łatwy',
      'normal': 'Normalny',
      'hard': 'Trudny',
      'veryHard': 'Bardzo trudny',
      'other': 'Nieznany poziom',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Zrównoważona',
      'aggressive': 'Agresywna',
      'expansive': 'Ekspansywna',
      'economic': 'Gospodarcza',
      'scientific': 'Naukowa',
      'other': 'Nieznana osobowość',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Nieznana trasa';

  @override
  String get pageUnavailable => 'Strona niedostępna';

  @override
  String unknownRouteMessage(String location) {
    return 'Nieznana trasa: $location';
  }

  @override
  String get missingRouteLocation => '(brak)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Mapa $mapId, $cols na $rows heksów';
  }

  @override
  String get mapInputHint =>
      'WASD lub strzałki przesuwają kamerę, Enter wybiera, M włącza ruch, I pokazuje inspekcję, R zmienia widok mapy, nawiasy kwadratowe przechodzą między czynnościami, a spacja wybiera następną czynność lub kończy turę. Tab przenosi fokus między kontrolkami. Przytrzymaj pole, aby wybrać obiekt. Ruch z podglądu wykonasz przyciskiem Potwierdź; klawiaturą użyj Tab i Enter.';

  @override
  String locationOption(int index) {
    return 'Cel $index';
  }

  @override
  String get tileDetails => 'Szczegóły pola';

  @override
  String get unexploredTile => 'Niezbadane pole';

  @override
  String get turnNextUnit => 'Następna jednostka';

  @override
  String get turnChooseProduction => 'Wybierz produkcję';

  @override
  String get turnSelectUnit => 'Wybierz jednostkę';

  @override
  String get artifactOnMap => 'Na mapie';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: 'pozostało $remainingTurns tur',
      few: 'pozostały $remainingTurns tury',
      one: 'pozostała 1 tura',
    );
    return 'Wykopaliska · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Wymagane tury utrzymania: $holdTurns · Punkty zwycięstwa: $victoryPoints · Złoto na turę: $goldPerTurn';
  }

  @override
  String get noHexSelected => 'Nie wybrano heksa';

  @override
  String get mapViewModeTooltip => 'Zmień tryb widoku mapy';

  @override
  String get mapViewGraphicUnavailable =>
      'Widok graficzny jest niedostępny dla tej mapy.';

  @override
  String get mapViewModeGraphic => 'Graficzna';

  @override
  String get mapViewModeTiles => 'Kafelki';

  @override
  String get selectionTerrain => 'Teren';

  @override
  String unitLabel(String unitId) {
    return 'Jednostka $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Pola wycofania · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Pole wycofania · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Pokaż trasę wycofania o najniższym koszcie ruchu';

  @override
  String get withdrawalPreviewNext => 'Pokaż kolejną trasę wycofania';

  @override
  String get withdrawalPreviewFocus => 'Wyśrodkuj mapę na polu wycofania';

  @override
  String get withdrawalNoTile => 'Brak pola wycofania w tej turze';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'Brak wolnych, widocznych pól w zasięgu',
      'promise': 'Pola za blisko miast objętych obietnicą',
      'threat': 'Pola w zasięgu widocznych wrogów',
      'mixed': 'Pola za blisko miast lub w zasięgu wroga',
      'other': 'Brak bezpiecznych pól w zasięgu',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Znajdź dłuższą trasę';

  @override
  String get withdrawalFindingRoute => 'Sprawdzanie tras…';

  @override
  String get withdrawalNoRoute =>
      'Nie znaleziono trasy do pobliskich widocznych pól';

  @override
  String get withdrawalRouteFailed =>
      'Nie udało się sprawdzić tras. Spróbuj ponownie.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Proponowana trasa · niskie ryzyko',
      'tight': 'Proponowana trasa · bez zapasu czasu',
      'high': 'Proponowana trasa · wysokie ryzyko',
      'other': 'Proponowana trasa',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · wyjście ze strefy w turze $exitTurn · termin w turze $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Postój w zasięgu wroga w turze $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Gra porównuje do ośmiu pobliskich celów. Ocenia ryzyko złamania obietnicy na podstawie planowanych postojów i widocznych miast. Sytuacja może się zmienić przed dotarciem do celu.';

  @override
  String get withdrawalTileHelp =>
      'W tej turze możesz wycofać się na pola poza zasięgiem widocznych wrogów i dalej niż 2 pola od widocznych miast objętych obietnicami.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Cel w pobliżu miasta $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Postój w pobliżu miasta $city w turze $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'Od tury $turn trzymaj jednostkę dalej niż 2 pola od miasta.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Koszt trasy $totalCost · pozostało $remaining';
  }

  @override
  String get confirmMove => 'Potwierdź ruch';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tury',
      many: '$turns tur',
      few: '$turns tury',
      one: '1 tura',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Wybierz cel. Znaczniki pokazują zasięg w tej turze.';

  @override
  String get movingUnit => 'Przemieszczanie jednostki';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Akcje jednostki',
      'fortify': 'Ufortyfikuj',
      'skip': 'Pomiń',
      'cancel': 'Anuluj akcję',
      'executing': 'Wykonywanie akcji jednostki',
      'logisticsTitle': 'Logistyka',
      'logisticsLoading': 'Ładowanie opcji logistycznych',
      'logisticsEmpty': 'Brak dostępnych działań logistycznych.',
      'autoExplore': 'Automatyczna eksploracja',
      'merchantRoute': 'Przypisz szlak handlowy',
      'merchantTravel': 'Przenieś do miasta',
      'detachTroop': 'Odłącz oddział',
      'heal': 'Lecz',
      'stopHealing': 'Przerwij leczenie',
      'stopFortifying': 'Przerwij fortyfikację',
      'cancelAutoExplore': 'Przerwij eksplorację',
      'cancelAutoWork': 'Anuluj automatyczną pracę',
      'cancelExcavation': 'Przerwij wykopywanie artefaktu',
      'cancelAttack': 'Przerwij atak',
      'cancelWorkerBuild': 'Przerwij budowę ulepszenia',
      'endWorkerAssignment': 'Zakończ pracę',
      'cancelTradeRouteSelection': 'Przerwij wybór trasy handlowej',
      'cancelMerchantMoveToCity': 'Przerwij przejście do miasta',
      'cancelCommanderMerge': 'Przerwij dołączanie oddziałów',
      'cancelMove': 'Anuluj marsz',
      'other': 'Akcja jednostki',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'Nie udało się wykonać żądania akcji jednostki.',
      'responseIncompatible':
          'Odpowiedź akcji jednostki jest niezgodna z tym klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'stale': 'Stan gry uległ zmianie. Sprawdź jednostkę i spróbuj ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'unitUnavailable':
          'Ta jednostka nie jest już dostępna do wydawania rozkazów.',
      'unitBusy':
          'Ta jednostka jest zajęta i nie może teraz wykonać tej akcji.',
      'internal': 'Nie udało się zastosować akcji jednostki. Spróbuj ponownie.',
      'logisticsRequestFailed': 'Nie udało się wykonać żądania logistycznego.',
      'logisticsResponseIncompatible':
          'Odpowiedź logistyczna jest niezgodna z tym klientem.',
      'logisticsOptionUnavailable':
          'Ta opcja logistyczna nie jest już dostępna.',
      'combatFailureRequestFailed': 'Nie udało się wykonać żądania walki.',
      'combatFailureResponseIncompatible':
          'Odpowiedź walki jest niezgodna z tym klientem.',
      'combatFailureSessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'combatFailureTargetUnavailable':
          'Dla tego celu nie ma dostępnego podglądu ataku.',
      'combatFailureStaleRevision':
          'Stan gry uległ zmianie. Sprawdź go i spróbuj ponownie.',
      'combatFailureMatchFinished': 'Mecz już się zakończył.',
      'combatFailureAttackerNotFound':
          'Atakująca jednostka nie jest już dostępna.',
      'combatFailureAttackerNotControlled':
          'Atakująca jednostka nie należy do tego gracza.',
      'combatFailureAttackerUnavailable':
          'Atakująca jednostka jest niedostępna.',
      'combatFailureAttackerExhausted': 'Atakująca jednostka jest wyczerpana.',
      'combatFailureAttackerOutOfBounds':
          'Atakująca jednostka znajduje się poza mapą.',
      'combatFailureAttackerCannotAttack': 'Ta jednostka nie może atakować.',
      'combatFailureAttackTargetNotVisible': 'Cel nie jest widoczny.',
      'combatFailureAttackTargetOutOfBounds': 'Cel znajduje się poza mapą.',
      'combatFailureAttackTargetNotFound': 'W tym miejscu nie ma celu.',
      'combatFailureAttackTargetNotEnemy': 'Ten cel nie jest wrogiem.',
      'combatFailureAttackTargetProtectedByTreaty': 'Traktat chroni ten cel.',
      'combatFailureAttackTargetOutOfRange': 'Cel jest poza zasięgiem.',
      'combatFailureAttackCityHasNoHealth': 'Tego miasta nie można zaatakować.',
      'combatFailureTurnPlayerNotActive':
          'Ten gracz nie może teraz wykonać akcji.',
      'combatFailureStateRevisionOverflow':
          'Stan gry nie może zostać dalej zmieniony.',
      'combatFailureUnitDefinitionMissing':
          'Ta jednostka nie ma definicji walki.',
      'other': 'Nie udało się wykonać akcji jednostki.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'Nowe wydarzenia · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Podsumowanie tury $turn';
  }

  @override
  String completedTurnCount(int count) {
    return 'Zapisane wydarzenia · $count';
  }

  @override
  String get completedTurnEmpty => 'Brak zapisanych wydarzeń w tej turze.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Wycofanie do tury $turn';
  }

  @override
  String get turnActionForeignContact => 'Obca jednostka w zasięgu wzroku';

  @override
  String get turnActionAwaitingOrders => 'Czeka na rozkaz';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'TURA $turn',
      'progress': 'Gotowi: $submitted z $required',
      'other': 'TURA $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'Twoja tura',
      'statusFinished': 'Tura zakończona',
      'statusSubmitted': 'Tura zgłoszona',
      'statusWaiting': 'Oczekiwanie',
      'statusPendingAction': 'Wymagana akcja',
      'actionEnd': 'Zakończ turę',
      'actionSubmit': 'Zatwierdź turę',
      'actionSubmitting': 'Zatwierdzanie tury',
      'actionEnding': 'Kończenie tury',
      'outcomeConquest': 'Zwycięstwo przez podbój',
      'outcomeDomination': 'Zwycięstwo przez dominację',
      'outcomeCultural': 'Zwycięstwo kulturowe',
      'outcomeScore': 'Zwycięstwo punktowe',
      'outcomeResignation': 'Rozgrywka zakończona rezygnacją',
      'outcomeDraw': 'Remis',
      'outcomeOngoing': 'Rozgrywka trwa',
      'activityTitle': 'Aktywność',
      'activityArtifact': 'Aktywność artefaktu',
      'activityCity': 'Aktywność miasta',
      'activityResearch': 'Postęp badań',
      'activityObjective': 'Aktualizacja celu strategicznego',
      'activityOutcome': 'Zaktualizowano wynik rozgrywki',
      'activityCombat': 'Aktywność bojowa',
      'activityDiplomacy': 'Aktywność dyplomatyczna',
      'activityUnit': 'Aktywność jednostki',
      'activityTurn': 'Zaktualizowano turę',
      'activityWorker': 'Robotnik ukończył zadanie',
      'combatTitle': 'Walka',
      'combatLoading': 'Ładowanie podglądu walki',
      'combatTarget': 'Cel',
      'combatDistance': 'Dystans',
      'combatOutgoing': 'Zadawane obrażenia',
      'combatRetaliation': 'Obrażenia odwetowe',
      'combatNone': 'Brak',
      'combatCapture': 'Przejmij miasto',
      'combatDestroy': 'Zniszcz miasto',
      'combatConfirm': 'Potwierdź atak',
      'combatExecuting': 'Rozstrzyganie walki',
      'combatResolved': 'Walka rozstrzygnięta',
      'combatAttackerHp': 'Zdrowie atakującego',
      'combatDefenderHp': 'Zdrowie obrońcy',
      'combatEventUnitAttacked': 'Jednostka zaatakowana',
      'combatEventCityAttacked': 'Miasto zaatakowane',
      'combatEventCombatResolved': 'Walka rozstrzygnięta',
      'combatEventUnitGainedExperience': 'Jednostka zdobyła doświadczenie',
      'combatEventUnitKilled': 'Jednostka pokonana',
      'combatEventUnitRetreated': 'Jednostka wycofała się',
      'combatEventCityCaptured': 'Miasto przejęte',
      'combatEventCityDestroyed': 'Miasto zniszczone',
      'combatEventDiplomaticScoreChanged': 'Relacja dyplomatyczna zmieniona',
      'other': 'Aktywność w grze',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'Nie udało się wykonać żądania zakończenia tury.',
      'responseIncompatible': 'Odpowiedź tury jest niezgodna z tym klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'stale_revision':
          'Stan gry uległ zmianie. Sprawdź go i spróbuj ponownie.',
      'match_finished': 'Rozgrywka już się zakończyła.',
      'turn_player_not_controlled':
          'Ten gracz nie może zakończyć bieżącej tury.',
      'turn_player_not_active': 'Ten gracz nie jest aktywny.',
      'turn_scope_invalid': 'Zakres bieżącej tury jest nieprawidłowy.',
      'turn_processor_unsupported': 'Wymagany procesor tury jest niedostępny.',
      'turn_number_overflow': 'Nie można zapisać numeru następnej tury.',
      'state_revision_overflow': 'Nie można zwiększyć rewizji gry.',
      'other': 'Nie udało się zakończyć tury.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Wczytywanie mapy';

  @override
  String get mapLoadingFailed => 'Nie udało się wczytać mapy';

  @override
  String get mapUnavailable => 'Mapa jest niedostępna';

  @override
  String get mapAdapterUnavailable =>
      'Natywny adapter gry jest niedostępny na tej platformie.';

  @override
  String get mapClientIncompatible =>
      'Natywny adapter gry jest niezgodny z tym klientem.';

  @override
  String get mapLoadSuperseded => 'Nowsze żądanie mapy zastąpiło to żądanie.';

  @override
  String get mapLoadFailure => 'Nie udało się wczytać mapy.';

  @override
  String get movementRequestFailed => 'Nie udało się wykonać żądania ruchu.';

  @override
  String get movementResponseIncompatible =>
      'Odpowiedź ruchu jest niezgodna z tym klientem.';

  @override
  String get movementSessionUnavailable =>
      'Lokalna sesja gry jest niedostępna.';

  @override
  String get moveRejectedStale =>
      'Stan gry uległ zmianie. Sprawdź aktualną pozycję i spróbuj ponownie.';

  @override
  String get moveRejectedUnitUnavailable =>
      'Ta jednostka nie jest już dostępna do ruchu.';

  @override
  String get moveRejectedUnitBusy =>
      'Ta jednostka jest zajęta i nie może się teraz ruszyć.';

  @override
  String get moveRejectedTargetUnavailable =>
      'To pole docelowe jest niedostępne.';

  @override
  String get moveRejectedMovementInsufficient =>
      'Jednostka nie ma wystarczającej liczby punktów ruchu.';

  @override
  String get moveRejectedPathUnavailable =>
      'Brak dostępnej prawidłowej trasy do tego celu.';

  @override
  String get moveRejectedInternal =>
      'Nie udało się zastosować ruchu. Spróbuj ponownie.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get openSettings => 'Otwórz ustawienia';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get audioSettings => 'Dźwięk';

  @override
  String get cameraSettings => 'Kamera';

  @override
  String get cameraSensitivity => 'Czułość przybliżenia';

  @override
  String get animationSettings => 'Animacje';

  @override
  String get showUnitMovementAnimations => 'Pokazuj animacje ruchu jednostki';

  @override
  String get showUnitIdleAnimations => 'Pokazuj animacje bezczynności';

  @override
  String get showRouteAnimations => 'Pokazuj animacje wyznaczonej trasy';

  @override
  String get showCombatAnimations => 'Pokazuj animacje walki';

  @override
  String get cinematicCamera => 'Filmowa kamera';

  @override
  String get smoothCameraMovement => 'Płynny ruch kamery';

  @override
  String get mapSettings => 'Mapa';

  @override
  String get mapGrid => 'Obramowanie heksów';

  @override
  String get mapGridDescription => 'Pokazuj czarne obramowanie heksów mapy.';

  @override
  String get mapResourceIcons => 'Ikony zasobów';

  @override
  String get mapResourceIconsDescription =>
      'Pokazuj zasoby dostępne na heksach mapy.';

  @override
  String get mapTerrainIcons => 'Ikony terenu';

  @override
  String get mapTerrainIconsDescription =>
      'Pokazuj typy terenu przypisane do każdego heksu.';

  @override
  String get mapHeightBadges => 'Etykiety wysokości';

  @override
  String get mapHeightBadgesDescription =>
      'Pokazuj zapisaną wysokość wyniesionych heksów.';

  @override
  String get mapElevationWalls => 'Ściany wysokości';

  @override
  String get mapElevationWallsDescription =>
      'Pokazuj głębokość wyniesionych heksów zależną od sąsiadów.';

  @override
  String get accessibilitySettings => 'Dostępność';

  @override
  String get reducedMotion => 'Ogranicz ruch';

  @override
  String get reducedMotionDescription => 'Wyłącz zbędne animacje i przejścia.';

  @override
  String get highContrast => 'Wysoki kontrast';

  @override
  String get highContrastDescription =>
      'Zwiększ kontrast interfejsu aplikacji.';

  @override
  String get resetSettings => 'Przywróć domyślne';

  @override
  String get objectivesTitle => 'Cele strategiczne';

  @override
  String get openObjectives => 'Otwórz cele strategiczne';

  @override
  String get closeObjectives => 'Zamknij cele strategiczne';

  @override
  String get objectivesEmpty => 'Ta mapa nie ma celów.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Kontroluje: $player\nPostęp utrzymania: $turns / $required';
  }

  @override
  String get objectiveControlUnknown => 'Brak znanego kontrolującego';

  @override
  String get objectivesAuthoredRules =>
      'Zajmuj te miejsca i utrzymuj kontrolę przez wymaganą liczbę tur.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruiny',
      'strategicPass': 'Przełęcz strategiczna',
      'holySite': 'Święte miejsce',
      'legendaryResource': 'Legendarny zasób',
      'other': 'Cel strategiczny',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Rozgrywka zakończona';

  @override
  String outcomeWinner(String playerId) {
    return 'Zwycięzca: $playerId';
  }

  @override
  String get outcomeNoWinner => 'Brak zwycięzcy';

  @override
  String get outcomeFinalScore => 'Wynik końcowy';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId: $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Bilans miasta',
      'sources': 'Źródła plonów',
      'gross': 'Przed modyfikatorami',
      'net': 'Plony końcowe',
      'growth': 'Wzrost populacji',
      'storedFood': 'Zgromadzona żywność',
      'growthCost': 'Żywność potrzebna do wzrostu',
      'populationUpkeep': 'Utrzymanie populacji',
      'netFood': 'Nadwyżka żywności',
      'foodAfterBuildings': 'Żywność po wpływie budynków',
      'stabilityFoodBonus': 'Premia żywności ze stabilności',
      'foodDeposit': 'Żywność odkładana na turę',
      'growthHalted': 'Wzrost wstrzymany',
      'noGrowthEstimate': 'Brak wzrostu przy obecnym tempie',
      'estimateHint': 'Szacunek zakłada niezmienną ilość odkładanej żywności.',
      'science': 'Nauka na turę',
      'base': 'Nauka podstawowa',
      'buildings': 'Budynki',
      'specialization': 'Specjalizacja',
      'technology': 'Technologia',
      'capAdjustment': 'Korekta limitu nauki',
      'artifacts': 'Artefakty',
      'wonders': 'Cuda',
      'project': 'Aktywny projekt',
      'total': 'Suma',
      'cohesion': 'Spójność',
      'coreCity': 'Miasto rdzeniowe',
      'distance': 'Odległość od rdzenia',
      'connected': 'Połączone z miastem rdzeniowym',
      'disconnected': 'Odłączone od miasta rdzeniowego',
      'cohesionCost': 'Koszt spójności',
      'projectProduction': 'Przetwarzana produkcja',
      'projectOutput': 'Wynik projektu',
      'before': 'Bazowe',
      'adjustment': 'Korekta',
      'after': 'Netto',
      'growthStabilityShort': 'Niska stabilność',
      'growthFoodShort': 'Brak wzrostu',
      'growthStabilityHint':
          'Niska stabilność wstrzymuje odkładanie żywności. Zwiększ stabilność imperium, aby wznowić gromadzenie zapasów.',
      'growthFoodHint':
          'Do magazynu nie trafia żywność. Przydziel mieszkańców do pól, które dają więcej żywności.',
      'growthEstimateUnavailable': 'Brak prognozy wzrostu',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'Centrum miasta',
      'population': 'Praca populacji',
      'worker': 'Praca jednostek',
      'passiveImprovement': 'Pasywne ulepszenia',
      'artifact': 'Artefakty',
      'buildings': 'Budynki',
      'wonders': 'Cuda',
      'technology': 'Technologia',
      'specialization': 'Specjalizacja',
      'technologyGoldBonus': 'Premia złota z technologii',
      'wonderGoldBonus': 'Premia złota z cudów',
      'stability': 'Korekta stabilności',
      'wonderProductionBonus': 'Premia produkcji z cudów',
      'populationUpkeep': 'Utrzymanie populacji',
      'wealthProject': 'Projekt bogactwa',
      'roadConnection': 'Połączenie drogowe',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Wzrost za $turns tury przy tym tempie',
      many: 'Wzrost za $turns tur przy tym tempie',
      few: 'Wzrost za $turns tury przy tym tempie',
      one: 'Wzrost za 1 turę przy tym tempie',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Miasto',
      'foundingTitle': 'Załóż miasto',
      'loading': 'Ładowanie danych miasta',
      'owner': 'Właściciel',
      'unknownOwner': 'Nieznany właściciel',
      'completedStructures': 'Budynki i cuda',
      'noCompletedStructures': 'Brak ukończonych budynków i cudów.',
      'health': 'Zdrowie',
      'population': 'Populacja',
      'territory': 'Terytorium',
      'foundingSelection': 'Terytorium miasta',
      'foundingConfirm': 'Załóż miasto',
      'foundingCancel': 'Anuluj',
      'foundingLocked': 'Nie możesz teraz wydawać rozkazów.',
      'foundingIncomplete': 'Najpierw wybierz poprawne pola miasta.',
      'executing': 'Wykonywanie akcji miasta',
      'cityYield': 'Dochód',
      'food': 'Żywność',
      'production': 'Produkcja',
      'gold': 'Złoto',
      'defense': 'Obrona',
      'workedHexes': 'Pola robocze',
      'workedHexSelect': 'Zarządzaj polami roboczymi',
      'workedHexHint': 'Wybierz podświetlone kontrolowane pole na mapie.',
      'expansion': 'Preferowana ekspansja',
      'expansionSelect': 'Wybierz ekspansję',
      'expansionHint': 'Wybierz podświetlone pole ekspansji na mapie.',
      'managementCancel': 'Zakończ wybór na mapie',
      'pinned': 'Przypięte',
      'automatic': 'Automatyczne',
      'pinTiles':
          'Wybierz pole, aby je przypiąć. Wybierz je ponownie, aby je odpiąć.',
      'pinLimit': 'Odepnij jedno pole, aby przypisać inne.',
      'noTiles': 'Nie ma jeszcze pól do przydzielenia.',
      'finish': 'Gotowe',
      'perTurn': 'Na turę',
      'tilePinned': 'Przypięto pole',
      'tileUnpinned': 'Odpięto pole',
      'outputUnchanged': 'Bilans miasta bez zmian',
      'currentTileOutput':
          'Liczby na polach pokazują ich obecny wkład w bilans miasta.',
      'other': 'Miasto',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Nie udało się wykonać żądania miasta.',
      'responseIncompatible': 'Odpowiedź miasta jest niezgodna z tym klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision':
          'Stan gry uległ zmianie. Sprawdź miasto i spróbuj ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'cityFounderNotFound':
          'Jednostka zakładająca miasto nie jest już dostępna.',
      'cityFounderNotControlled':
          'Jednostka zakładająca miasto nie należy do tego gracza.',
      'cityFounderBusy': 'Jednostka zakładająca miasto jest zajęta.',
      'cityFounderInvalid': 'Ta jednostka nie może założyć miasta.',
      'cityFounderNoSettlers': 'Jednostka nie ma osadników.',
      'citySiteInvalid': 'W tym miejscu nie można założyć miasta.',
      'cityCenterOccupied': 'Centrum miasta jest zajęte.',
      'cityCenterClaimed': 'Centrum miasta jest już zajęte terytorialnie.',
      'cityCenterTooClose': 'Centrum miasta jest zbyt blisko innego miasta.',
      'cityControlledHexesInvalid':
          'Wybrane terytorium początkowe jest nieprawidłowe.',
      'cityNotFound': 'To miasto nie jest już dostępne.',
      'cityNotControlled': 'To miasto nie należy do tego gracza.',
      'workedHexUnavailable': 'To pole robocze jest niedostępne.',
      'workedHexLimitReached': 'Miasto osiągnęło limit pól roboczych.',
      'cityExpansionHexUnavailable': 'To pole ekspansji jest niedostępne.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać żądania miasta.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Robotnik',
      'loading': 'Ładowanie opcji robotnika',
      'empty': 'Brak dostępnych akcji robotnika.',
      'executing': 'Wykonywanie akcji robotnika',
      'buildCharges': 'Ładunki budowy',
      'progress': 'Postęp',
      'assigned': 'Przypisane pole',
      'openActions': 'Ulepsz pole',
      'closeActions': 'Anuluj wybór',
      'selectImprovement': 'Wybierz',
      'confirmImprovement': 'Potwierdź ulepszenie',
      'cancelJob': 'Anuluj budowę',
      'assign': 'Przypisz do pola',
      'cancelAssignment': 'Anuluj przypisanie',
      'buildRoad': 'Zbuduj drogę',
      'automate': 'Automatyzuj',
      'plannedWork': 'Zaplanowana praca',
      'recommended': 'Polecane',
      'selected': 'Wybrano',
      'blocked': 'Niedostępne',
      'noChange': 'Bez zmian w premiach pola',
      'other': 'Robotnik',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'Niedostępne na tym polu',
      'notControlled': 'Poza terytorium twoich miast',
      'cityCenter': 'Centrum miasta',
      'alreadyImproved': 'Pole już ulepszone',
      'requiresResearch': 'Wymagana technologia',
      'requiresTerrain': 'Nieodpowiedni teren',
      'requiresRiver': 'Wymagana rzeka',
      'requiresResource': 'Brak wymaganego surowca',
      'other': 'Niedostępne na tym polu',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Możliwe straty po odejściu wojska';

  @override
  String get roadRepairImpact => 'Efekt naprawy';

  @override
  String get roadImpactCities => 'Miasta z premią za połączenie';

  @override
  String get roadImpactUnits => 'Zaopatrywane jednostki';

  @override
  String get roadImpactEstimate =>
      'Szacunek uwzględnia tylko widoczne drogi i siły wroga. Mogą istnieć inne trasy.';

  @override
  String get roadImpactUnknown =>
      'Na podstawie widocznych dróg nie da się potwierdzić strat.';

  @override
  String roadDamageCount(int count) {
    return 'Uszkodzone drogi · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Pokaż uszkodzenie na polu $col, $row';
  }

  @override
  String get roadDamageHint =>
      'Bursztynowa przerwa oznacza uszkodzoną drogę. Wyślij tam robotnika, aby ją naprawić.';

  @override
  String get roadRepairFind => 'Zaplanuj naprawy';

  @override
  String get roadRepairPriorityArmy => 'Wojsko';

  @override
  String get repairPriorityShortage => 'Niedobory';

  @override
  String get repairRelievesShortage => 'Pomaga uzupełnić niedobór';

  @override
  String get roadRepairPriorityEconomy => 'Gospodarka';

  @override
  String get roadRepairUnavailable =>
      'Brak bezpiecznej trasy do miejsca naprawy. Sprawdź widoczność i pozycje wrogów.';

  @override
  String get roadRepairActive => 'Naprawy w toku';

  @override
  String get roadRepairStopped => 'Naprawa przerwana';

  @override
  String get roadRepairConfirm => 'Wyślij robotnika';

  @override
  String get roadRepairSafety =>
      'Robotnik pokonuje jedno pole na turę. Wykona naprawę w turze po dotarciu na miejsce. W razie zagrożenia przerwie zlecenie.';

  @override
  String get roadRepairCities => 'Przywrócone premie miast';

  @override
  String get roadRepairNow => 'W tej turze';

  @override
  String get roadRepairAllAssigned =>
      'Do każdego miejsca naprawy przydzielono już robotnika.';

  @override
  String get pillageImprovement => 'Splądruj ulepszenie';

  @override
  String get repairImprovement => 'Napraw ulepszenie';

  @override
  String get pillageImprovementEffect =>
      'Pole straci premię do czasu naprawy. Jeśli trwa tu wydobycie, zostanie wstrzymane. Straty miasta zależą od wykorzystania pola.';

  @override
  String get repairImprovementEffect =>
      'Naprawa przywróci premię pola bez zużycia ładunku budowy. Zysk miasta zależy od wykorzystania pola.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource na turę';
  }

  @override
  String get improvementDamageStatus => 'Splądrowane';

  @override
  String get pillagedImprovement =>
      'Splądrowane. Premia pola wróci, gdy robotnik naprawi ulepszenie.';

  @override
  String improvementDamageCount(int count) {
    return 'Uszkodzone ulepszenia · $count';
  }

  @override
  String get improvementDamageHint =>
      'Wyślij tam robotnika, by naprawić zniszczenia.';

  @override
  String get pillageRoad => 'Splądruj drogę';

  @override
  String get repairRoad => 'Napraw drogę';

  @override
  String get pillageRoadEffect =>
      'Do czasu naprawy ten odcinek przestanie przyspieszać ruch i dostarczać zaopatrzenie. Wróg może nadal korzystać z innych tras. Ulepszenia pola pozostaną nienaruszone.';

  @override
  String get repairRoadEffect =>
      'Ten odcinek znów przyspieszy ruch. Zaopatrzenie może wrócić, jeśli droga do twojego miasta będzie przejezdna.';

  @override
  String get workerRoadPlan => 'Zaplanuj drogę do miasta';

  @override
  String get workerRoadChoose => 'Wybierz cel';

  @override
  String get workerRoadConfirm => 'Rozpocznij budowę';

  @override
  String workerRoadSegments(int count) {
    return 'Nowe odcinki · $count';
  }

  @override
  String get workerRoadSafety =>
      'W razie zagrożenia robotnik przerwie pracę. Premia do zaopatrzenia nie uwzględnia limitu mapy.';

  @override
  String workerRoadActive(String city) {
    return 'Droga do miasta $city';
  }

  @override
  String get workerRoadHint =>
      'Zacznij w swoim mieście, obok niego lub na połączonej z nim drodze. Zbadaj bezpieczną trasę do drugiego miasta.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Nie udało się wykonać żądania robotnika.',
      'responseIncompatible': 'Odpowiedź robotnika jest niezgodna z klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision': 'Stan gry uległ zmianie. Sprawdź robotnika ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'workerNotFound': 'Robotnik nie jest już dostępny.',
      'workerNotControlled': 'Robotnik nie należy do tego gracza.',
      'workerUnavailable': 'Robotnik jest niedostępny.',
      'workerNoMovementPoints': 'Robotnik nie ma punktów ruchu.',
      'workerQueuedPathActive': 'Robotnik ma aktywny rozkaz ruchu.',
      'workerImprovementNotSelected': 'Najpierw wybierz ulepszenie.',
      'workerActionNotControlled':
          'Oczekująca akcja robotnika nie jest kontrolowana.',
      'workerImprovementUnavailable': 'To ulepszenie jest niedostępne.',
      'workerJobNotActive': 'Robotnik nie prowadzi budowy.',
      'workerAssignmentUnavailable':
          'Nie można przypisać robotnika do tego pola.',
      'workerAssignmentNotActive': 'Robotnik nie ma aktywnego przypisania.',
      'workerRoadUnavailable': 'Nie można tutaj zbudować drogi.',
      'roadConstructionExistingRoad': 'Na tym polu jest już droga.',
      'roadConstructionCity': 'Nie można budować drogi w centrum miasta.',
      'roadConstructionEnemyTerritory':
          'Nie można budować drogi na terenie wroga.',
      'roadConstructionImpassableTerrain':
          'Na tym terenie nie można zbudować drogi.',
      'workerAutomationNotActive': 'Automatyzacja robotnika nie jest aktywna.',
      'workerAutomationNoTarget': 'Automatyzacja nie znalazła celu.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać żądania robotnika.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'Koszt jednorazowy';

  @override
  String productionOilUpkeep(int amount) {
    return 'Co turę · $amount jedn. ropy';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Produkcja i zasoby',
      'loading': 'Ładowanie opcji produkcji',
      'executing': 'Aktualizacja produkcji miasta',
      'current': 'Bieżąca produkcja',
      'invested': 'Zainwestowano',
      'overflow': 'Nadwyżka',
      'resources': 'Zasoby strategiczne',
      'buildings': 'Budynki',
      'units': 'Jednostki',
      'projects': 'Projekty',
      'wonders': 'Cuda',
      'specializations': 'Specjalizacje',
      'rush': 'Przyspiesz produkcję',
      'cost': 'koszt',
      'requires': 'wymaga',
      'empty': 'Brak dostępnych opcji.',
      'choose': 'Wybierz cel produkcji tego miasta.',
      'ready': 'Gotowe do ukończenia',
      'spawnBlocked': 'Oczekiwanie na wolne pole',
      'noEstimate': 'Brak szacowanego czasu',
      'continuous': 'Projekt ciągły',
      'futureBuildings': 'Przyszłe budynki',
      'futureBuildingsHint': 'Odblokuj te budynki dzięki badaniom.',
      'completedBuildings': 'Ukończone budynki',
      'produce': 'Produkuj',
      'inProgress': 'W toku',
      'details': 'Szczegóły',
      'completed': 'Ukończono w tym mieście',
      'search': 'Szukaj produkcji',
      'clearSearch': 'Wyczyść wyszukiwanie',
      'noSearchResults': 'Brak pasujących pozycji produkcji',
      'other': 'Produkcja',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Nie udało się wykonać żądania produkcji.',
      'responseIncompatible': 'Odpowiedź produkcji jest niezgodna z klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision': 'Miasto uległo zmianie. Sprawdź produkcję ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'cityNotFound': 'Miasto nie jest już dostępne.',
      'cityNotControlled': 'Miasto nie należy do tego gracza.',
      'buildingNotAvailable': 'Ten budynek jest niedostępny.',
      'unitProductionInvalidResourceOption':
          'Ta opcja zasobów jest nieprawidłowa.',
      'unitProductionNotAvailable': 'Ta jednostka jest niedostępna.',
      'unitProductionRequiresResource': 'Wybierz opcję zasobów.',
      'unitProductionMissingStrategicResource': 'Brakuje wymaganych zasobów.',
      'unitProductionRequiresCoast': 'Ta jednostka wymaga miasta nadbrzeżnego.',
      'unitSupplyLimitReached': 'Osiągnięto limit jednostek.',
      'wonderNotAvailable': 'Ten cud jest niedostępny.',
      'citySpecializationLocked': 'Ta specjalizacja jest zablokowana.',
      'citySpecializationUnchanged': 'Ta specjalizacja jest już aktywna.',
      'citySpecializationMissingBuilding': 'Brakuje wymaganego budynku.',
      'productionQueueEmpty': 'Kolejka produkcji jest pusta.',
      'projectCannotBeRushed': 'Nie można przyspieszyć projektu ciągłego.',
      'rushProductionUnavailable': 'Przyspieszenie produkcji jest niedostępne.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać żądania produkcji.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Artefakty świata',
      'executing': 'Wykonywanie akcji artefaktu',
      'startExcavation': 'Rozpocznij wykopaliska',
      'storeInCity': 'Umieść w mieście',
      'targetPlayer': 'Gracz docelowy',
      'onMap': 'Na mapie',
      'carried': 'Niesiony przez',
      'stored': 'Przechowywany w',
      'excavation': 'Wykopaliska',
      'turnsRemaining': 'pozostało tur',
      'excavateStep': 'Wykop',
      'carryStep': 'Przenieś',
      'storeStep': 'Złóż',
      'bonus': 'Premia w mieście',
      'distinct': 'Różne artefakty',
      'unknownUnit': 'Nieznana jednostka',
      'unknownCity': 'Nieznane miasto',
      'trade': 'Przekaż artefakt',
      'offeredGold': 'Dołącz złoto',
      'other': 'Artefakt',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Starożytna korona cesarska',
      'astronomersTablets': 'Tablice astronoma',
      'prophetMask': 'Maska proroka',
      'heroSword': 'Miecz bohatera',
      'merchantsSeal': 'Pieczęć kupca',
      'firstPeoplesChronicle': 'Kronika pierwszych ludów',
      'templeReliquary': 'Relikwiarz świątynny',
      'queensMirror': 'Lustro królowej',
      'other': 'Artefakt świata',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Symbol władzy dawnej dynastii.',
      'astronomersTablets': 'Starożytne mapy nieba wyryte w kamieniu.',
      'prophetMask': 'Obrzędowa maska dawnych wyroczni.',
      'heroSword': 'Oręż legendarnego dowódcy.',
      'merchantsSeal': 'Znak pierwszych gildii kupieckich.',
      'firstPeoplesChronicle': 'Kronika najstarszych osad i granic.',
      'templeReliquary': 'Święte naczynie z zaginionej świątyni.',
      'queensMirror':
          'Skarb przekazywany przez pokolenia na królewskim dworze.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 do obrony',
      'astronomersTablets': '+1 do nauki',
      'prophetMask': '+1 do złota',
      'heroSword': '+2 PD dla szkolonych tu jednostek',
      'merchantsSeal': '+2 do złota',
      'firstPeoplesChronicle': '+1 do żywności',
      'templeReliquary': '+1 do żywności i +1 do obrony',
      'queensMirror': '+1 do złota',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' i $gold szt. złota',
      zero: '',
    );
    return '$recipient od razu otrzyma „$artifact”$_temp0.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Niesiony przez: $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Przechowywany w: $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Nie udało się wykonać żądania artefaktu.',
      'responseIncompatible': 'Odpowiedź artefaktu jest niezgodna z klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision': 'Stan gry uległ zmianie. Sprawdź artefakt ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'unitNotFound': 'Jednostka nie jest już dostępna.',
      'unitNotControlled': 'Jednostka nie należy do tego gracza.',
      'unitUnavailable': 'Jednostka jest niedostępna.',
      'unitAlreadyCarryingArtifact': 'Jednostka już niesie artefakt.',
      'artifactNotFound': 'Artefakt nie jest już dostępny.',
      'unitNotCarryingArtifact': 'Jednostka nie niesie artefaktu.',
      'cityNotFound': 'Miasto nie jest już dostępne.',
      'cityNotControlled': 'Miasto nie należy do tego gracza.',
      'unitNotInCity': 'Jednostka nie znajduje się w tym mieście.',
      'cityArtifactSlotFull': 'Miejsce na artefakt w mieście jest zajęte.',
      'artifactTradeActorUnavailable':
          'Ten gracz nie może wymieniać artefaktów.',
      'artifactTradeTargetInvalid': 'Gracz docelowy jest nieprawidłowy.',
      'artifactTradeGoldInvalid': 'Oferta złota jest nieprawidłowa.',
      'artifactTradeBlockedByWar':
          'Wymiana artefaktów jest zablokowana przez wojnę.',
      'artifactTradeGoldUnavailable': 'Oferowane złoto jest niedostępne.',
      'offeredArtifactUnavailable': 'Oferowany artefakt jest niedostępny.',
      'targetArtifactSlotUnavailable':
          'Gracz docelowy nie ma miejsca na artefakt.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać żądania artefaktu.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Pokaż aktywne badanie';

  @override
  String get researchLocateSelection => 'Pokaż wybraną technologię';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Rekomendacje',
      'title': 'Badania',
      'open': 'Otwórz badania',
      'close': 'Zamknij badania',
      'loading': 'Ładowanie opcji badań',
      'retry': 'Ponów',
      'selecting': 'Wybieranie technologii',
      'selectionRequired': 'Wybierz technologię, aby kontynuować',
      'sciencePerTurn': 'Nauka na turę',
      'overflow': 'Zachowana nauka',
      'active': 'Aktywna technologia',
      'none': 'Brak',
      'cost': 'Koszt',
      'progress': 'Postęp',
      'boost': 'Rabat za premię',
      'prerequisites': 'Wymagania',
      'blockedBy': 'Blokowane przez',
      'unlocks': 'Odblokowuje',
      'choose': 'Wybierz',
      'tree': 'Drzewo technologii',
      'catalog': 'Katalog badań',
      'backToTree': 'Powrót do drzewa',
      'treeUnavailable': 'Diagram zależności jest niedostępny.',
      'other': 'Badania',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Zbadana',
      'active': 'Aktywna',
      'available': 'Dostępna',
      'lockedByPrerequisites': 'Wymaga wcześniejszych technologii',
      'lockedByTechnology': 'Zablokowana przez technologię',
      'other': 'Niedostępna',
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
      'requestFailed': 'Nie udało się wykonać żądania badań.',
      'responseIncompatible': 'Odpowiedź badań jest niezgodna z klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision': 'Stan badań uległ zmianie. Sprawdź opcje ponownie.',
      'technologyPlayerNotControlled': 'Ten gracz nie może wybrać badań.',
      'technologyNotAvailable': 'Ta technologia jest niedostępna.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać żądania badań.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Dyplomacja',
      'open': 'Otwórz dyplomację',
      'close': 'Zamknij dyplomację',
      'noContacts': 'Brak kontaktów',
      'compose': 'Nowa akcja',
      'target': 'Kontrahent',
      'action': 'Akcja',
      'send': 'Wyślij',
      'invalid': 'Sprawdź warunki formularza.',
      'pending': 'Wysyłanie akcji dyplomatycznej',
      'relations': 'Relacje',
      'proposals': 'Propozycje',
      'messages': 'Wiadomości prywatne',
      'agreements': 'Umowy zasobowe',
      'accept': 'Akceptuj',
      'reject': 'Odrzuć',
      'amount': 'Kwota',
      'goldPerTurn': 'Złoto na turę',
      'duration': 'Liczba tur',
      'resource': 'Zasób',
      'offered': 'Oferowany zasób',
      'requested': 'Żądany zasób',
      'topic': 'Temat',
      'other': 'Dyplomacja',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'Nie udało się wykonać akcji dyplomatycznej.',
      'responseIncompatible': 'Odpowiedź dyplomacji jest niezgodna z klientem.',
      'sessionUnavailable': 'Lokalna sesja gry jest niedostępna.',
      'staleRevision': 'Stan dyplomacji się zmienił. Sprawdź go ponownie.',
      'matchFinished': 'Rozgrywka już się zakończyła.',
      'diplomacyPlayerNotControlled':
          'Ten gracz nie może prowadzić dyplomacji.',
      'diplomacyTargetNotDiscovered': 'Ten kontrahent jest niedostępny.',
      'diplomacyProposalNotAllowed': 'Ta propozycja jest niedozwolona.',
      'diplomacyDuplicateProposal': 'Taka propozycja już istnieje.',
      'diplomacyProposalNotFound': 'Ta propozycja już nie istnieje.',
      'diplomacyProposalPaymentUnavailable':
          'Płatność propozycji jest niedostępna.',
      'diplomacyMessageCooldown': 'Podobną wiadomość wysłano zbyt niedawno.',
      'diplomacyDuplicateMessage': 'Taka wiadomość już istnieje.',
      'diplomacyMessageNotFound': 'Ta wiadomość już nie istnieje.',
      'diplomacyMessageUnavailable': 'Tej wiadomości nie można teraz użyć.',
      'diplomacyTruceActive': 'Obowiązuje rozejm.',
      'diplomacyWarAlreadyActive': 'Wojna już trwa.',
      'diplomacyInvalidGoldAmount': 'Kwota złota jest nieprawidłowa.',
      'diplomacyGoldGiftBlockedByRelation': 'Ta relacja blokuje dar złota.',
      'diplomacyGoldUnavailable': 'Wymagane złoto jest niedostępne.',
      'diplomacyGoldGiftUnavailable': 'Ten dar złota jest niedostępny.',
      'invalidResourceTradeTarget': 'Cel handlu zasobami jest nieprawidłowy.',
      'invalidResourceTradeResource': 'Wybrany zasób jest nieprawidłowy.',
      'invalidResourceTradeTerms': 'Warunki handlu zasobami są nieprawidłowe.',
      'resourceTradeBlockedByWar': 'Wojna blokuje ten handel zasobami.',
      'resourceTradeGoldUnavailable': 'Złoto dla handlu jest niedostępne.',
      'resourceTradeAlreadyActive': 'Taki handel zasobami już trwa.',
      'invalidResourceTradeAgreementId':
          'Identyfikator umowy jest nieprawidłowy.',
      'resourceTradeAgreementIdConflict': 'Identyfikator umowy jest zajęty.',
      'resourceTradeExportUnavailable': 'Eksport zasobu jest niedostępny.',
      'resourceTradeOfferUnavailable': 'Oferowany zasób jest niedostępny.',
      'resourceTradeRequestUnavailable': 'Żądany zasób jest niedostępny.',
      'stateRevisionOverflow': 'Stan gry nie może przejść dalej.',
      'other': 'Nie udało się wykonać akcji dyplomatycznej.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Gospodarstwo',
      'riverFarm': 'Gospodarstwo rzeczne',
      'mine': 'Kopalnia',
      'lumberMill': 'Tartak',
      'pasture': 'Pastwisko',
      'camp': 'Obóz',
      'quarry': 'Kamieniołom',
      'fishingBoats': 'Łodzie rybackie',
      'orchard': 'Sad',
      'plantation': 'Plantacja',
      'vineyard': 'Winnica',
      'tradingPost': 'Faktoria handlowa',
      'prospectorCamp': 'Obóz poszukiwaczy',
      'horseRanch': 'Stadnina',
      'pearlDivers': 'Poławiacze pereł',
      'coalShaft': 'Szyb węglowy',
      'oilWell': 'Szyb naftowy',
      'bauxiteMine': 'Kopalnia boksytu',
      'uraniumMine': 'Kopalnia uranu',
      'wheat': 'Pszenica',
      'fish': 'Ryby',
      'deer': 'Jelenie',
      'sheep': 'Owce',
      'rice': 'Ryż',
      'cow': 'Krowy',
      'apple': 'Jabłka',
      'banana': 'Banany',
      'citrus': 'Cytrusy',
      'gold': 'Złoto',
      'silver': 'Srebro',
      'gems': 'Klejnoty',
      'silk': 'Jedwab',
      'spices': 'Przyprawy',
      'cotton': 'Bawełna',
      'grapes': 'Winogrona',
      'ivory': 'Kość słoniowa',
      'pearls': 'Perły',
      'coffee': 'Kawa',
      'cocoa': 'Kakao',
      'tobacco': 'Tytoń',
      'sugar': 'Cukier',
      'iron': 'Żelazo',
      'coal': 'Węgiel',
      'oil': 'Ropa',
      'aluminium': 'Aluminium',
      'uranium': 'Uran',
      'horses': 'Konie',
      'marble': 'Marmur',
      'commander': 'Dowódca',
      'warrior': 'Wojownik',
      'archer': 'Łucznik',
      'settler': 'Osadnik',
      'worker': 'Robotnik',
      'merchant': 'Kupiec',
      'scout': 'Zwiadowca',
      'spearman': 'Włócznik',
      'cavalry': 'Kawaleria',
      'catapult': 'Katapulta',
      'heavyInfantry': 'Ciężka piechota',
      'fieldCannon': 'Działo polowe',
      'rifleman': 'Strzelec',
      'tank': 'Czołg',
      'scoutShip': 'Okręt zwiadowczy',
      'warship': 'Okręt wojenny',
      'reconPlane': 'Samolot rozpoznawczy',
      'building': 'Budynek',
      'improvement': 'Ulepszenie',
      'resourceVisibility': 'Widoczność zasobu',
      'unit': 'Jednostka',
      'wonder': 'Cud',
      'friendly': 'Przyjazne',
      'neutral': 'Neutralne',
      'hostile': 'Wrogie',
      'truce': 'Rozejm',
      'war': 'Wojna',
      'warning': 'Ostrzeżenie',
      'complaint': 'Skarga',
      'request': 'Prośba',
      'praise': 'Pochwała',
      'threat': 'Groźba',
      'cooperation': 'Współpraca',
      'troopsNearCities': 'Wojska w pobliżu miast',
      'citiesTooClose': 'Miasta zbyt blisko',
      'blockedRoutes': 'Zablokowane szlaki',
      'withdrawScouts': 'Wycofaj zwiadowców',
      'avoidEscalation': 'Unikaj eskalacji',
      'commonEnemy': 'Wspólny wróg',
      'expansionProvocation': 'Prowokacja ekspansją',
      'peacefulPraise': 'Pochwała pokoju',
      'conciliatory': 'Pojednawcza',
      'evasive': 'Wymijająca',
      'aggressive': 'Agresywna',
      'declareWar': 'Wypowiedz wojnę',
      'goldGift': 'Dar złota',
      'friendshipProposal': 'Propozycja przyjaźni',
      'truceProposal': 'Propozycja rozejmu',
      'message': 'Wiadomość',
      'resourceTrade': 'Handel zasobami',
      'resourceExchange': 'Wymiana zasobów',
      'granary': 'Spichlerz',
      'workshop': 'Warsztat',
      'industry': 'Przemysł',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Rolnictwo',
      'woodworking': 'Obróbka drewna',
      'mining': 'Górnictwo',
      'animalHusbandry': 'Hodowla zwierząt',
      'hunting': 'Łowiectwo',
      'fishing': 'Rybołówstwo',
      'craftsmanship': 'Rzemiosło',
      'trade': 'Handel',
      'storage': 'Magazynowanie',
      'waterEngineering': 'Inżynieria wodna',
      'stoneworking': 'Kamieniarstwo',
      'militaryOrganization': 'Organizacja wojskowa',
      'advancedTrade': 'Zaawansowany handel',
      'construction': 'Budownictwo',
      'navigation': 'Nawigacja',
      'irrigation': 'Irygacja',
      'banking': 'Bankowość',
      'engineering': 'Inżynieria',
      'metallurgy': 'Metalurgia',
      'horsebackRiding': 'Jeździectwo',
      'ironWorking': 'Obróbka żelaza',
      'coalMining': 'Górnictwo węgla',
      'machinery': 'Maszyny',
      'administration': 'Administracja',
      'logistics': 'Logistyka',
      'shipbuilding': 'Okrętownictwo',
      'tactics': 'Taktyka',
      'economy': 'Gospodarka',
      'urbanization': 'Urbanizacja',
      'fortifications': 'Fortyfikacje',
      'strategy': 'Strategia',
      'specialization': 'Specjalizacja',
      'writing': 'Pismo',
      'mathematics': 'Matematyka',
      'medicine': 'Medycyna',
      'civilService': 'Służba cywilna',
      'siegecraft': 'Sztuka oblężnicza',
      'cartography': 'Kartografia',
      'guilds': 'Cechy',
      'law': 'Prawo',
      'education': 'Edukacja',
      'urbanPlanning': 'Planowanie miejskie',
      'navalDoctrine': 'Doktryna morska',
      'steel': 'Stal',
      'bureaucracy': 'Biurokracja',
      'nationalism': 'Nacjonalizm',
      'scientificMethod': 'Metoda naukowa',
      'steamPower': 'Energia parowa',
      'electricity': 'Elektryczność',
      'combustion': 'Silnik spalinowy',
      'flight': 'Lotnictwo',
      'massProduction': 'Produkcja masowa',
      'radio': 'Radio',
      'nuclearPhysics': 'Fizyka jądrowa',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Wzrost',
      'industry': 'Przemysł',
      'commerce': 'Handel',
      'science': 'Nauka',
      'military': 'Wojsko',
      'wealth': 'Bogactwo',
      'research': 'Badania',
      'granary': 'Spichlerz',
      'waterMill': 'Młyn wodny',
      'workshop': 'Warsztat',
      'storehouse': 'Magazyn',
      'housing': 'Zabudowa mieszkaniowa',
      'merchantHall': 'Hala kupiecka',
      'stonemason': 'Zakład kamieniarski',
      'barracks': 'Koszary',
      'marketplace': 'Targowisko',
      'port': 'Port',
      'aqueduct': 'Akwedukt',
      'forge': 'Kuźnia',
      'stable': 'Stajnia',
      'bank': 'Bank',
      'buildersGuild': 'Cech budowniczych',
      'factory': 'Fabryka',
      'lighthouse': 'Latarnia morska',
      'trainingGrounds': 'Plac ćwiczeń',
      'townHall': 'Ratusz',
      'monument': 'Pomnik',
      'archive': 'Archiwum',
      'academy': 'Akademia',
      'university': 'Uniwersytet',
      'observatory': 'Obserwatorium',
      'laboratory': 'Laboratorium',
      'reactor': 'Reaktor',
      'courthouse': 'Sąd',
      'court': 'Dwór',
      'governorsOffice': 'Urząd gubernatora',
      'surveyorsOffice': 'Urząd geodetów',
      'planningOffice': 'Biuro planowania',
      'apothecary': 'Apteka',
      'publicBaths': 'Łaźnie publiczne',
      'hospital': 'Szpital',
      'ministries': 'Ministerstwa',
      'walls': 'Mury',
      'armory': 'Zbrojownia',
      'siegeWorkshop': 'Warsztat oblężniczy',
      'citadel': 'Cytadela',
      'warCollege': 'Akademia wojenna',
      'conscriptionOffice': 'Biuro poboru',
      'borderFort': 'Fort graniczny',
      'airfield': 'Lotnisko',
      'artisansGuild': 'Cech rzemieślników',
      'masterWorkshop': 'Warsztat mistrzowski',
      'steelworks': 'Huta stali',
      'railDepot': 'Zajezdnia kolejowa',
      'powerPlant': 'Elektrownia',
      'assemblyPlant': 'Montownia',
      'refinery': 'Rafineria',
      'mapRoom': 'Sala map',
      'shipyard': 'Stocznia',
      'dryDock': 'Suchy dok',
      'navalAcademy': 'Akademia morska',
      'harborCustoms': 'Urząd celny portu',
      'museum': 'Muzeum',
      'parliament': 'Parlament',
      'broadcastTower': 'Wieża nadawcza',
      'worldFairGrounds': 'Tereny wystawy światowej',
      'greatLibrary': 'Wielka Biblioteka',
      'hangingGardens': 'Wiszące Ogrody',
      'greatWall': 'Wielki Mur',
      'petra': 'Petra',
      'centralBank': 'Bank Centralny',
      'imperialUniversity': 'Uniwersytet Cesarski',
      'grandCathedral': 'Wielka Katedra',
      'motherFactory': 'Fabryka Matka',
      'nationalObservatory': 'Obserwatorium Narodowe',
      'svalbardSeedVault': 'Globalny Bank Nasion na Svalbardzie',
      'grandExposition': 'Wielka Wystawa',
      'other': 'Nieznana zawartość miasta',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Przyjaźń',
      'truce': 'Rozejm',
      'other': 'Nieznana propozycja',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Droga',
      'unitKilled': 'KO',
      'unitRetreated': 'Odwrót',
      'artifactExcavationStarted': 'Wykop',
      'artifactCarried': 'Artefakt przenoszony',
      'artifactStored': 'Artefakt w mieście',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'ŻYW',
      'production': 'PROD',
      'gold': 'ZŁ',
      'defense': 'DEF',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement => 'Kieruj kamerę na ruch mojej jednostki';

  @override
  String get followOwnUnitMovement => 'Śledź ruch mojej jednostki kamerą';

  @override
  String get focusForeignUnitMovement =>
      'Kieruj kamerę na ruch jednostki wroga';

  @override
  String get followForeignUnitMovement => 'Śledź ruch jednostki wroga kamerą';

  @override
  String get gameSoundsLabel => 'Dźwięki gry';

  @override
  String get soundVolumeLabel => 'Głośność dźwięków';

  @override
  String get gameMusicLabel => 'Muzyka w grze';

  @override
  String get musicVolumeLabel => 'Głośność muzyki';

  @override
  String get natureSoundsLabel => 'Odgłosy natury';

  @override
  String get natureVolumeLabel => 'Głośność natury';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Idealne pod miasto',
      'goodCitySite': 'Dobre pod miasto',
      'fertileField': 'Żyzne pole',
      'fertilePlains': 'Żyzna równina',
      'richPlain': 'Bogata równina',
      'strategicBorderland': 'Strategiczne pogranicze',
      'strategicField': 'Pole strategiczne',
      'defensivePosition': 'Pozycja obronna',
      'fertileForest': 'Żyzny las',
      'forestBackline': 'Leśne zaplecze',
      'forestForge': 'Leśna kuźnia',
      'wildLand': 'Dziki teren',
      'richWilds': 'Bogata dzicz',
      'exoticBackline': 'Egzotyczne zaplecze',
      'difficultStrategicTerrain': 'Trudny teren strategiczny',
      'highGround': 'Wysoka pozycja',
      'riverHills': 'Wzgórza nad rzeką',
      'industrialStronghold': 'Twierdza przemysłowa',
      'richHills': 'Bogate wzgórza',
      'barrenLand': 'Jałowy teren',
      'oasis': 'Oaza',
      'tradeOasis': 'Oaza handlowa',
      'desertDeposits': 'Pustynne złoża',
      'harshLand': 'Surowy teren',
      'coldPastures': 'Zimne pastwiska',
      'resourceOutpost': 'Surowcowa placówka',
      'hostileLand': 'Nieprzyjazny teren',
      'arcticDeposits': 'Arktyczne złoża',
      'coast': 'Wybrzeże',
      'fishingCoast': 'Rybackie wybrzeże',
      'richCoast': 'Bogate wybrzeże',
      'riverPort': 'Portowe ujście',
      'regionalPortHeart': 'Portowe serce regionu',
      'openSea': 'Otwarte morze',
      'naturalBarrier': 'Naturalna bariera',
      'promisingLand': 'Obiecujący teren',
      'weakLand': 'Słaby teren',
      'ordinaryLand': 'Zwykły teren',
      'mapTile': 'Pole mapy',
      'other': 'Pole mapy',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'Bardzo mocne miejsce pod osadę: żywność, wzrost i przestrzeń rozwoju są już w jednym pakiecie.',
      'goodCitySite':
          'Solidny teren pod centrum miasta, z dość dobrą bazą pod wczesny rozwój.',
      'fertileField':
          'Trawiaste pole nad rzeką, dobre pod żywność, populację i pracę robotnika.',
      'fertilePlains':
          'Otwarte równiny z rzeką, przydatne do zbalansowania żywności i produkcji.',
      'richPlain':
          'Wartościowe otwarte pole z luksusem albo handlem, warte objęcia granicami.',
      'strategicBorderland':
          'Dobry teren o znaczeniu strategicznym, przydatny zanim zajmie go rywal.',
      'strategicField':
          'Równinne pole powiązane z zasobem strategicznym lub presją na granicy.',
      'defensivePosition':
          'Teren wzmacniający kontrolę obronną i utrzymanie pobliskich podejść.',
      'fertileForest':
          'Las z dostępem do rzeki, łączący potencjał wzrostu z naturalną osłoną.',
      'forestBackline':
          'Bezpieczniejszy leśny heks, dobry pod zaplecze lub ulepszenia łowieckie.',
      'forestForge':
          'Las z zasobem przemysłowym, obiecujący pod produkcję po ulepszeniu.',
      'wildLand':
          'Gęsty i trudniejszy teren; opłaca się dopiero z jasnym planem robotnika lub ekspansji.',
      'richWilds':
          'Dziki teren z dość dobrą żyznością albo zasobami, wart ostrożnego rozwoju.',
      'exoticBackline':
          'Dżungla lub mokradła z wartością luksusową dla późniejszych granic i handlu.',
      'difficultStrategicTerrain':
          'Trudny teren z zasobem strategicznym; mocny później, niewygodny na starcie.',
      'highGround':
          'Wzgórza lepsze do obrony i kontroli mapy niż do szybkiego wzrostu.',
      'riverHills':
          'Wzgórza nad rzeką, łączące obronę z lepszym potencjałem ekonomicznym.',
      'industrialStronghold':
          'Wzgórza z zasobami przemysłowymi, mocny cel produkcyjny dla miasta.',
      'richHills':
          'Bogate wzgórza przydatne pod złoto albo ekspansję nastawioną na produkcję.',
      'barrenLand':
          'Suchy teren o małej wartości natychmiastowej, chyba że plan zmienią technologie lub granice.',
      'oasis':
          'Pustynia złagodzona rzeką, zmieniająca słabe pole w użyteczny heks wzrostu.',
      'tradeOasis':
          'Pustynna kieszeń handlowa, która może zyskać wartość po właściwym ulepszeniu.',
      'desertDeposits':
          'Słaby teren osadniczy ze złożem strategicznym ważniejszym w późniejszych erach.',
      'harshLand':
          'Zimny albo surowy teren z ograniczoną ekonomią i wolnym rozwojem na starcie.',
      'coldPastures':
          'Zimny teren z pastwiskową wartością wystarczającą dla miasta granicznego.',
      'resourceOutpost':
          'Odległy zimny teren wart zajęcia głównie przez chroniony zasób.',
      'hostileLand':
          'Nieprzyjazny teren o słabej wartości osadniczej i małym zwrocie na starcie.',
      'arcticDeposits':
          'Śnieżne złoża trudne w użyciu, ale ważne strategicznie.',
      'coast': 'Wybrzeże otwierające dostęp morski i elastyczny rozwój miasta.',
      'fishingCoast':
          'Wybrzeże z żywnością, dobry powód do pracy pola albo osady przy wodzie.',
      'richCoast':
          'Wybrzeże z luksusem lub handlem, warte włączenia do granic miasta.',
      'riverPort':
          'Ujście rzeki z wartością handlową i ruchową dla miasta nad wodą.',
      'regionalPortHeart':
          'Mocne centrum portowe, gdzie rzeka i zasoby nakładają się na siebie.',
      'openSea':
          'Woda przydatna dla statków i zwiadu, ale nie dla osadnictwa lądowego.',
      'naturalBarrier':
          'Blokujący teren, który kształtuje ruch i obronę bardziej niż ekonomię.',
      'promisingLand':
          'Ogólnie użyteczne pole z wartością, którą warto sprawdzić przed ruchem dalej.',
      'weakLand':
          'Nisko opłacalny teren, który rzadko zasługuje na wczesny czas robotnika.',
      'ordinaryLand':
          'Zwykłe pole bez wyraźnej przewagi, użyteczne gdy pasuje do planu miasta.',
      'mapTile':
          'Zwykłe pole mapy bez dość mocnych danych do jednoznacznej oceny.',
      'other':
          'Zwykłe pole mapy bez dość mocnych danych do jednoznacznej oceny.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Dobra lokacja pod rozwój',
      'defendHere': 'Dobra pozycja obronna',
      'exploitEconomy': 'Warto eksploatować',
      'avoid': 'Lepiej ominąć bez planu',
      'neutral': 'Sprawdź przed ruchem',
      'other': 'Sprawdź przed ruchem',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'Jeśli granice są wolne, rozważ założenie miasta albo skierowanie tu osadnika.',
      'defendHere':
          'Użyj jako punktu oparcia dla jednostek, granic lub obrony pobliskiego miasta.',
      'exploitEconomy':
          'Warto objąć granicami i wysłać robotnika, gdy miasto może skorzystać z yieldu.',
      'avoid':
          'Na początku pomiń, chyba że zasób, trasa albo potrzeba militarna zmienia ocenę.',
      'neutral':
          'Odkryj sąsiednie pola i porównaj zasoby, zanim poświęcisz ruch lub robotnika.',
      'other':
          'Odkryj sąsiednie pola i porównaj zasoby, zanim poświęcisz ruch lub robotnika.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Inspekcja heksu',
      'close': 'Zamknij inspekcję',
      'loading': 'Odczytywanie heksu…',
      'requestFailed': 'Nie udało się odczytać heksu. Spróbuj ponownie.',
      'responseIncompatible': 'Odpowiedź inspekcji heksu jest niezgodna.',
      'sessionUnavailable': 'Sesja gry jest niedostępna.',
      'description': 'Opis',
      'terrain': 'Teren',
      'resources': 'Zasoby',
      'none': 'Brak',
      'height': 'Wysokość',
      'improvements': 'Możliwe ulepszenia',
      'noImprovements': 'Brak pasujących ulepszeń.',
      'fromStart': 'Dostępne od początku',
      'unlocked': 'Technologia odkryta',
      'locked': 'Wymagana technologia',
      'riverBonus': 'Premia rzeki',
      'defenseBonus': 'Teren obronny',
      'outsideCity': 'Poza granicami kontrolowanego miasta',
      'cityCenter': 'Centrum miasta',
      'alreadyImproved': 'Ten heks jest już ulepszony',
      'objective': 'Cel mapy',
      'other': 'Inspekcja heksu',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Pracuje dla miasta $city';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    return 'Czas budowy: $turns tur';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Ocean',
      'coast': 'Wybrzeże',
      'lake': 'Jezioro',
      'plains': 'Równiny',
      'grassland': 'Łąki',
      'desert': 'Pustynia',
      'tundra': 'Tundra',
      'snow': 'Śnieg',
      'mountain': 'Góra',
      'hills': 'Wzgórza',
      'wetlands': 'Mokradła',
      'jungle': 'Dżungla',
      'forest': 'Las',
      'river': 'Rzeka',
      'other': 'Równiny',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Gamepad';

  @override
  String get gamepadEnabled => 'Wejście gamepada';

  @override
  String get gamepadDeadzone => 'Martwa strefa gamepada';

  @override
  String get gamepadCameraSensitivity => 'Czułość kamery gamepada';

  @override
  String get gamepadInvertCameraY => 'Odwróć oś Y kamery gamepada';

  @override
  String get gamepadButtonBindings => 'Przypisania przycisków';

  @override
  String get gamepadAxisBindings => 'Przypisania osi';

  @override
  String get gamepadResetBindings => 'Przywróć przypisania';

  @override
  String get gamepadUnassigned => 'Bez przypisania';

  @override
  String gamepadAssignedTo(String action) {
    return 'Przypisano do: $action';
  }

  @override
  String get gamepadActionConfirm => 'Potwierdź';

  @override
  String get gamepadActionCancel => 'Anuluj';

  @override
  String get gamepadActionMoveMode => 'Tryb ruchu';

  @override
  String get gamepadActionInspect => 'Inspekcja pola';

  @override
  String get gamepadActionHudPrevious => 'Poprzednia sekcja HUD';

  @override
  String get gamepadActionHudNext => 'Następna sekcja HUD';

  @override
  String get gamepadActionPrevious => 'Poprzednie oczekujące działanie';

  @override
  String get gamepadActionNext => 'Następne oczekujące działanie';

  @override
  String get gamepadActionPrimary => 'Główna akcja';

  @override
  String get gamepadActionUp => 'D-pad w górę';

  @override
  String get gamepadActionDown => 'D-pad w dół';

  @override
  String get gamepadActionLeft => 'D-pad w lewo';

  @override
  String get gamepadActionRight => 'D-pad w prawo';

  @override
  String get gamepadActionZoomIn => 'Przybliż';

  @override
  String get gamepadActionZoomOut => 'Oddal';

  @override
  String get gamepadActionCursorX => 'Kursor X';

  @override
  String get gamepadActionCursorY => 'Kursor Y';

  @override
  String get gamepadActionCameraX => 'Kamera X';

  @override
  String get gamepadActionCameraY => 'Kamera Y';

  @override
  String get gamepadControlHome => 'Home';

  @override
  String get gamepadControlTouchpad => 'Panel dotykowy';

  @override
  String get gamepadControlLeftStickX => 'Lewy drążek X';

  @override
  String get gamepadControlLeftStickY => 'Lewy drążek Y';

  @override
  String get gamepadControlRightStickX => 'Prawy drążek X';

  @override
  String get gamepadControlRightStickY => 'Prawy drążek Y';

  @override
  String get gamepadControlLeftTrigger => 'Lewy trigger (LT)';

  @override
  String get gamepadControlRightTrigger => 'Prawy trigger (RT)';

  @override
  String get keyboardSettings => 'Klawiatura';

  @override
  String get keyboardScope =>
      'Skróty mapy działają, gdy mapa ma fokus klawiatury. Kliknij mapę, aby przywrócić jej fokus.';

  @override
  String get keyboardPanKeys => 'W / A / S / D lub strzałki';

  @override
  String get keyboardPan => 'Przesuń kamerę';

  @override
  String get keyboardSelect =>
      'Wybierz heks pod kursorem lub bieżące zaznaczenie';

  @override
  String get keyboardMove =>
      'Włącz lub wyłącz wskazywanie celu ruchu zaznaczonej jednostki';

  @override
  String get keyboardInspect =>
      'Sprawdź heks pod kursorem, zaznaczony heks lub środek widoku';

  @override
  String get keyboardMapMode =>
      'Przełącz widok mapy między graficznym a kafelkowym';

  @override
  String get keyboardPending => 'Poprzednia / następna czynność w turze';

  @override
  String get keyboardSpace => 'Spacja';

  @override
  String get keyboardPrimary =>
      'Przejdź do następnej czynności; zakończ turę, gdy nie ma już żadnej';

  @override
  String get keyboardCancel =>
      'Zamknij aktywny panel lub anuluj bieżącą interakcję';

  @override
  String get keyboardFocus => 'Przejdź do następnej / poprzedniej kontrolki';

  @override
  String get textSize => 'Wielkość tekstu';

  @override
  String get textSizeDescription =>
      'Powiększenie stosowane dodatkowo do wielkości tekstu ustawionej w systemie.';

  @override
  String get textScaleStandard => 'Standardowy (100%)';

  @override
  String get textScaleLarge => 'Duży (115%)';

  @override
  String get textScaleExtraLarge => 'Bardzo duży (130%)';

  @override
  String get languageSettings => 'Język';

  @override
  String get languageSystem => 'Język systemowy';

  @override
  String get windowSettingsTitle => 'Okno';

  @override
  String get windowModeFullscreen => 'Pełny ekran';

  @override
  String get windowModeWindowed => 'W oknie';

  @override
  String get windowSettingsBusy => 'Zmienianie trybu okna…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load': 'Nie udało się wczytać ustawień okna. Wybrano tryb domyślny.',
      'apply': 'Nie udało się zmienić trybu okna. Spróbuj wybrać go ponownie.',
      'save':
          'Nie udało się zapisać ustawienia okna. Spróbuj wybrać tryb ponownie.',
      'restore':
          'Nie udało się przywrócić poprzedniego trybu okna. Wybierz tryb ponownie.',
      'other': 'Nie udało się zakończyć operacji okna.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automatyzacja';

  @override
  String get advanceActions => 'Przechodź do następnej czynności';

  @override
  String get advanceActionsDescription =>
      'Po wykonaniu czynności wybierz następną jednostkę, miasto lub badanie wymagające uwagi.';

  @override
  String get automaticEndTurn => 'Kończ tury automatycznie';

  @override
  String get automaticEndTurnDescription =>
      'Zakończ turę, gdy nie ma już czynności do wykonania. Ręczny wybór i otwarte panele wstrzymują automatyzację.';

  @override
  String get performanceSettings => 'Wydajność';

  @override
  String get showFps => 'Pokaż FPS';

  @override
  String get showFpsDescription =>
      'Pokazuj liczbę klatek na sekundę w całej aplikacji.';

  @override
  String get showMapZoom => 'Pokaż zbliżenie mapy';

  @override
  String get showMapZoomDescription =>
      'Pokazuj bieżące powiększenie podczas wyświetlania mapy.';

  @override
  String get aiSettings => 'AI';

  @override
  String get aiBatterySaver => 'Oszczędzanie baterii AI';

  @override
  String get aiBatterySaverDescription =>
      'Ogranicza wyszukiwanie taktyczne podczas lokalnych tur AI.';

  @override
  String get mapAppearanceSettings => 'Wygląd mapy';

  @override
  String get mapMarkingsSettings => 'Oznaczenia mapy';

  @override
  String get preferredMapViewMode => 'Domyślny widok mapy';

  @override
  String get preferredMapViewModeDescription =>
      'Używany przy otwieraniu gry lub powtórki.';

  @override
  String get mapCitySites => 'Miejsca pod miasta';

  @override
  String get mapCitySitesDescription =>
      'Pokazuj potencjalne miejsca pod miasta na odkrytym terenie.';

  @override
  String get mapCityGrowth => 'Rozwój miast';

  @override
  String get mapCityGrowthDescription =>
      'Pokazuj odkryte pola poza terytorium znanych miast.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}T';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Włączone',
      'gold': 'Złoto',
      'science': 'Nauka',
      'stability': 'Stabilność',
      'resources': 'Zasoby',
      'victory': 'Zwycięstwo',
      'turn': 'Tura',
      'close': 'Zamknij szczegóły',
      'treasury': 'Skarbiec',
      'income': 'Przychód',
      'cityIncome': 'Przychód miast',
      'projectIncome': 'Przychód projektów',
      'upkeep': 'Utrzymanie jednostek',
      'netPerTurn': 'Na turę',
      'freeUnits': 'Darmowe jednostki',
      'paidUnits': 'Płatne jednostki',
      'nextWorker': 'Utrzymanie następnego robotnika',
      'activeResearch': 'Aktywne badanie',
      'overflow': 'Zgromadzona nauka',
      'sources': 'Źródła',
      'baseOrder': 'Porządek bazowy',
      'buildings': 'Budynki',
      'luxuries': 'Dobra luksusowe',
      'technologies': 'Technologie',
      'artifacts': 'Artefakty',
      'wonders': 'Cuda',
      'cities': 'Miasta',
      'population': 'Populacja',
      'cohesion': 'Spójność',
      'conqueredCities': 'Podbite miasta',
      'warWeariness': 'Zmęczenie wojną',
      'hegemony': 'Podatek hegemonii',
      'relativeStanding': 'Pozycja względna',
      'totalSources': 'Suma źródeł',
      'totalCosts': 'Suma kosztów',
      'stockpile': 'Zapasy',
      'output': 'Produkcja na turę',
      'empty': 'Brak źródeł',
      'score': 'Wynik',
      'conquest': 'Podbój',
      'domination': 'Dominacja',
      'culture': 'Kultura',
      'holdTurns': 'Tury utrzymania',
      'remainingTurns': 'Pozostałe tury',
      'turnLimit': 'Limit tur',
      'submitted': 'Zatwierdzono',
      'required': 'Wymagane zatwierdzenia',
      'content': 'Dobrobyt',
      'stable': 'Stabilne',
      'strained': 'Napięcie',
      'unrest': 'Niepokoje',
      'warning': 'Ostrzeżenie',
      'negativeBalance': 'Skarbiec ma ujemne saldo.',
      'deficitWithinThreeTurns':
          'Przy obecnym dochodzie skarbiec będzie miał ujemne saldo w ciągu trzech tur.',
      'shortage': 'Brakuje zasobów dla odblokowanych jednostek',
      'victoryCritical': 'Zbliża się rozstrzygnięcie warunku zwycięstwa.',
      'leader': 'Lider',
      'noVictory': 'Brak warunku zwycięstwa',
      'goalCompact': 'Cel',
      'scoreCapCompact': 'LIMIT',
      'summary': 'Podsumowanie',
      'projects': 'Projekty',
      'wealth': 'Bogactwo',
      'scienceTitle': 'Nauka i badania',
      'scienceRate': 'Nauka / turę',
      'band': 'Obecny stan',
      'netStability': 'Stabilność netto',
      'costs': 'Koszty',
      'empireSize': 'Rozmiar imperium',
      'frontier': 'Spójność pogranicza',
      'hegemonyPressure': 'Presja hegemonii',
      'other': 'Zasoby',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Zapis automatyczny';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Gracze',
      'active': 'Aktywny',
      'finished': 'Tura zakończona',
      'submitted': 'Zatwierdzono',
      'waiting': 'Oczekiwanie',
      'ended': 'Mecz zakończony',
      'privateStatus': 'Status tury jest prywatny',
      'noContact': 'Brak kontaktu dyplomatycznego',
      'other': 'Gracze',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Zakończone mecze Online',
      'loading': 'Ładowanie historii meczów',
      'empty': 'Nie ma jeszcze zakończonych meczów.',
      'failed': 'Nie udało się wczytać historii. Spróbuj odświeżyć.',
      'refresh': 'Odśwież',
      'previous': 'Poprzednia strona',
      'next': 'Następna strona',
      'turn': 'Ostatnia tura',
      'won': 'Wygrana',
      'lost': 'Przegrana',
      'resigned': 'Zrezygnowano z meczu',
      'removed': 'Usunięto Cię z meczu',
      'other': 'Zakończone mecze Online',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Twój profil',
      'description': 'Zmiana nazwy zachowuje konto i mecze multiplayer.',
      'save': 'Zapisz nazwę',
      'saved': 'Nazwa została zapisana.',
      'taken': 'Ta nazwa jest już zajęta.',
      'changed': 'Konto uległo zmianie. Wczytaj profil ponownie.',
      'other': 'Twój profil',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Odkryto technologię';

  @override
  String get showResearchDiscoveries => 'Pokazuj odkrycia technologii';

  @override
  String get researchDiscoverySuppress => 'Nie pokazuj więcej';

  @override
  String get researchDiscoveryMinimize => 'Minimalizuj';

  @override
  String get researchDiscoveryRestore => 'Przywróć odkrycie';

  @override
  String get researchDiscoveryContinue => 'OK';

  @override
  String researchRecommendationRank(int rank) {
    return 'Rekomendacja $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Przewidywana liczba tur: $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Aktywna premia obniża koszt badań.',
      'workerYields': 'Nowe ulepszenia zwiększają dochód z pól z zasobami.',
      'unlocks': 'Odblokujesz nowe możliwości.',
      'effects': 'Stała premia obejmuje całą gospodarkę.',
      'nearCompletion': 'Badania wkrótce się zakończą.',
      'other': 'Rekomendacje',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Otwiera podstawową ścieżkę wzrostu. Farmy i farmy rzeczne pozwalają szybciej zwiększać populację oraz stabilizują pierwsze miasto.',
      'woodworking':
          'Rozwija produkcyjną stronę górnictwa. Tartaki zmieniają lasy w źródło produkcji bez wchodzenia głęboko w metalurgię.',
      'mining':
          'Otwiera ścieżkę przemysłu i infrastruktury. Kopalnie są pierwszym dużym skokiem produkcji miasta.',
      'animalHusbandry':
          'Wzmacnia rozwój przez zasoby zwierzęce. Pastwiska budują gospodarkę żywnościową i przygotowują drogę do jazdy konnej.',
      'hunting':
          'Otwiera militarną i eksploracyjną gałąź. Daje obozy oraz pierwszą jednostkę dystansową do produkcji w mieście.',
      'fishing':
          'Rozwija miasta przy wodzie. Łodzie rybackie pomagają coastal city szybciej rosnąć i przygotowują drogę do portu.',
      'craftsmanship':
          'Pierwszy miejski upgrade produkcji. Warsztat sprawia, że kolejne budynki i jednostki nie blokują kolejki na zbyt długo.',
      'trade':
          'Pierwszy krok w ekonomii złota. Hala kupiecka daje miastu prosty payoff finansowy po wyborze gałęzi wzrostu.',
      'storage':
          'Stabilizuje wzrost miasta. Magazynowanie pomaga utrzymać tempo żywności i zmniejsza ryzyko przestojów rozwoju.',
      'waterEngineering':
          'Rozbudowuje wodną ścieżkę wzrostu. Młyn wodny nagradza miasta kontrolujące rzeki.',
      'stoneworking':
          'Łączy produkcję i obronę. Kamieniołomy oraz kamieniarz wzmacniają miasta w gałęzi infrastruktury.',
      'militaryOrganization':
          'Buduje pierwszy militarny rdzeń miasta. Koszary wzmacniają produkcję i obronę, zanim pojawią się późniejsze premie armii.',
      'advancedTrade':
          'Rozwija ekonomię po handlu. Targowisko jest mocniejszym budynkiem złota i przygotowuje ścieżkę do bankowości.',
      'construction':
          'Poszerza terytorium i dojrzewanie miasta. Mieszkania zwiększają kontrolę pól i prowadzą do administracji oraz inżynierii.',
      'navigation':
          'Otwiera miejski payoff dla wybrzeża. Port wymaga dostępu do coast/ocean i nagradza miasta nad wodą żywnością oraz złotem.',
      'irrigation':
          'Specjalizacja wodnego wzrostu. Akwedukt daje mocny food bonus i dodatkową kontrolę terytorium.',
      'banking':
          'Specjalizacja gałęzi handlu. Bank zamienia wcześniejsze targi w silny przychód miasta i odblokowuje dalszą gospodarkę.',
      'engineering':
          'Specjalizacja budowlana. Gildia budowniczych przyspiesza produkcję i zwiększa limit kontrolowanych pól.',
      'metallurgy':
          'Mocny payoff przemysłowy po kamieniarstwie. Kuźnia podnosi produkcję i przygotowuje ścieżkę do żelaza oraz węgla.',
      'horsebackRiding':
          'Technologia łącząca wzrost i wojsko. Stajnia wspiera miasta, które wcześniej inwestowały w zwierzęta i łowiectwo.',
      'ironWorking':
          'Przemysłowy efekt zasobów. Każde kontrolowane żelazo zwiększa produkcję miasta.',
      'coalMining':
          'Późniejszy efekt zasobów przemysłowych. Kontrolowany węgiel zwiększa produkcję miasta i wspiera ścieżkę fabryki.',
      'machinery':
          'Późny payoff infrastruktury. Fabryka daje duży wzrost produkcji dla miast, które weszły w inżynierię.',
      'administration':
          'Łączy infrastrukturę z ekonomią. Ratusz i pomnik wzmacniają dojrzałe miasta oraz prowadzą do urbanizacji.',
      'logistics':
          'Przyspiesza produkcję jednostek. To główna technologia dla gracza, który chce częściej wystawiać armię z miast.',
      'shipbuilding':
          'Rozwija coastal/exploration subbranch. Latarnia morska wymaga dostępu do wybrzeża i wzmacnia miasta nad wodą.',
      'tactics':
          'Militarna specjalizacja miasta. Plac ćwiczeń dodaje obronę i produkcję dla ośrodków wojskowych.',
      'economy':
          'Systemowy payoff za bankowość. Zwiększa złoto generowane przez ekonomię miast.',
      'urbanization':
          'Końcowy kierunek rozwoju dużych miast. Zwiększa limit populacji, gdy system populacji zacznie używać twardych limitów.',
      'fortifications':
          'Wzmacnia obronę miast. Daje defensywny bonus gospodarce miasta, a pełne znaczenie wzrośnie po rozbudowie walki i oblężeń.',
      'strategy':
          'Końcowy kierunek wojskowy. Wzmacnia skuteczność armii jako late-game payoff po logistyce.',
      'specialization':
          'Końcowy payoff civic/economy. Odblokowuje specjalizacje miast, dodaje naukę miastom i pomaga domykać późne technologie w dłuższej partii.',
      'writing':
          'Pierwszy krok do nauki, prawa i administracji. Archiwum daje miastu trwałą podstawę badań.',
      'mathematics':
          'Łączy naukę z planowaniem terytorium. Urząd mierniczy pomaga miastom lepiej kontrolować granice.',
      'medicine':
          'Rozwija zdrowie i długoterminowy wzrost dużych miast przez apteki, łaźnie i szpitale.',
      'civilService':
          'Usprawnia zarządzanie dużym imperium i odblokowuje sądy stabilizujące miasta.',
      'siegecraft':
          'Otwiera oblężenia. Katapulty i warsztaty oblężnicze przełamują miasta-fortece.',
      'cartography':
          'Rozwija eksplorację, mapy i wybrzeże. Daje salę map oraz pierwsze okręty zwiadowcze.',
      'guilds':
          'Daje miastom produkcyjnym etap między warsztatem a przemysłem.',
      'law':
          'Wprowadza porządek, polityki i cywilne zarządzanie przez trybunały.',
      'education':
          'Buduje pełną ścieżkę naukową dla miast przez akademie i uniwersytety.',
      'urbanPlanning':
          'Rozwija wielkie miasta i kontrolę terytorium przez planowanie przestrzenne.',
      'navalDoctrine':
          'Zamienia porty w centra floty, stoczni i projekcji siły na morzu.',
      'steel':
          'Wprowadza ciężki przemysł oraz ciężką piechotę dla późniejszego frontu.',
      'bureaucracy':
          'Daje duży cywilny cel po administracji: urzędy, ministerstwa, muzea i parlament.',
      'nationalism': 'Łączy obronę granic, mobilizację i tożsamość imperium.',
      'scientificMethod':
          'Przygotowuje późną naukę, laboratoria, obserwatoria i projekty technologiczne.',
      'steamPower': 'Otwiera kolej, cięższą logistykę i przemysł parowy.',
      'electricity': 'Wprowadza energię, infrastrukturę i zasięg informacyjny.',
      'combustion':
          'Nadaje ropie znaczenie i odblokowuje nowoczesne jednostki frontowe.',
      'flight': 'Wprowadza lotnictwo, zwiad i projekcję siły ponad frontem.',
      'massProduction':
          'Rozwija końcową produkcję przemysłową, czołgi i zakłady montażowe.',
      'radio':
          'Wzmacnia komunikację, widoczność i wpływ imperium przez wieże nadawcze.',
      'nuclearPhysics': 'Otwiera reaktor, uran i późne projekty końcowe.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Zwycięstwo';

  @override
  String get gameOutcomeDefeatTitle => 'Porażka';

  @override
  String get gameOutcomeDrawTitle => 'Remis';

  @override
  String get gameOutcomeCompleteTitle => 'Koniec gry';

  @override
  String get gameOutcomeConditionConquest => 'Podbój';

  @override
  String get gameOutcomeConditionScore => 'Punkty';

  @override
  String get gameOutcomeConditionScoreDraw => 'Remis punktowy';

  @override
  String get gameOutcomeConditionDomination => 'Dominacja';

  @override
  String get gameOutcomeConditionResignation => 'Rezygnacja';

  @override
  String get gameOutcomeConquestNoWinner => 'Na mapie zostało jedno imperium.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner zostaje ostatnim imperium na mapie.';
  }

  @override
  String get gameOutcomeScoreNoWinner => 'Limit tur rozstrzygnął wynik.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner wygrywa na punkty.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'Po ostatniej turze kilku graczy dzieli pierwsze miejsce.';

  @override
  String get gameOutcomeDominationNoWinner =>
      'Kontrola mapy została utrzymana.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner utrzymuje dominację terytorialną.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'Mecz zakończył się wskutek rezygnacji.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner wygrywa po rezygnacji pozostałych imperiów.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Zwycięzca';

  @override
  String get gameOutcomeConditionMetric => 'Warunek';

  @override
  String get gameOutcomeEliminationMetric => 'Eliminacja';

  @override
  String get gameOutcomeMapControlMetric => 'Kontrola mapy';

  @override
  String get gameOutcomeHoldMetric => 'Utrzymanie';

  @override
  String get gameOutcomeThresholdMetric => 'Próg';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required tur';
  }

  @override
  String get returnToMenuAction => 'Wróć do menu';

  @override
  String get researchDetails => 'Szczegóły';

  @override
  String get gameOutcomeExhibition => 'Wielka Wystawa Dziedzictwa';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner kończy Wielką Wystawę Dziedzictwa.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'Wielka Wystawa Dziedzictwa dobiegła końca.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Zwycięstwo',
      'defeat': 'Porażka',
      'draw': 'Remis',
      'complete': 'Rozgrywka zakończona',
      'control': 'Kontrola mapy',
      'threshold': 'Wymagana kontrola',
      'other': 'Rozgrywka zakończona',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'wymiana',
      'importDirection': 'Importujesz',
      'exportDirection': 'Eksportujesz',
      'title': 'Gospodarka strategiczna',
      'healthy': 'Zaopatrzenie strategiczne jest stabilne.',
      'resources': 'Zasoby strategiczne',
      'alerts': 'Alerty gospodarcze',
      'allocations': 'Przydziały produkcji',
      'noAllocations': 'Brak przydzielonych zasobów strategicznych.',
      'sources': 'Źródła',
      'noSources': 'Brak aktywnych źródeł zasobów strategicznych.',
      'agreements': 'Aktywne umowy',
      'noAgreements': 'Brak aktywnych umów zasobowych.',
      'partners': 'Partnerzy handlowi',
      'noPartners': 'Brak znanej cywilizacji dostępnej do handlu zasobami.',
      'openTrade': 'Otwórz handel',
      'goToCity': 'Przejdź do miasta',
      'stored': 'Zapas',
      'allocated': 'Przydzielono',
      'controlled': 'Kontrolowane złoża',
      'available': 'Dostępne',
      'production': 'Produkcja krajowa',
      'imports': 'Import',
      'exports': 'Eksport',
      'tankDemand': 'Paliwo na turę',
      'fuelCoverage': 'Zapas paliwa',
      'sustained': 'Stabilny',
      'fuelShortfall': 'Niedobór za turę',
      'fuelForecast':
          'Prognoza zakłada, że liczba czołgów, wydobycie ropy i dostawy się nie zmienią.',
      'fuelAdvice':
          'Jeśli po rozliczeniu handlu zabraknie ropy, wszystkie twoje czołgi stracą na tę turę 1 punkt ruchu.',
      'fuelRecovery':
          'Aby w następnej turze odzyskać pełny zasięg ruchu, zapewnij dość ropy z wydobycia lub importu.',
      'fuelLimited': 'W tej turze każdy twój czołg ma o 1 punkt ruchu mniej.',
      'inspectOil': 'Pokaż złoże',
      'importOil': 'Negocjuj import',
      'net': 'Netto / turę',
      'stockWarningDetail':
          'Nowa produkcja wymagająca tego zasobu jest zablokowana.',
      'tradeWarningDetail':
          'Sprawdź umowę, zanim zmieni się przepływ zasobów strategicznych.',
      'other': 'Gospodarka strategiczna',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemu wymaga uwagi.',
      many: '$count problemów wymaga uwagi.',
      few: '$count problemy wymagają uwagi.',
      one: '1 problem wymaga uwagi.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Prognozowany niedobór paliwa w kolejnej turze · $amount jedn. ropy';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'Brak wolnego zasobu: $resourceName';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'Za mało wolnego zasobu: $resourceName';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'za $turns tur',
      few: 'za $turns tury',
      one: 'za 1 turę',
    );
    return 'Umowa na $resourceName wygasa $_temp0';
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
      other: 'pozostało $remainingTurns tur',
      few: 'pozostały $remainingTurns tury',
      one: 'pozostała 1 tura',
    );
    return '$direction: $amount $resourceName/turę · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn złota/turę';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Do budowy ($count)';
  }

  @override
  String get productionStabilityBuildings => 'Budynki poprawiające stabilność';

  @override
  String get productionStabilityEmpty =>
      'W tym mieście nie można teraz rozpocząć budowy żadnego budynku poprawiającego stabilność.';

  @override
  String get productionShowFullCatalog => 'Pokaż cały katalog';

  @override
  String get productionShowAllBuildings => 'Pokaż wszystkie budynki';

  @override
  String get productionComparisonTitle => 'Porównanie budynków';

  @override
  String get productionComparisonReference => 'Przypięty';

  @override
  String get productionComparisonCandidate => 'Wybrany';

  @override
  String get productionPinBuilding => 'Porównaj z innym budynkiem';

  @override
  String get productionClearComparison => 'Zakończ porównanie';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost produkcji';
  }

  @override
  String productionRate(int amount) {
    return '$amount produkcji / turę';
  }

  @override
  String get cityProductionChangeTitle => 'Zmienić produkcję?';

  @override
  String get cityProductionChangeWarning =>
      'Bieżący cel produkcji zostanie zastąpiony. Cały dotychczasowy postęp przejdzie na nowy cel.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Zwolni: $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Przydzieli: $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Wolne po zmianie: $resources';
  }

  @override
  String get cityProductionChangeAction => 'Zmień produkcję';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Przyspiesz o $production produkcji · $gold złota';
  }

  @override
  String productionTreasury(int gold) {
    return 'Dostępne złoto: $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Około $turns tur',
      one: 'Około 1 tury',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount złota / turę';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount nauki / turę';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Wzmacnia miasta naukowe i przygotowuje drogę do wyższej edukacji.',
      'airfield':
          'Lotnisko wojskowe dla lotnictwa, zwiadu i nowoczesnej projekcji siły.',
      'apothecary':
          'Wczesne zdrowie miasta, które pomaga utrzymać stabilny wzrost.',
      'aqueduct':
          'Dostarcza wodę, wspierając wzrost oraz dalszą ekspansję miasta.',
      'archive':
          'Pierwszy budynek wiedzy, który porządkuje zapisy i wspiera badania.',
      'armory': 'Lepsze centrum rekrutacji i wyposażenia oddziałów.',
      'artisansGuild':
          'Etap produkcji przed fabryką, oparty na rzemiośle i warsztatach.',
      'assemblyPlant': 'Końcowy budynek przemysłowy dla masowej produkcji.',
      'bank': 'Centralizuje finanse i znacząco zwiększa dochód miasta.',
      'barracks': 'Zapewnia wojskową infrastrukturę oraz dodatkową obronę.',
      'borderFort': 'Wzmacnia obronę i widoczność na granicach imperium.',
      'broadcastTower': 'Wzmacnia wpływ, widoczność i komunikację imperium.',
      'buildersGuild':
          'Skupia fachowców budowlanych, przyspieszając produkcję i rozwój terytorium.',
      'citadel': 'Późna obrona strategiczna dla miast przy ważnych granicach.',
      'conscriptionOffice':
          'Mobilizuje armię i przyspiesza przygotowanie nowych oddziałów.',
      'court': 'Rozwija prawo, polityki miasta i cywilną kontrolę.',
      'courthouse':
          'Stabilizuje duże lub zdobyte miasta przez administrację prawa.',
      'dryDock': 'Późny port wojenny dla większych okrętów.',
      'factory':
          'Przemysłowy budynek późniejszej gry, który daje dużą premię produkcyjną.',
      'forge': 'Koncentruje obróbkę metalu i mocno zwiększa produkcję.',
      'governorsOffice':
          'Wzmacnia specjalizację miasta oraz zarządzanie terytorium.',
      'granary':
          'Wczesny budynek żywnościowy, który stabilizuje wzrost miasta.',
      'harborCustoms': 'Urząd portowy wzmacniający handel i kontrolę wybrzeża.',
      'hospital':
          'Późna infrastruktura populacji dla długoterminowego rozwoju.',
      'housing':
          'Rozbudowuje przestrzeń mieszkalną i pozwala miastu kontrolować więcej pól.',
      'laboratory':
          'Zaplecze późnych projektów technologicznych i nowoczesnej nauki.',
      'lighthouse':
          'Wzmacnia nadmorską gospodarkę miasta dzięki żegludze i handlowi.',
      'mapRoom': 'Wspiera eksplorację, widoczność i planowanie wypraw.',
      'marketplace':
          'Rozwija handel miejski i mocno zwiększa przychód w złocie.',
      'masterWorkshop':
          'Specjalistyczny warsztat dla miast nastawionych na produkcję.',
      'merchantHall': 'Organizuje handel lokalny i zwiększa dochód miasta.',
      'ministries':
          'Limitowany budynek imperium wzmacniający administrację i złoto.',
      'monument': 'Symbol prestiżu miasta, zapewniający złoto oraz obronę.',
      'museum': 'Prestiżowy budynek imperium wzmacniający wpływ miasta.',
      'navalAcademy':
          'Militarna akademia morska dla wyspecjalizowanych portów.',
      'observatory': 'Łączy geografię z nauką i wspiera zaawansowane badania.',
      'parliament': 'Limitowany budynek cywilny dla dojrzałego państwa.',
      'planningOffice':
          'Rozwija miasto przez urbanistykę, produkcję i kontrolę terenu.',
      'port': 'Otwiera miasto na handel morski i żywność z wybrzeża.',
      'powerPlant':
          'Późna infrastruktura energii dla mocnej produkcji przemysłowej.',
      'publicBaths': 'Poprawiają stabilność i wzrost większych miast.',
      'railDepot':
          'Dworzec kolejowy usprawniający logistykę i mobilność między miastami.',
      'reactor':
          'Potężny budynek końcowy wymagający uranu i silnej infrastruktury.',
      'refinery': 'Przetwarza ropę dla nowoczesnej armii i późnych projektów.',
      'shipyard': 'Rozwija flotę i produkcję w miastach portowych.',
      'siegeWorkshop': 'Produkuje i utrzymuje zaplecze machin oblężniczych.',
      'stable': 'Wspiera hodowlę i logistykę, dając żywność oraz produkcję.',
      'steelworks': 'Ciężki przemysł oparty na żelazie lub węglu.',
      'stonemason': 'Wzmacnia zaplecze budowlane i defensywne miasta.',
      'storehouse':
          'Usprawnia magazynowanie plonów i zwiększa odkładaną żywność.',
      'surveyorsOffice':
          'Ułatwia planowanie granic i zwiększa zasięg kontroli miasta.',
      'townHall':
          'Administracyjne centrum miasta, wzmacniające gospodarkę i kontrolę terenu.',
      'trainingGrounds':
          'Rozwija wojskowe szkolenie i poprawia obronność miasta.',
      'university':
          'Późniejszy budynek naukowy dla dużych, rozwiniętych miast.',
      'walls': 'Wczesna obrona miasta przeciw pierwszym atakom.',
      'warCollege':
          'Akademia wojskowa, która wzmacnia koordynację armii i generałów.',
      'waterMill':
          'Wykorzystuje kontrolowane pola rzeczne, zwiększając żywność z miasta.',
      'workshop':
          'Podstawowe centrum rzemiosła, które podnosi produkcję miasta.',
      'worldFairGrounds':
          'Pokojowy projekt prestiżu dla bogatego, rozwiniętego miasta.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'Jednostka dystansowa, która atakuje z większego zasięgu, ale słabiej broni się w zwarciu.',
      'catapult':
          'Machina oblężnicza o większym zasięgu, skuteczna przeciw umocnieniom.',
      'cavalry':
          'Mobilna jednostka uderzeniowa, która szybko reaguje na słabe punkty frontu.',
      'commander':
          'Generał dowodzi armią, prowadzi rozpoznanie i może działać szybciej niż zwykłe oddziały.',
      'fieldCannon': 'Nowoczesna artyleria polowa do ostrzału z dystansu.',
      'heavyInfantry':
          'Wytrzymała piechota frontowa z wysoką obroną i solidnym atakiem.',
      'merchant':
          'Porusza się automatycznie między własnymi miastami po trasie handlowej i może wejść do zajętego centrum przyjaznego miasta.',
      'reconPlane':
          'Samolot zwiadowczy o dużym zasięgu widzenia i bardzo wysokiej mobilności.',
      'rifleman': 'Nowoczesna piechota liniowa, stabilna w ataku i obronie.',
      'scout':
          'Szybka jednostka rozpoznawcza do odkrywania mapy i wykrywania zagrożeń.',
      'scoutShip':
          'Lekki okręt do rozpoznania wybrzeży i ochrony pierwszych tras morskich.',
      'settler':
          'Zakłada nowe miasta i rozszerza imperium, lecz potrzebuje ochrony w drodze.',
      'spearman':
          'Wczesna piechota defensywna, dobra do osłony miast i powstrzymywania szarż.',
      'tank': 'Ciężka jednostka pancerna o wysokiej sile i dużej mobilności.',
      'warrior':
          'Podstawowa jednostka bojowa do obrony miasta oraz walki w zwarciu.',
      'warship': 'Silny okręt bojowy do kontroli morza i ostrzału z dystansu.',
      'worker':
          'Ulepsza pola wokół miast, zwiększając żywność, produkcję i złoto.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionWonderDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'centralBank':
          'Instytucja finansowa wzmacniająca złoto imperium i dająca natychmiastową rezerwę skarbca.',
      'grandCathedral':
          'Obywatelski i duchowy monument, który dodaje stabilność, gdy wspiera go marmur.',
      'grandExposition':
          'Późna wystawa kulturowa, która zamienia globalną uwagę w złoto i stabilność.',
      'greatLibrary':
          'Światowe centrum wiedzy pisanej. Dodaje naukę w całym imperium i kończy aktywne badanie po ukończeniu.',
      'greatWall':
          'Defensywny megaprojekt wzmacniający odporność każdego miasta na ataki.',
      'hangingGardens':
          'Legendarny kompleks ogrodów, który zamienia miasto nad rzeką w zaplecze żywnościowe całego imperium.',
      'imperialUniversity':
          'Prestiżowy kampus zwiększający naukę w każdym mieście.',
      'motherFactory':
          'Ciężki kompleks przemysłowy zwiększający produkcję imperium i przyspieszający miasto gospodarza po ukończeniu.',
      'nationalObservatory':
          'Obserwatorium zwrócone ku górom, które podnosi późną naukę całego imperium.',
      'petra':
          'Wykuty w skale cud handlu, który czyni pustynne miasto gospodarza produktywnym i bogatym.',
      'svalbardSeedVault':
          'Polarne miejsce zachowania nasion, poprawiające bezpieczeństwo żywności i stabilność imperium.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cityProductionSortLabel => 'Sortuj';

  @override
  String get cityBuildingSortRecommended => 'Polecane';

  @override
  String get cityBuildingSortFastestImpact => 'Najszybszy efekt';

  @override
  String get cityBuildingSortBestReturn => 'Najlepszy zwrot';

  @override
  String get cityBuildingSortGrowth => 'Rozwój';

  @override
  String get cityBuildingSortIndustry => 'Przemysł';

  @override
  String get cityBuildingSortScience => 'Nauka';

  @override
  String get cityBuildingSortDefenseMilitary => 'Obrona / wojsko';

  @override
  String get cityBuildingSortEconomy => 'Ekonomia';

  @override
  String get technologyDetailsStatus => 'Status';

  @override
  String get technologyDetailsCost => 'Koszt';

  @override
  String get technologyDetailsProgress => 'Postęp';

  @override
  String get technologyDetailsPrerequisites => 'Wymagania';

  @override
  String get technologyDetailsEffects => 'Efekty';

  @override
  String get technologyDetailsNoEffects => 'Brak efektów pasywnych';

  @override
  String commonListOr(String first, String last) {
    return '$first lub $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'Brak';

  @override
  String get buildingDetailsYieldImpact => 'Wpływ na miasto';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Technologia: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Dostęp do wybrzeża';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Zasób: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield do wyniku miasta';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield za kontrolowane pole z rzeką (maks. $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount limitu kontrolowanych pól miasta';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% odkładanej żywności po turze';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value żywności';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return '$value produkcji';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return '$value złota';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return '$value obrony';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return '$value nauki';
  }

  @override
  String get buildingDetailsNoYieldChange => 'Brak zmiany zasobów';

  @override
  String get wonderDetailsStandingEffects => 'Efekty stałe';

  @override
  String get wonderDetailsCompletionEffects => 'Efekty ukończenia';

  @override
  String get wonderDetailsNoStandingEffects => 'Brak efektów stałych';

  @override
  String get wonderDetailsNoCompletionEffects => 'Brak efektów ukończenia';

  @override
  String get wonderDetailsRequirementAdjacentRiver => 'Sąsiedztwo rzeki';

  @override
  String get wonderDetailsRequirementAdjacentMountain => 'Sąsiedztwo góry';

  @override
  String wonderDetailsRequirementTerrain(String terrain) {
    return 'Teren: $terrain';
  }

  @override
  String wonderDetailsEmpireFlatYieldEffect(String yield) {
    return '$yield w każdym mieście';
  }

  @override
  String wonderDetailsHostCityFlatYieldEffect(String yield) {
    return '$yield w mieście gospodarzu';
  }

  @override
  String wonderDetailsEmpireScienceEffect(String amount) {
    return '$amount nauki w każdym mieście';
  }

  @override
  String wonderDetailsEmpireGoldMultiplierEffect(String percent) {
    return '$percent złota imperium';
  }

  @override
  String wonderDetailsEmpireProductionMultiplierEffect(String percent) {
    return '$percent produkcji imperium';
  }

  @override
  String wonderDetailsStabilityEffect(String amount) {
    return '$amount stabilności';
  }

  @override
  String get wonderDetailsGrantFreeTechnology => 'Kończy aktywne badanie';

  @override
  String wonderDetailsProductionBurst(int amount) {
    return '+$amount nadwyżki produkcji w mieście gospodarzu';
  }

  @override
  String wonderDetailsGrantGold(int amount) {
    return '+$amount złota';
  }

  @override
  String unitSelectionMovementSubtitle(String movement) {
    return 'Ruch $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Pominięto turę',
      'other': 'Rozkaz w toku',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify': 'Jednostka pozostanie na miejscu do odwołania rozkazu.',
      'cancelFirst': 'Najpierw anuluj bieżący rozkaz.',
      'noTarget': 'Brak celów w zasięgu.',
      'waiting': 'Poczekaj na zakończenie bieżącej akcji.',
      'other': 'Rozkaz niedostępny.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Produkcja',
      'economy': 'Gospodarka',
      'buildings': 'Budynki',
      'artifacts': 'Artefakty',
      'objectives': 'Cele',
      'tiles': 'Pola',
      'expand': 'Rozbuduj',
      'improve': 'Ulepsz',
      'road': 'Droga',
      'assign': 'Przypisz',
      'automate': 'Automat',
      'explore': 'Eksploruj',
      'trade': 'Handel',
      'travel': 'Podróż',
      'stop': 'Przerwij',
      'excavate': 'Wykop',
      'store': 'Złóż',
      'units': 'Jednostki',
      'undoSkip': 'Cofnij',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'Więcej';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return 'Ruch $movement  ·  Życie $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Leczenie · +$amount PŻ/turę';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'Jednostka pozostanie na miejscu i odzyska $amount PŻ na turę aż do pełnego zdrowia.';
  }

  @override
  String get endTurnSupplyRisk => 'Ranne jednostki bez zaopatrzenia';

  @override
  String get endTurnSupplyHelp =>
      'Bez zaopatrzenia umocnione jednostki leczą się wolniej. Wybierz jednostkę, aby sprawdzić trasę powrotu do zaopatrzenia.';

  @override
  String get endTurnCombinedRisk => 'Przed zakończeniem tury';

  @override
  String get supplyRecoveryTitle => 'Powrót';

  @override
  String get supplyRecoveryPreview => 'Pokaż trasę do zaopatrzenia';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Tury · $turns   Koszt ruchu · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Leczenie po fortyfikacji · +$here → +$there PŻ/turę';
  }

  @override
  String get supplyRecoveryNone =>
      'Brak bezpiecznej trasy przez widoczne pola.';

  @override
  String get supplyRecoveryBlocked =>
      'Jednostka nie może się ruszyć lub ma już rozkazy.';

  @override
  String get supplyRecoveryChanged =>
      'Trasa się zmieniła. Wybierz jednostkę ponownie.';

  @override
  String get supplyRecoveryHint =>
      'Przed ruchem w każdej turze jednostka sprawdza trasę. Zatrzyma się, jeśli droga przestanie być bezpieczna lub cel straci zaopatrzenie.';

  @override
  String get supplyReturnStopped => 'Powrót do zaopatrzenia wstrzymany';

  @override
  String get supplyReturnStoppedHelp =>
      'Wybierz jednostkę, by sprawdzić inną trasę. Jednostka czeka na Twój rozkaz.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Część trasy zniknęła z pola widzenia.',
      'occupied': 'Pole na trasie było zajęte.',
      'blockade': 'Blokada odcięła drogę powrotną.',
      'threatenedRoad': 'Wróg znalazł się przy drodze zaopatrzeniowej.',
      'enemyRange': 'Część trasy znalazła się w zasięgu ataku wroga.',
      'supplyLost': 'Cel stracił zaopatrzenie.',
      'routeUnavailable': 'Jednostka nie mogła kontynuować marszu tą trasą.',
      'other': 'Jednostka nie mogła kontynuować marszu tą trasą.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Znajdź inną trasę do zaopatrzenia';

  @override
  String get supplyReturnGuard => 'Trasa sprawdzana co turę';

  @override
  String unitSupplyLost(int count) {
    return 'Utrata zaopatrzenia · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Wznowienie dostaw · $count';
  }

  @override
  String get workerBypassPlan => 'Zaplanuj objazd';

  @override
  String get workerRoadRoutes => 'Zaplanuj trasę';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Objazd ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Jednostki, które odzyskają zaopatrzenie · $count';
  }

  @override
  String get workerBypassChange => 'Zmień objazd';

  @override
  String get workerBypassReplace => 'Zatwierdź nową trasę';

  @override
  String get workerBypassCurrent => 'Obecna trasa';

  @override
  String get workerBypassAlternative => 'Alternatywna trasa';

  @override
  String get turnBypassTitle => 'Budowa objazdów';

  @override
  String get turnBypassHelp =>
      'Wybierz robotnika, aby sprawdzić drogę. Zamknięcie okna pozostawi wszystkie rozkazy bez zmian.';

  @override
  String get turnBypassStop => 'Przerwij budowę';

  @override
  String get turnBypassStopConfirm =>
      'Przerwać budowę objazdu? Gotowe odcinki pozostaną na mapie. Postęp na niedokończonym odcinku przepadnie.';

  @override
  String get turnBypassKeep => 'Kontynuuj budowę';

  @override
  String get turnBypassPreview => 'Pokaż inną trasę';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Część trasy zniknęła z pola widzenia.',
      'occupied': 'Pole na trasie zostało zajęte.',
      'blockade': 'Blokada odcięła drogę.',
      'enemyRange': 'Trasa znalazła się w zasięgu ataku przeciwnika.',
      'anchorLost': 'Utracono miasto zaopatrujące ten odcinek.',
      'routeUnavailable':
          'Robotnik nie mógł dalej pracować na wyznaczonej trasie.',
      'displaced': 'Robotnik został zmuszony do opuszczenia placu budowy.',
      'other': 'Robotnik nie mógł dalej pracować na wyznaczonej trasie.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Przerwano budowę objazdu · cel ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Pokaż trasę do pierwotnego celu';

  @override
  String get turnBypassUnavailable =>
      'Z tej pozycji nie ma bezpiecznego objazdu.';

  @override
  String get turnBypassNoMoves =>
      'Robotnik potrzebuje punktów ruchu, aby rozpocząć nową trasę.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'Budowa przebiega zgodnie z planem.',
      'unsafe': 'Dalsza trasa może być niebezpieczna.',
      'unneeded': 'Objazd nie poprawi już zaopatrzenia.',
      'betterRoute': 'Dostępny jest korzystniejszy objazd.',
      'interrupted': 'Budowa została przerwana przed ukończeniem objazdu.',
      'other':
          'Nie udało się sprawdzić trasy. Wybierz robotnika, aby ponowić próbę.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Budowa objazdu';

  @override
  String get workerBypassConfirm => 'Zbuduj objazd';

  @override
  String get workerBypassSafety =>
      'Prognoza zakłada, że jednostki i blokady pozostaną na miejscu. Robotnik przerwie budowę, jeśli trasa stanie się niebezpieczna. Premia do zaopatrzenia nie uwzględnia limitu mapy.';

  @override
  String get supplyBypassFind => 'Znajdź objazd';

  @override
  String get supplyBypassMore => 'Sprawdź kolejnych robotników';

  @override
  String get supplyBypassWorkers => 'Wybierz robotnika, aby zobaczyć trasę';

  @override
  String get supplyBypassUnavailable =>
      'Nie znaleziono bezpiecznego objazdu. Zbadaj okolice blokady i ustaw robotnika w pobliżu połączonej drogi.';

  @override
  String get supplyBypassChanged =>
      'Nie udało się potwierdzić objazdu. Sprawdź sieć dróg i spróbuj ponownie.';

  @override
  String get supplyBypassNoWorkers =>
      'Brak wolnych robotników z punktami ruchu w tej turze.';

  @override
  String get supplyDisruptions => 'Przerwy w zaopatrzeniu';

  @override
  String get supplyPathBlockades => 'Blokady na trasie';

  @override
  String get supplyDispatch => 'Droga wyjazdowa z miasta';

  @override
  String get supplyOtherBlockades => 'Pozostałe blokady';

  @override
  String get supplyCutUnits => 'Odcięte jednostki';

  @override
  String get supplyDisconnectedRoads => 'Odcięte drogi';

  @override
  String get supplyThreatenedRoads => 'Zagrożone drogi';

  @override
  String get supplyClearHint =>
      'Usuń zaznaczone blokady, by przywrócić dostawy tą trasą, lub wycofaj jednostkę w zasięg zaopatrzenia.';

  @override
  String get supplyThreatHint =>
      'Tymi drogami wciąż dociera zaopatrzenie. Chroń je przed pobliskimi wrogami.';

  @override
  String get supplyDetourHint =>
      'Usuń blokadę, by otworzyć drogę. Objazd może przywrócić dostawy do odciętych jednostek.';

  @override
  String get supplyMapTitle => 'Zaopatrzenie';

  @override
  String get supplyMapShow => 'Pokaż zaopatrzenie na mapie';

  @override
  String get supplyMapHide => 'Ukryj zaopatrzenie na mapie';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Miasto',
      'road': 'Droga',
      'blockade': 'Blokada',
      'threat': 'Zagrożenie',
      'other': 'Cel',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Dostawy z miasta',
      'road': 'Dostawy drogą',
      'none': 'Brak zaopatrzenia',
      'lost': 'Utrata zaopatrzenia',
      'restored': 'Wznowienie dostaw',
      'other': 'Zaopatrzenie nieznane',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'Zaopatrzenie z miasta',
      'road': 'Zaopatrzenie drogą',
      'cut': 'Wroga blokada odcięła zaopatrzenie',
      'noRoad': 'Zaopatrzenie wymaga własnej czynnej drogi przy centrum miasta',
      'outOfRange': 'Poza zasięgiem zaopatrzenia',
      'other': 'Poza zasięgiem zaopatrzenia',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Pole ($col, $row) · Odległość $distance · Zasięg $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'Po umocnieniu · +$amount PŻ/turę';
  }

  @override
  String get unitDetailsMovement => 'Ruch';

  @override
  String get unitDetailsCombat => 'Walka';

  @override
  String get unitDetailsPace => 'Tempo';

  @override
  String get visualCurrentLabel => 'Teraz';

  @override
  String get visualAfterLabel => 'Po zmianie';

  @override
  String get eventCombatStatAttack => 'atak';

  @override
  String get eventCombatStatDefense => 'obrona';

  @override
  String get eventCombatStatHp => 'HP';

  @override
  String get eventCombatStatRange => 'zasięg';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Żywność odkładana na turę',
      'tileLimit': 'Limit kontrolowanych pól',
      'base': 'Bazowe',
      'effective': 'Z technologią',
      'upkeep': 'Bazowe utrzymanie / turę',
      'supplyUsed': 'Wykorzystane zaopatrzenie (bez tej kolejki)',
      'supplyCost': 'Koszt zaopatrzenia',
      'resourceOptions': 'Warianty zasobów strategicznych',
      'riverApplications': 'Uwzględnione pola rzeczne',
      'movement': 'Punkty ruchu / turę',
      'other': 'Bazowe',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'Brak kontrolującego',
      'contested': 'Sporny',
      'holding': 'Utrzymywany',
      'completed': 'Ukończony',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Nieujawniony uczestnik';

  @override
  String diplomacyRelationScore(int score) {
    return 'Relacje: $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Zmiana relacji: $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Wygasa w turze $turn';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Utworzono: tura $created · Wygasa: tura $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Kontakty',
      'replies': 'Do odpowiedzi',
      'wars': 'Wojny',
      'treaties': 'Układy',
      'trade': 'Umowy handlowe',
      'search': 'Znajdź kontakt',
      'clear': 'Wyczyść wyszukiwanie',
      'empty': 'Brak pasujących kontaktów',
      'back': 'Wróć do negocjacji',
      'due': 'Czekają na odpowiedź',
      'next': 'Najbliższy termin',
      'free': 'Bez opłaty w złocie',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Wojna kończy wzajemny handel i usuwa propozycje oraz wiadomości między wami. Relacje z innymi państwami mogą się pogorszyć.',
      'gift': 'Złoto od razu trafi do odbiorcy.',
      'friendship': 'Po przyjęciu propozycji relacje staną się przyjazne.',
      'truce':
          'Po przyjęciu propozycji zacznie obowiązywać czasowy rozejm i zapłacisz oferowane złoto.',
      'message':
          'Druga strona może odpowiedzieć. Jej odpowiedź może zmienić relacje.',
      'needConflict':
          'Rozejm można zaproponować przy wrogich relacjach lub w czasie wojny.',
      'needPeace':
          'Przyjaźń można zaproponować przy neutralnych lub wrogich relacjach albo w trakcie rozejmu.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return 'Wypowiedzieć wojnę graczowi $name?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'Po przyjęciu propozycji otrzymasz $gold złota.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'Jeśli druga strona się zgodzi, zapłacisz $gold złota.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutralna';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'Zacznie obowiązywać rozejm. Obie strony odwołają zaplanowane ataki na siebie.',
      'friendship':
          'Relacje staną się przyjazne. Obie strony odwołają zaplanowane ataki na siebie.',
      'decline': 'Relacje się pogorszą. Żadna ze stron nie zapłaci złota.',
      'conciliatory': 'Relacje wyraźnie się poprawią.',
      'neutral': 'Relacje nieznacznie się poprawią.',
      'evasive': 'Relacje się pogorszą.',
      'aggressive': 'Relacje znacznie się pogorszą.',
      'withdrawal':
          'Odpowiadając pojednawczo, obiecujesz trzymać wszystkie jednostki dalej niż 2 pola od miast nadawcy. Złamanie obietnicy pogorszy relacje.',
      'later': 'Do upływu terminu możesz odpowiedzieć w panelu Dyplomacja.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Jednostki zasobu na turę: $amount · Złoto na turę: $gold · Pozostałe tury: $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'Oczekuje na odpowiedź';

  @override
  String get cityStoredArtifacts => 'Przechowywane artefakty';

  @override
  String get cityArtifactContribution => 'Wkład artefaktów w bilans miasta';

  @override
  String get commonEmpire => 'Imperium';

  @override
  String get globalHudCloseEmpire => 'Zamknij imperium';

  @override
  String get unitsSection => 'Jednostki';

  @override
  String get commonCities => 'Miasta';

  @override
  String get empireReturn => 'Wróć do imperium';

  @override
  String get empirePriorities => 'Priorytety';

  @override
  String get empireNoPriorities => 'Brak pilnych spraw w tym raporcie.';

  @override
  String get empireMorePriorities => 'Więcej priorytetów';

  @override
  String get empireFewerPriorities => 'Pokaż mniej';

  @override
  String get empireCommitments => 'Zobowiązania';

  @override
  String get saferRouteFind => 'Znajdź bezpieczniejszą trasę';

  @override
  String get saferRouteTitle => 'Porównaj trasy';

  @override
  String get saferRouteCurrent => 'Obecny rozkaz';

  @override
  String get saferRouteProposed => 'Proponowana trasa';

  @override
  String get saferRouteChanged =>
      'Cel się zmieni. Jednostka zatrzyma się w nowym miejscu.';

  @override
  String get saferRouteSame =>
      'Cel pozostaje ten sam. Zmieni się przebieg trasy.';

  @override
  String get saferRouteTrade =>
      'Szlak handlowy będzie prowadzić do innego miasta.';

  @override
  String get saferRouteLower => 'Brak znanych zagrożeń na postojach';

  @override
  String get saferRouteNone =>
      'Nie znaleziono bezpieczniejszej trasy do widocznych pól w pobliżu. Rozkaz pozostaje bez zmian.';

  @override
  String get saferRouteMerchantNone =>
      'Brak bezpiecznej drogi do innego miasta bez postojów. Rozkaz kupca pozostaje bez zmian.';

  @override
  String get saferRouteConfirm => 'Zmień rozkaz';

  @override
  String get saferRouteBack => 'Wróć';

  @override
  String get saferRouteInfo =>
      'Porównaj pozostały czas podróży i koszt ruchu. Ocena uwzględnia widoczne zagrożenia i aktywne obietnice.';

  @override
  String get saferRouteChangeTarget => 'Zmień cel';

  @override
  String get saferRouteMapKey => 'Obecny i proponowany cel';

  @override
  String get routePrioritySafety => 'Bezpieczeństwo';

  @override
  String get routePrioritySpeed => 'Szybkość';

  @override
  String get routePriorityCost => 'Koszt ruchu';

  @override
  String get routePriorityLabel => 'Priorytet';

  @override
  String get routePriorityHint =>
      'Bezpieczniejsze trasy mają mniej postojów w strefie wycofania, tuż obok niej lub tuż poza zasięgiem wroga.';

  @override
  String routeNearDanger(int count) {
    return 'Postoje blisko zagrożeń · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Pola od pierwotnego celu · $count';
  }

  @override
  String get routeSameTarget => 'Ten sam cel';

  @override
  String routeSelected(int number) {
    return 'Wybrana trasa $number';
  }

  @override
  String get routeRecommended => 'Polecana';

  @override
  String routeAlternatives(int count) {
    return 'Warianty · $count';
  }

  @override
  String get routeShowMap => 'Podgląd na mapie';

  @override
  String get routeMapAdd => 'Dodaj trasę';

  @override
  String get routeMapRemove => 'Usuń drugą trasę';

  @override
  String routeMapSwap(int number) {
    return 'Wybierz trasę $number';
  }

  @override
  String routeMapNumber(int number) {
    return 'Trasa $number';
  }

  @override
  String get routeMapShared => 'Wspólny odcinek';

  @override
  String get routeMapEqual => 'Taki sam czas';

  @override
  String get routeMapClear => 'Brak znanych zagrożeń';

  @override
  String get routeMapNearby => 'Blisko zagrożenia';

  @override
  String get routeMapBoth => 'Obie trasy';

  @override
  String get routeMapNextComparison => 'Następna trasa do porównania';

  @override
  String get routeMapPreviousComparison => 'Poprzednia trasa do porównania';

  @override
  String get routeMapBack => 'Porównaj';

  @override
  String get routeMapThreat => 'Zasięg wroga';

  @override
  String get routeMapWithdrawal => 'Strefa wycofania';

  @override
  String get routeMapAll => 'Cała trasa';

  @override
  String routeMapStop(int number, int total) {
    return 'Postój $number z $total';
  }

  @override
  String get routeMapNext => 'Następny postój';

  @override
  String get routeMapPrevious => 'Poprzedni postój';

  @override
  String get routeMapNextRoute => 'Następna trasa';

  @override
  String get routeMapPreviousRoute => 'Poprzednia trasa';

  @override
  String get routeMapMerchant => 'Znane jest tylko miasto docelowe.';

  @override
  String get routeMapTurns => 'Liczby oznaczają tury dotarcia.';

  @override
  String get routeMapDestination => 'Cel';

  @override
  String get routeTimeline => 'Oś czasu';

  @override
  String get routeTimelineEvents => 'Kluczowe wydarzenia';

  @override
  String get routeTimelineDanger => 'Pierwsze zagrożenie';

  @override
  String get routeTimelineClear => 'Wyjście ze strefy zagrożenia';

  @override
  String get routeTimelineDeadline => 'Termin wycofania';

  @override
  String get routeTimelineArrival => 'Dotarcie do celu';

  @override
  String get routeTimelineDeparture => 'Wyjście ze strefy wycofania';

  @override
  String get routeTimelinePast => 'Miniona tura';

  @override
  String get routeTimelinePlay => 'Odtwórz symulację';

  @override
  String get routeTimelinePause => 'Wstrzymaj symulację';

  @override
  String get routeTimelineRestart => 'Powtórz symulację';

  @override
  String get routeTimelineNext => 'Następna tura';

  @override
  String get routeTimelinePrevious => 'Poprzednia tura';

  @override
  String get routeTimelineBack => 'Wróć do tras';

  @override
  String routeTimelineTurn(int turn) {
    return 'Koniec tury $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Wyjście ze strefy w turze $turn';
  }

  @override
  String get routeTimelineAvoided => 'Omija strefę wycofania';

  @override
  String get routeTimelineOutside => 'Poza znanymi zagrożeniami';

  @override
  String routeTimelineMargin(String duration) {
    return 'Zapas · $duration';
  }

  @override
  String get routeTimelineTight => 'Bez zapasu czasu';

  @override
  String routeTimelineLate(String duration) {
    return 'Opóźnienie · $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · termin w turze $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Pole ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Zagrożone trasy';

  @override
  String get turnRouteRiskHelp =>
      'Postój może narazić jednostkę na atak lub naruszyć obietnicę wycofania. Wybierz jednostkę, aby sprawdzić jej trasę na mapie.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · planowany postój w turze $turn · termin wycofania w turze $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · dotarcie do celu w turze $turn · termin wycofania w turze $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Trzymaj jednostki dalej niż 2 pola od tych miast, aby nie pogorszyć relacji. Wybierz jednostkę, aby pokazać ją na mapie.';

  @override
  String get endTurnAnyway => 'Zakończ mimo to';

  @override
  String get endTurnPlannedStop => 'Planowany postój';

  @override
  String get empireWithdrawalRisk => 'Ryzyko złamania obietnicy';

  @override
  String get empireWithdrawalRule =>
      'Od wskazanej tury trzymaj wszystkie jednostki dalej niż 2 pola od miast drugiej strony. Ostrzeżenia dotyczą tylko widocznych miast.';

  @override
  String get empireWithdrawalClear =>
      'Brak jednostek w pobliżu widocznych miast objętych obietnicą.';

  @override
  String get empirePromiseActive => 'Obowiązuje';

  @override
  String get empireByPartner => 'Według partnera';

  @override
  String get empireExposure => 'W zasięgu wroga';

  @override
  String get empireExposureHint =>
      'Te pola są w zasięgu ataku widocznych wrogich jednostek. Wybierz miasto lub jednostkę, aby zobaczyć je na mapie.';

  @override
  String get empireTreasuryNegative => 'Ujemne saldo skarbca';

  @override
  String get empireTreasuryRisk => 'Ryzyko deficytu w ciągu 3 tur';

  @override
  String get empireResourceShortage => 'Niedobory zasobów';

  @override
  String get empireStatsTitle => 'Stan imperium';

  @override
  String get empireStatsSubtitle =>
      'Szybki obraz gotowości, składu i rozwoju miast';

  @override
  String get empireStatsReadinessTitle => 'Gotowość jednostek';

  @override
  String get empireStatsUnitCompositionTitle => 'Skład jednostek';

  @override
  String get empireStatsCityComparisonTitle => 'Porównanie miast';

  @override
  String get empireStatsOrders => 'Z rozkazami';

  @override
  String get empireStatsNoMovement => 'Bez ruchu';

  @override
  String get empireStatsAveragePopulation => 'Śr. pop.';

  @override
  String get empireStatsTotalBuildings => 'Budynki';

  @override
  String get empireStatsStoredArtifacts => 'Artefakty';

  @override
  String get empireStatsTerritory => 'Terytorium';

  @override
  String get empireStatsCitiesProducing => 'Produkcja';

  @override
  String get empireStatsOther => 'Inne';

  @override
  String get empireStatsEmptyUnits => 'Brak jednostek do analizy';

  @override
  String get empireStatsEmptyCities => 'Brak miast do analizy';

  @override
  String get empireStatsMetricPopulation => 'Pop.';

  @override
  String get empireStatsMetricProduction => 'Prod.';

  @override
  String get empireStatsMetricFood => 'Żyw.';

  @override
  String get empireStatsMetricGold => 'Złoto';

  @override
  String get empireUnitsEmptyTitle => 'Brak jednostek';

  @override
  String get empireUnitsEmptyBody =>
      'Nowe jednostki pojawią się tutaj po produkcji w mieście albo rekrutacji z wydarzeń.';

  @override
  String get empireCitiesEmptyTitle => 'Brak miast';

  @override
  String get empireCitiesEmptyBody =>
      'Załóż pierwsze miasto osadnikiem, aby odblokować produkcję, naukę i granice imperium.';

  @override
  String get empireShowUnitTooltip => 'Pokaż jednostkę na mapie';

  @override
  String get empireShowCityTooltip => 'Pokaż miasto na mapie';

  @override
  String get empireNoFoodDeposit => 'Bez przyrostu zapasów';

  @override
  String get empireChooseProduction => 'Wybierz produkcję';

  @override
  String get empireCityGrowth => 'Wzrost (żywność/turę)';

  @override
  String get empireSearchUnits => 'Szukaj po nazwie lub typie';

  @override
  String get empireNoMatchingUnits => 'Nie znaleziono jednostek';

  @override
  String get empireAllUnits => 'Wszystkie jednostki';

  @override
  String get empireUnitStatus => 'Stan jednostki';

  @override
  String get empireGoldSources => 'Przychody i wydatki';

  @override
  String get empireRoadNetwork => 'Sieć drogowa';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold złota/turę · +$supply zaopatrzenia';
  }

  @override
  String get empireRoadIsolated => 'Brak połączenia';

  @override
  String empireRoadBlockades(int count) {
    return 'Blokady · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Pokaż blokadę na polu $col, $row';
  }

  @override
  String get empireRoadLegend =>
      'Połącz swoje miasta własnymi drogami. Złote linie oznaczają sieć, a czerwone kreski blokady wrogich wojsk. Każde miasto zyskuje premię raz. Wartość zaopatrzenia podano przed uwzględnieniem limitu mapy.';

  @override
  String get empireGoldBalance => 'Bilans złota na turę';

  @override
  String get empireReviewCities => 'Miasta do sprawdzenia';

  @override
  String get empireNoCityIssues => 'Brak miast do sprawdzenia.';

  @override
  String get empireNoProductionOutput => 'Zerowa produkcja na turę';

  @override
  String get empireGoldNet => 'Saldo';

  @override
  String get empireStabilityResearch => 'Badania poprawiające stabilność';

  @override
  String get empireStabilityTruce => 'Rozmowy o rozejmie';

  @override
  String get empireStabilityCityChoice =>
      'Wybierz miasto, żeby sprawdzić, co możesz zbudować.';

  @override
  String get empireStabilityApplied =>
      'Stabilność uwzględniona w bieżących plonach miast';

  @override
  String get empireStabilityAdvice => 'Jak zadbać o stabilność';

  @override
  String get empireStabilityForecast => 'Prognoza stabilności';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content': 'Na tym poziomie każde miasto odkładałoby więcej żywności.',
      'stable': 'Ten poziom nie zmienia plonów miast.',
      'strained':
          'Na tym poziomie miasta zyskiwałyby mniej złota i nie odkładałyby żywności.',
      'unrest':
          'Na tym poziomie miasta wytwarzałyby mniej złota, miałyby niższą produkcję i nie odkładałyby żywności.',
      'other': 'Wpływ tego poziomu na plony jest nieznany.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Rozważ rozejm. Zmęczenie wojną spada po zakończeniu wszystkich wojen.',
      'peace': 'W czasie pokoju zmęczenie wojną samo spada z każdą turą.',
      'frontier':
          'Zakładaj miasta blisko miasta rdzeniowego. Dbaj o spójność ich terytoriów.',
      'conqueredCities':
          'Podbite miasta dodatkowo obniżają stabilność. Wzmocnij porządek przed kolejnym podbojem.',
      'empireSize':
          'Każde kolejne miasto obniża stabilność. Przed ekspansją rozbuduj obecne miasta.',
      'population':
          'Duże miasta obniżają stabilność. Wznoś budynki, które poprawiają porządek.',
      'hegemonyPressure':
          'Kontrolujesz dużą część lądu. Odłóż dalszą ekspansję.',
      'relativeStanding':
          'Ponadprzeciętny udział w terytorium obniża stabilność. Wzmocnij porządek.',
      'buildings': 'Jeśli to możliwe, zbuduj ratusz lub pomnik.',
      'luxuries':
          'Zajmij pole z nowym rodzajem dobra luksusowego. Ten sam rodzaj daje premię tylko raz.',
      'research': 'Sprawdź, czy możesz zbadać Prawo lub Administrację.',
      'other': 'Sprawdź, co najbardziej obniża stabilność.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Szukaj miasta';

  @override
  String get empireNoMatchingCities => 'Nie znaleziono miast';

  @override
  String get empireSortAscending => 'Sortuj rosnąco';

  @override
  String get empireSortDescending => 'Sortuj malejąco';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Wczytywanie przeglądu imperium',
      'failed': 'Nie udało się wczytać przeglądu imperium.',
      'ready': 'Gotowe',
      'population': 'Populacja',
      'science': 'Nauka',
      'defense': 'Obrona',
      'producing': 'Produkuje',
      'idle': 'Bezczynne',
      'readyUnits': 'Gotowe jednostki',
      'idleCities': 'Miasta bez produkcji',
      'fortified': 'Umocnienie',
      'autoExploring': 'Automatyczna eksploracja',
      'autoWorking': 'Automatyczna praca',
      'building': 'Budowa',
      'working': 'Praca na polu',
      'enRoute': 'W drodze',
      'founding': 'Zakładanie miasta',
      'excavating': 'Wykopaliska',
      'other': 'Imperium',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Historia relacji',
      'loading': 'Wczytywanie historii relacji',
      'retry': 'Spróbuj ponownie',
      'empty': 'Brak zapisanych zmian.',
      'earlier': 'Wcześniejsze zmiany',
      'changes': 'Pokaż zmiany',
      'score': 'Ocena',
      'other': 'Historia relacji',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Zapisana korekta',
      'unitAttack': 'Atak na jednostkę',
      'cityAttack': 'Atak na miasto',
      'declarationOfWar': 'Wypowiedzenie wojny',
      'warmongerPenalty': 'Kara za agresję',
      'proposalAccepted': 'Przyjęcie propozycji',
      'proposalRejected': 'Odrzucenie propozycji',
      'messageResponse': 'Odpowiedź na wiadomość',
      'commonEnemyCooperation': 'Współpraca przeciw wspólnemu wrogowi',
      'goldGift': 'Dar złota',
      'promiseBroken': 'Złamana obietnica',
      'other': 'Zapisana korekta',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Tura $turn · zmiana $delta · ocena $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Tury $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Prośba dyplomatyczna',
      'minimize': 'Minimalizuj',
      'later': 'Później',
      'expired': 'Termin odpowiedzi minął',
      'other': 'Prośba dyplomatyczna',
    });
    return '$_temp0';
  }

  @override
  String diplomacyNoticeCount(int count) {
    return 'Dyplomacja ($count)';
  }

  @override
  String diplomacyEventText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Wiadomości dyplomatyczne',
      'contact': 'Nawiązano kontakt z tą cywilizacją.',
      'accepted': 'Propozycja przyjęta',
      'rejected': 'Propozycja odrzucona',
      'expired': 'Propozycja wygasła',
      'promiseBroken': 'Złamana obietnica',
      'close': 'Zamknij',
      'truceExpired': 'Rozejm wygasł',
      'other': 'Wiadomości dyplomatyczne',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Termin obietnicy: tura $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Otrzymano: tura $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Twój następny cel',
      'threat': 'Presja terytorialna',
      'other': 'Twój następny cel',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'Brak aktywnego celu zwycięstwa.',
      'conquest': 'Wyeliminuj pozostałych przeciwników.',
      'expandTerritory':
          'Dodatkowe przechodnie pola do opanowania: $remaining.',
      'holdTerritory':
          'Pozostałe kolejne tury utrzymania kontroli: $remaining.',
      'collectArtifacts':
          'Dodatkowe różne typy artefaktów do przechowania: $remaining.',
      'holdArtifacts':
          'Pozostałe kolejne tury utrzymania kolekcji: $remaining.',
      'awaitScore': 'Tury do rozstrzygnięcia punktowego: $remaining.',
      'ready': 'Próg i wymagany czas utrzymania zostały osiągnięte.',
      'other': 'Brak aktywnego celu zwycięstwa.',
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
          '$player zbliża się do progu kontroli. Brakujące pola: $hexes.',
      'holding':
          '$player utrzymuje próg kontroli. Przerwij kontrolę w ciągu $turns tur.',
      'imminent':
          '$player jest blisko zwycięstwa przez dominację. Pozostałe tury utrzymania: $turns.',
      'other': '$player zbliża się do progu kontroli. Brakujące pola: $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Wczytywanie ofert handlowych',
      'retry': 'Spróbuj ponownie',
      'war': 'Handel jest niedostępny podczas wojny.',
      'noPurchases': 'Brak zasobów dostępnych do zakupu.',
      'noExchanges': 'Brak dostępnych wymian zasobów.',
      'exchange': 'Wymiana zasobów',
      'other': 'Wymiana zasobów',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return 'Oddaj $offered za $requested';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'Ten partner nie oferuje teraz surowca „$resourceName”. Wybierz innego partnera lub inny surowiec.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Maksymalna płatność: $gold złota na turę';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Twoje zaznaczenie',
      'resources': 'Zasoby i cele',
      'menu': 'Menu gry',
      'orders': 'Rozkazy jednostek',
      'research': 'Badania',
      'city': 'Miasta i produkcja',
      'nextAction': 'Następna akcja',
      'endTurn': 'Zakończenie tury',
      'other': 'Twoje zaznaczenie',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Wybierz jednostkę lub miasto, aby zobaczyć dostępne działania. Przytrzymaj pole albo użyj inspekcji, aby wybrać jedną z jednostek, miasto lub teren.',
      'resources':
          'Otwórz zasób na górnym pasku, aby zobaczyć szczegóły. Panel celów pokazuje warunki zwycięstwa i bieżący postęp.',
      'menu':
          'W menu w lewym górnym rogu znajdziesz zapis gry lokalnej, dyplomację, warstwy mapy i ustawienia. Ikony z lewej otwierają cele, badania i przegląd imperium.',
      'orders':
          'Wskaż pole, aby zobaczyć trasę. Wybierz to samo pole ponownie lub użyj przycisku „Potwierdź ruch”. Aby zamknąć podgląd, wybierz „Anuluj” lub naciśnij Esc.',
      'research':
          'Otwórz badania, aby przejrzeć technologie, wymagania i rekomendacje. Wybierz dostępną technologię, gdy badania wymagają decyzji.',
      'city':
          'Wybierz własne miasto, aby sprawdzić gospodarkę i produkcję. Przejrzyj dostępne projekty i ich koszty przed zatwierdzeniem.',
      'nextAction':
          'Przycisk tury prowadzi do kolejnej jednostki, miasta lub wyboru badań. Wybierz licznik, aby zobaczyć wszystkie oczekujące działania.',
      'endTurn':
          'Gdy wszystko będzie gotowe, użyj przycisku tury. Zakończy on twoją turę lub zatwierdzi rozkazy do wspólnego rozliczenia. Przycisk pomocy ponownie otwiera poradnik.',
      'other':
          'Wybierz własną jednostkę lub miasto. Panel zaznaczenia pokaże szczegóły i dostępne działania.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Otwórz poradnik pierwszej tury',
      'minimize': 'Zminimalizuj poradnik',
      'previous': 'Wstecz',
      'next': 'Dalej',
      'done': 'Zakończ',
      'skip': 'Pomiń poradnik',
      'disable': 'Wyłącz poradnik',
      'other': 'Otwórz poradnik pierwszej tury',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Droga',
      'title': 'Dziennik aktywności',
      'close': 'Zamknij dziennik',
      'loading': 'Wczytywanie aktywności…',
      'failed': 'Nie udało się wczytać aktywności.',
      'empty': 'Brak zapisanych zdarzeń w tej kategorii.',
      'earlier': 'Wcześniejsze zdarzenia',
      'all': 'Wszystkie',
      'combat': 'Walka',
      'city': 'Miasta',
      'diplomacy': 'Dyplomacja',
      'technology': 'Technologia',
      'artifactExcavationStarted': 'Rozpoczęto wykopaliska',
      'artifactCarried': 'Podniesiono artefakt',
      'artifactStored': 'Zdeponowano artefakt',
      'other': 'Pozostałe',
      'timeline': 'Aktywność według tur',
      'details': 'Szczegóły',
      'focus': 'Pokaż zapisane miejsce',
      'truncated': 'Zachowano tylko najnowsze zdarzenia.',
      'partial': 'Wcześniejsze zdarzenia są niedostępne dla tego zapisu.',
      'production': 'Zwrócona produkcja',
      'delta': 'Zmiana relacji',
      'score': 'Punkty relacji',
      'expires': 'Wygasa w turze',
      'net': 'Bilans stabilności',
      'holdTurns': 'Utrzymane tury',
      'requiredHoldTurns': 'Wymagane tury',
      'victoryPoints': 'Punkty zwycięstwa',
      'goldPerTurn': 'Złoto na turę',
      'controlPercent': 'Kontrola terytorium (%)',
      'requiredControlPercent': 'Wymagana kontrola (%)',
      'unknownPlayer': 'Nieznany uczestnik',
      'accepted': 'Przyjęto',
      'rejected': 'Odrzucono',
      'combatResolved': 'Rozstrzygnięto walkę',
      'unitKilled': 'Jednostka pokonana',
      'unitRetreated': 'Jednostka wycofana',
      'cityFounded': 'Założono miasto',
      'cityBuiltBuilding': 'Ukończono budynek',
      'cityProducedUnit': 'Utworzono jednostkę',
      'cityBuiltWonder': 'Ukończono cud',
      'wonderProductionRefunded': 'Zwrócono produkcję cudu',
      'cityClaimedHex': 'Miasto poszerzyło granice',
      'cityCaptured': 'Zdobyto miasto',
      'cityDestroyed': 'Zniszczono miasto',
      'workerCompletedJob': 'Robotnik ukończył pracę',
      'technologyResearched': 'Odkryto technologię',
      'diplomaticScoreChanged': 'Zmieniono stosunki dyplomatyczne',
      'diplomaticProposalSent': 'Wysłano propozycję dyplomatyczną',
      'diplomaticProposalResponded': 'Odpowiedziano na propozycję',
      'diplomaticProposalExpired': 'Propozycja dyplomatyczna wygasła',
      'diplomaticMessageSent': 'Wysłano wiadomość dyplomatyczną',
      'diplomaticMessageResponded': 'Odpowiedziano na wiadomość',
      'diplomaticPromiseBroken': 'Złamano obietnicę dyplomatyczną',
      'diplomaticRelationChanged': 'Zmieniono status dyplomatyczny',
      'stabilityBandChanged': 'Zmieniła się stabilność',
      'mapObjectiveSecured': 'Zabezpieczono cel mapy',
      'dominationThresholdReached': 'Osiągnięto próg dominacji',
      'matchEnded': 'Mecz zakończony',
      'allPlayersSubmitted': 'Wszyscy zatwierdzili turę',
      'playerTimedOut': 'Upłynął czas tury',
      'playerKicked': 'Usunięto uczestnika',
      'playerResigned': 'Uczestnik zrezygnował',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Tura $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Szybka gra',
      'publicBrowse': 'Przeglądaj mecze publiczne',
      'publicHost': 'Utwórz mecz publiczny',
      'privateHost': 'Utwórz mecz prywatny',
      'privateJoin': 'Dołącz do meczu prywatnego',
      'other': 'Szybka gra',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Tryb multiplayer',
      'name': 'Nazwa meczu',
      'publicEmpty': 'Brak dostępnych meczów publicznych.',
      'publicTitle': 'Mecze publiczne',
      'more': 'Więcej meczów',
      'code': 'Kod zaproszenia',
      'joinPrivate': 'Dołącz przez zaproszenie',
      'copy': 'Kopiuj zaproszenie',
      'copied': 'Skopiowano zaproszenie.',
      'copyFailed': 'Nie udało się skopiować zaproszenia.',
      'inviteIntro': 'Udostępnij ten kod znajomym.',
      'quickWait':
          'Oczekiwanie na graczy. Mecz rozpocznie się automatycznie, gdy wszyscy się połączą.',
      'quickJoin': 'Znajdź mecz',
      'quickPreferred':
          'Preferowana cywilizacja zostanie wybrana, jeśli jest dostępna.',
      'unnamed': 'Mecz publiczny',
      'privateDenied':
          'Zaproszenie jest nieprawidłowe lub to lobby nie jest już dostępne.',
      'full': 'Lobby jest pełne. Odśwież listę.',
      'other': 'Mecze publiczne',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return 'Gracze: $occupied / $total';
  }

  @override
  String get onlineReferenceHelp =>
      'Odnośnik Online: zaloguj się na to samo konto i serwer, aby wznowić grę lub powtórkę.';

  @override
  String get onlineReferenceCompleted =>
      'Odnośnik do meczu Online jest gotowy.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Przed importem odnośnika Online zaloguj się na właściwe konto i serwer.';

  @override
  String get turnActionButtonLabel => 'Akcja';

  @override
  String get endTurnButtonLabel => 'Koniec tury';

  @override
  String get waitingTurnButtonLabel => 'Czeka';

  @override
  String get waitingForPlayersTooltip => 'Czeka na innych graczy';

  @override
  String submitTurnTooltip(int turn) {
    return 'Zgłoś gotowość w turze $turn';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'Koniec tury $turn';
  }

  @override
  String get nextActionTooltip => 'Przejdź do następnej akcji';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Przejdź do następnej akcji ($count pozostało)';
  }

  @override
  String get turnActionListTooltip => 'Wybierz akcję z listy';

  @override
  String get turnActionUnitKind => 'Jednostka';

  @override
  String get turnActionCityProductionKind => 'Miasto';

  @override
  String get turnActionResearchKind => 'Badania';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return '$cityName produkcja';
  }

  @override
  String get turnActionResearchLabel => 'Wybierz badanie';

  @override
  String get turnWorkLoadingTooltip => 'Wczytywanie akcji tury';

  @override
  String get bottomToolbarResolvingTurn => 'Rozliczanie tury';

  @override
  String get armyTitle => 'Armia';

  @override
  String get armyEmpty => 'Ta armia nie ma oddziałów.';

  @override
  String get armyUndisclosed => 'Skład armii nie został ujawniony.';

  @override
  String get armyUnknownTroop => 'Nieznany oddział';

  @override
  String get armyClose => 'Powrót do jednostki';

  @override
  String armyDetachTroop(String troop) {
    return 'Odłącz: $troop';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop: $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Szlak handlowy',
      'travelTitle': 'Podróż do miasta',
      'routeInstruction':
          'Wybierz miasto docelowe na mapie lub poniżej. Po dotarciu kupiec automatycznie wróci do miasta początkowego.',
      'travelInstruction':
          'Wybierz miasto docelowe na mapie lub poniżej. Ta podróż kończy się w jego centrum.',
      'cancelRoute': 'Anuluj wybór szlaku',
      'cancelTravel': 'Anuluj wybór podróży',
      'empty': 'Brak dostępnych miast docelowych.',
      'cancelRouteOrder': 'Anuluj szlak handlowy',
      'cancelTravelOrder': 'Anuluj obecną podróż',
      'sortName': 'Nazwa miasta',
      'sortTime': 'Czas podróży',
      'sortCost': 'Koszt ruchu',
      'other': 'Kupiec',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'Jednostka pracuje.',
      'fortified': 'Najpierw anuluj umocnienie.',
      'routeConflict': 'Najpierw anuluj obecny szlak handlowy.',
      'merchantNotInCity': 'Rozpocznij szlak z centrum własnego miasta.',
      'noDestination': 'Brak innego miasta docelowego.',
      'noPath': 'Brak drogi do miasta docelowego.',
      'matchFinished': 'Rozgrywka zakończona.',
      'turnPlayerNotActive': 'Poczekaj na swoją turę.',
      'stateRevisionOverflow': 'Akcja niedostępna.',
      'other': 'Akcja niedostępna.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points pkt ruchu';
  }

  @override
  String merchantDestinationCostCompact(String points) {
    return '$points PR';
  }

  @override
  String merchantDestinationEta(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tury',
      many: '$turns tur',
      few: '$turns tury',
      one: '1 tura',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'Nowa propozycja';

  @override
  String get diplomacyIncomingMessageTitle => 'Nowa depesza';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'Od: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Spotkano cywilizację';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'Na horyzoncie pojawiła się cywilizacja $civilizationName. To nowy sąsiad, rywal albo przyszły sojusznik.';
  }

  @override
  String get diplomacyNoticeOk => 'OK';

  @override
  String get diplomacyHideEncounters => 'Ukryj spotkania w tej grze';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Kazimierz Wielki',
      'ukraine': 'Jarosław Mądry',
      'germany': 'Otto von Bismarck',
      'france': 'Napoleon Bonaparte',
      'unitedKingdom': 'Królowa Wiktoria',
      'italy': 'Juliusz Cezar',
      'spain': 'Izabela I',
      'netherlands': 'Wilhelm Orański',
      'sweden': 'Gustaw Adolf',
      'russia': 'Katarzyna Wielka',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong Wielki',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Henryk Żeglarz',
      'india': 'Aśoka',
      'brazil': 'Pedro II',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juárez',
      'turkey': 'Sulejman Wspaniały',
      'saudiArabia': 'Ibn Saud',
      'egypt': 'Hatszepsut',
      'greece': 'Perykles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyProposalOffer(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'truce': 'Propozycja rozejmu',
      'friendship': 'Propozycja przyjaźni',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities':
          'Za dużo wojsk rozmieszczonych jest pod moimi miastami.',
      'citiesTooClose': 'Zakładasz miasta zbyt blisko moich granic.',
      'blockedRoutes': 'Twoje oddziały blokują moje szlaki.',
      'withdrawScouts': 'Proszę o wycofanie zwiadowców z mojego terytorium.',
      'avoidEscalation': 'Nasze cywilizacje powinny unikać dalszej eskalacji.',
      'commonEnemy': 'Wspólny wróg zagraża nam obu.',
      'expansionProvocation': 'Twoja ekspansja jest odbierana jako prowokacja.',
      'peacefulPraise': 'Doceniamy pokojowe relacje między naszymi ludami.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tur',
      few: '$count tury',
      one: '1 tura',
      zero: '0 tur',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Gotowe';

  @override
  String get turnEtaNoProgress => 'brak postępu';

  @override
  String get technologyUnlockEffect => 'Efekt';

  @override
  String get technologyButtonResearched => 'ZBADANE';

  @override
  String get technologyButtonActive => 'AKTYWNE';

  @override
  String get technologyButtonResearch => 'BADAJ';

  @override
  String get technologyButtonLocked => 'NIEDOSTĘPNE';

  @override
  String get technologyTreeTitle => 'DRZEWO TECHNOLOGII';

  @override
  String get technologyRecommendationsTitle => 'Rekomendowane badania';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Pokaż drzewo ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Warto teraz';

  @override
  String get technologyFullTreeTitle => 'Pełne drzewo technologii';

  @override
  String get technologyRecommendationsBackAction => 'Rekomendacje';

  @override
  String get technologyPrerequisitesNone => 'Brak';

  @override
  String get technologyStateCompleted => 'Ukończone';

  @override
  String get technologyStateInProgress => 'W toku';

  @override
  String get technologyStateAvailable => 'Dostępne';

  @override
  String get technologyDetailsUnlocks => 'Odblokowuje';

  @override
  String get technologyUnlockFieldImprovementCategory => 'Ulepszenie pola';

  @override
  String technologyBlockedBy(String technology) {
    return 'Blokowane przez: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Wymaga: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Budynek';

  @override
  String get productionCategoryUnit => 'Jednostka';

  @override
  String get productionCategoryWonder => 'Cud';

  @override
  String get technologyUnlocksNone => 'Brak bezpośrednich odblokowań';

  @override
  String get objectivesMenuClosePrefix => 'Zamknij cele';

  @override
  String get objectivesMenuOpenPrefix => 'Cele';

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
      other: '$count celów',
      few: '$count cele',
      one: '1 cel',
    );
    return '$_temp0';
  }

  @override
  String get objectivesMenuBadgeScore => 'PKT';

  @override
  String get objectivesMenuBadgeDomination => 'DOM';

  @override
  String get objectivesMenuDescriptorDomination => 'dominacja';

  @override
  String get objectivesMenuDescriptorDominationThreat => 'zagrożenie dominacją';

  @override
  String get objectivesMenuDescriptorScoreLead => 'obrona prowadzenia';

  @override
  String get objectivesMenuDescriptorScorePressure => 'presja punktów';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'aktywny cel';

  @override
  String get objectivesPanelTitle => 'CELE';

  @override
  String get objectiveMicroTooltipLabel => 'Dlaczego';

  @override
  String get objectiveOverviewGuidanceLabel => 'AKTYWNY CEL';

  @override
  String get objectiveOverviewStrategicLabel => 'PILNE';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'PRESJA PUNKTÓW';

  @override
  String get objectiveOverviewScoreProtectLabel => 'OBRONA PROWADZENIA';

  @override
  String get objectiveOverviewDominationHoldLabel => 'DOMINACJA';

  @override
  String get objectiveOverviewDominationThreatLabel => 'ZAGROŻENIE DOMINACJĄ';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Najważniejsze: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Postęp $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Fundament';

  @override
  String get objectivePhaseExpansion => 'Ekspansja';

  @override
  String get objectivePhasePressure => 'Presja';

  @override
  String get objectivePhaseEndgame => 'Finał';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ tempo nauki',
      'foundCapital': '+ baza produkcji',
      'exploreNearby': '+ lepsze decyzje',
      'queueWorker': '+ rozwój pól',
      'improveFirstHex': '+ mocniejsza ekonomia',
      'foundSecondCity': '+ skala imperium',
      'buildFirstBuilding': '+ trwała przewaga miasta',
      'improveThreeHexes': '+ stabilny przychód',
      'foundThirdCity': '+ skala mapowa',
      'exploreRegion': '+ plan strategiczny',
      'buildCombatForce': '+ bezpieczeństwo granic',
      'raiseStability': '+ stabilny wzrost',
      'holdDomination': '+ zwycięstwo mapowe',
      'breakDominationHold': '+ zatrzymane odliczanie',
      'holdScoreLead': '+ zwycięstwo punktowe',
      'overtakeScoreLeader': '+ szansa na zwycięstwo',
      'secureMapObjective': '+ nagrody celu',
      'breakMapObjectiveHold': '+ zablokowany cel',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'Badania zmieniają każdą kolejną turę w konkretny kierunek rozwoju.',
      'foundCapital':
          'Stolica uruchamia produkcję, wzrost i zasięg terytorium.',
      'exploreNearby':
          'Wczesne rozpoznanie pomaga wybrać miejsca pod miasta i uniknąć ślepych ruchów.',
      'queueWorker': 'Robotnik zamienia dobre pola w stały przyrost zasobów.',
      'improveFirstHex':
          'Pierwsze ulepszenie pokazuje, która ekonomia miasta ma rosnąć najszybciej.',
      'foundSecondCity':
          'Drugie miasto zwiększa tempo produkcji bez czekania na jedną stolicę.',
      'buildFirstBuilding':
          'Budynki zostają w mieście i skalują się przez wiele tur.',
      'improveThreeHexes':
          'Trzy ulepszenia tworzą stabilną bazę pod wojsko, badania lub ekspansję.',
      'foundThirdCity':
          'Trzecie miasto daje drugi front rozwoju i więcej decyzji co turę.',
      'exploreRegion':
          'Szersza mapa odsłania rywali, zasoby strategiczne i bezpieczne granice.',
      'buildCombatForce':
          'Stała osłona chroni osadników, robotników i rozwinięte miasta.',
      'raiseStability':
          'Przeciążone i niespokojne imperia tracą wzrost miast i część dochodów, dopóki stabilność nie wróci.',
      'holdDomination':
          'Utrzymaj wymagany udział w mapie przez kolejne tury, aby wygrać przez dominację.',
      'breakDominationHold':
          'Gdy kontrola rywala spadnie poniżej progu, odliczanie do dominacji zacznie się od nowa.',
      'holdScoreLead':
          'Po upływie limitu tur o zwycięstwie decyduje wynik punktowy. Utrzymaj prowadzenie do końca.',
      'overtakeScoreLeader':
          'Rozwijaj miasta, technologie, jednostki i ulepszenia. Remis punktowy w ostatniej turze oznacza remis w grze.',
      'secureMapObjective':
          'Cele mapowe mają trójkątne znaczniki i dają punkty zwycięstwa albo złoto dopiero po kolejnych turach kontroli.',
      'breakMapObjectiveHold':
          'Własna jednostka na celu kontestuje kontrolę i resetuje postęp rywala.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Wybierz badania';

  @override
  String get objectiveChooseResearchHint =>
      'Nadaj kierunek rozwoju, zanim minie pierwsza tura.';

  @override
  String get objectiveFoundCapitalTitle => 'Załóż pierwsze miasto';

  @override
  String get objectiveFoundCapitalHint =>
      'Osadnik powinien szybko zamienić dobry teren w stolicę.';

  @override
  String get objectiveExploreNearbyTitle => 'Odkryj okolicę';

  @override
  String get objectiveExploreNearbyHint =>
      'Wojownik powinien odsłonić pobliskie zasoby i miejsca pod miasta.';

  @override
  String get objectiveQueueWorkerTitle => 'Zleć robotnika';

  @override
  String get objectiveQueueWorkerHint =>
      'Robotnik zamienia żywność i produkcję z mapy w realną przewagę.';

  @override
  String get objectiveImproveFirstHexTitle => 'Ulepsz pierwsze pole';

  @override
  String get objectiveImproveFirstHexHint =>
      'Pierwsze ulepszenie powinno wesprzeć żywność, produkcję albo złoto.';

  @override
  String get objectiveFoundSecondCityTitle => 'Załóż drugie miasto';

  @override
  String get objectiveFoundSecondCityHint =>
      'Druga osada otwiera ekspansję bez zalewania mapy jednostkami.';

  @override
  String get objectiveBuildFirstBuildingTitle => 'Zbuduj pierwszy budynek';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'Pierwszy budynek powinien wzmacniać jedzenie, produkcję albo złoto.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Ulepsz trzy pola';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Kilka ulepszeń zmienia miasto z obozu startowego w gospodarkę.';

  @override
  String get objectiveFoundThirdCityTitle => 'Załóż trzecie miasto';

  @override
  String get objectiveFoundThirdCityHint =>
      'Trzecia osada tworzy prawdziwe imperium i drugi kierunek ekspansji.';

  @override
  String get objectiveExploreRegionTitle => 'Odkryj region';

  @override
  String get objectiveExploreRegionHint =>
      'Szeroka mapa ujawnia zasoby, rywali i miejsca warte obrony.';

  @override
  String get objectiveBuildCombatForceTitle => 'Zbuduj siłę obronną';

  @override
  String get objectiveBuildCombatForceHint =>
      'Kilka oddziałów pozwala chronić ekspansję i naciskać rywali.';

  @override
  String get objectiveRaiseStabilityTitle => 'Przywróć stabilność';

  @override
  String get objectiveRaiseStabilityHint =>
      'Twoje imperium jest przeciążone. Dodaj budynki porządku, podłącz luksusy lub skonsoliduj się, zanim wpadnie w niepokoje.';

  @override
  String get objectiveHoldDominationTitle => 'Utrzymaj dominację';

  @override
  String get objectiveHoldDominationHint =>
      'Jesteś nad progiem mapy. Utrzymaj kontrolę, aż odliczanie dobiegnie końca.';

  @override
  String get objectiveBreakDominationHoldTitle => 'Przerwij dominację rywala';

  @override
  String get objectiveBreakDominationHoldHint =>
      'Rywal jest nad progiem mapy. Odbierz mu terytorium, zanim utrzyma cel.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Utrzymaj prowadzenie';

  @override
  String get objectiveHoldScoreLeadHint =>
      'Limit tur jest blisko. Pilnuj wyniku i nie oddawaj przewagi w ostatnich turach.';

  @override
  String get objectiveOvertakeScoreLeaderTitle => 'Dogoń lidera punktów';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'Limit tur jest blisko. Potrzebujesz szybkiego przyrostu score albo osłabienia lidera.';

  @override
  String get objectiveSecureMapObjectiveTitle => 'Zabezpiecz cel mapowy';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Utrzymaj na tym polu jednostkę lub kontroluj je z miasta przez wymaganą liczbę tur.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle => 'Przerwij kontrolę rywala';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Wejdź na oznaczone pole, zanim rywal otrzyma nagrodę.';

  @override
  String get helpPopupsTitle => 'Podpowiedzi';

  @override
  String get autoTurnHintTitle => 'Automatyczne kończenie tur';

  @override
  String get autoTurnHintBody =>
      'Automatyczne kończenie tur wysyła turę, gdy nie ma już ważnych akcji. Automatyczne kończenie akcji możesz kontrolować osobno w opcjach mapy.';

  @override
  String get autoTurnHintEnableAction => 'Włącz';

  @override
  String get autoTurnHintDisableAction => 'Wyłącz';

  @override
  String get autoTurnHintStatusOn => 'Włączone';

  @override
  String get autoTurnHintStatusOff => 'Wyłączone';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Szybki przełącznik automatycznego prowadzenia tury.';

  @override
  String get firstTurnTutorialPopupTitle => 'Samouczek';

  @override
  String get firstTurnTutorialPopupSubtitle =>
      'Przewodnik po pierwszych turach';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Farma',
      'riverFarm': 'Farma rzeczna',
      'mine': 'Kopalnia',
      'lumberMill': 'Tartak',
      'pasture': 'Pastwisko',
      'camp': 'Obóz',
      'quarry': 'Kamieniołom',
      'fishingBoats': 'Łodzie rybackie',
      'orchard': 'Sad',
      'plantation': 'Plantacja',
      'vineyard': 'Winnica',
      'tradingPost': 'Faktoria',
      'prospectorCamp': 'Obóz poszukiwaczy',
      'horseRanch': 'Stadnina',
      'pearlDivers': 'Poławiacze pereł',
      'coalShaft': 'Szyb węglowy',
      'oilWell': 'Szyb naftowy',
      'bauxiteMine': 'Kopalnia boksytu',
      'uraniumMine': 'Kopalnia uranu',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Tryb ruchu';

  @override
  String get cityProductionAvailableLabel => 'Dostępny';

  @override
  String get cityProductionAvailableUnitLabel => 'Dostępna';

  @override
  String cityProductionCostShort(int production) {
    return '$production prod.';
  }

  @override
  String cityProductionPaceShort(int production) {
    return '$production prod./turę';
  }

  @override
  String get productionButtonLocked => 'NIEDOSTĘPNE';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep złota/turę';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'teren',
      'fortification': 'fortyfikacje',
      'technology': 'technologia',
      'counter': 'typ przeciwnika',
      'troopComposition': 'skład oddziału',
      'veterancy': 'doświadczenie',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => 'Dlaczego tak?';

  @override
  String get combatPreviewNoSourcesLine =>
      'Brak modyfikatorów: decydują bazowe statystyki jednostek i wynik walki.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return '$movement pola/turę';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Na dolnym pasku otwórz panel robotnika. Wybierz ulepszenie tego pola i zatwierdź budowę.';

  @override
  String get modeBannerAttackTargetingTitle => 'Atak';

  @override
  String get technologyEraFoundation => 'Podstawy';

  @override
  String get technologyEraSettlement => 'Osadnictwo';

  @override
  String get technologyEraExpansion => 'Ekspansja';

  @override
  String get technologyEraSpecialization => 'Specjalizacja';

  @override
  String get technologyEraIndustry => 'Przemysł';

  @override
  String get technologyEraStrategy => 'Strategia';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return '+$production produkcji za każdy kontrolowany zasób: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent złota w ekonomii miast';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount obrony miasta';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent produkcji jednostek w miastach';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return '+$percent siły armii';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount maksymalnego terytorium miasta';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount nauki na miasto';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Miej $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Kontroluj $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'pszenicę',
      'fish': 'ryby',
      'deer': 'zwierzynę',
      'sheep': 'owce',
      'rice': 'ryż',
      'cow': 'bydło',
      'apple': 'jabłka',
      'banana': 'banany',
      'citrus': 'cytrusy',
      'gold': 'złoto',
      'silver': 'srebro',
      'gems': 'klejnoty',
      'silk': 'jedwab',
      'spices': 'przyprawy',
      'cotton': 'bawełnę',
      'grapes': 'winogrona',
      'ivory': 'kość słoniową',
      'pearls': 'perły',
      'coffee': 'kawę',
      'cocoa': 'kakao',
      'tobacco': 'tytoń',
      'sugar': 'cukier',
      'iron': 'żelazo',
      'coal': 'węgiel',
      'oil': 'ropę',
      'aluminium': 'aluminium',
      'uranium': 'uran',
      'horses': 'konie',
      'marble': 'marmur',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Miej ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Kontroluj: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return '$value ataku';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return '$value obrony';
  }

  @override
  String get technologyEffectNoArmyStatsBonus => 'Brak bonusu statystyk armii';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts dla armii';
  }

  @override
  String get technologyDetailsBoosts => 'Boosty';

  @override
  String get technologyDetailsNoBoosts => 'Brak boostów';

  @override
  String get technologyBoostActiveBest =>
      'Aktualnie działa najlepszy dostępny boost.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (-$discount kosztu)';
  }

  @override
  String get firstTurnMovementTip => 'Wskaż pole, aby zaplanować ruch.';
}
