// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AonwLocalizationsFr extends AonwLocalizations {
  AonwLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get foundingChooseTiles =>
      'Sélectionnez les cases en surbrillance sur la carte.';

  @override
  String get foundingReady => 'Vous pouvez maintenant fonder la ville.';

  @override
  String get foundingTileList => 'Liste des cases';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Ici',
      'north': 'Nord',
      'northEast': 'Nord-est',
      'east': 'Est',
      'southEast': 'Sud-est',
      'south': 'Sud',
      'southWest': 'Sud-ouest',
      'west': 'Ouest',
      'northWest': 'Nord-ouest',
      'other': 'Ici',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Attaque';

  @override
  String get combatCancelAttack => 'Annuler l’attaque';

  @override
  String get combatAttackInstructionEmpty =>
      'Sélectionnez un ennemi surligné ou son hexagone pour voir la prévision du combat.';

  @override
  String get combatAttackInstructionSelected =>
      'Vérifiez la prévision du combat et confirmez l’attaque.';

  @override
  String get combatPreviewBody =>
      'Les dégâts et la riposte sont présentés sous forme de plages. Confirmez pour donner l’ordre d’attaquer.';

  @override
  String get combatForecastTitle => 'Prévision du combat';

  @override
  String get combatAttackerLabel => 'Attaquant';

  @override
  String get combatDefenderLabel => 'Défenseur';

  @override
  String researchUnlockSource(String technology) {
    return 'Débloqué par : $technology';
  }

  @override
  String get moveTargeting => 'Déplacer';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Menu principal';

  @override
  String get mainMenuWelcome =>
      'Bienvenue dans Age of New Worlds. Fondez des villes, dirigez vos commandants, découvrez de nouvelles terres et écrivez l’histoire de votre civilisation.';

  @override
  String get mainMenuSynopsisTitle => 'Bâtir · Rechercher · Commander';

  @override
  String get mainMenuWhatsNew => 'Nouveautés';

  @override
  String get singlePlayer => 'Solo';

  @override
  String get singlePlayerSublabel => 'Jouer contre l’ordinateur';

  @override
  String get multiplayerSublabel => 'Jouer en ligne';

  @override
  String get hotseat => 'Multijoueur local';

  @override
  String get hotseatSublabel => 'Plusieurs joueurs sur un même appareil';

  @override
  String get hotseatUnavailable =>
      'La configuration du multijoueur local n’est pas encore disponible.';

  @override
  String get hotseatHandoffTitle => 'Passez l’appareil';

  @override
  String hotseatHandoffBody(String name) {
    return 'Confiez l’appareil à $name. Sa carte reste masquée jusqu’à sa confirmation.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Continuer avec $name';
  }

  @override
  String get hotseatHandoffSwitching => 'Préparation du joueur suivant';

  @override
  String get hotseatHandoffFailure =>
      'Impossible d’ouvrir la session du joueur local suivant en toute sécurité.';

  @override
  String get loadGame => 'Charger une partie';

  @override
  String get loadGameSublabel => 'Sauvegardes et rediffusions';

  @override
  String get exitGame => 'Quitter';

  @override
  String get instructions => 'Manuel';

  @override
  String get creditsTitle => 'Crédits';

  @override
  String creditsCreatedBy(String name) {
    return 'Créé par $name';
  }

  @override
  String get devlogLinkLabel => 'Journal de développement : ernest.dev';

  @override
  String get feedbackTitle => 'Commentaires';

  @override
  String get feedbackDescription =>
      'Partagez vos idées, signalez des problèmes et suivez le développement avec la communauté d’Age of New Worlds.';

  @override
  String get openFeedback => 'Ouvrir r/aonw';

  @override
  String get externalLinkUnavailable =>
      'Les liens externes ne sont pas disponibles sur cette plateforme.';

  @override
  String get serverUpdateSoon =>
      'Une nouvelle version est prête et sera bientôt disponible sur cette plateforme. Consultez à nouveau votre boutique ou votre lanceur dans quelques instants.';

  @override
  String get continueGame => 'Continuer';

  @override
  String get resumingGame => 'Reprise de la partie';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get multiplayerTitle => 'Multijoueur';

  @override
  String get multiplayerUnavailable =>
      'Le multijoueur n’est pas disponible dans cette version.';

  @override
  String get loadingMultiplayer => 'Connexion au multijoueur';

  @override
  String get multiplayerAuthenticationTitle => 'Compte AoNW';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get displayNameLabel => 'Nom d’affichage';

  @override
  String get invalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get invalidPassword => 'Utilisez au moins 12 caractères.';

  @override
  String get invalidDisplayName => 'Saisissez un nom d’affichage.';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get createNewAccount => 'Créer un nouveau compte';

  @override
  String get useExistingAccount => 'Utiliser un compte existant';

  @override
  String get multiplayerLobbyTitle => 'Salon de la partie';

  @override
  String signedInAccount(String userId) {
    return 'Compte : $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Créer une partie en ligne';

  @override
  String get multiplayerSetupIntro =>
      'Choisissez votre civilisation et votre carte avant d’ouvrir la salle d’attente gérée par le serveur.';

  @override
  String get multiplayerTurnModeDescription =>
      'Tous les joueurs agissent au cours d’un même tour. Le moteur le résout une fois toutes les validations requises reçues ou le délai du serveur écoulé.';

  @override
  String get continueToLobby => 'Accéder au salon';

  @override
  String get createMultiplayerMatch => 'Créer une partie';

  @override
  String get joinMultiplayerMatch => 'Rejoindre une partie';

  @override
  String get matchIdLabel => 'Identifiant de la partie';

  @override
  String get playerSeatLabel => 'Place du joueur';

  @override
  String get playerSeatOne => 'Joueur un';

  @override
  String get playerSeatTwo => 'Joueur deux';

  @override
  String playerSeatNumber(int number) {
    return 'Joueur $number';
  }

  @override
  String get refreshMatches => 'Actualiser les parties';

  @override
  String get yourMatches => 'Vos parties';

  @override
  String get noMultiplayerMatches =>
      'Vous n’avez encore rejoint aucune partie.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Révision $revision · position d’événement $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'salle d’attente',
      'running': 'en cours',
      'finished': 'terminée',
      'abandoned': 'abandonnée',
      'other': 'inconnu',
    });
    return 'Statut : $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Salle d’attente de la partie';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Prêt',
      'connected': 'Connecté',
      'connecting': 'Connexion',
      'reconnecting': 'Reconnexion',
      'offline': 'Hors ligne',
      'open': 'Place libre',
      'other': 'Hors ligne',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Prêt';

  @override
  String get multiplayerNotReady => 'Pas prêt';

  @override
  String get multiplayerSeatOpen => 'Place libre';

  @override
  String get multiplayerHumanSeat => 'Humain';

  @override
  String get multiplayerAiSeat => 'Ordinateur';

  @override
  String get multiplayerHost => 'Hôte';

  @override
  String get multiplayerCurrentPlayer => 'Vous';

  @override
  String get markReady => 'Se déclarer prêt';

  @override
  String get markNotReady => 'Annuler l’état prêt';

  @override
  String get waitingForPlayers =>
      'Chaque joueur humain doit être connecté et prêt avant le début de la partie.';

  @override
  String get refreshMatch => 'Actualiser la partie';

  @override
  String get leaveMultiplayerMatch => 'Quitter la partie';

  @override
  String get multiplayerResignTitle => 'Abandonner cette partie ?';

  @override
  String get multiplayerResignBody =>
      'Votre participation prendra fin immédiatement. Cette action est irréversible.';

  @override
  String get multiplayerResignConfirm => 'Abandonner';

  @override
  String get multiplayerMatchTitle => 'Partie en ligne';

  @override
  String get multiplayerParticipants => 'Participants';

  @override
  String get multiplayerRemoveParticipant => 'Exclure';

  @override
  String get multiplayerRemoveParticipantTitle => 'Exclure ce participant ?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return 'Exclure $name de cette partie ? Ce participant ne pourra plus s’y reconnecter.';
  }

  @override
  String get cancelDialog => 'Annuler';

  @override
  String matchIdentifier(String matchId) {
    return 'Partie : $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Joueur : $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Tour $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Validations : $submitted sur $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Unités visibles : $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'connexion en cours',
      'ready': 'en ligne',
      'reconnecting': 'reconnexion en cours',
      'resyncing': 'synchronisation en cours',
      'failed': 'hors ligne',
      'closed': 'fermée',
      'other': 'indisponible',
    });
    return 'Connexion : $_temp0';
  }

  @override
  String get submitTurn => 'Valider le tour';

  @override
  String get reconnect => 'Se reconnecter';

  @override
  String get backToLobby => 'Retour au salon';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required':
          'Mettez le client à jour avant de vous connecter.',
      'authentication_required': 'Reconnectez-vous pour continuer.',
      'invalid_authentication_response':
          'La réponse d’authentification était invalide.',
      'authentication_identity_changed':
          'L’identité du compte a changé pendant l’actualisation.',
      'connection_interrupted':
          'La connexion a été interrompue. Reconnectez-vous pour synchroniser la partie.',
      'invalid_server_response':
          'La réponse du serveur a échoué à la validation.',
      'invalid_command_sequence':
          'La séquence de commandes n’était pas continue.',
      'invalid_resync_sequence': 'L’état synchronisé est revenu en arrière.',
      'invalid_match_lifecycle':
          'La réponse concernant le déroulement de la partie était incohérente.',
      'match_not_found': 'La partie est introuvable.',
      'match_not_started': 'L’hôte n’a pas encore lancé la partie.',
      'match_already_started': 'La partie a déjà commencé.',
      'host_required': 'Seul l’hôte peut effectuer cette action.',
      'lobby_not_ready':
          'Chaque joueur humain doit être connecté et prêt avant le début de la partie.',
      'participant_not_claimable':
          'Les places contrôlées par l’ordinateur ne peuvent pas être occupées par un joueur.',
      'participant_not_active': 'Ce participant n’est plus actif.',
      'invalid_kick_target': 'L’hôte ne peut pas s’exclure lui-même.',
      'player_seat_taken': 'Cette place est déjà occupée.',
      'other': 'La requête multijoueur n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'Comment jouer';

  @override
  String get helpIntroduction =>
      'Bâtissez une civilisation tour après tour. Le moteur applique toutes les règles ; ce guide explique les décisions disponibles dans le client.';

  @override
  String get helpObjectiveTitle => 'Poursuivez votre objectif';

  @override
  String get helpObjectiveBody =>
      'Étendez votre territoire, développez vos villes et accomplissez les objectifs du scénario avant votre adversaire. Ouvrez les objectifs stratégiques sur la carte pour consulter les buts définis pour le scénario.';

  @override
  String get helpMapTitle => 'Explorez et commandez';

  @override
  String get helpMapBody =>
      'Sélectionnez un hexagone visible pour l’inspecter. Sélectionnez votre unité, choisissez une destination en surbrillance et confirmez l’itinéraire. Le clavier, la manette et les commandes tactiles utilisent les mêmes commandes.';

  @override
  String get helpDevelopmentTitle => 'Développez votre civilisation';

  @override
  String get helpDevelopmentBody =>
      'Utilisez les panneaux de ville, recherche, production, ouvriers, logistique, artefacts et diplomatie lorsque leurs actions deviennent disponibles.';

  @override
  String get helpTurnTitle => 'Terminez le tour au bon moment';

  @override
  String get helpTurnBody =>
      'Achevez vos actions, puis terminez le tour. L’ordinateur accomplit son tour selon les règles du moteur avant de vous rendre la main.';

  @override
  String get helpSaveReplayTitle => 'Sauvegardez et analysez';

  @override
  String get helpSaveReplayBody =>
      'Sauvegardez depuis la carte. Continuer ouvre la dernière sauvegarde valide ; la rediffusion permet de revoir l’historique des commandes validées sans modifier la partie.';

  @override
  String get startOnboarding => 'Lancer la visite guidée';

  @override
  String get onboardingTitle => 'Visite guidée';

  @override
  String onboardingProgress(int step, int count) {
    return 'Étape $step sur $count';
  }

  @override
  String get onboardingExploreTitle => 'Lisez la carte';

  @override
  String get onboardingExploreBody =>
      'La carte ne montre que les informations visibles par votre joueur. Sélectionnez des hexagones pour inspecter le terrain, les villes et les unités, puis déplacez ou zoomez la vue pour préparer votre prochaine action.';

  @override
  String get onboardingCommandTitle => 'Donnez des ordres précis';

  @override
  String get onboardingCommandBody =>
      'Les destinations et actions disponibles sont fournies par le moteur de jeu. Faites votre choix, examinez l’aperçu et confirmez ; les commandes refusées ou périmées ne modifient jamais la partie.';

  @override
  String get onboardingDevelopTitle => 'Prenez un avantage durable';

  @override
  String get onboardingDevelopBody =>
      'Villes, production, recherche, ouvriers, logistique, artefacts et diplomatie façonnent votre stratégie. Leurs panneaux proposent uniquement les actions actuellement autorisées par le moteur.';

  @override
  String get onboardingContinueTitle => 'Reprenez en toute confiance';

  @override
  String get onboardingContinueBody =>
      'Sauvegardez l’état validé de la partie avant de quitter. Continuer le vérifie dans une nouvelle session du moteur ; la rediffusion permet de consulter le même historique sans le modifier.';

  @override
  String get previousOnboardingStep => 'Précédent';

  @override
  String get nextOnboardingStep => 'Suivant';

  @override
  String get skipOnboarding => 'Passer';

  @override
  String get finishOnboarding => 'Créer une partie';

  @override
  String get newGameTitle => 'Créer une partie locale';

  @override
  String get singlePlayerSetupTitle => 'Jouer contre l’ordinateur';

  @override
  String get singlePlayerSetupIntro =>
      'Choisissez votre civilisation et configurez votre partie.';

  @override
  String get hotseatSetupTitle => 'Jouer en multijoueur local';

  @override
  String get hotseatSetupIntro =>
      'Partagez un même appareil. La vue de chaque joueur humain reste masquée jusqu’à ce que le joueur suivant confirme qu’il a reçu l’appareil.';

  @override
  String get chooseCivilizationTitle => 'Choisir une civilisation';

  @override
  String get gameSetupTitle => 'Configuration de la partie';

  @override
  String get gamePaceTitle => 'Rythme de jeu';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 min',
      'normal90': '≈ 90 min',
      'long120': '≈ 120 min',
      'unlimited': 'Sans limite',
      'other': 'Inconnu',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Mode de tours';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Traditionnel',
      'simultaneous': 'Simultané',
      'other': 'Inconnu',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Les civilisations jouent et résolvent leurs tours l’une après l’autre.';

  @override
  String get turnModeSimultaneousDescription =>
      'Vous et l’ordinateur agissez au cours d’un même tour, puis le moteur résout les phases communes.';

  @override
  String get opponentsTitle => 'Adversaires';

  @override
  String get opponentControlLabel => 'Contrôle de l’adversaire';

  @override
  String opponentNumberLabel(int number) {
    return 'Adversaire $number';
  }

  @override
  String get humanOpponent => 'Joueur humain';

  @override
  String get aiOpponent => 'Ordinateur';

  @override
  String get mapSetupTitle => 'Carte';

  @override
  String get mapSetupBody =>
      'Une carte compacte de 7 × 7 cases, conçue pour une partie à deux civilisations.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players civilisations';
  }

  @override
  String get victoryPathsTitle => 'Voies vers la victoire';

  @override
  String get victoryPathsBody =>
      'La conquête, la domination, la culture et le score sont évalués par le moteur de jeu.';

  @override
  String get settlementToEmpireTitle => 'D’une colonie à un empire';

  @override
  String get settlementToEmpireBody =>
      'Explorez, fondez des villes, menez des recherches, formez des armées et bâtissez des avantages durables.';

  @override
  String get continueToSummary => 'Accéder au récapitulatif';

  @override
  String get gameSummaryTitle => 'L’expédition est prête';

  @override
  String get gameSummaryIntro =>
      'Vérifiez chaque participant local avant de créer la partie.';

  @override
  String get summaryModeLabel => 'Mode';

  @override
  String get summaryTurnModeLabel => 'Tours';

  @override
  String get summaryCivilizationLabel => 'Votre civilisation';

  @override
  String get summaryOpponentLabel => 'Adversaire';

  @override
  String get summaryMapLabel => 'Carte';

  @override
  String get summaryFogLabel => 'Brouillard de guerre';

  @override
  String get summaryAiLabel => 'Profil de l’ordinateur';

  @override
  String get changeSetup => 'Modifier la configuration';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Solo',
      'hotseat': 'Multijoueur local',
      'other': 'Partie locale',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Humain',
      'ai': 'Ordinateur',
      'other': 'Inconnu',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Activé',
      'disabled': 'Désactivé',
      'other': 'Inconnu',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Joueur 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Joueur $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Ordinateur $number';
  }

  @override
  String get scenarioLabel => 'Carte';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Initiation',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Carte locale',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Votre pays';

  @override
  String get aiCountryLabel => 'Pays de l’IA';

  @override
  String get aiDifficultyLabel => 'Difficulté de l’IA';

  @override
  String get aiPersonaLabel => 'Personnalité de l’IA';

  @override
  String get fogOfWarLabel => 'Brouillard de guerre';

  @override
  String get startGame => 'Lancer la partie';

  @override
  String get startingGame => 'Lancement de la partie';

  @override
  String get localGameStartFailed => 'Impossible de lancer la partie locale.';

  @override
  String get saveGame => 'Sauvegarder la partie';

  @override
  String get savingGame => 'Sauvegarde en cours';

  @override
  String get gameSaved => 'Partie sauvegardée';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'La sauvegarde n’est pas disponible pour cette session.',
      'exportFailed': 'Impossible d’exporter la partie.',
      'writeFailed': 'Impossible d’enregistrer le fichier de sauvegarde.',
      'other': 'Impossible de sauvegarder la partie.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Les sauvegardes ne sont pas disponibles sur cette plateforme.',
      'missing': 'Aucune sauvegarde trouvée.',
      'unreadable': 'Impossible de lire la sauvegarde.',
      'incompatible':
          'La sauvegarde est invalide ou incompatible avec le jeu actuel.',
      'other': 'Impossible de reprendre la partie sauvegardée.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Charger une partie';

  @override
  String get loadGameEmpty => 'Aucune sauvegarde trouvée.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Solo · $scenario';
  }

  @override
  String get importSave => 'Importer une sauvegarde';

  @override
  String get exportSave => 'Exporter';

  @override
  String get saveTransferUnavailable =>
      'L’importation et l’exportation de sauvegardes ne sont pas disponibles sur cette plateforme.';

  @override
  String saveImportCompleted(String map) {
    return '$map a été importée dans une sauvegarde distincte.';
  }

  @override
  String saveExportCompleted(String map) {
    return '$map a été exportée.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Le transfert de sauvegardes n’est pas disponible sur cette plateforme.',
      'unreadable': 'Impossible de lire le fichier de sauvegarde sélectionné.',
      'tooLarge':
          'Le fichier de sauvegarde sélectionné dépasse la limite de 16 Mio.',
      'incompatible':
          'La sauvegarde sélectionnée est invalide ou ne correspond à aucune carte, aucun ensemble de règles ou aucune version du moteur installés.',
      'missing': 'La sauvegarde sélectionnée n’existe plus.',
      'writeFailed': 'Impossible d’enregistrer la sauvegarde importée.',
      'exportFailed': 'Impossible d’exporter le fichier de sauvegarde.',
      'other': 'Impossible de terminer le transfert de sauvegarde.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Rediffusion';

  @override
  String get loadingReplay => 'Chargement de la rediffusion';

  @override
  String get replayUnavailable =>
      'La lecture des rediffusions n’est pas disponible.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'La lecture des rediffusions n’est pas disponible sur cette plateforme.',
      'missing':
          'Aucune rediffusion trouvée. Sauvegardez d’abord une partie locale.',
      'unreadable': 'Impossible de lire le fichier de rediffusion.',
      'incompatible':
          'La rediffusion est invalide ou incompatible avec le jeu actuel.',
      'seekFailed': 'Impossible de charger l’étape demandée de la rediffusion.',
      'other': 'Impossible d’ouvrir la rediffusion.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Carte de la rediffusion';

  @override
  String get replayControls => 'Commandes de rediffusion';

  @override
  String get playReplay => 'Lire la rediffusion';

  @override
  String get pauseReplay => 'Mettre la rediffusion en pause';

  @override
  String get saveAndExit => 'Enregistrer et quitter';

  @override
  String get exitWithoutSaving => 'Quitter sans enregistrer';

  @override
  String get unsavedGameWarning =>
      'Si vous quittez sans enregistrer, vous perdrez les modifications depuis la dernière sauvegarde.';

  @override
  String get gameMenuTitle => 'Menu du jeu';

  @override
  String get mapLayersTitle => 'Couches de la carte';

  @override
  String get backToMenu => 'Retour au menu principal';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position sur $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return 'Vitesse $value×';
  }

  @override
  String get aiTurnRunning => 'L’ordinateur joue son tour.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed': 'Impossible de terminer le tour de l’ordinateur.',
      'responseIncompatible':
          'La réponse du tour de l’ordinateur est incompatible avec ce client.',
      'incomplete':
          'L’ordinateur n’a pas terminé son tour dans la limite de commandes autorisée.',
      'other': 'Impossible de terminer le tour de l’ordinateur.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Joueur';

  @override
  String get defaultAiName => 'Ordinateur';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Pologne',
      'ukraine': 'Ukraine',
      'germany': 'Allemagne',
      'france': 'France',
      'unitedKingdom': 'Royaume-Uni',
      'italy': 'Italie',
      'spain': 'Espagne',
      'netherlands': 'Pays-Bas',
      'sweden': 'Suède',
      'russia': 'Russie',
      'unitedStates': 'États-Unis',
      'canada': 'Canada',
      'china': 'Chine',
      'korea': 'Corée',
      'japan': 'Japon',
      'portugal': 'Portugal',
      'india': 'Inde',
      'brazil': 'Brésil',
      'indonesia': 'Indonésie',
      'mexico': 'Mexique',
      'turkey': 'Turquie',
      'saudiArabia': 'Arabie saoudite',
      'egypt': 'Égypte',
      'greece': 'Grèce',
      'other': 'Pays inconnu',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Facile',
      'normal': 'Normale',
      'hard': 'Difficile',
      'veryHard': 'Très difficile',
      'other': 'Difficulté inconnue',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Équilibrée',
      'aggressive': 'Agressive',
      'expansive': 'Expansionniste',
      'economic': 'Économique',
      'scientific': 'Scientifique',
      'other': 'Personnalité inconnue',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Page inconnue';

  @override
  String get pageUnavailable => 'Page indisponible';

  @override
  String unknownRouteMessage(String location) {
    return 'Page inconnue : $location';
  }

  @override
  String get missingRouteLocation => '(absente)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Carte $mapId, $cols par $rows hexagones';
  }

  @override
  String get mapInputHint =>
      'Utilisez WASD ou les flèches pour déplacer la caméra, Entrée pour sélectionner, M pour déplacer une unité, I pour inspecter, R pour changer de vue, les crochets pour parcourir les actions en attente et Espace pour passer à l’action suivante ou terminer le tour. Tab permet de parcourir les commandes. Maintenez une case appuyée pour choisir un objet. Exécutez le déplacement affiché en aperçu avec Confirmer ; activez le bouton avec Tab et Entrée.';

  @override
  String locationOption(int index) {
    return 'Destination $index';
  }

  @override
  String get tileDetails => 'Détails de la case';

  @override
  String get unexploredTile => 'Case inexplorée';

  @override
  String get turnNextUnit => 'Unité suivante';

  @override
  String get turnChooseProduction => 'Choisir la production';

  @override
  String get turnSelectUnit => 'Choisir une unité';

  @override
  String get artifactOnMap => 'Sur la carte';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns tours restants',
      one: '$remainingTurns tour restant',
    );
    return 'Fouilles · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Tours de contrôle requis : $holdTurns · Points de victoire : $victoryPoints · Or par tour : $goldPerTurn';
  }

  @override
  String get noHexSelected => 'Aucun hexagone sélectionné';

  @override
  String get mapViewModeTooltip => 'Changer le mode d’affichage de la carte';

  @override
  String get mapViewGraphicUnavailable =>
      'La vue graphique n’est pas disponible pour cette carte.';

  @override
  String get mapViewModeGraphic => 'Graphique';

  @override
  String get mapViewModeTiles => 'Cases';

  @override
  String get selectionTerrain => 'Terrain';

  @override
  String unitLabel(String unitId) {
    return 'Unité $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Cases de repli · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Case de repli · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Afficher le trajet de repli le moins coûteux';

  @override
  String get withdrawalPreviewNext => 'Afficher le trajet de repli suivant';

  @override
  String get withdrawalPreviewFocus => 'Centrer la carte sur la case de repli';

  @override
  String get withdrawalNoTile => 'Aucune case de repli ce tour-ci';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'Aucune case libre et visible à portée',
      'promise': 'Cases trop proches des villes concernées par vos promesses',
      'threat': 'Toutes les cases sont à portée d’ennemis visibles',
      'mixed': 'Cases trop proches des villes ou à portée de l’ennemi',
      'other': 'Aucune case sûre à portée',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Chercher un trajet plus long';

  @override
  String get withdrawalFindingRoute => 'Vérification des trajets…';

  @override
  String get withdrawalNoRoute =>
      'Aucun trajet trouvé vers les cases visibles à proximité';

  @override
  String get withdrawalRouteFailed =>
      'Impossible de vérifier les trajets. Réessayez.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Trajet proposé · risque faible',
      'tight': 'Trajet proposé · délai serré',
      'high': 'Trajet proposé · risque élevé',
      'other': 'Trajet proposé',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · sortie de la zone au tour $exitTurn · échéance au tour $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Arrêt à portée de l’ennemi au tour $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Compare jusqu’à huit destinations proches. Le risque de rompre une promesse dépend des arrêts prévus et des villes visibles. La situation peut changer avant l’arrivée.';

  @override
  String get withdrawalTileHelp =>
      'Choisissez une case accessible ce tour-ci, hors de portée des ennemis visibles et à plus de 2 cases des villes visibles concernées par vos promesses.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Destination près de $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Arrêt près de $city au tour $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'Dès le tour $turn, gardez plus de 2 cases de distance.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Coût du trajet $totalCost · reste $remaining';
  }

  @override
  String get confirmMove => 'Confirmer le déplacement';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tours',
      one: '$turns tour',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Choisissez une destination. Les marques indiquent les cases à portée ce tour-ci.';

  @override
  String get movingUnit => 'Déplacement de l’unité';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Actions de l’unité',
      'fortify': 'Fortifier',
      'skip': 'Passer',
      'cancel': 'Annuler l’action',
      'executing': 'Exécution de l’action de l’unité',
      'logisticsTitle': 'Logistique',
      'logisticsLoading': 'Chargement des options logistiques',
      'logisticsEmpty':
          'Aucune action logistique n’est disponible actuellement.',
      'autoExplore': 'Exploration automatique',
      'merchantRoute': 'Affecter une route commerciale',
      'merchantTravel': 'Rejoindre une ville',
      'detachTroop': 'Détacher une troupe',
      'heal': 'Soigner',
      'stopHealing': 'Arrête de guérir',
      'stopFortifying': 'Arrête de fortifier',
      'cancelAutoExplore': 'Annuler l\'exploration',
      'cancelAutoWork': 'Annuler le travail automatique',
      'cancelExcavation': 'Annuler l\'excavation des artefacts',
      'cancelAttack': 'Annuler l\'attaque',
      'cancelWorkerBuild': 'Annuler la construction d\'amélioration',
      'endWorkerAssignment': 'Terminer le travail',
      'cancelTradeRouteSelection':
          'Annuler la sélection de l\'itinéraire commercial',
      'cancelMerchantMoveToCity': 'Annuler le voyage en ville',
      'cancelCommanderMerge': 'Annuler la fusion des troupes',
      'cancelMove': 'Annuler le déplacement',
      'other': 'Action de l’unité',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'La demande d’action de l’unité n’a pas pu aboutir.',
      'responseIncompatible':
          'La réponse à l’action de l’unité est incompatible avec ce client.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'stale': 'L’état de la partie a changé. Vérifiez l’unité et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'unitUnavailable': 'Cette unité ne peut plus recevoir d’ordres.',
      'unitBusy':
          'Cette unité est occupée et ne peut pas effectuer cette action maintenant.',
      'internal': 'Impossible d’appliquer l’action de l’unité. Réessayez.',
      'logisticsRequestFailed': 'La demande logistique n’a pas pu aboutir.',
      'logisticsResponseIncompatible':
          'La réponse logistique est incompatible avec ce client.',
      'logisticsOptionUnavailable':
          'Cette option logistique n’est plus disponible.',
      'combatFailureRequestFailed': 'La demande de combat n’a pas pu aboutir.',
      'combatFailureResponseIncompatible':
          'La réponse de combat est incompatible avec ce client.',
      'combatFailureSessionUnavailable':
          'La session de jeu locale n’est pas disponible.',
      'combatFailureTargetUnavailable':
          'Aucun aperçu d’attaque n’est disponible pour cette cible.',
      'combatFailureStaleRevision':
          'L’état de la partie a changé. Vérifiez-le et réessayez.',
      'combatFailureMatchFinished': 'La partie est déjà terminée.',
      'combatFailureAttackerNotFound':
          'L’unité attaquante n’est plus disponible.',
      'combatFailureAttackerNotControlled':
          'Ce joueur ne contrôle pas l’unité attaquante.',
      'combatFailureAttackerUnavailable':
          'L’unité attaquante n’est pas disponible.',
      'combatFailureAttackerExhausted': 'L’unité attaquante est épuisée.',
      'combatFailureAttackerOutOfBounds':
          'L’unité attaquante se trouve hors de la carte.',
      'combatFailureAttackerCannotAttack': 'Cette unité ne peut pas attaquer.',
      'combatFailureAttackTargetNotVisible': 'La cible n’est pas visible.',
      'combatFailureAttackTargetOutOfBounds':
          'La cible se trouve hors de la carte.',
      'combatFailureAttackTargetNotFound':
          'Aucune cible ne se trouve à cet endroit.',
      'combatFailureAttackTargetNotEnemy': 'Cette cible n’est pas un ennemi.',
      'combatFailureAttackTargetProtectedByTreaty':
          'Un traité protège cette cible.',
      'combatFailureAttackTargetOutOfRange': 'La cible est hors de portée.',
      'combatFailureAttackCityHasNoHealth':
          'Cette ville ne peut pas être attaquée.',
      'combatFailureTurnPlayerNotActive':
          'Ce joueur ne peut pas agir maintenant.',
      'combatFailureStateRevisionOverflow':
          'L’état du jeu ne peut plus progresser.',
      'combatFailureUnitDefinitionMissing':
          'Cette unité n’a pas de définition de combat.',
      'other': 'Impossible d’effectuer l’action de l’unité.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'Nouveaux événements · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Bilan du tour $turn';
  }

  @override
  String completedTurnCount(int count) {
    return 'Événements enregistrés · $count';
  }

  @override
  String get completedTurnEmpty => 'Aucun événement enregistré pour ce tour.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Retrait avant la fin du tour $turn';
  }

  @override
  String get turnActionForeignContact => 'Unité étrangère en vue';

  @override
  String get turnActionAwaitingOrders => 'En attente d’ordres';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'TOUR $turn',
      'progress': 'Prêts : $submitted sur $required',
      'other': 'TOUR $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'À vous de jouer',
      'statusFinished': 'Tour terminé',
      'statusSubmitted': 'Tour validé',
      'statusWaiting': 'En attente',
      'statusPendingAction': 'Action requise',
      'actionEnd': 'Terminer le tour',
      'actionSubmit': 'Valider le tour',
      'actionSubmitting': 'Validation du tour',
      'actionEnding': 'Fin du tour en cours',
      'outcomeConquest': 'Victoire par conquête',
      'outcomeDomination': 'Victoire par domination',
      'outcomeCultural': 'Victoire culturelle',
      'outcomeScore': 'Victoire au score',
      'outcomeResignation': 'Partie terminée par abandon',
      'outcomeDraw': 'Match nul',
      'outcomeOngoing': 'Partie en cours',
      'activityTitle': 'Activité',
      'activityArtifact': 'Activité des artefacts',
      'activityCity': 'Activité des villes',
      'activityResearch': 'Avancée de la recherche',
      'activityObjective': 'Mise à jour d’un objectif stratégique',
      'activityOutcome': 'Résultat de la partie mis à jour',
      'activityCombat': 'Activité des combats',
      'activityDiplomacy': 'Activité diplomatique',
      'activityUnit': 'Activité des unités',
      'activityTurn': 'Tour mis à jour',
      'activityWorker': 'Travaux de l’ouvrier terminés',
      'combatTitle': 'Combat',
      'combatLoading': 'Chargement de l’aperçu du combat',
      'combatTarget': 'Cible',
      'combatDistance': 'Distance',
      'combatOutgoing': 'Dégâts infligés',
      'combatRetaliation': 'Dégâts de riposte',
      'combatNone': 'Aucun',
      'combatCapture': 'Capturer la ville',
      'combatDestroy': 'Détruire la ville',
      'combatConfirm': 'Confirmer l’attaque',
      'combatExecuting': 'Résolution du combat',
      'combatResolved': 'Combat résolu',
      'combatAttackerHp': 'Santé de l’attaquant',
      'combatDefenderHp': 'Santé du défenseur',
      'combatEventUnitAttacked': 'Unité attaquée',
      'combatEventCityAttacked': 'Ville attaquée',
      'combatEventCombatResolved': 'Combat résolu',
      'combatEventUnitGainedExperience': 'Unité ayant gagné de l’expérience',
      'combatEventUnitKilled': 'Unité vaincue',
      'combatEventUnitRetreated': 'Unité repliée',
      'combatEventCityCaptured': 'Ville capturée',
      'combatEventCityDestroyed': 'Ville détruite',
      'combatEventDiplomaticScoreChanged': 'Relation diplomatique modifiée',
      'other': 'Activité du jeu',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'La demande de tour n’a pas pu aboutir.',
      'responseIncompatible':
          'La réponse du tour est incompatible avec ce client.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'stale_revision':
          'L’état de la partie a changé. Vérifiez-le et réessayez.',
      'match_finished': 'La partie est déjà terminée.',
      'turn_player_not_controlled':
          'Ce joueur ne peut pas terminer le tour actuel.',
      'turn_player_not_active': 'Ce joueur n’est pas actif.',
      'turn_scope_invalid': 'Le périmètre du tour actuel est invalide.',
      'turn_processor_unsupported':
          'Un traitement nécessaire au tour n’est pas disponible.',
      'turn_number_overflow':
          'Le numéro du prochain tour dépasse la limite autorisée.',
      'state_revision_overflow':
          'La révision de la partie ne peut plus être augmentée.',
      'other': 'Impossible de terminer le tour.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Chargement de la carte';

  @override
  String get mapLoadingFailed => 'Échec du chargement de la carte';

  @override
  String get mapUnavailable => 'Carte indisponible';

  @override
  String get mapAdapterUnavailable =>
      'L’adaptateur natif du jeu n’est pas disponible sur cette plateforme.';

  @override
  String get mapClientIncompatible =>
      'L’adaptateur natif du jeu est incompatible avec ce client.';

  @override
  String get mapLoadSuperseded =>
      'Une demande de carte plus récente a remplacé celle-ci.';

  @override
  String get mapLoadFailure => 'Impossible de charger la carte.';

  @override
  String get movementRequestFailed =>
      'La demande de déplacement n’a pas pu aboutir.';

  @override
  String get movementResponseIncompatible =>
      'La réponse de déplacement est incompatible avec ce client.';

  @override
  String get movementSessionUnavailable =>
      'La session de jeu locale n’est pas disponible.';

  @override
  String get moveRejectedStale =>
      'L’état de la partie a changé. Vérifiez la dernière position et réessayez.';

  @override
  String get moveRejectedUnitUnavailable =>
      'Cette unité n’est plus disponible pour un déplacement.';

  @override
  String get moveRejectedUnitBusy =>
      'Cette unité est occupée et ne peut pas se déplacer maintenant.';

  @override
  String get moveRejectedTargetUnavailable =>
      'Cette destination n’est pas disponible.';

  @override
  String get moveRejectedMovementInsufficient =>
      'L’unité n’a pas assez de points de déplacement restants.';

  @override
  String get moveRejectedPathUnavailable =>
      'Aucun itinéraire valide ne mène à cette destination.';

  @override
  String get moveRejectedInternal =>
      'Impossible d’appliquer le déplacement. Réessayez.';

  @override
  String get retry => 'Réessayer';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get audioSettings => 'Audio';

  @override
  String get cameraSettings => 'Caméra';

  @override
  String get cameraSensitivity => 'Sensibilité du zoom';

  @override
  String get animationSettings => 'Animations';

  @override
  String get showUnitMovementAnimations =>
      'Afficher les animations de déplacement des unités';

  @override
  String get showUnitIdleAnimations =>
      'Afficher les animations des unités au repos';

  @override
  String get showRouteAnimations =>
      'Afficher les animations des itinéraires prévus';

  @override
  String get showCombatAnimations => 'Afficher les animations de combat';

  @override
  String get cinematicCamera => 'Caméra cinématique';

  @override
  String get smoothCameraMovement => 'Mouvement fluide de la caméra';

  @override
  String get mapSettings => 'Carte';

  @override
  String get mapGrid => 'Bordures des hexagones';

  @override
  String get mapGridDescription =>
      'Afficher des bordures noires autour des hexagones de la carte.';

  @override
  String get mapResourceIcons => 'Icônes des ressources';

  @override
  String get mapResourceIconsDescription =>
      'Afficher les ressources disponibles sur les hexagones de la carte.';

  @override
  String get mapTerrainIcons => 'Icônes du terrain';

  @override
  String get mapTerrainIconsDescription =>
      'Afficher les caractéristiques du terrain de chaque hexagone.';

  @override
  String get mapHeightBadges => 'Indicateurs de hauteur';

  @override
  String get mapHeightBadgesDescription =>
      'Afficher la hauteur définie pour les hexagones surélevés.';

  @override
  String get mapElevationWalls => 'Parois de relief';

  @override
  String get mapElevationWallsDescription =>
      'Afficher la profondeur des hexagones surélevés en fonction de leurs voisins.';

  @override
  String get accessibilitySettings => 'Accessibilité';

  @override
  String get reducedMotion => 'Réduire les animations';

  @override
  String get reducedMotionDescription =>
      'Éviter les animations et transitions non essentielles.';

  @override
  String get highContrast => 'Contraste élevé';

  @override
  String get highContrastDescription =>
      'Augmenter le contraste de l’interface de l’application.';

  @override
  String get resetSettings => 'Rétablir les valeurs par défaut';

  @override
  String get objectivesTitle => 'Objectifs stratégiques';

  @override
  String get openObjectives => 'Ouvrir les objectifs';

  @override
  String get closeObjectives => 'Fermer les objectifs';

  @override
  String get objectivesEmpty => 'Cette carte n’a aucun objectif.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Contrôlé par $player\nMaintien du contrôle : $turns / $required';
  }

  @override
  String get objectiveControlUnknown => 'Aucun contrôleur connu';

  @override
  String get objectivesAuthoredRules =>
      'Contrôlez ces lieux et conservez-les pendant le nombre de tours requis.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruines',
      'strategicPass': 'Passage stratégique',
      'holySite': 'Lieu saint',
      'legendaryResource': 'Ressource légendaire',
      'other': 'Objectif stratégique',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Partie terminée';

  @override
  String outcomeWinner(String playerId) {
    return 'Vainqueur : $playerId';
  }

  @override
  String get outcomeNoWinner => 'Aucun vainqueur';

  @override
  String get outcomeFinalScore => 'Score final';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId : $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Bilan de la ville',
      'sources': 'Sources de rendement',
      'gross': 'Avant ajustements',
      'net': 'Rendement final',
      'growth': 'Croissance de la population',
      'storedFood': 'Nourriture stockée',
      'growthCost': 'Nourriture requise pour grandir',
      'populationUpkeep': 'Entretien de la population',
      'netFood': 'Excédent de nourriture',
      'foodAfterBuildings': 'Nourriture après bâtiments',
      'stabilityFoodBonus': 'Bonus alimentaire de stabilité',
      'foodDeposit': 'Nourriture stockée par tour',
      'growthHalted': 'Croissance suspendue',
      'noGrowthEstimate': 'Aucune croissance au rythme actuel',
      'estimateHint':
          'Cette estimation suppose un stockage de nourriture constant.',
      'science': 'Science par tour',
      'base': 'Science de base',
      'buildings': 'Bâtiments',
      'specialization': 'Spécialisation',
      'technology': 'Technologie',
      'capAdjustment': 'Ajustement du plafond scientifique',
      'artifacts': 'Artefacts',
      'wonders': 'Merveilles',
      'project': 'Projet actif',
      'total': 'Total',
      'cohesion': 'Cohésion',
      'coreCity': 'Ville centrale',
      'distance': 'Distance du centre',
      'connected': 'Reliée à la ville centrale',
      'disconnected': 'Séparée de la ville centrale',
      'cohesionCost': 'Coût de cohésion',
      'projectProduction': 'Production convertie',
      'projectOutput': 'Résultat du projet',
      'before': 'Base',
      'adjustment': 'Effets',
      'after': 'Net',
      'growthStabilityShort': 'Faible stabilité',
      'growthFoodShort': 'Croissance à l’arrêt',
      'growthStabilityHint':
          'La faible stabilité empêche de stocker de la nourriture. Améliorez la stabilité de l’empire pour reprendre le stockage.',
      'growthFoodHint':
          'Aucune nourriture n’est stockée. Affectez les habitants à des cases qui produisent davantage de nourriture.',
      'growthEstimateUnavailable': 'Prévision de croissance indisponible',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'Centre-ville',
      'population': 'Travail de la population',
      'worker': 'Travail des unités',
      'passiveImprovement': 'Aménagements passifs',
      'artifact': 'Artefacts',
      'buildings': 'Bâtiments',
      'wonders': 'Merveilles',
      'technology': 'Technologie',
      'specialization': 'Spécialisation',
      'technologyGoldBonus': 'Bonus en or des technologies',
      'wonderGoldBonus': 'Bonus en or des merveilles',
      'stability': 'Ajustement de stabilité',
      'wonderProductionBonus': 'Bonus de production des merveilles',
      'populationUpkeep': 'Entretien de la population',
      'wealthProject': 'Projet de richesse',
      'roadConnection': 'Liaison routière',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Croissance dans $turns tours à ce rythme',
      one: 'Croissance dans 1 tour à ce rythme',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Ville',
      'foundingTitle': 'Fonder une ville',
      'loading': 'Chargement des détails de la ville',
      'owner': 'Propriétaire',
      'unknownOwner': 'Propriétaire inconnu',
      'completedStructures': 'Bâtiments et merveilles',
      'noCompletedStructures': 'Aucun bâtiment ni merveille achevé.',
      'health': 'Santé',
      'population': 'Population',
      'territory': 'Territoire',
      'foundingSelection': 'Territoire initial',
      'foundingConfirm': 'Fonder une ville',
      'foundingCancel': 'Annuler',
      'foundingLocked': 'Vous ne pouvez pas donner d\'ordres maintenant.',
      'foundingIncomplete': 'Choisissez d\'abord les tuiles de ville valides.',
      'executing': 'Application de l’action de la ville',
      'cityYield': 'Rendement',
      'food': 'Nourriture',
      'production': 'Production',
      'gold': 'Or',
      'defense': 'Défense',
      'workedHexes': 'Hexagones exploités',
      'workedHexSelect': 'Gérer les hexagones exploités',
      'workedHexHint':
          'Sélectionnez un hexagone contrôlé en surbrillance sur la carte.',
      'expansion': 'Expansion privilégiée',
      'expansionSelect': 'Choisir l’expansion',
      'expansionHint':
          'Sélectionnez un hexagone d’expansion en surbrillance sur la carte.',
      'managementCancel': 'Terminer la sélection sur la carte',
      'pinned': 'Fixées',
      'automatic': 'Automatiques',
      'pinTiles':
          'Sélectionnez une case pour la fixer. Sélectionnez-la à nouveau pour la libérer.',
      'pinLimit': 'Libérez une case pour en affecter une autre.',
      'noTiles': 'Aucune case à affecter pour le moment.',
      'finish': 'Terminé',
      'perTurn': 'Par tour',
      'tilePinned': 'Case épinglée',
      'tileUnpinned': 'Case détachée',
      'outputUnchanged': 'Rendement de la ville inchangé',
      'currentTileOutput':
          'Les chiffres sur les cases indiquent leur contribution actuelle.',
      'other': 'Ville',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande concernant la ville n’a pas pu aboutir.',
      'responseIncompatible':
          'La réponse concernant la ville est incompatible avec ce client.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'L’état de la partie a changé. Vérifiez la ville et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'cityFounderNotFound': 'L’unité fondatrice n’est plus disponible.',
      'cityFounderNotControlled':
          'Ce joueur ne contrôle pas l’unité fondatrice.',
      'cityFounderBusy': 'L’unité fondatrice est occupée.',
      'cityFounderInvalid': 'Cette unité ne peut pas fonder de ville.',
      'cityFounderNoSettlers': 'L’unité fondatrice ne dispose d’aucun colon.',
      'citySiteInvalid': 'Il est impossible de fonder une ville à cet endroit.',
      'cityCenterOccupied': 'Le centre de la ville est occupé.',
      'cityCenterClaimed': 'Le centre de la ville est déjà revendiqué.',
      'cityCenterTooClose':
          'Le centre de la ville est trop proche d’une autre ville.',
      'cityControlledHexesInvalid':
          'Le territoire initial sélectionné est invalide.',
      'cityNotFound': 'Cette ville n’est plus disponible.',
      'cityNotControlled': 'Ce joueur ne contrôle pas cette ville.',
      'workedHexUnavailable': 'Cet hexagone exploité n’est pas disponible.',
      'workedHexLimitReached':
          'La ville a atteint sa limite d’hexagones exploités.',
      'cityExpansionHexUnavailable':
          'Cet hexagone d’expansion n’est pas disponible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande concernant la ville n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Ouvrier',
      'loading': 'Chargement des options de l’ouvrier',
      'empty': 'Aucune action d’ouvrier n’est disponible actuellement.',
      'executing': 'Application de l’action de l’ouvrier',
      'buildCharges': 'Charges de construction',
      'progress': 'Progression',
      'assigned': 'Hexagone assigné',
      'openActions': 'Aménager l’hexagone',
      'closeActions': 'Annuler la sélection',
      'selectImprovement': 'Sélectionner',
      'confirmImprovement': 'Confirmer l’aménagement',
      'cancelJob': 'Annuler la construction',
      'assign': 'Assigner à l’hexagone',
      'cancelAssignment': 'Annuler l’affectation',
      'buildRoad': 'Construire une route',
      'automate': 'Automatiser',
      'plannedWork': 'Travail prévu',
      'recommended': 'Recommandé',
      'selected': 'Sélectionné',
      'blocked': 'Indisponible',
      'noChange': 'Rendements inchangés',
      'other': 'Ouvrier',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'Indisponible ici',
      'notControlled': 'Hors du territoire de la ville',
      'cityCenter': 'Centre-ville',
      'alreadyImproved': 'Case déjà améliorée',
      'requiresResearch': 'Recherche requise',
      'requiresTerrain': 'Terrain inadapté',
      'requiresRiver': 'Rivière requise',
      'requiresResource': 'Ressource requise absente',
      'other': 'Indisponible ici',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Pertes possibles après le retrait';

  @override
  String get roadRepairImpact => 'Effet de la réparation';

  @override
  String get roadImpactCities => 'Villes avec un bonus de liaison';

  @override
  String get roadImpactUnits => 'Unités ravitaillées';

  @override
  String get roadImpactEstimate =>
      'L’estimation se fonde sur les routes et les forces ennemies visibles. D’autres itinéraires sont possibles.';

  @override
  String get roadImpactUnknown =>
      'Les routes visibles ne permettent de confirmer aucune perte.';

  @override
  String roadDamageCount(int count) {
    return 'Routes endommagées · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Voir les dégâts en $col, $row';
  }

  @override
  String get roadDamageHint =>
      'Une coupure orange signale une route endommagée. Envoyez un ouvrier sur place pour la réparer.';

  @override
  String get roadRepairFind => 'Planifier les réparations';

  @override
  String get roadRepairPriorityArmy => 'Armée';

  @override
  String get repairPriorityShortage => 'Pénuries';

  @override
  String get repairRelievesShortage => 'Aide à réduire une pénurie';

  @override
  String get roadRepairPriorityEconomy => 'Économie';

  @override
  String get roadRepairUnavailable =>
      'Aucun trajet sûr vers le site endommagé. Vérifiez la visibilité et les ennemis proches.';

  @override
  String get roadRepairActive => 'Réparations en cours';

  @override
  String get roadRepairStopped => 'Réparation interrompue';

  @override
  String get roadRepairConfirm => 'Envoyer un ouvrier';

  @override
  String get roadRepairSafety =>
      'L’ouvrier avance d’une case par tour et effectue la réparation au tour suivant son arrivée. En cas de danger, il interrompt sa mission.';

  @override
  String get roadRepairCities => 'Bonus de ville rétablis';

  @override
  String get roadRepairNow => 'Ce tour';

  @override
  String get roadRepairAllAssigned =>
      'Un ouvrier est déjà affecté à chaque site endommagé.';

  @override
  String get pillageImprovement => 'Piller l’aménagement';

  @override
  String get repairImprovement => 'Réparer l’aménagement';

  @override
  String get pillageImprovementEffect =>
      'Jusqu’à la réparation, la case perd son bonus et toute extraction cesse. Les pertes de la ville dépendent de l’utilisation de la case.';

  @override
  String get repairImprovementEffect =>
      'Rétablissez le bonus sans dépenser de charge de construction. Le gain de la ville dépend de l’utilisation de la case.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource par tour';
  }

  @override
  String get improvementDamageStatus => 'Pillage subi';

  @override
  String get pillagedImprovement =>
      'Aménagement pillé. Le bonus reviendra dès qu’un ouvrier l’aura réparé.';

  @override
  String improvementDamageCount(int count) {
    return 'Aménagements endommagés · $count';
  }

  @override
  String get improvementDamageHint =>
      'Envoyez un ouvrier sur place pour effectuer les réparations.';

  @override
  String get pillageRoad => 'Piller la route';

  @override
  String get repairRoad => 'Réparer la route';

  @override
  String get pillageRoadEffect =>
      'Jusqu’à sa réparation, ce tronçon ne facilitera plus les déplacements et ne transportera plus de ravitaillement. L’ennemi peut rester ravitaillé par d’autres routes. Les aménagements de la case resteront intacts.';

  @override
  String get repairRoadEffect =>
      'Ce tronçon facilitera à nouveau les déplacements. Le ravitaillement pourra reprendre si la voie vers votre ville est libre.';

  @override
  String get workerRoadPlan => 'Planifier une route vers une ville';

  @override
  String get workerRoadChoose => 'Choisir la destination';

  @override
  String get workerRoadConfirm => 'Lancer les travaux';

  @override
  String workerRoadSegments(int count) {
    return 'Nouveaux tronçons · $count';
  }

  @override
  String get workerRoadSafety =>
      'En cas de danger, l’ouvrier s’arrête. Le ravitaillement affiché précède la limite de la carte.';

  @override
  String workerRoadActive(String city) {
    return 'Route vers $city';
  }

  @override
  String get workerRoadHint =>
      'Partez de votre ville, d’une case voisine ou d’une route reliée à la ville. Explorez un trajet sûr vers une autre ville.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande concernant l’ouvrier n’a pas pu aboutir.',
      'responseIncompatible':
          'La réponse concernant l’ouvrier est incompatible avec ce client.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'L’état de la partie a changé. Vérifiez l’ouvrier et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'workerNotFound': 'L’ouvrier n’est plus disponible.',
      'workerNotControlled': 'Ce joueur ne contrôle pas l’ouvrier.',
      'workerUnavailable': 'L’ouvrier n’est pas disponible.',
      'workerNoMovementPoints': 'L’ouvrier n’a plus de points de déplacement.',
      'workerQueuedPathActive': 'L’ouvrier a un ordre de déplacement actif.',
      'workerImprovementNotSelected': 'Sélectionnez d’abord un aménagement.',
      'workerActionNotControlled':
          'L’action d’ouvrier en attente n’est pas contrôlée par ce joueur.',
      'workerImprovementUnavailable': 'Cet aménagement n’est pas disponible.',
      'workerJobNotActive': 'L’ouvrier n’a aucune construction en cours.',
      'workerAssignmentUnavailable': 'L’ouvrier ne peut pas être assigné ici.',
      'workerAssignmentNotActive': 'L’ouvrier n’a aucune affectation active.',
      'workerRoadUnavailable':
          'La construction d’une route n’est pas possible ici.',
      'roadConstructionExistingRoad': 'Une route existe déjà ici.',
      'roadConstructionCity':
          'Une route ne peut pas être construite sur un centre-ville.',
      'roadConstructionEnemyTerritory':
          'Une route ne peut pas être construite en territoire ennemi.',
      'roadConstructionImpassableTerrain':
          'Une route ne peut pas être construite sur ce terrain.',
      'workerAutomationNotActive':
          'L’automatisation de l’ouvrier n’est pas active.',
      'workerAutomationNoTarget':
          'L’automatisation de l’ouvrier n’a trouvé aucune cible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande concernant l’ouvrier n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'Coût initial';

  @override
  String productionOilUpkeep(int amount) {
    return 'Entretien · $amount de pétrole/tour';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Production et ressources',
      'loading': 'Chargement des options de production',
      'executing': 'Mise à jour de la production de la ville',
      'current': 'Production actuelle',
      'invested': 'Investissement',
      'overflow': 'Excédent',
      'resources': 'Ressources stratégiques',
      'buildings': 'Bâtiments',
      'units': 'Unités',
      'projects': 'Projets',
      'wonders': 'Merveilles',
      'specializations': 'Spécialisations',
      'rush': 'Accélérer la production',
      'cost': 'coût',
      'requires': 'nécessite',
      'empty': 'Aucune option n’est disponible actuellement.',
      'choose': 'Choisissez une production pour cette ville.',
      'ready': 'Prêt à terminer',
      'spawnBlocked': 'En attente d’une case libre',
      'noEstimate': 'Durée non estimable',
      'continuous': 'Projet continu',
      'futureBuildings': 'Bâtiments à débloquer',
      'futureBuildingsHint': 'Débloquez ces bâtiments grâce à la recherche.',
      'completedBuildings': 'Bâtiments achevés',
      'produce': 'Produire',
      'inProgress': 'En cours',
      'details': 'Détails',
      'completed': 'Terminé dans cette ville',
      'search': 'Rechercher une production',
      'clearSearch': 'Effacer la recherche',
      'noSearchResults': 'Aucune production correspondante',
      'other': 'Production',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande de production n’a pas pu aboutir.',
      'responseIncompatible': 'La réponse de production est incompatible.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'La ville a changé. Vérifiez la production et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'cityNotFound': 'La ville n’est plus disponible.',
      'cityNotControlled': 'Ce joueur ne contrôle pas la ville.',
      'buildingNotAvailable': 'Ce bâtiment n’est pas disponible.',
      'unitProductionInvalidResourceOption':
          'Cette option de ressource est invalide.',
      'unitProductionNotAvailable': 'Cette unité n’est pas disponible.',
      'unitProductionRequiresResource': 'Sélectionnez une option de ressource.',
      'unitProductionMissingStrategicResource':
          'Les ressources requises sont manquantes.',
      'unitProductionRequiresCoast': 'Cette unité nécessite une ville côtière.',
      'unitSupplyLimitReached':
          'La limite d’entretien des unités est atteinte.',
      'wonderNotAvailable': 'Cette merveille n’est pas disponible.',
      'citySpecializationLocked': 'Cette spécialisation est verrouillée.',
      'citySpecializationUnchanged': 'Cette spécialisation est déjà active.',
      'citySpecializationMissingBuilding': 'Un bâtiment requis est manquant.',
      'productionQueueEmpty': 'La file de production est vide.',
      'projectCannotBeRushed': 'Un projet continu ne peut pas être accéléré.',
      'rushProductionUnavailable':
          'L’accélération de la production n’est pas disponible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande de production n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Artefacts du monde',
      'executing': 'Application de l’action d’artefact',
      'startExcavation': 'Commencer les fouilles',
      'storeInCity': 'Déposer dans une ville',
      'targetPlayer': 'Joueur destinataire',
      'onMap': 'Sur la carte en',
      'carried': 'Transporté par',
      'stored': 'Déposé dans',
      'excavation': 'Fouilles en',
      'turnsRemaining': 'tours restants',
      'excavateStep': 'Exhumer',
      'carryStep': 'Transporter',
      'storeStep': 'Déposer',
      'bonus': 'Bonus en ville',
      'distinct': 'Artefacts distincts',
      'unknownUnit': 'Unité inconnue',
      'unknownCity': 'Ville inconnue',
      'trade': 'Transférer l’artefact',
      'offeredGold': 'Or à joindre',
      'other': 'Artefact',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Couronne impériale antique',
      'astronomersTablets': 'Tablettes de l’astronome',
      'prophetMask': 'Masque du prophète',
      'heroSword': 'Épée du héros',
      'merchantsSeal': 'Sceau du marchand',
      'firstPeoplesChronicle': 'Chronique des premiers peuples',
      'templeReliquary': 'Reliquaire du temple',
      'queensMirror': 'Miroir de la reine',
      'other': 'Artefact du monde',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Un symbole du pouvoir d’une dynastie disparue.',
      'astronomersTablets':
          'Des cartes célestes antiques gravées dans la pierre.',
      'prophetMask': 'Un masque de cérémonie porté par les oracles.',
      'heroSword': 'La lame d’un commandant légendaire.',
      'merchantsSeal': 'L’emblème des premières guildes marchandes.',
      'firstPeoplesChronicle':
          'Un récit des premières colonies et de leurs frontières.',
      'templeReliquary': 'Un vase sacré issu d’un temple disparu.',
      'queensMirror':
          'Un trésor transmis de génération en génération à la cour.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 en défense',
      'astronomersTablets': '+1 en science',
      'prophetMask': '+1 en or',
      'heroSword': '+2 XP pour les unités formées ici',
      'merchantsSeal': '+2 en or',
      'firstPeoplesChronicle': '+1 en nourriture',
      'templeReliquary': '+1 en nourriture et +1 en défense',
      'queensMirror': '+1 en or',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' et $gold en or',
      zero: '',
    );
    return '$recipient reçoit immédiatement « $artifact »$_temp0.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Transporté par $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Déposé dans $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande concernant l’artefact n’a pas pu aboutir.',
      'responseIncompatible':
          'La réponse concernant l’artefact est incompatible.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'L’état de la partie a changé. Vérifiez l’artefact et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'unitNotFound': 'L’unité n’est plus disponible.',
      'unitNotControlled': 'Ce joueur ne contrôle pas l’unité.',
      'unitUnavailable': 'L’unité n’est pas disponible.',
      'unitAlreadyCarryingArtifact': 'L’unité transporte déjà un artefact.',
      'artifactNotFound': 'L’artefact n’est plus disponible.',
      'unitNotCarryingArtifact': 'L’unité ne transporte aucun artefact.',
      'cityNotFound': 'La ville n’est plus disponible.',
      'cityNotControlled': 'Ce joueur ne contrôle pas la ville.',
      'unitNotInCity': 'L’unité ne se trouve pas dans cette ville.',
      'cityArtifactSlotFull':
          'L’emplacement d’artefact de la ville est occupé.',
      'artifactTradeActorUnavailable':
          'Ce joueur ne peut pas échanger d’artefacts.',
      'artifactTradeTargetInvalid': 'Le joueur destinataire est invalide.',
      'artifactTradeGoldInvalid': 'L’offre d’or est invalide.',
      'artifactTradeBlockedByWar':
          'La guerre empêche les échanges d’artefacts.',
      'artifactTradeGoldUnavailable': 'L’or proposé n’est pas disponible.',
      'offeredArtifactUnavailable': 'L’artefact proposé n’est pas disponible.',
      'targetArtifactSlotUnavailable':
          'Le destinataire n’a aucun emplacement d’artefact disponible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande concernant l’artefact n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Afficher la recherche active';

  @override
  String get researchLocateSelection => 'Afficher la technologie sélectionnée';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Recommandations',
      'title': 'Recherche',
      'open': 'Ouvrir la recherche',
      'close': 'Fermer la recherche',
      'loading': 'Chargement des options de recherche',
      'retry': 'Réessayer',
      'selecting': 'Sélection de la technologie',
      'selectionRequired': 'Sélectionnez une technologie pour continuer',
      'sciencePerTurn': 'Science par tour',
      'overflow': 'Science accumulée',
      'active': 'Technologie active',
      'none': 'Aucune',
      'cost': 'Coût',
      'progress': 'Progression',
      'boost': 'Réduction par accélération',
      'prerequisites': 'Prérequis',
      'blockedBy': 'Bloquée par',
      'unlocks': 'Débloque',
      'choose': 'Sélectionner',
      'tree': 'Arbre technologique',
      'catalog': 'Catalogue de recherche',
      'backToTree': 'Retour à l’arbre',
      'treeUnavailable': 'Le diagramme des dépendances est indisponible.',
      'other': 'Recherche',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Recherchée',
      'active': 'Active',
      'available': 'Disponible',
      'lockedByPrerequisites': 'Prérequis nécessaires',
      'lockedByTechnology': 'Bloquée par une technologie',
      'other': 'Indisponible',
    });
    return '$_temp0';
  }

  @override
  String researchUnlock(String kind, String target) {
    return '$kind : $target';
  }

  @override
  String researchFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande de recherche n’a pas pu aboutir.',
      'responseIncompatible': 'La réponse de recherche est incompatible.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'La recherche a changé. Vérifiez les options et réessayez.',
      'technologyPlayerNotControlled':
          'Ce joueur ne peut pas choisir de recherche.',
      'technologyNotAvailable': 'Cette technologie n’est pas disponible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande de recherche n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomatie',
      'open': 'Ouvrir la diplomatie',
      'close': 'Fermer la diplomatie',
      'noContacts': 'Aucun contact',
      'compose': 'Nouvelle action',
      'target': 'Interlocuteur',
      'action': 'Action',
      'send': 'Envoyer',
      'invalid': 'Vérifiez les conditions du formulaire.',
      'pending': 'Envoi de l’action diplomatique',
      'relations': 'Relations',
      'proposals': 'Propositions',
      'messages': 'Messages privés',
      'agreements': 'Accords de ressources',
      'accept': 'Accepter',
      'reject': 'Refuser',
      'amount': 'Quantité',
      'goldPerTurn': 'Or par tour',
      'duration': 'Tours',
      'resource': 'Ressource',
      'offered': 'Ressource proposée',
      'requested': 'Ressource demandée',
      'topic': 'Sujet',
      'other': 'Diplomatie',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'La demande diplomatique n’a pas pu aboutir.',
      'responseIncompatible': 'La réponse diplomatique est incompatible.',
      'sessionUnavailable': 'La session de jeu locale n’est pas disponible.',
      'staleRevision':
          'La situation diplomatique a changé. Vérifiez l’état actuel et réessayez.',
      'matchFinished': 'La partie est déjà terminée.',
      'diplomacyPlayerNotControlled':
          'Ce joueur ne peut pas effectuer d’actions diplomatiques.',
      'diplomacyTargetNotDiscovered': 'Cet interlocuteur n’est pas disponible.',
      'diplomacyProposalNotAllowed': 'Cette proposition n’est pas autorisée.',
      'diplomacyDuplicateProposal': 'Cette proposition existe déjà.',
      'diplomacyProposalNotFound': 'Cette proposition n’existe plus.',
      'diplomacyProposalPaymentUnavailable':
          'Le paiement de la proposition n’est pas disponible.',
      'diplomacyMessageCooldown':
          'Un message similaire a été envoyé trop récemment.',
      'diplomacyDuplicateMessage': 'Ce message existe déjà.',
      'diplomacyMessageNotFound': 'Ce message n’existe plus.',
      'diplomacyMessageUnavailable':
          'Ce message ne peut pas être utilisé maintenant.',
      'diplomacyTruceActive': 'Une trêve est en vigueur.',
      'diplomacyWarAlreadyActive': 'La guerre est déjà déclarée.',
      'diplomacyInvalidGoldAmount': 'La quantité d’or est invalide.',
      'diplomacyGoldGiftBlockedByRelation':
          'Cette relation empêche les dons d’or.',
      'diplomacyGoldUnavailable': 'L’or requis n’est pas disponible.',
      'diplomacyGoldGiftUnavailable': 'Ce don d’or n’est pas disponible.',
      'invalidResourceTradeTarget':
          'Le destinataire de l’échange de ressources est invalide.',
      'invalidResourceTradeResource': 'La ressource sélectionnée est invalide.',
      'invalidResourceTradeTerms':
          'Les conditions de l’échange de ressources sont invalides.',
      'resourceTradeBlockedByWar':
          'La guerre empêche cet échange de ressources.',
      'resourceTradeGoldUnavailable':
          'L’or nécessaire à l’échange n’est pas disponible.',
      'resourceTradeAlreadyActive': 'Cet échange de ressources est déjà actif.',
      'invalidResourceTradeAgreementId':
          'L’identifiant de l’accord est invalide.',
      'resourceTradeAgreementIdConflict':
          'L’identifiant de l’accord est en conflit.',
      'resourceTradeExportUnavailable':
          'L’exportation de ressources n’est pas disponible.',
      'resourceTradeOfferUnavailable':
          'La ressource proposée n’est pas disponible.',
      'resourceTradeRequestUnavailable':
          'La ressource demandée n’est pas disponible.',
      'stateRevisionOverflow': 'L’état de la partie ne peut plus évoluer.',
      'other': 'La demande diplomatique n’a pas pu aboutir.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Ferme',
      'riverFarm': 'Ferme riveraine',
      'mine': 'Mine',
      'lumberMill': 'Scierie',
      'pasture': 'Pâturage',
      'camp': 'Camp',
      'quarry': 'Carrière',
      'fishingBoats': 'Bateaux de pêche',
      'orchard': 'Verger',
      'plantation': 'Plantation',
      'vineyard': 'Vignoble',
      'tradingPost': 'Comptoir commercial',
      'prospectorCamp': 'Camp de prospecteurs',
      'horseRanch': 'Élevage de chevaux',
      'pearlDivers': 'Plongeurs de perles',
      'coalShaft': 'Puits de charbon',
      'oilWell': 'Puits de pétrole',
      'bauxiteMine': 'Mine de bauxite',
      'uraniumMine': 'Mine d’uranium',
      'wheat': 'Blé',
      'fish': 'Poisson',
      'deer': 'Cerf',
      'sheep': 'Mouton',
      'rice': 'Riz',
      'cow': 'Vache',
      'apple': 'Pomme',
      'banana': 'Banane',
      'citrus': 'Agrumes',
      'gold': 'Or',
      'silver': 'Argent',
      'gems': 'Pierres précieuses',
      'silk': 'Soie',
      'spices': 'Épices',
      'cotton': 'Coton',
      'grapes': 'Raisin',
      'ivory': 'Ivoire',
      'pearls': 'Perles',
      'coffee': 'Café',
      'cocoa': 'Cacao',
      'tobacco': 'Tabac',
      'sugar': 'Sucre',
      'iron': 'Fer',
      'coal': 'Charbon',
      'oil': 'Pétrole',
      'aluminium': 'Aluminium',
      'uranium': 'Uranium',
      'horses': 'Chevaux',
      'marble': 'Marbre',
      'commander': 'Commandant',
      'warrior': 'Guerrier',
      'archer': 'Archer',
      'settler': 'Colon',
      'worker': 'Ouvrier',
      'merchant': 'Marchand',
      'scout': 'Éclaireur',
      'spearman': 'Lancier',
      'cavalry': 'Cavalerie',
      'catapult': 'Catapulte',
      'heavyInfantry': 'Infanterie lourde',
      'fieldCannon': 'Canon de campagne',
      'rifleman': 'Fusilier',
      'tank': 'Char',
      'scoutShip': 'Navire d’exploration',
      'warship': 'Navire de guerre',
      'reconPlane': 'Avion de reconnaissance',
      'building': 'Bâtiment',
      'improvement': 'Aménagement',
      'resourceVisibility': 'Visibilité des ressources',
      'unit': 'Unité',
      'wonder': 'Merveille',
      'friendly': 'Amicale',
      'neutral': 'Neutre',
      'hostile': 'Hostile',
      'truce': 'Trêve',
      'war': 'Guerre',
      'warning': 'Avertissement',
      'complaint': 'Plainte',
      'request': 'Demande',
      'praise': 'Éloge',
      'threat': 'Menace',
      'cooperation': 'Coopération',
      'troopsNearCities': 'Troupes près des villes',
      'citiesTooClose': 'Villes trop proches',
      'blockedRoutes': 'Itinéraires bloqués',
      'withdrawScouts': 'Retirer les éclaireurs',
      'avoidEscalation': 'Éviter l’escalade',
      'commonEnemy': 'Ennemi commun',
      'expansionProvocation': 'Provocation par l’expansion',
      'peacefulPraise': 'Éloge pacifique',
      'conciliatory': 'Conciliante',
      'evasive': 'Évasive',
      'aggressive': 'Agressive',
      'declareWar': 'Déclarer la guerre',
      'goldGift': 'Don d’or',
      'friendshipProposal': 'Proposition d’amitié',
      'truceProposal': 'Proposition de trêve',
      'message': 'Message',
      'resourceTrade': 'Commerce de ressources',
      'resourceExchange': 'Échange de ressources',
      'granary': 'Grenier',
      'workshop': 'Atelier',
      'industry': 'Industrie',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Agriculture',
      'woodworking': 'Travail du bois',
      'mining': 'Exploitation minière',
      'animalHusbandry': 'Élevage',
      'hunting': 'Chasse',
      'fishing': 'Pêche',
      'craftsmanship': 'Artisanat',
      'trade': 'Commerce',
      'storage': 'Stockage',
      'waterEngineering': 'Hydraulique',
      'stoneworking': 'Taille de la pierre',
      'militaryOrganization': 'Organisation militaire',
      'advancedTrade': 'Commerce avancé',
      'construction': 'Construction',
      'navigation': 'Navigation',
      'irrigation': 'Irrigation',
      'banking': 'Banque',
      'engineering': 'Ingénierie',
      'metallurgy': 'Métallurgie',
      'horsebackRiding': 'Équitation',
      'ironWorking': 'Travail du fer',
      'coalMining': 'Extraction du charbon',
      'machinery': 'Machines',
      'administration': 'Administration',
      'logistics': 'Logistique',
      'shipbuilding': 'Construction navale',
      'tactics': 'Tactique',
      'economy': 'Économie',
      'urbanization': 'Urbanisation',
      'fortifications': 'Fortifications',
      'strategy': 'Stratégie',
      'specialization': 'Spécialisation',
      'writing': 'Écriture',
      'mathematics': 'Mathématiques',
      'medicine': 'Médecine',
      'civilService': 'Fonction publique',
      'siegecraft': 'Techniques de siège',
      'cartography': 'Cartographie',
      'guilds': 'Guildes',
      'law': 'Droit',
      'education': 'Éducation',
      'urbanPlanning': 'Urbanisme',
      'navalDoctrine': 'Doctrine navale',
      'steel': 'Acier',
      'bureaucracy': 'Bureaucratie',
      'nationalism': 'Nationalisme',
      'scientificMethod': 'Méthode scientifique',
      'steamPower': 'Machine à vapeur',
      'electricity': 'Électricité',
      'combustion': 'Combustion',
      'flight': 'Aviation',
      'massProduction': 'Production de masse',
      'radio': 'Radio',
      'nuclearPhysics': 'Physique nucléaire',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Croissance',
      'industry': 'Industrie',
      'commerce': 'Commerce',
      'science': 'Science',
      'military': 'Militaire',
      'wealth': 'Richesse',
      'research': 'Recherche',
      'granary': 'Grenier',
      'waterMill': 'Moulin à eau',
      'workshop': 'Atelier',
      'storehouse': 'Entrepôt',
      'housing': 'Logements',
      'merchantHall': 'Halle marchande',
      'stonemason': 'Tailleur de pierre',
      'barracks': 'Caserne',
      'marketplace': 'Marché',
      'port': 'Port',
      'aqueduct': 'Aqueduc',
      'forge': 'Forge',
      'stable': 'Écurie',
      'bank': 'Banque',
      'buildersGuild': 'Guilde des bâtisseurs',
      'factory': 'Usine',
      'lighthouse': 'Phare',
      'trainingGrounds': 'Terrain d’entraînement',
      'townHall': 'Hôtel de ville',
      'monument': 'Monument',
      'archive': 'Archives',
      'academy': 'Académie',
      'university': 'Université',
      'observatory': 'Observatoire',
      'laboratory': 'Laboratoire',
      'reactor': 'Réacteur',
      'courthouse': 'Palais de justice',
      'court': 'Cour',
      'governorsOffice': 'Bureau du gouverneur',
      'surveyorsOffice': 'Bureau des géomètres',
      'planningOffice': 'Bureau d’urbanisme',
      'apothecary': 'Apothicairerie',
      'publicBaths': 'Bains publics',
      'hospital': 'Hôpital',
      'ministries': 'Ministères',
      'walls': 'Remparts',
      'armory': 'Armurerie',
      'siegeWorkshop': 'Atelier de siège',
      'citadel': 'Citadelle',
      'warCollege': 'École de guerre',
      'conscriptionOffice': 'Bureau de conscription',
      'borderFort': 'Fort frontalier',
      'airfield': 'Aérodrome',
      'artisansGuild': 'Guilde des artisans',
      'masterWorkshop': 'Atelier de maître',
      'steelworks': 'Aciérie',
      'railDepot': 'Dépôt ferroviaire',
      'powerPlant': 'Centrale électrique',
      'assemblyPlant': 'Usine d’assemblage',
      'refinery': 'Raffinerie',
      'mapRoom': 'Salle des cartes',
      'shipyard': 'Chantier naval',
      'dryDock': 'Cale sèche',
      'navalAcademy': 'École navale',
      'harborCustoms': 'Douanes portuaires',
      'museum': 'Musée',
      'parliament': 'Parlement',
      'broadcastTower': 'Tour de radiodiffusion',
      'worldFairGrounds': 'Site d’exposition universelle',
      'greatLibrary': 'Grande Bibliothèque',
      'hangingGardens': 'Jardins suspendus',
      'greatWall': 'Grande Muraille',
      'petra': 'Pétra',
      'centralBank': 'Banque centrale',
      'imperialUniversity': 'Université impériale',
      'grandCathedral': 'Grande Cathédrale',
      'motherFactory': 'Usine mère',
      'nationalObservatory': 'Observatoire national',
      'svalbardSeedVault': 'Réserve de semences du Svalbard',
      'grandExposition': 'Grande Exposition',
      'other': 'Élément de ville inconnu',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Amitié',
      'truce': 'Trêve',
      'other': 'Proposition inconnue',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Route',
      'unitKilled': 'KO',
      'unitRetreated': 'Repli',
      'artifactExcavationStarted': 'Fouilles',
      'artifactCarried': 'Artefact transporté',
      'artifactStored': 'Artefact déposé',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'NOURR',
      'production': 'PROD',
      'gold': 'OR',
      'defense': 'DÉF',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement =>
      'Centrer la caméra sur les déplacements de mes unités';

  @override
  String get followOwnUnitMovement =>
      'Suivre les déplacements de mes unités avec la caméra';

  @override
  String get focusForeignUnitMovement =>
      'Centrer la caméra sur les déplacements des unités ennemies';

  @override
  String get followForeignUnitMovement =>
      'Suivre les déplacements des unités ennemies avec la caméra';

  @override
  String get gameSoundsLabel => 'Sons du jeu';

  @override
  String get soundVolumeLabel => 'Volume des sons';

  @override
  String get gameMusicLabel => 'Musique du jeu';

  @override
  String get musicVolumeLabel => 'Volume de la musique';

  @override
  String get natureSoundsLabel => 'Sons de la nature';

  @override
  String get natureVolumeLabel => 'Volume de la nature';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Site idéal pour une ville',
      'goodCitySite': 'Bon site pour une ville',
      'fertileField': 'Champ fertile',
      'fertilePlains': 'Plaines fertiles',
      'richPlain': 'Plaine riche',
      'strategicBorderland': 'Zone frontalière stratégique',
      'strategicField': 'Champ stratégique',
      'defensivePosition': 'Position défensive',
      'fertileForest': 'Forêt fertile',
      'forestBackline': 'Arrière-pays forestier',
      'forestForge': 'Forêt industrielle',
      'wildLand': 'Terre sauvage',
      'richWilds': 'Terres sauvages riches',
      'exoticBackline': 'Arrière-pays exotique',
      'difficultStrategicTerrain': 'Terrain stratégique difficile',
      'highGround': 'Hauteurs',
      'riverHills': 'Collines riveraines',
      'industrialStronghold': 'Bastion industriel',
      'richHills': 'Collines riches',
      'barrenLand': 'Terre aride',
      'oasis': 'Oasis',
      'tradeOasis': 'Oasis commerciale',
      'desertDeposits': 'Gisements désertiques',
      'harshLand': 'Terre inhospitalière',
      'coldPastures': 'Pâturages froids',
      'resourceOutpost': 'Avant-poste de ressources',
      'hostileLand': 'Terre hostile',
      'arcticDeposits': 'Gisements arctiques',
      'coast': 'Côte',
      'fishingCoast': 'Côte poissonneuse',
      'richCoast': 'Côte riche',
      'riverPort': 'Port fluvial',
      'regionalPortHeart': 'Pôle portuaire régional',
      'openSea': 'Haute mer',
      'naturalBarrier': 'Barrière naturelle',
      'promisingLand': 'Terre prometteuse',
      'weakLand': 'Terre peu productive',
      'ordinaryLand': 'Terre ordinaire',
      'mapTile': 'Case de la carte',
      'other': 'Case de la carte',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'Une case de grande valeur pour une colonie, réunissant nourriture, croissance et potentiel d’expansion.',
      'goodCitySite':
          'Un terrain solide pour un centre-ville, avec assez de valeur initiale pour soutenir les premiers développements.',
      'fertileField':
          'Une prairie irriguée par une rivière, favorable à la nourriture, à la croissance démographique et aux aménagements des ouvriers.',
      'fertilePlains':
          'Des plaines ouvertes près d’une rivière, utiles pour équilibrer nourriture et production.',
      'richPlain':
          'Une case ouverte de valeur, dotée de ressources de luxe ou d’un potentiel commercial, à intégrer dans vos frontières.',
      'strategicBorderland':
          'Une bonne terre à valeur stratégique, utile pour s’étendre avant que les rivaux ne la revendiquent.',
      'strategicField':
          'Une plaine liée à des ressources stratégiques ou à des tensions frontalières.',
      'defensivePosition':
          'Un terrain qui renforce le contrôle défensif et aide à tenir les accès voisins.',
      'fertileForest':
          'Une forêt proche d’une rivière, mêlant potentiel de croissance et couvert naturel.',
      'forestBackline':
          'Une case forestière plus sûre, pouvant soutenir la croissance ou des aménagements de chasse.',
      'forestForge':
          'Une forêt dotée de ressources industrielles, prometteuse pour la production après aménagement.',
      'wildLand':
          'Un terrain dense et contraignant, utile seulement avec un plan précis de travaux ou d’expansion.',
      'richWilds':
          'Un terrain sauvage assez fertile ou riche en ressources pour justifier un développement réfléchi.',
      'exoticBackline':
          'Une case de jungle ou de zone humide dotée de ressources de luxe, utile à une future expansion ou au commerce.',
      'difficultStrategicTerrain':
          'Un terrain difficile riche en ressources stratégiques, puissant à long terme mais peu commode au début.',
      'highGround':
          'Des collines favorisant davantage la défense et le contrôle de la carte qu’une croissance rapide.',
      'riverHills':
          'Des collines au bord d’une rivière, associant défense et meilleur potentiel économique.',
      'industrialStronghold':
          'Des collines dotées de ressources industrielles, une excellente cible pour la production d’une ville.',
      'richHills':
          'Des collines riches en ressources précieuses, utiles pour une expansion axée sur l’or ou la production.',
      'barrenLand':
          'Une terre sèche à faible valeur immédiate, sauf si de futures technologies ou frontières changent la donne.',
      'oasis':
          'Un désert adouci par l’accès à une rivière, transformant une terre peu productive en case propice à la croissance.',
      'tradeOasis':
          'Une poche commerciale désertique pouvant devenir précieuse avec le bon aménagement.',
      'desertDeposits':
          'Une terre peu adaptée aux colonies, mais dotée d’un gisement stratégique important aux époques ultérieures.',
      'harshLand':
          'Une terre froide ou accidentée, à l’économie initiale limitée et au développement lent.',
      'coldPastures':
          'Un terrain froid offrant assez de pâturages pour soutenir une ville frontalière.',
      'resourceOutpost':
          'Une terre froide et reculée à revendiquer surtout pour la ressource qu’elle protège.',
      'hostileLand':
          'Un terrain hostile, peu adapté aux colonies et offrant peu de rendements immédiats.',
      'arcticDeposits':
          'Une terre enneigée dotée de ressources, difficile à exploiter mais potentiellement stratégique.',
      'coast':
          'Un terrain côtier ouvrant un accès naval et des possibilités variées de croissance urbaine.',
      'fishingCoast':
          'Une côte nourricière, bonne raison d’exploiter les abords de l’eau ou de s’y installer.',
      'richCoast':
          'Des ressources de luxe ou un potentiel commercial côtier à intégrer aux frontières d’une ville.',
      'riverPort':
          'Une embouchure offrant des avantages commerciaux et de déplacement à une ville côtière.',
      'regionalPortHeart':
          'Un centre côtier puissant où se cumulent les atouts de la rivière et des ressources.',
      'openSea':
          'Une étendue d’eau utile aux navires et à l’exploration, mais pas à la fondation de villes terrestres.',
      'naturalBarrier':
          'Un terrain infranchissable qui façonne les déplacements et la défense plutôt que l’économie.',
      'promisingLand':
          'Une case généralement utile, offrant assez de valeur pour mériter une inspection.',
      'weakLand':
          'Un terrain à faible rendement qui mérite rarement le temps d’un ouvrier en début de partie.',
      'ordinaryLand':
          'Une case ordinaire sans atout majeur, utile lorsqu’elle s’intègre au projet d’une ville.',
      'mapTile':
          'Une simple case de la carte, sans assez d’informations pour porter un jugement précis.',
      'other':
          'Une simple case de la carte, sans assez d’informations pour porter un jugement précis.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Bon site de développement',
      'defendHere': 'Bonne position défensive',
      'exploitEconomy': 'À exploiter',
      'avoid': 'À éviter sans plan précis',
      'neutral': 'Inspecter avant de se déplacer',
      'other': 'Inspecter avant de se déplacer',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'Si les frontières sont libres, envisagez d’y fonder une ville ou d’y diriger un colon.',
      'defendHere':
          'Utilisez cette position pour déployer des unités, protéger les frontières ou couvrir les villes voisines.',
      'exploitEconomy':
          'Intégrez cette case à vos frontières et assignez-y un ouvrier lorsque la ville peut en profiter.',
      'avoid':
          'Délaissez cette case au début, sauf si une ressource, un itinéraire ou un besoin militaire change sa valeur.',
      'neutral':
          'Explorez les cases voisines et comparez les ressources avant d’engager un ouvrier ou un colon.',
      'other':
          'Explorez les cases voisines et comparez les ressources avant d’engager un ouvrier ou un colon.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Inspection de l’hexagone',
      'close': 'Fermer l’inspection',
      'loading': 'Inspection de l’hexagone…',
      'requestFailed': 'Impossible d’inspecter l’hexagone. Réessayez.',
      'responseIncompatible':
          'La réponse d’inspection de l’hexagone est incompatible.',
      'sessionUnavailable': 'La session de jeu n’est pas disponible.',
      'description': 'Description',
      'terrain': 'Terrain',
      'resources': 'Ressources',
      'none': 'Aucune',
      'height': 'Hauteur',
      'improvements': 'Aménagements possibles',
      'noImprovements': 'Aucun aménagement correspondant.',
      'fromStart': 'Disponible dès le début',
      'unlocked': 'Technologie débloquée',
      'locked': 'Technologie requise',
      'riverBonus': 'Bonus de rivière',
      'defenseBonus': 'Terrain défensif',
      'outsideCity': 'Hors des frontières d’une ville contrôlée',
      'cityCenter': 'Centre-ville',
      'alreadyImproved': 'Cet hexagone est déjà aménagé',
      'objective': 'Objectif de la carte',
      'other': 'Inspection de l’hexagone',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Exploité par $city';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tours',
      one: '$turns tour',
    );
    return 'Durée de construction : $_temp0';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Océan',
      'coast': 'Côte',
      'lake': 'Lac',
      'plains': 'Plaines',
      'grassland': 'Prairie',
      'desert': 'Désert',
      'tundra': 'Toundra',
      'snow': 'Neige',
      'mountain': 'Montagne',
      'hills': 'Collines',
      'wetlands': 'Zones humides',
      'jungle': 'Jungle',
      'forest': 'Forêt',
      'river': 'Rivière',
      'other': 'Plaines',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Manette';

  @override
  String get gamepadEnabled => 'Commandes à la manette';

  @override
  String get gamepadDeadzone => 'Zone morte de la manette';

  @override
  String get gamepadCameraSensitivity =>
      'Sensibilité de la caméra à la manette';

  @override
  String get gamepadInvertCameraY =>
      'Inverser l’axe Y de la caméra à la manette';

  @override
  String get gamepadButtonBindings => 'Affectation des boutons';

  @override
  String get gamepadAxisBindings => 'Affectation des axes';

  @override
  String get gamepadResetBindings => 'Réinitialiser les affectations';

  @override
  String get gamepadUnassigned => 'Non affecté';

  @override
  String gamepadAssignedTo(String action) {
    return 'Affecté à : $action';
  }

  @override
  String get gamepadActionConfirm => 'Confirmer';

  @override
  String get gamepadActionCancel => 'Annuler';

  @override
  String get gamepadActionMoveMode => 'Mode de déplacement';

  @override
  String get gamepadActionInspect => 'Inspecter l’hexagone';

  @override
  String get gamepadActionHudPrevious => 'Section précédente de l’interface';

  @override
  String get gamepadActionHudNext => 'Section suivante de l’interface';

  @override
  String get gamepadActionPrevious => 'Action en attente précédente';

  @override
  String get gamepadActionNext => 'Action en attente suivante';

  @override
  String get gamepadActionPrimary => 'Action principale';

  @override
  String get gamepadActionUp => 'Croix directionnelle haut';

  @override
  String get gamepadActionDown => 'Croix directionnelle bas';

  @override
  String get gamepadActionLeft => 'Croix directionnelle gauche';

  @override
  String get gamepadActionRight => 'Croix directionnelle droite';

  @override
  String get gamepadActionZoomIn => 'Zoom avant';

  @override
  String get gamepadActionZoomOut => 'Zoom arrière';

  @override
  String get gamepadActionCursorX => 'Axe X du curseur';

  @override
  String get gamepadActionCursorY => 'Axe Y du curseur';

  @override
  String get gamepadActionCameraX => 'Axe X de la caméra';

  @override
  String get gamepadActionCameraY => 'Axe Y de la caméra';

  @override
  String get gamepadControlHome => 'Accueil';

  @override
  String get gamepadControlTouchpad => 'Pavé tactile';

  @override
  String get gamepadControlLeftStickX => 'Stick gauche, axe X';

  @override
  String get gamepadControlLeftStickY => 'Stick gauche, axe Y';

  @override
  String get gamepadControlRightStickX => 'Stick droit, axe X';

  @override
  String get gamepadControlRightStickY => 'Stick droit, axe Y';

  @override
  String get gamepadControlLeftTrigger => 'Gâchette gauche (LT)';

  @override
  String get gamepadControlRightTrigger => 'Gâchette droite (RT)';

  @override
  String get keyboardSettings => 'Clavier';

  @override
  String get keyboardScope =>
      'Les raccourcis de la carte fonctionnent lorsque celle-ci reçoit les commandes du clavier. Cliquez sur la carte pour lui redonner le focus.';

  @override
  String get keyboardPanKeys => 'W / A / S / D ou flèches';

  @override
  String get keyboardPan => 'Déplacer la caméra';

  @override
  String get keyboardSelect =>
      'Sélectionner l’hexagone sous le pointeur ou la sélection actuelle';

  @override
  String get keyboardMove =>
      'Activer ou désactiver le choix de destination de l’unité sélectionnée';

  @override
  String get keyboardInspect =>
      'Inspecter l’hexagone sous le pointeur, l’hexagone sélectionné ou le centre de la vue';

  @override
  String get keyboardMapMode =>
      'Basculer entre la vue graphique et la vue en cases';

  @override
  String get keyboardPending =>
      'Action de tour en attente précédente / suivante';

  @override
  String get keyboardSpace => 'Espace';

  @override
  String get keyboardPrimary =>
      'Passer à l’action en attente suivante ; terminer le tour s’il n’en reste aucune';

  @override
  String get keyboardCancel =>
      'Fermer le panneau actif ou annuler l’interaction actuelle';

  @override
  String get keyboardFocus => 'Passer à la commande suivante / précédente';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get textSizeDescription =>
      'S’ajoute à la taille du texte définie dans le système.';

  @override
  String get textScaleStandard => 'Standard (100%)';

  @override
  String get textScaleLarge => 'Grand (115%)';

  @override
  String get textScaleExtraLarge => 'Très grand (130%)';

  @override
  String get languageSettings => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get windowSettingsTitle => 'Fenêtre';

  @override
  String get windowModeFullscreen => 'Plein écran';

  @override
  String get windowModeWindowed => 'En fenêtre';

  @override
  String get windowSettingsBusy => 'Changement du mode de fenêtre…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load':
          'Les préférences de fenêtre n’ont pas pu être chargées. Le mode par défaut a été demandé.',
      'apply':
          'Le mode de fenêtre n’a pas pu être modifié. Réessayez de choisir un mode.',
      'save':
          'La préférence de fenêtre n’a pas pu être enregistrée. Réessayez de choisir un mode.',
      'restore':
          'Le mode de fenêtre précédent n’a pas pu être rétabli. Choisissez à nouveau un mode.',
      'other': 'L’opération sur la fenêtre n’a pas pu être effectuée.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automatisation';

  @override
  String get advanceActions => 'Passer à l’action suivante';

  @override
  String get advanceActionsDescription =>
      'Après une action, sélectionner la prochaine unité, ville ou recherche nécessitant votre attention.';

  @override
  String get automaticEndTurn => 'Terminer les tours automatiquement';

  @override
  String get automaticEndTurnDescription =>
      'Terminer votre tour lorsqu’il ne reste plus d’actions. Les choix manuels et les panneaux ouverts suspendent l’automatisation.';

  @override
  String get performanceSettings => 'Performances';

  @override
  String get showFps => 'Afficher les FPS';

  @override
  String get showFpsDescription =>
      'Afficher le nombre d’images par seconde dans toute l’application.';

  @override
  String get showMapZoom => 'Afficher le zoom de la carte';

  @override
  String get showMapZoomDescription =>
      'Afficher le zoom actuel lorsque la carte est ouverte.';

  @override
  String get aiSettings => 'IA';

  @override
  String get aiBatterySaver => 'Économie de batterie pour l’IA';

  @override
  String get aiBatterySaverDescription =>
      'Réduit le travail de recherche tactique pendant les tours locaux de l’IA.';

  @override
  String get mapAppearanceSettings => 'Apparence de la carte';

  @override
  String get mapMarkingsSettings => 'Repères de la carte';

  @override
  String get preferredMapViewMode => 'Vue de carte par défaut';

  @override
  String get preferredMapViewModeDescription =>
      'Utilisée à l’ouverture d’une partie ou d’un replay.';

  @override
  String get mapCitySites => 'Sites de villes';

  @override
  String get mapCitySitesDescription =>
      'Afficher les sites de villes potentiels sur le terrain exploré.';

  @override
  String get mapCityGrowth => 'Expansion des villes';

  @override
  String get mapCityGrowthDescription =>
      'Afficher les cases explorées en dehors du territoire des villes connues.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}T';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Activée',
      'gold': 'Or',
      'science': 'Science',
      'stability': 'Stabilité',
      'resources': 'Ressources',
      'victory': 'Victoire',
      'turn': 'Tour',
      'close': 'Fermer les détails',
      'treasury': 'Trésorerie',
      'income': 'Revenus',
      'cityIncome': 'Revenus des villes',
      'projectIncome': 'Revenus des projets',
      'upkeep': 'Entretien des unités',
      'netPerTurn': 'Par tour',
      'freeUnits': 'Unités gratuites',
      'paidUnits': 'Unités payantes',
      'nextWorker': 'Entretien du prochain ouvrier',
      'activeResearch': 'Recherche active',
      'overflow': 'Science stockée',
      'sources': 'Sources',
      'baseOrder': 'Ordre de base',
      'buildings': 'Bâtiments',
      'luxuries': 'Produits de luxe',
      'technologies': 'Technologies',
      'artifacts': 'Artefacts',
      'wonders': 'Merveilles',
      'cities': 'Villes',
      'population': 'Population',
      'cohesion': 'Cohésion',
      'conqueredCities': 'Villes conquises',
      'warWeariness': 'Lassitude de guerre',
      'hegemony': 'Taxe hégémonique',
      'relativeStanding': 'Position relative',
      'totalSources': 'Total des sources',
      'totalCosts': 'Total des coûts',
      'stockpile': 'Réserves',
      'output': 'Production par tour',
      'empty': 'Aucune source',
      'score': 'Score',
      'conquest': 'Conquête',
      'domination': 'Domination',
      'culture': 'Culture',
      'holdTurns': 'Tours de maintien',
      'remainingTurns': 'Tours restants',
      'turnLimit': 'Limite de tours',
      'submitted': 'Confirmé',
      'required': 'Confirmations requises',
      'content': 'Prospère',
      'stable': 'Stable',
      'strained': 'Sous tension',
      'unrest': 'Troubles',
      'warning': 'Avertissement',
      'negativeBalance': 'La trésorerie est négative.',
      'deficitWithinThreeTurns':
          'Au revenu actuel, la trésorerie sera négative dans les trois prochains tours.',
      'shortage': 'Ressources insuffisantes pour les unités débloquées',
      'victoryCritical': 'Une condition de victoire est proche.',
      'leader': 'En tête',
      'noVictory': 'Aucune condition de victoire',
      'goalCompact': 'Objectif',
      'scoreCapCompact': 'LIMITE',
      'summary': 'Résumé',
      'projects': 'Projets',
      'wealth': 'Richesse',
      'scienceTitle': 'Science et recherche',
      'scienceRate': 'Science / tour',
      'band': 'État actuel',
      'netStability': 'Stabilité nette',
      'costs': 'Coûts',
      'empireSize': 'Taille de l\'empire',
      'frontier': 'Cohésion frontalière',
      'hegemonyPressure': 'Pression hégémonique',
      'other': 'Ressources',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Sauvegarde automatique';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Joueurs',
      'active': 'Actif',
      'finished': 'Tour terminé',
      'submitted': 'Validé',
      'waiting': 'En attente',
      'ended': 'Partie terminée',
      'privateStatus': 'Le statut du tour est privé',
      'noContact': 'Aucun contact diplomatique',
      'other': 'Joueurs',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Parties en ligne terminées',
      'loading': 'Chargement de l’historique',
      'empty': 'Aucune partie terminée pour le moment.',
      'failed': 'Impossible de charger l’historique. Essayez d’actualiser.',
      'refresh': 'Actualiser',
      'previous': 'Page précédente',
      'next': 'Page suivante',
      'turn': 'Dernier tour',
      'won': 'Vous avez gagné',
      'lost': 'Vous avez perdu',
      'resigned': 'Vous avez abandonné',
      'removed': 'Vous avez été retiré de la partie',
      'other': 'Parties en ligne terminées',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Votre profil',
      'description':
          'Changer de nom conserve votre compte et vos parties multijoueurs.',
      'save': 'Enregistrer le nom',
      'saved': 'Nom enregistré.',
      'taken': 'Ce nom est déjà utilisé.',
      'changed': 'Le compte a changé. Rechargez le profil.',
      'other': 'Votre profil',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Technologie découverte';

  @override
  String get showResearchDiscoveries =>
      'Afficher les découvertes technologiques';

  @override
  String get researchDiscoverySuppress => 'Ne plus afficher';

  @override
  String get researchDiscoveryMinimize => 'Minimiser';

  @override
  String get researchDiscoveryRestore => 'Rétablir la découverte';

  @override
  String get researchDiscoveryContinue => 'Très bien.';

  @override
  String researchRecommendationRank(int rank) {
    return 'Recommandation $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Tours estimés : $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Une stimulation active réduit le coût de la recherche.',
      'workerYields':
          'De nouvelles améliorations de tuiles transforment rapidement les ressources en rendement.',
      'unlocks': 'Nouveaux déblocages',
      'effects':
          'Une prime permanente s\'applique à l\'ensemble de l\'économie.',
      'nearCompletion': 'Presque terminé',
      'other': 'Recommandations',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Ouvre la voie de croissance de base. Les fermes et les fermes fluviales permettent à la population de croître plus rapidement et de stabiliser la première ville.',
      'woodworking':
          'Développe le côté production de l\'exploitation minière. Les moulins à bois transforment les forêts en production sans aller profondément dans la métallurgie.',
      'mining':
          'Ouvre la voie de l\'industrie et de l\'infrastructure. Les mines constituent le premier saut majeur dans la production urbaine.',
      'animalHusbandry':
          'Renforce la croissance grâce aux ressources animales. Les pâturages construisent une économie alimentaire et préparent le chemin à l\'équitation.',
      'hunting':
          'Ouvre la branche militaire et d\'exploration. Fournit des camps et la première unité de production urbaine.',
      'fishing':
          'Développe des villes près de l\'eau. Les bateaux de pêche aident les villes côtières à croître plus rapidement et à se préparer au port.',
      'craftsmanship':
          'Première amélioration de la production urbaine. L\'atelier empêche les bâtiments et les unités de bloquer la file d\'attente trop longtemps.',
      'trade':
          'La première étape de l\'économie de l\'or. La salle des marchands donne à une ville un avantage financier simple après avoir choisi une branche de croissance.',
      'storage':
          'Stabilise la croissance de la ville. Le stockage aide à maintenir le rythme des aliments et réduit le risque de décrochage.',
      'waterEngineering':
          'Élargit le chemin de croissance de l\'eau. Le moulin à eau récompense les villes qui contrôlent les rivières.',
      'stoneworking':
          'Combine production et défense. Les carrières et le maçon de pierre renforcent les villes de la branche infrastructure.',
      'militaryOrganization':
          'Construit le premier noyau militaire d\'une ville. Les casernes renforcent la production et la défense avant que des bonus militaires plus tard apparaissent.',
      'advancedTrade':
          'Développe l\'économie après le commerce. Le marché est un bâtiment aurifère plus fort et prépare la voie à la banque.',
      'construction':
          'Élargit le territoire et la maturité de la ville. Le logement augmente le contrôle des tuiles et conduit à l\'administration et à l\'ingénierie.',
      'navigation':
          'Ouvre une ville pour la côte. Le port a besoin d\'un accès côtier/océanique et récompense les villes riveraines avec de la nourriture et de l\'or.',
      'irrigation':
          'Spécialise la croissance à base d\'eau. L\'aqueduc accorde une forte prime alimentaire et un contrôle territorial supplémentaire.',
      'banking':
          'Spécialisé dans le commerce. La banque transforme les marchés antérieurs en revenus urbains solides et libère l\'économie plus large.',
      'engineering':
          'Spécialisation de la construction. La guilde des constructeurs accélère la production et augmente la limite des tuiles contrôlées.',
      'metallurgy':
          'Une forte rentabilité industrielle après la pierre. La forge augmente la production et prépare le chemin vers le fer et le charbon.',
      'horsebackRiding':
          'Une technologie qui relie croissance et guerre. L\'écurie soutient les villes qui ont investi plus tôt dans les animaux et la chasse.',
      'ironWorking':
          'Un effet ressources industrielles. Chaque ressource de fer contrôlée augmente la production de la ville.',
      'coalMining':
          'Un effet sur les ressources industrielles. Le charbon contrôlé augmente la production urbaine et soutient le chemin de l\'usine.',
      'machinery':
          'Une récupération tardive de l\'infrastructure. L\'usine donne une forte augmentation de la production aux villes qui sont entrées dans l\'ingénierie.',
      'administration':
          'Liens entre l\'infrastructure et l\'économie. Les mairies et les monuments renforcent les villes matures et mènent à l\'urbanisation.',
      'logistics':
          'Vitesse de production unitaire. C\'est la principale technologie pour les joueurs qui veulent faire campagne les armées des villes plus souvent.',
      'shipbuilding':
          'Développe la sous-branche côtière/exploration. Le phare nécessite un accès à la côte et renforce les villes riveraines.',
      'tactics':
          'Spécialisation des villes militaires. Les terrains d\'entraînement ajoutent la défense et la production pour les centres militaires.',
      'economy':
          'Une compensation systémique pour la banque. Augmente l\'or généré par les économies urbaines.',
      'urbanization':
          'La dernière orientation pour la croissance des grandes villes. Augmente la limite de population une fois que le système de population commence à utiliser des plafonds durs.',
      'fortifications':
          'Renforce la défense de la ville. Accorde un bonus défensif à l\'économie de la ville, avec son plein sens croissant après le combat et l\'expansion du siège.',
      'strategy':
          'La dernière direction militaire. Renforce l\'efficacité de l\'armée en tant que compensation tardive après la logistique.',
      'specialization':
          'La dernière compensation civique/économie. Débloque les spécialisations de la ville, ajoute les sciences de la ville, et aide à terminer les technologies tardives dans des parties plus longs.',
      'writing':
          'Le premier pas vers la science, le droit et l\'administration. Les archives donnent à une ville une base de recherche permanente.',
      'mathematics':
          'Relier la science à l\'aménagement du territoire. Le bureau d\'arpentage aide les villes à mieux contrôler les frontières.',
      'medicine':
          'Développer la santé et la croissance à long terme dans les grandes villes grâce aux apothicaires, aux bains et aux hôpitaux.',
      'civilService':
          'Améliore la gestion d\'un grand empire et débloque les tribunaux qui stabilisent les villes.',
      'siegecraft':
          'Ouvre la guerre de siège. Catapultes et ateliers de siège brisent les villes forteresses.',
      'cartography':
          'Développer l\'exploration, les cartes et la côte. Accorde la salle des cartes et les premiers vaisseaux éclaireurs.',
      'guilds':
          'Donne aux villes de production une étape entre l\'atelier et l\'industrie.',
      'law':
          'Introduit l\'ordre, les politiques et la gouvernance civile par les tribunaux.',
      'education':
          'Construire la voie scientifique complète pour les villes à travers les académies et les universités.',
      'urbanPlanning':
          'Développer les grandes villes et le contrôle territorial par l\'aménagement du territoire.',
      'navalDoctrine':
          'Transforme les ports en centres de flottes, de chantiers navals et de projection de force en mer.',
      'steel':
          'Introduit l\'industrie lourde et l\'infanterie lourde pour le front ultérieur.',
      'bureaucracy':
          'Fournit un objectif civique majeur après l\'administration: bureaux, ministères, musées et parlement.',
      'nationalism':
          'Combine la défense frontalière, la mobilisation et l\'identité de l\'empire.',
      'scientificMethod':
          'Préparer des projets scientifiques, des laboratoires, des observatoires et des technologies.',
      'steamPower':
          'Ouvre le rail, la logistique plus lourde et l\'industrie de la vapeur.',
      'electricity':
          'Introduit la puissance, l\'infrastructure et la portée de l\'information.',
      'combustion':
          'Donne de l\'importance à l\'huile et déverrouille les unités de première ligne modernes.',
      'flight':
          'Introduit l\'aviation, la reconnaissance et la projection de force sur le front.',
      'massProduction':
          'Développer la production industrielle finale, les réservoirs et les usines de montage.',
      'radio':
          'Renforce la communication, la visibilité et l\'influence de l\'empire à travers les tours de diffusion.',
      'nuclearPhysics':
          'Ouvre le réacteur, l\'uranium et les projets de fin de jeu.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Victoire';

  @override
  String get gameOutcomeDefeatTitle => 'Défaite';

  @override
  String get gameOutcomeDrawTitle => 'Match nul';

  @override
  String get gameOutcomeCompleteTitle => 'Fin de partie';

  @override
  String get gameOutcomeConditionConquest => 'Conquête';

  @override
  String get gameOutcomeConditionScore => 'Score';

  @override
  String get gameOutcomeConditionScoreDraw => 'Égalité aux points';

  @override
  String get gameOutcomeConditionDomination => 'Domination';

  @override
  String get gameOutcomeConditionResignation => 'Abandon';

  @override
  String get gameOutcomeConquestNoWinner => 'Un empire reste sur la carte.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner est le dernier empire sur la carte.';
  }

  @override
  String get gameOutcomeScoreNoWinner =>
      'Le résultat se joue aux points à la limite de tours.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner remporte la partie aux points à la fin du dernier tour.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'Limite de tours atteinte. Plusieurs joueurs partagent le meilleur score.';

  @override
  String get gameOutcomeDominationNoWinner =>
      'Le contrôle de la carte a été maintenu.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner détient la domination territoriale.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'La partie s\'est terminée par abandon.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner gagne après l\'abandon des autres empires.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Gagnant';

  @override
  String get gameOutcomeConditionMetric => 'Condition';

  @override
  String get gameOutcomeEliminationMetric => 'Élimination';

  @override
  String get gameOutcomeMapControlMetric => 'Contrôle de la carte';

  @override
  String get gameOutcomeHoldMetric => 'Maintien';

  @override
  String get gameOutcomeThresholdMetric => 'Seuil';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required tours';
  }

  @override
  String get returnToMenuAction => 'Retour au menu';

  @override
  String get researchDetails => 'Détails';

  @override
  String get gameOutcomeExhibition => 'Grande Exposition du patrimoine';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner a achevé la Grande Exposition du patrimoine.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'La Grande Exposition du patrimoine est terminée.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Victoire',
      'defeat': 'Défaite',
      'draw': 'Égalité',
      'complete': 'Partie terminée',
      'control': 'Contrôle de la carte',
      'threshold': 'Contrôle requis',
      'other': 'Partie terminée',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'troc',
      'importDirection': 'Importation',
      'exportDirection': 'Exportations',
      'title': 'Économie stratégique',
      'healthy': 'L’approvisionnement stratégique est stable.',
      'resources': 'Ressources stratégiques',
      'alerts': 'Alertes économiques',
      'allocations': 'Allocations de production',
      'noAllocations': 'Aucune ressource stratégique n’est allouée.',
      'sources': 'Sources',
      'noSources': 'Aucune source active de ressources stratégiques.',
      'agreements': 'Accords actifs',
      'noAgreements': 'Pas d\'accord sur les ressources actives.',
      'partners': 'Partenaires commerciaux',
      'noPartners':
          'Aucune civilisation connue n’est disponible pour le commerce de ressources.',
      'openTrade': 'Ouvrir le commerce',
      'goToCity': 'Voir la ville',
      'stored': 'Stock',
      'allocated': 'Alloué',
      'controlled': 'Dépôts contrôlés',
      'available': 'Disponible',
      'production': 'Production nationale',
      'imports': 'Importations',
      'exports': 'Exportations',
      'tankDemand': 'Carburant des chars / tour',
      'fuelCoverage': 'Réserves de carburant',
      'sustained': 'Stables',
      'fuelShortfall': 'Manque au prochain tour',
      'fuelForecast':
          'La prévision suppose un nombre de chars, une production et des livraisons de pétrole constants.',
      'fuelAdvice':
          'S’il manque du pétrole après les échanges, chacun de vos chars perd 1 point de mouvement pour ce tour.',
      'fuelRecovery':
          'Assurez un approvisionnement suffisant en pétrole par la production ou les importations pour retrouver toute votre mobilité au prochain tour.',
      'fuelLimited':
          'Chacun de vos chars a 1 point de mouvement en moins ce tour-ci.',
      'inspectOil': 'Voir le gisement',
      'importOil': 'Négocier un import',
      'net': 'Net / tour',
      'stockWarningDetail':
          'Toute nouvelle production nécessitant cette ressource est bloquée.',
      'tradeWarningDetail':
          'Vérifiez l’accord avant que le flux stratégique ne change.',
      'other': 'Économie stratégique',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes requièrent votre attention.',
      one: '1 problème requiert votre attention.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Manque de carburant pour les chars au prochain tour · $amount de pétrole';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'Aucune unité de $resourceName libre';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'Pas assez de $resourceName libre';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tours',
      one: '1 tour',
    );
    return 'L’accord de $resourceName expire dans $_temp0';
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
      other: '$remainingTurns tours restants',
      one: '1 tour restant',
    );
    return '$direction : $amount $resourceName/tour · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn or/tour';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Constructibles ($count)';
  }

  @override
  String get productionStabilityBuildings =>
      'Bâtiments qui améliorent la stabilité';

  @override
  String get productionStabilityEmpty =>
      'Aucun bâtiment améliorant la stabilité ne peut être construit dans cette ville pour le moment.';

  @override
  String get productionShowFullCatalog => 'Afficher tout le catalogue';

  @override
  String get productionShowAllBuildings => 'Afficher tous les bâtiments';

  @override
  String get productionComparisonTitle => 'Comparaison des bâtiments';

  @override
  String get productionComparisonReference => 'Épinglé';

  @override
  String get productionComparisonCandidate => 'Sélectionné';

  @override
  String get productionPinBuilding => 'Comparer avec un autre bâtiment';

  @override
  String get productionClearComparison => 'Terminer la comparaison';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost de production';
  }

  @override
  String productionRate(int amount) {
    return '$amount de production / tour';
  }

  @override
  String get cityProductionChangeTitle => 'Changer la production ?';

  @override
  String get cityProductionChangeWarning =>
      'L\'objectif de production actuel sera remplacé. Toute la progression sera transférée au nouvel objectif.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Libère : $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Alloue : $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Libre après le changement : $resources';
  }

  @override
  String get cityProductionChangeAction => 'Changer la production';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Accélérer de $production · $gold or';
  }

  @override
  String productionTreasury(int gold) {
    return 'Or disponible : $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Environ $turns tours',
      one: 'Environ 1 tour',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount or / tour';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount science / tour';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Renforcer les villes scientifiques et préparer le chemin vers l\'enseignement supérieur.',
      'airfield':
          'Un aérodrome militaire pour l\'aviation, la reconnaissance et la projection des forces modernes.',
      'apothecary':
          'La santé des premières villes contribue à maintenir une croissance régulière.',
      'aqueduct':
          'Offre de l\'eau, favorisant la croissance et l\'expansion de la ville.',
      'archive':
          'La première acquisition de connaissances, l\'organisation de documents et l\'appui à la recherche.',
      'armory':
          'Un meilleur centre de recrutement et d\'équipement pour les troupes.',
      'artisansGuild':
          'Une étape de production avant l\'usine, basée sur l\'artisanat et les ateliers.',
      'assemblyPlant': 'Un bâtiment industriel pour la production de masse.',
      'bank':
          'Centralise les finances et augmente considérablement les revenus des villes.',
      'barracks':
          'Fournit une infrastructure militaire et une défense supplémentaire.',
      'borderFort':
          'Renforce la défense et la visibilité aux frontières de l\'empire.',
      'broadcastTower':
          'Renforce l\'influence de l\'empire, la visibilité et la communication.',
      'buildersGuild':
          'Rassemble des spécialistes de la construction, accélère la production et la croissance territoriale.',
      'citadel':
          'Défense stratégique tardive pour les villes aux frontières importantes.',
      'conscriptionOffice':
          'Mobilise l\'armée et accélère la préparation des nouvelles troupes.',
      'court':
          'Développer le droit, les politiques municipales et le contrôle civil.',
      'courthouse':
          'Stabilise les grandes villes ou les villes capturées par l\'administration légale.',
      'dryDock': 'Un port naval tardif pour les plus grands navires de guerre.',
      'factory':
          'Un bâtiment industriel plus tard-jeu qui accorde un grand bonus de production.',
      'forge':
          'Concentre le travail des métaux et augmente considérablement la production.',
      'governorsOffice':
          'Renforcer la spécialisation urbaine et la gestion territoriale.',
      'granary':
          'Un bâtiment alimentaire précoce qui stabilise la croissance de la ville.',
      'harborCustoms':
          'Un bureau portuaire qui renforce le commerce et le contrôle côtier.',
      'hospital':
          'Infrastructure démographique tardive pour le développement à long terme.',
      'housing':
          'Élargit l\'espace vital et permet à la ville de contrôler plus de tuiles.',
      'laboratory':
          'Soutien aux projets technologiques tardifs et aux sciences modernes.',
      'lighthouse':
          'Renforcer l\'économie côtière par la navigation et le commerce.',
      'mapRoom':
          'Soutient l\'exploration, la visibilité et la planification des expéditions.',
      'marketplace':
          'Développe le commerce urbain et augmente considérablement le revenu de l\'or.',
      'masterWorkshop':
          'Un atelier spécialisé pour les villes axées sur la production.',
      'merchantHall':
          'Organise le commerce local et augmente le revenu de la ville.',
      'ministries': 'Un empire limité qui renforce l\'administration et l\'or.',
      'monument':
          'Symbole du prestige de la ville, fournissant l\'or et la défense.',
      'museum':
          'Un bâtiment prestigieux qui renforce l\'influence de la ville.',
      'navalAcademy':
          'Une académie militaire navale pour les ports spécialisés.',
      'observatory':
          'Établir des liens entre la géographie et la science et appuyer la recherche avancée.',
      'parliament': 'Un bâtiment civique limité pour un état mature.',
      'planningOffice':
          'Développe la ville par la planification, la production et le contrôle territorial.',
      'port': 'Ouvre la ville au commerce maritime et à la nourriture côtière.',
      'powerPlant':
          'Infrastructure énergétique tardive pour une production industrielle forte.',
      'publicBaths':
          'Améliorer la stabilité et la croissance dans les grandes villes.',
      'railDepot':
          'Un dépôt ferroviaire améliorant la logistique et la mobilité entre les villes.',
      'reactor':
          'Un puissant bâtiment de jeu nécessitant de l\'uranium et une infrastructure solide.',
      'refinery':
          'Procéde au pétrole pour les armées modernes et les projets tardifs.',
      'shipyard':
          'Développer les flottes et la production dans les villes portuaires.',
      'siegeWorkshop':
          'Produit et maintient la base de soutien des moteurs de siège.',
      'stable':
          'Soutient l\'élevage et la logistique, ajoutant nourriture et production.',
      'steelworks': 'Industrie lourde basée sur le fer ou le charbon.',
      'stonemason':
          'Renforce la construction de la ville et la base défensive.',
      'storehouse':
          'Améliore l\'entreposage des récoltes et augmente les aliments entreposés.',
      'surveyorsOffice':
          'Facilite la planification des frontières et augmente la portée du contrôle urbain.',
      'townHall':
          'Le centre administratif de la ville, renforçant l\'économie et le contrôle territorial.',
      'trainingGrounds':
          'Développer l\'entraînement militaire et améliorer la défense de la ville.',
      'university':
          'Un bâtiment scientifique ultérieur pour de grandes villes développées.',
      'walls': 'Défense de la ville contre les premières attaques.',
      'warCollege':
          'Une académie militaire qui renforce l\'armée et la coordination générale.',
      'waterMill':
          'Utilise des tuiles de rivière contrôlées pour augmenter la nourriture de la ville.',
      'workshop':
          'Un centre d\'artisanat de base qui élève la production urbaine.',
      'worldFairGrounds':
          'Un projet de prestige paisible pour une ville riche et développée.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'Une unité variée qui attaque de plus loin mais se défend mal en mêlée.',
      'catapult':
          'Un moteur de siège à plus longue portée, efficace contre les fortifications.',
      'cavalry':
          'Une unité de frappe mobile qui réagit rapidement aux points faibles sur le front.',
      'commander':
          'Un général commande une armée, dirige la reconnaissance et peut agir plus rapidement que les troupes régulières.',
      'fieldCannon':
          'L\'artillerie de campagne moderne pour les bombardements.',
      'heavyInfantry':
          'Fantassin en première ligne durable avec haute défense et attaque solide.',
      'merchant':
          'Voyage automatiquement entre vos villes le long d\'une route commerciale et peut entrer dans les centres-villes accueillants occupés.',
      'reconPlane':
          'Un avion de reconnaissance à longue portée et à très haute mobilité.',
      'rifleman':
          'Une infanterie de ligne moderne, fiable en attaque comme en défense.',
      'scout':
          'Une unité de reconnaissance rapide pour explorer la carte et détecter les menaces.',
      'scoutShip':
          'Un navire léger pour la reconnaissance côtière et la protection des routes maritimes précoces.',
      'settler':
          'Fonde de nouvelles villes et étend l\'empire, mais a besoin de protection sur la route.',
      'spearman':
          'Fantassin défensif, bon pour couvrir les villes et arrêter les charges.',
      'tank':
          'Une unité blindée lourde avec une grande résistance et une grande mobilité.',
      'warrior':
          'Une unité de combat de base pour la défense de la ville et les combats de mêlée.',
      'warship':
          'Un fort navire de combat pour le contrôle maritime et le bombardement.',
      'worker':
          'Améliore les carreaux autour des villes, augmentant la nourriture, la production et l\'or.',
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
  String get cityProductionSortLabel => 'Tri';

  @override
  String get cityBuildingSortRecommended => 'Recommandation';

  @override
  String get cityBuildingSortFastestImpact => 'Impact le plus rapide';

  @override
  String get cityBuildingSortBestReturn => 'Meilleur retour';

  @override
  String get cityBuildingSortGrowth => 'Croissance';

  @override
  String get cityBuildingSortIndustry => 'Industrie';

  @override
  String get cityBuildingSortScience => 'Science';

  @override
  String get cityBuildingSortDefenseMilitary => 'Défense / militaire';

  @override
  String get cityBuildingSortEconomy => 'Économie';

  @override
  String get technologyDetailsStatus => 'État';

  @override
  String get technologyDetailsCost => 'Coût';

  @override
  String get technologyDetailsProgress => 'Progrès accomplis';

  @override
  String get technologyDetailsPrerequisites => 'Exigences';

  @override
  String get technologyDetailsEffects => 'Effets';

  @override
  String get technologyDetailsNoEffects => 'Aucun effet passif';

  @override
  String commonListOr(String first, String last) {
    return '$first ou $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'Aucune';

  @override
  String get buildingDetailsYieldImpact => 'Impact sur la ville';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Technologie: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Accès côtier';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Ressources: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield à rendement urbain';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield par dalle de rivière contrôlée (maximum $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount ville limite de tuile contrôlée';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% aliments stockés après le tour';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value aliment';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return 'Production $value';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return 'Or $value';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return 'Défense $value';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return 'Sciences $value';
  }

  @override
  String get buildingDetailsNoYieldChange => 'Pas de changement de ressources';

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
    return 'Déplacer $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Tour passé',
      'other': 'Ordre en cours',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify': 'Gardez la position jusqu’à l’annulation de l’ordre.',
      'cancelFirst': 'Annulez d’abord l’ordre en cours.',
      'noTarget': 'Aucune cible à portée.',
      'waiting': 'Attendez la fin de l’action en cours.',
      'other': 'Ordre indisponible.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Production',
      'economy': 'Économie',
      'buildings': 'Bâtiments',
      'artifacts': 'Artefacts',
      'objectives': 'Objectifs',
      'tiles': 'Cases',
      'expand': 'Étendre',
      'improve': 'Améliorer',
      'road': 'Route',
      'assign': 'Affecter',
      'automate': 'Auto',
      'explore': 'Explorer',
      'trade': 'Commerce',
      'travel': 'Voyager',
      'stop': 'Arrêter',
      'excavate': 'Fouiller',
      'store': 'Stocker',
      'units': 'Unités',
      'undoSkip': 'Annuler',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'Plus';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return 'Déplacer $movement • HP $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Soins · +$amount HP/tour';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'Gardez la position et récupérez $amount HP par tour jusqu’à guérison complète.';
  }

  @override
  String get endTurnSupplyRisk => 'Unités blessées sans ravitaillement';

  @override
  String get endTurnSupplyHelp =>
      'Sans ravitaillement, les unités en position fortifiée guérissent plus lentement. Sélectionnez une unité pour voir son trajet de retour vers une zone ravitaillée.';

  @override
  String get endTurnCombinedRisk => 'Avant de terminer le tour';

  @override
  String get supplyRecoveryTitle => 'Retour';

  @override
  String get supplyRecoveryPreview =>
      'Voir le trajet vers une zone ravitaillée';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Tours · $turns   Coût de déplacement · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Soins en position fortifiée · +$here → +$there HP/tour';
  }

  @override
  String get supplyRecoveryNone => 'Aucun trajet sûr par les cases visibles.';

  @override
  String get supplyRecoveryBlocked =>
      'L’unité ne peut pas se déplacer ou a déjà reçu des ordres.';

  @override
  String get supplyRecoveryChanged =>
      'Le trajet a changé. Sélectionnez à nouveau l’unité.';

  @override
  String get supplyRecoveryHint =>
      'Avant de se déplacer à chaque tour, l’unité vérifie son itinéraire. Elle s’arrête en cas de danger ou si la destination perd son ravitaillement.';

  @override
  String get supplyReturnStopped => 'Retour au ravitaillement interrompu';

  @override
  String get supplyReturnStoppedHelp =>
      'Sélectionnez une unité pour examiner un autre trajet. Elle attend votre ordre.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Une partie du trajet n’était plus visible.',
      'occupied': 'Une case du trajet était occupée.',
      'blockade': 'Un blocus a coupé le chemin du retour.',
      'threatenedRoad': 'Un tronçon de route était menacé.',
      'enemyRange':
          'Une partie du trajet est passée à portée d’une attaque ennemie.',
      'supplyLost': 'La destination n’était plus ravitaillée.',
      'routeUnavailable': 'L’unité ne pouvait plus suivre ce trajet.',
      'other': 'L’unité ne pouvait plus suivre ce trajet.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Chercher un autre trajet de ravitaillement';

  @override
  String get supplyReturnGuard => 'Trajet vérifié à chaque tour';

  @override
  String unitSupplyLost(int count) {
    return 'Ravitaillement perdu · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Ravitaillement rétabli · $count';
  }

  @override
  String get workerBypassPlan => 'Planifier un détour';

  @override
  String get workerRoadRoutes => 'Planifier un itinéraire';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Détour ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Unités ravitaillées à nouveau · $count';
  }

  @override
  String get workerBypassChange => 'Modifier le détour';

  @override
  String get workerBypassReplace => 'Confirmer le trajet';

  @override
  String get workerBypassCurrent => 'Trajet actuel';

  @override
  String get workerBypassAlternative => 'Autre trajet';

  @override
  String get turnBypassTitle => 'Construction de détours';

  @override
  String get turnBypassHelp =>
      'Choisissez un ouvrier pour examiner la route. Fermer cette fenêtre conserve les ordres en cours.';

  @override
  String get turnBypassStop => 'Arrêter les travaux';

  @override
  String get turnBypassStopConfirm =>
      'Arrêter la construction du détour ? Les tronçons achevés resteront en place. La progression du tronçon inachevé sera perdue.';

  @override
  String get turnBypassKeep => 'Continuer les travaux';

  @override
  String get turnBypassPreview => 'Voir l’autre trajet';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Une partie du trajet est sortie du champ de vision.',
      'occupied': 'Une case du trajet était occupée.',
      'blockade': 'Un blocus a coupé la route.',
      'enemyRange': 'Le trajet est passé à portée des attaques ennemies.',
      'anchorLost': 'La ville de ravitaillement a été perdue.',
      'routeUnavailable': 'Le travailleur ne pouvait plus suivre le trajet.',
      'displaced': 'Le travailleur a été contraint de quitter le chantier.',
      'other': 'Le travailleur ne pouvait plus suivre le trajet.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Déviation interrompue · destination ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Voir le trajet vers la destination initiale';

  @override
  String get turnBypassUnavailable =>
      'Aucune déviation sûre depuis cette position.';

  @override
  String get turnBypassNoMoves =>
      'Le travailleur a besoin de points de mouvement pour suivre un nouveau trajet.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'Les travaux avancent comme prévu.',
      'unsafe': 'La suite du trajet pourrait être dangereuse.',
      'unneeded': 'Le détour n’améliore plus le ravitaillement.',
      'betterRoute': 'Un meilleur détour est disponible.',
      'interrupted': 'Les travaux se sont arrêtés avant la fin du détour.',
      'other':
          'Impossible de vérifier le trajet. Sélectionnez l’ouvrier pour réessayer.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Construction du détour';

  @override
  String get workerBypassConfirm => 'Construire le détour';

  @override
  String get workerBypassSafety =>
      'La prévision suppose que les unités et les blocages restent en place. L’ouvrier s’arrêtera si le trajet devient dangereux. Le ravitaillement affiché précède la limite de la carte.';

  @override
  String get supplyBypassFind => 'Chercher un détour';

  @override
  String get supplyBypassMore => 'Vérifier d’autres ouvriers';

  @override
  String get supplyBypassWorkers => 'Choisissez un ouvrier pour voir le trajet';

  @override
  String get supplyBypassUnavailable =>
      'Aucun détour sûr trouvé. Explorez les environs du blocage et placez un ouvrier près d’une route reliée au réseau.';

  @override
  String get supplyBypassChanged =>
      'Impossible de vérifier le détour. Vérifiez le réseau routier et réessayez.';

  @override
  String get supplyBypassNoWorkers =>
      'Aucun ouvrier libre ne dispose encore de points de mouvement ce tour-ci.';

  @override
  String get supplyDisruptions => 'Ruptures de ravitaillement';

  @override
  String get supplyPathBlockades => 'Blocus sur cet itinéraire';

  @override
  String get supplyDispatch => 'Sortie de la ville';

  @override
  String get supplyOtherBlockades => 'Autres blocus';

  @override
  String get supplyCutUnits => 'Unités isolées';

  @override
  String get supplyDisconnectedRoads => 'Routes coupées';

  @override
  String get supplyThreatenedRoads => 'Routes menacées';

  @override
  String get supplyClearHint =>
      'Levez les blocus indiqués pour rouvrir cet itinéraire ou repliez l’unité dans une zone ravitaillée.';

  @override
  String get supplyThreatHint =>
      'Ces routes acheminent encore du ravitaillement. Protégez-les des ennemis proches.';

  @override
  String get supplyDetourHint =>
      'Levez le blocus pour rouvrir la route. Une déviation peut rétablir le ravitaillement des unités isolées.';

  @override
  String get supplyMapTitle => 'Ravitaillement';

  @override
  String get supplyMapShow => 'Afficher le ravitaillement sur la carte';

  @override
  String get supplyMapHide => 'Masquer le ravitaillement sur la carte';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Ville',
      'road': 'Route',
      'blockade': 'Blocus',
      'threat': 'Danger',
      'other': 'Destination',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Par la ville',
      'road': 'Par la route',
      'none': 'Sans ravitaillement',
      'lost': 'Ravitaillement perdu',
      'restored': 'Ravitaillement rétabli',
      'other': 'Ravitaillement inconnu',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'Ravitaillement par la ville',
      'road': 'Ravitaillement par la route',
      'cut': 'Ravitaillement coupé par un blocus ennemi',
      'noRoad':
          'Le ravitaillement exige une de vos routes ouvertes à côté du centre-ville',
      'outOfRange': 'Hors de portée du ravitaillement',
      'other': 'Hors de portée du ravitaillement',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Case ($col, $row) · Distance $distance · Portée $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'En position fortifiée · +$amount HP/tour';
  }

  @override
  String get unitDetailsMovement => 'Mouvement';

  @override
  String get unitDetailsCombat => 'Lutte';

  @override
  String get unitDetailsPace => 'Pace';

  @override
  String get visualCurrentLabel => 'Tout de suite';

  @override
  String get visualAfterLabel => 'Après changement';

  @override
  String get eventCombatStatAttack => 'attaque';

  @override
  String get eventCombatStatDefense => 'défense';

  @override
  String get eventCombatStatHp => 'HP';

  @override
  String get eventCombatStatRange => 'plage';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Nourriture stockée par tour',
      'tileLimit': 'Limite de cases contrôlées',
      'base': 'Base',
      'effective': 'Avec technologie',
      'upkeep': 'Entretien de base / tour',
      'supplyUsed': 'Ravitaillement utilisé (hors cette file)',
      'supplyCost': 'Coût de ravitaillement',
      'resourceOptions': 'Options de ressources stratégiques',
      'riverApplications': 'Cases de rivière prises en compte',
      'movement': 'Points de mouvement / tour',
      'other': 'Base',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'Sans contrôle',
      'contested': 'Contesté',
      'holding': 'En cours de maintien',
      'completed': 'Terminé',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Participant non divulgué';

  @override
  String diplomacyRelationScore(int score) {
    return 'Relations : $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Évolution des relations : $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Expire au tour $turn';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Création : tour $created · Expiration : tour $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Contacts',
      'replies': 'À traiter',
      'wars': 'En guerre',
      'treaties': 'Traités',
      'trade': 'Accords commerciaux',
      'search': 'Rechercher un contact',
      'clear': 'Effacer la recherche',
      'empty': 'Aucun contact trouvé',
      'back': 'Retour aux négociations',
      'due': 'Réponses attendues',
      'next': 'Prochaine échéance',
      'free': 'Aucun paiement en or',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'La guerre met fin à vos échanges et efface vos propositions et messages mutuels. Vos contacts communs pourraient se retourner contre vous.',
      'gift': 'Le transfert d’or est immédiat.',
      'friendship': 'En cas d’accord, les relations deviennent amicales.',
      'truce':
          'En cas d’accord, une trêve temporaire débute et vous versez l’or proposé.',
      'message':
          'L’autre partie peut répondre. Sa réponse peut modifier les relations.',
      'needConflict': 'Une trêve exige des relations hostiles ou une guerre.',
      'needPeace':
          'L’amitié exige des relations neutres ou hostiles, ou une trêve.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return 'Déclarer la guerre à $name ?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'Si vous acceptez, vous recevrez $gold unités d’or.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'Si l’autre partie accepte, vous paierez $gold unités d’or.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutre';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'Une trêve temporaire commence. Chaque camp annule ses attaques prévues contre l’autre.',
      'friendship':
          'Les relations deviennent amicales. Chaque camp annule ses attaques prévues contre l’autre.',
      'decline': 'Les relations se dégradent. Aucun transfert d’or.',
      'conciliatory': 'Les relations s’améliorent nettement.',
      'neutral': 'Les relations s’améliorent légèrement.',
      'evasive': 'Les relations se dégradent.',
      'aggressive': 'Les relations se dégradent fortement.',
      'withdrawal':
          'Une réponse conciliante vous engage à maintenir toutes vos unités à plus de 2 cases des villes de l’expéditeur. Rompre cette promesse nuit aux relations.',
      'later': 'Vous pouvez répondre dans Diplomatie avant l’échéance.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Unités par tour : $amount · Or par tour : $gold · Tours restants : $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'En attente d’une réponse';

  @override
  String get cityStoredArtifacts => 'Artefacts conservés';

  @override
  String get cityArtifactContribution =>
      'Contribution des artefacts à cette ville';

  @override
  String get commonEmpire => 'Empire';

  @override
  String get globalHudCloseEmpire => 'Fermez l\'empire';

  @override
  String get unitsSection => 'Unités';

  @override
  String get commonCities => 'Villes';

  @override
  String get empireReturn => 'Revenir à l’empire';

  @override
  String get empirePriorities => 'Priorités';

  @override
  String get empireNoPriorities => 'Aucune urgence dans ce rapport.';

  @override
  String get empireMorePriorities => 'Autres priorités';

  @override
  String get empireFewerPriorities => 'Afficher moins';

  @override
  String get empireCommitments => 'Engagements';

  @override
  String get saferRouteFind => 'Chercher un trajet plus sûr';

  @override
  String get saferRouteTitle => 'Comparer les trajets';

  @override
  String get saferRouteCurrent => 'Ordre actuel';

  @override
  String get saferRouteProposed => 'Trajet proposé';

  @override
  String get saferRouteChanged =>
      'La destination changera. L’unité s’arrêtera à sa nouvelle destination.';

  @override
  String get saferRouteSame =>
      'Le trajet changera. La destination restera la même.';

  @override
  String get saferRouteTrade =>
      'La route commerciale desservira une autre ville.';

  @override
  String get saferRouteLower => 'Aucun risque connu aux arrêts prévus';

  @override
  String get saferRouteNone =>
      'Aucun trajet plus sûr vers les cases visibles à proximité. L’ordre reste inchangé.';

  @override
  String get saferRouteMerchantNone =>
      'Aucun trajet direct sûr vers une autre ville. L’ordre du marchand reste inchangé.';

  @override
  String get saferRouteConfirm => 'Modifier l’ordre';

  @override
  String get saferRouteBack => 'Retour';

  @override
  String get saferRouteInfo =>
      'Comparez le temps de trajet restant et le coût de déplacement. L’évaluation tient compte des menaces visibles et des promesses en vigueur.';

  @override
  String get saferRouteChangeTarget => 'Changer de destination';

  @override
  String get saferRouteMapKey => 'Destination actuelle et destination proposée';

  @override
  String get routePrioritySafety => 'Sécurité';

  @override
  String get routePrioritySpeed => 'Rapidité';

  @override
  String get routePriorityCost => 'Coût de déplacement';

  @override
  String get routePriorityLabel => 'Priorité';

  @override
  String get routePriorityHint =>
      'Les trajets plus sûrs comptent moins d’arrêts dans les zones de retrait, à leur bord ou juste hors de portée de l’ennemi.';

  @override
  String routeNearDanger(int count) {
    return 'Arrêts proches du danger · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Cases jusqu’à la destination initiale · $count';
  }

  @override
  String get routeSameTarget => 'Même destination';

  @override
  String routeSelected(int number) {
    return 'Trajet choisi $number';
  }

  @override
  String get routeRecommended => 'Recommandé';

  @override
  String routeAlternatives(int count) {
    return 'Autres trajets · $count';
  }

  @override
  String get routeShowMap => 'Voir sur la carte';

  @override
  String get routeMapAdd => 'Ajouter un trajet';

  @override
  String get routeMapRemove => 'Retirer le second trajet';

  @override
  String routeMapSwap(int number) {
    return 'Choisir le trajet $number';
  }

  @override
  String routeMapNumber(int number) {
    return 'Trajet $number';
  }

  @override
  String get routeMapShared => 'Tronçon commun';

  @override
  String get routeMapEqual => 'Même durée';

  @override
  String get routeMapClear => 'Aucun danger connu';

  @override
  String get routeMapNearby => 'Danger à proximité';

  @override
  String get routeMapBoth => 'Les deux trajets';

  @override
  String get routeMapNextComparison => 'Trajet suivant à comparer';

  @override
  String get routeMapPreviousComparison => 'Trajet précédent à comparer';

  @override
  String get routeMapBack => 'Comparer';

  @override
  String get routeMapThreat => 'Portée ennemie';

  @override
  String get routeMapWithdrawal => 'Zone de retrait';

  @override
  String get routeMapAll => 'Trajet complet';

  @override
  String routeMapStop(int number, int total) {
    return 'Arrêt $number sur $total';
  }

  @override
  String get routeMapNext => 'Arrêt suivant';

  @override
  String get routeMapPrevious => 'Arrêt précédent';

  @override
  String get routeMapNextRoute => 'Trajet suivant';

  @override
  String get routeMapPreviousRoute => 'Trajet précédent';

  @override
  String get routeMapMerchant => 'Seule la ville de destination est connue.';

  @override
  String get routeMapTurns => 'Les nombres indiquent les tours d’arrivée.';

  @override
  String get routeMapDestination => 'Destination';

  @override
  String get routeTimeline => 'Chronologie';

  @override
  String get routeTimelineEvents => 'Événements clés';

  @override
  String get routeTimelineDanger => 'Premier danger';

  @override
  String get routeTimelineClear => 'Hors de danger';

  @override
  String get routeTimelineDeadline => 'Échéance du retrait';

  @override
  String get routeTimelineArrival => 'Arrivée';

  @override
  String get routeTimelineDeparture => 'Sortie de la zone de retrait';

  @override
  String get routeTimelinePast => 'Tour passé';

  @override
  String get routeTimelinePlay => 'Lancer la simulation';

  @override
  String get routeTimelinePause => 'Suspendre la simulation';

  @override
  String get routeTimelineRestart => 'Rejouer la simulation';

  @override
  String get routeTimelineNext => 'Tour suivant';

  @override
  String get routeTimelinePrevious => 'Tour précédent';

  @override
  String get routeTimelineBack => 'Retour aux trajets';

  @override
  String routeTimelineTurn(int turn) {
    return 'Fin du tour $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Hors de danger au tour $turn';
  }

  @override
  String get routeTimelineAvoided => 'Évite la zone de retrait';

  @override
  String get routeTimelineOutside => 'Hors de tout danger connu';

  @override
  String routeTimelineMargin(String duration) {
    return 'Marge · $duration';
  }

  @override
  String get routeTimelineTight => 'Aucune marge';

  @override
  String routeTimelineLate(String duration) {
    return 'Retard · $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · échéance au tour $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Case ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Itinéraires à risque';

  @override
  String get turnRouteRiskHelp =>
      'Un arrêt prévu pourrait exposer une unité à une attaque ou compromettre une promesse de retrait. Sélectionnez une unité pour vérifier son itinéraire sur la carte.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · arrêt prévu au tour $turn · retrait au plus tard au tour $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · arrivée à destination au tour $turn · retrait au plus tard au tour $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Gardez vos unités à plus de 2 cases de ces villes pour préserver vos relations. Sélectionnez une unité pour la voir sur la carte.';

  @override
  String get endTurnAnyway => 'Terminer quand même';

  @override
  String get endTurnPlannedStop => 'Arrêt prévu';

  @override
  String get empireWithdrawalRisk => 'Promesse en danger';

  @override
  String get empireWithdrawalRule =>
      'Dès le tour indiqué, gardez toutes vos unités à plus de 2 cases des villes de l’autre partie. Les alertes ne concernent que les villes visibles.';

  @override
  String get empireWithdrawalClear =>
      'Aucune unité à proximité des villes visibles couvertes par une promesse.';

  @override
  String get empirePromiseActive => 'En vigueur';

  @override
  String get empireByPartner => 'Par partenaire';

  @override
  String get empireExposure => 'À portée de l’ennemi';

  @override
  String get empireExposureHint =>
      'Ces cases sont à portée d’attaque des unités ennemies visibles. Sélectionnez une ville ou une unité pour la voir sur la carte.';

  @override
  String get empireTreasuryNegative => 'Trésor en déficit';

  @override
  String get empireTreasuryRisk => 'Déficit prévu sous 3 tours';

  @override
  String get empireResourceShortage => 'Pénuries de ressources';

  @override
  String get empireStatsTitle => 'Statut Empire';

  @override
  String get empireStatsSubtitle =>
      'Une lecture rapide de la préparation, de la composition et de la croissance de la ville';

  @override
  String get empireStatsReadinessTitle => 'Préparation de l\'unité';

  @override
  String get empireStatsUnitCompositionTitle => 'Composition de l\'unité';

  @override
  String get empireStatsCityComparisonTitle => 'Comparaison des villes';

  @override
  String get empireStatsOrders => 'Avec des ordres';

  @override
  String get empireStatsNoMovement => 'Pas de mouvement';

  @override
  String get empireStatsAveragePopulation => '- Oui.';

  @override
  String get empireStatsTotalBuildings => 'Bâtiments';

  @override
  String get empireStatsStoredArtifacts => 'Artefacts';

  @override
  String get empireStatsTerritory => 'Territoire';

  @override
  String get empireStatsCitiesProducing => 'Production';

  @override
  String get empireStatsOther => 'Autres';

  @override
  String get empireStatsEmptyUnits => 'Aucune unité à analyser';

  @override
  String get empireStatsEmptyCities => 'Aucune ville à analyser';

  @override
  String get empireStatsMetricPopulation => 'Père.';

  @override
  String get empireStatsMetricProduction => 'Produit.';

  @override
  String get empireStatsMetricFood => 'Produits alimentaires';

  @override
  String get empireStatsMetricGold => 'Or';

  @override
  String get empireUnitsEmptyTitle => 'Pas d\'unités';

  @override
  String get empireUnitsEmptyBody =>
      'De nouvelles unités apparaîtront ici après la production urbaine ou le recrutement d\'événements.';

  @override
  String get empireCitiesEmptyTitle => 'Pas de villes';

  @override
  String get empireCitiesEmptyBody =>
      'Trouvé votre première ville avec un colon pour débloquer la production, la science, et les frontières de l\'empire.';

  @override
  String get empireShowUnitTooltip => 'Afficher l\'unité sur la carte';

  @override
  String get empireShowCityTooltip => 'Montrer la ville sur la carte';

  @override
  String get empireNoFoodDeposit => 'Réserves sans hausse';

  @override
  String get empireChooseProduction => 'Choisir la production';

  @override
  String get empireCityGrowth => 'Croissance (nourriture/tour)';

  @override
  String get empireSearchUnits => 'Chercher par nom ou type';

  @override
  String get empireNoMatchingUnits => 'Aucune unité trouvée';

  @override
  String get empireAllUnits => 'Toutes les unités';

  @override
  String get empireUnitStatus => 'État de l’unité';

  @override
  String get empireGoldSources => 'Revenus et dépenses';

  @override
  String get empireRoadNetwork => 'Réseau routier';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold or/tour · +$supply en ravitaillement';
  }

  @override
  String get empireRoadIsolated => 'Sans liaison';

  @override
  String empireRoadBlockades(int count) {
    return 'Blocages · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Voir le blocage en $col, $row';
  }

  @override
  String get empireRoadLegend =>
      'Reliez vos villes avec vos propres routes. Les lignes dorées indiquent le réseau et les barres rouges les blocages ennemis. Chaque ville reçoit un seul bonus. Le ravitaillement est affiché avant application de la limite de la carte.';

  @override
  String get empireGoldBalance => 'Or par tour';

  @override
  String get empireReviewCities => 'Villes à vérifier';

  @override
  String get empireNoCityIssues => 'Aucune ville à vérifier.';

  @override
  String get empireNoProductionOutput => 'Production nulle par tour';

  @override
  String get empireGoldNet => 'Solde net';

  @override
  String get empireStabilityResearch =>
      'Recherches qui améliorent la stabilité';

  @override
  String get empireStabilityTruce => 'Négocier une trêve';

  @override
  String get empireStabilityCityChoice =>
      'Choisissez une ville pour voir ce que vous pouvez construire.';

  @override
  String get empireStabilityApplied =>
      'Stabilité utilisée pour les rendements actuels des villes';

  @override
  String get empireStabilityAdvice => 'Comment préserver la stabilité';

  @override
  String get empireStabilityForecast => 'Prévision de stabilité';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content':
          'À ce niveau, chaque ville stockerait davantage de nourriture.',
      'stable': 'Ce niveau ne modifie pas les rendements des villes.',
      'strained':
          'À ce niveau, les villes gagneraient moins d’or et ne stockeraient plus de nourriture.',
      'unrest':
          'À ce niveau, les villes gagneraient moins d’or, produiraient moins et ne stockeraient plus de nourriture.',
      'other':
          'L’effet de ce niveau sur les rendements des villes est inconnu.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Envisagez une trêve. La lassitude de guerre diminue une fois toutes les guerres terminées.',
      'peace':
          'En temps de paix, la lassitude de guerre diminue d’elle-même à chaque tour.',
      'frontier':
          'Fondez vos villes près de la ville centrale. Gardez le territoire de chaque ville d’un seul tenant.',
      'conqueredCities':
          'Les villes conquises coûtent davantage de stabilité. Renforcez l’ordre avant la prochaine conquête.',
      'empireSize':
          'Chaque ville supplémentaire coûte de la stabilité. Développez vos villes avant de vous étendre.',
      'population':
          'Les grandes villes coûtent de la stabilité. Construisez des bâtiments qui renforcent l’ordre.',
      'hegemonyPressure':
          'Vous contrôlez une grande part des terres. Reportez votre expansion.',
      'relativeStanding':
          'Une part des terres supérieure à la moyenne réduit la stabilité. Renforcez l’ordre pour compenser.',
      'buildings': 'Construisez un hôtel de ville ou un monument si possible.',
      'luxuries':
          'Prenez une case avec un nouveau type de bien de luxe. Chaque type ne compte qu’une fois.',
      'research':
          'Vérifiez si vous pouvez étudier le Droit ou l’Administration.',
      'other': 'Vérifiez ce qui réduit le plus la stabilité.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Rechercher une ville';

  @override
  String get empireNoMatchingCities => 'Aucune ville trouvée';

  @override
  String get empireSortAscending => 'Trier par ordre croissant';

  @override
  String get empireSortDescending => 'Trier par ordre décroissant';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Chargement de la vue de l’empire',
      'failed': 'Impossible de charger la vue de l’empire.',
      'ready': 'Prêtes',
      'population': 'Population',
      'science': 'Science',
      'defense': 'Défense',
      'producing': 'En production',
      'idle': 'Inactive',
      'readyUnits': 'Unités prêtes',
      'idleCities': 'Villes sans production',
      'fortified': 'Retranchement',
      'autoExploring': 'Exploration automatique',
      'autoWorking': 'Travail automatique',
      'building': 'Construction',
      'working': 'Travail sur la case',
      'enRoute': 'En route',
      'founding': 'Fondation d’une ville',
      'excavating': 'Fouilles',
      'other': 'Empire',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Historique des relations',
      'loading': 'Chargement des relations',
      'retry': 'Réessayer',
      'empty': 'Aucun changement enregistré.',
      'earlier': 'Changements précédents',
      'changes': 'Afficher les changements',
      'score': 'Score',
      'other': 'Historique des relations',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Ajustement enregistré',
      'unitAttack': 'Attaque d’une unité',
      'cityAttack': 'Attaque d’une ville',
      'declarationOfWar': 'Déclaration de guerre',
      'warmongerPenalty': 'Pénalité de bellicisme',
      'proposalAccepted': 'Proposition acceptée',
      'proposalRejected': 'Proposition refusée',
      'messageResponse': 'Réponse à un message',
      'commonEnemyCooperation': 'Coopération contre un ennemi commun',
      'goldGift': 'Don d’or',
      'promiseBroken': 'Promesse rompue',
      'other': 'Ajustement enregistré',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Tour $turn · variation $delta · score $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Tours $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Demande diplomatique',
      'minimize': 'Réduire',
      'later': 'Plus tard',
      'expired': 'Délai de réponse écoulé',
      'other': 'Demande diplomatique',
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
      'title': 'Nouvelles diplomatiques',
      'contact': 'Vous avez établi le contact avec cette civilisation.',
      'accepted': 'Proposition acceptée',
      'rejected': 'Proposition refusée',
      'expired': 'Proposition expirée',
      'promiseBroken': 'Promesse rompue',
      'close': 'Fermer',
      'truceExpired': 'Trêve expirée',
      'other': 'Nouvelles diplomatiques',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Échéance de la promesse : tour $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Reçu : tour $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Votre prochain objectif',
      'threat': 'Pression territoriale',
      'other': 'Votre prochain objectif',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'Aucun objectif de victoire actif.',
      'conquest': 'Éliminez les adversaires restants.',
      'expandTerritory':
          'Cases praticables supplémentaires à contrôler : $remaining.',
      'holdTerritory': 'Tours consécutifs de contrôle restants : $remaining.',
      'collectArtifacts':
          'Types distincts supplémentaires d’artefacts à entreposer : $remaining.',
      'holdArtifacts':
          'Tours consécutifs restants pour conserver la collection : $remaining.',
      'awaitScore': 'Tours avant le décompte des points : $remaining.',
      'ready': 'Le seuil et la durée de maintien requis sont atteints.',
      'other': 'Aucun objectif de victoire actif.',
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
          '$player approche du seuil de contrôle. Cases manquantes : $hexes.',
      'holding':
          '$player maintient le seuil de contrôle. Brisez ce contrôle sous $turns tours.',
      'imminent':
          '$player menace de remporter une victoire par domination. Tours de maintien restants : $turns.',
      'other':
          '$player approche du seuil de contrôle. Cases manquantes : $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Chargement des offres commerciales',
      'retry': 'Réessayer',
      'war': 'Le commerce est indisponible pendant la guerre.',
      'noPurchases': 'Aucune ressource disponible à l’achat.',
      'noExchanges': 'Aucun échange de ressources disponible.',
      'exchange': 'Échange de ressources',
      'other': 'Échange de ressources',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return 'Offrir $offered contre $requested';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'Ce partenaire ne propose pas cette ressource pour le moment ($resourceName). Choisissez un autre partenaire ou une autre ressource.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Paiement maximal : $gold pièces d’or par tour';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Votre sélection',
      'resources': 'Ressources et objectifs',
      'menu': 'Menu du jeu',
      'orders': 'Ordres des unités',
      'research': 'Recherche',
      'city': 'Villes et production',
      'nextAction': 'Action suivante',
      'endTurn': 'Terminer votre tour',
      'other': 'Votre sélection',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Sélectionnez une unité ou une ville pour voir ses actions. Maintenez une case appuyée ou utilisez Inspecter pour choisir parmi ses unités, sa ville et son terrain.',
      'resources':
          'Ouvrez une ressource dans la barre supérieure pour consulter son détail. Le panneau des objectifs affiche les conditions de victoire et votre progression.',
      'menu':
          'Le menu en haut à gauche permet de sauvegarder une partie locale et d’accéder à la diplomatie, aux couches de la carte et aux paramètres. Les icônes à gauche ouvrent les objectifs, la recherche et votre empire.',
      'orders':
          'Choisissez une case pour voir le trajet. Sélectionnez à nouveau la même case ou confirmez le déplacement pour avancer. Utilisez Annuler ou Échap pour fermer l’aperçu.',
      'research':
          'Ouvrez la recherche pour consulter les technologies, leurs prérequis et les recommandations. Choisissez une technologie disponible lorsqu’une décision est nécessaire.',
      'city':
          'Sélectionnez une de vos villes pour consulter son économie et sa production. Examinez les projets disponibles et leurs coûts avant de confirmer.',
      'nextAction':
          'Le bouton de tour permet de passer à la prochaine unité, ville ou recherche à choisir. Sélectionnez le compteur pour voir toutes les actions en attente.',
      'endTurn':
          'Lorsque vous êtes prêt, utilisez le bouton de tour. Il termine votre tour ou soumet vos ordres à une résolution simultanée. Le bouton d’aide rouvre ce guide.',
      'other':
          'Sélectionnez une de vos unités ou villes. Le panneau de sélection affiche ses détails et les actions disponibles.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Ouvrir le guide du premier tour',
      'minimize': 'Réduire le guide',
      'previous': 'Précédent',
      'next': 'Suivant',
      'done': 'Terminer',
      'skip': 'Passer le guide',
      'disable': 'Désactiver le guide',
      'other': 'Ouvrir le guide du premier tour',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Route',
      'title': 'Journal des événements',
      'close': 'Fermer le journal',
      'loading': 'Chargement des événements…',
      'failed': 'Impossible de charger les événements.',
      'empty': 'Aucun événement enregistré dans cette catégorie.',
      'earlier': 'Événements précédents',
      'all': 'Tous',
      'combat': 'Combat',
      'city': 'Villes',
      'diplomacy': 'Diplomatie',
      'technology': 'Technologie',
      'artifactExcavationStarted': 'Fouilles commencées',
      'artifactCarried': 'Artefact récupéré',
      'artifactStored': 'Artefact déposé',
      'other': 'Autres',
      'timeline': 'Événements par tour',
      'details': 'Détails',
      'focus': 'Afficher le lieu enregistré',
      'truncated': 'Seuls les événements les plus récents sont conservés.',
      'partial':
          'Les événements antérieurs sont indisponibles pour cette sauvegarde.',
      'production': 'Production remboursée',
      'delta': 'Variation de relation',
      'score': 'Score de relation',
      'expires': 'Expire au tour',
      'net': 'Bilan de stabilité',
      'holdTurns': 'Tours maintenus',
      'requiredHoldTurns': 'Tours requis',
      'victoryPoints': 'Points de victoire',
      'goldPerTurn': 'Or par tour',
      'controlPercent': 'Contrôle du territoire (%)',
      'requiredControlPercent': 'Contrôle requis (%)',
      'unknownPlayer': 'Participant inconnu',
      'accepted': 'Accepté',
      'rejected': 'Refusé',
      'combatResolved': 'Combat résolu',
      'unitKilled': 'Unité vaincue',
      'unitRetreated': 'Unité en retraite',
      'cityFounded': 'Ville fondée',
      'cityBuiltBuilding': 'Bâtiment achevé',
      'cityProducedUnit': 'Unité produite',
      'cityBuiltWonder': 'Merveille achevée',
      'wonderProductionRefunded': 'Production de merveille remboursée',
      'cityClaimedHex': 'Ville agrandie',
      'cityCaptured': 'Ville capturée',
      'cityDestroyed': 'Ville détruite',
      'workerCompletedJob': 'Travail de l’ouvrier terminé',
      'technologyResearched': 'Technologie découverte',
      'diplomaticScoreChanged': 'Relations diplomatiques modifiées',
      'diplomaticProposalSent': 'Proposition diplomatique envoyée',
      'diplomaticProposalResponded': 'Réponse à une proposition diplomatique',
      'diplomaticProposalExpired': 'Proposition diplomatique expirée',
      'diplomaticMessageSent': 'Message diplomatique envoyé',
      'diplomaticMessageResponded': 'Réponse à un message diplomatique',
      'diplomaticPromiseBroken': 'Promesse diplomatique rompue',
      'diplomaticRelationChanged': 'Statut diplomatique modifié',
      'stabilityBandChanged': 'Stabilité modifiée',
      'mapObjectiveSecured': 'Objectif de carte sécurisé',
      'dominationThresholdReached': 'Seuil de domination atteint',
      'matchEnded': 'Partie terminée',
      'allPlayersSubmitted': 'Tous les tours sont validés',
      'playerTimedOut': 'Délai du tour dépassé',
      'playerKicked': 'Participant exclu',
      'playerResigned': 'Participant ayant abandonné',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Tour $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Partie rapide',
      'publicBrowse': 'Parcourir les parties publiques',
      'publicHost': 'Créer une partie publique',
      'privateHost': 'Créer une partie privée',
      'privateJoin': 'Rejoindre une partie privée',
      'other': 'Partie rapide',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Mode multijoueur',
      'name': 'Nom de la partie',
      'publicEmpty': 'Aucune partie publique disponible.',
      'publicTitle': 'Parties publiques',
      'more': 'Plus de parties',
      'code': 'Code d’invitation',
      'joinPrivate': 'Rejoindre sur invitation',
      'copy': 'Copier l’invitation',
      'copied': 'Invitation copiée.',
      'copyFailed': 'Impossible de copier l’invitation.',
      'inviteIntro': 'Partagez ce code avec vos amis.',
      'quickWait':
          'En attente de joueurs. La partie démarre automatiquement quand tout le monde est connecté.',
      'quickJoin': 'Trouver une partie',
      'quickPreferred':
          'Votre civilisation préférée est choisie si elle est disponible.',
      'unnamed': 'Partie publique',
      'privateDenied':
          'L’invitation est invalide ou ce salon n’est plus disponible.',
      'full': 'Le salon est complet. Actualisez la liste.',
      'other': 'Parties publiques',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return '$occupied / $total joueurs';
  }

  @override
  String get onlineReferenceHelp =>
      'Référence en ligne : connectez-vous au même compte et serveur pour reprendre ou revoir la partie.';

  @override
  String get onlineReferenceCompleted =>
      'La référence de la partie en ligne est prête.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Connectez-vous au compte et au serveur correspondants avant d’importer cette référence.';

  @override
  String get turnActionButtonLabel => 'Décision';

  @override
  String get endTurnButtonLabel => 'Fin du tour';

  @override
  String get waitingTurnButtonLabel => 'Attendre';

  @override
  String get waitingForPlayersTooltip => 'Attendre d\'autres joueurs';

  @override
  String submitTurnTooltip(int turn) {
    return 'Soumettre l\'état de préparation au tour $turn';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'Fin du tour $turn';
  }

  @override
  String get nextActionTooltip => 'Aller à la prochaine action';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Aller à l\'action suivante ($count à gauche)';
  }

  @override
  String get turnActionListTooltip => 'Choisissez une action dans la liste';

  @override
  String get turnActionUnitKind => 'Unité';

  @override
  String get turnActionCityProductionKind => 'Ville';

  @override
  String get turnActionResearchKind => 'Recherche';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return 'Production $cityName';
  }

  @override
  String get turnActionResearchLabel => 'Choisir la recherche';

  @override
  String get turnWorkLoadingTooltip => 'Chargement des actions du tour';

  @override
  String get bottomToolbarResolvingTurn => 'Résolution du tour';

  @override
  String get armyTitle => 'Armée';

  @override
  String get armyEmpty => 'Cette armée ne contient aucune troupe.';

  @override
  String get armyUndisclosed => 'La composition de cette armée est inconnue.';

  @override
  String get armyUnknownTroop => 'Troupe inconnue';

  @override
  String get armyClose => 'Revenir à l’unité';

  @override
  String armyDetachTroop(String troop) {
    return 'Détacher : $troop';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop : $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Route commerciale',
      'travelTitle': 'Voyage vers une ville',
      'routeInstruction':
          'Choisissez la ville de destination sur la carte ou ci-dessous. Le marchand retourne automatiquement à la ville de départ après son arrivée.',
      'travelInstruction':
          'Choisissez la ville de destination sur la carte ou ci-dessous. Ce voyage se termine dans son centre.',
      'cancelRoute': 'Annuler le choix de route',
      'cancelTravel': 'Annuler le choix de voyage',
      'empty': 'Aucune ville de destination accessible.',
      'cancelRouteOrder': 'Annuler la route commerciale',
      'cancelTravelOrder': 'Annuler le voyage en cours',
      'sortName': 'Nom de la ville',
      'sortTime': 'Durée du trajet',
      'sortCost': 'Coût en points de mouvement',
      'other': 'Marchand',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'Cette unité travaille.',
      'fortified': 'Annulez d’abord la fortification.',
      'routeConflict': 'Annulez d’abord la route commerciale actuelle.',
      'merchantNotInCity': 'Commencez la route au centre d’une de vos villes.',
      'noDestination': 'Aucune autre ville de destination.',
      'noPath': 'Aucun chemin vers une ville de destination.',
      'matchFinished': 'La partie est terminée.',
      'turnPlayerNotActive': 'Attendez votre tour.',
      'stateRevisionOverflow': 'Cette action est indisponible.',
      'other': 'Cette action est indisponible.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points points de mouvement';
  }

  @override
  String merchantDestinationCostCompact(String points) {
    return '$points PM';
  }

  @override
  String merchantDestinationEta(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tours',
      one: '1 tour',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'Nouvelle proposition';

  @override
  String get diplomacyIncomingMessageTitle => 'Nouvelle expédition';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'De: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Civilisation rencontrée';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'La civilisation de $civilizationName est apparue à l\'horizon. Un nouveau voisin, rival ou futur allié fait maintenant partie de votre monde.';
  }

  @override
  String get diplomacyNoticeOk => 'Très bien.';

  @override
  String get diplomacyHideEncounters =>
      'Masquer les rencontres pour cette partie';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Casimir III le Grand',
      'ukraine': 'Yaroslav le Sage',
      'germany': 'Otto von Bismarck',
      'france': 'Napoléon Bonaparte',
      'unitedKingdom': 'Reine Victoria',
      'italy': 'Jules César',
      'spain': 'Isabella I',
      'netherlands': 'Guillaume d\'Orange',
      'sweden': 'Gustavus Adolphe',
      'russia': 'Catherine la Grande',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong le Grand',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Henry le navigateur',
      'india': 'Ashoka',
      'brazil': 'Pierre II',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juárez',
      'turkey': 'Soliman le Magnifique',
      'saudiArabia': 'Ibn Saoud',
      'egypt': 'Hatchepsout',
      'greece': 'Périclès',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyProposalOffer(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'truce': 'Proposition de trêve',
      'friendship': 'Proposition d\'amitié',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities': 'Trop de troupes sont placées près de mes villes.',
      'citiesTooClose':
          'Vous êtes des villes fondatrices trop proches de mes frontières.',
      'blockedRoutes': 'Vos unités bloquent mes routes.',
      'withdrawScouts': 'Retirez vos éclaireurs de mon territoire.',
      'avoidEscalation':
          'Nos civilisations devraient éviter une nouvelle escalade.',
      'commonEnemy': 'Un ennemi commun nous menace tous les deux.',
      'expansionProvocation':
          'Votre expansion est perçue comme une provocation.',
      'peacefulPraise':
          'Nous apprécions les relations pacifiques entre nos peuples.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
      zero: '0 tour',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Prêt';

  @override
  String get turnEtaNoProgress => 'Pas de progrès';

  @override
  String get technologyUnlockEffect => 'Effet';

  @override
  String get technologyButtonResearched => 'RECHERCHÉE';

  @override
  String get technologyButtonActive => 'ACTIVE';

  @override
  String get technologyButtonResearch => 'RECHERCHER';

  @override
  String get technologyButtonLocked => 'VERROUILLÉE';

  @override
  String get technologyTreeTitle => 'ARBRE TECHNOLOGIQUE';

  @override
  String get technologyRecommendationsTitle => 'Recherche recommandée';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Afficher l\'arbre ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Pourquoi maintenant';

  @override
  String get technologyFullTreeTitle => 'Arbre technologique complet';

  @override
  String get technologyRecommendationsBackAction => 'Recommandations';

  @override
  String get technologyPrerequisitesNone => 'Aucune';

  @override
  String get technologyStateCompleted => 'Achevé';

  @override
  String get technologyStateInProgress => 'En cours';

  @override
  String get technologyStateAvailable => 'Disponible';

  @override
  String get technologyDetailsUnlocks => 'Déverrouillage';

  @override
  String get technologyUnlockFieldImprovementCategory =>
      'Amélioration sur le terrain';

  @override
  String technologyBlockedBy(String technology) {
    return 'Bloqué par: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Nécessite: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Bâtiment';

  @override
  String get productionCategoryUnit => 'Unité';

  @override
  String get productionCategoryWonder => 'Merveille';

  @override
  String get technologyUnlocksNone => 'Aucun déverrouillage direct';

  @override
  String get objectivesMenuClosePrefix => 'Objectifs étroits';

  @override
  String get objectivesMenuOpenPrefix => 'Objectifs';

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
      other: '$count objectifs',
      one: '1 objectif',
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
  String get objectivesMenuDescriptorDominationThreat => 'menace de domination';

  @override
  String get objectivesMenuDescriptorScoreLead => 'défense principale';

  @override
  String get objectivesMenuDescriptorScorePressure => 'pression nominale';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'objectif actif';

  @override
  String get objectivesPanelTitle => 'OBJECTIFS';

  @override
  String get objectiveMicroTooltipLabel => 'Pourquoi';

  @override
  String get objectiveOverviewGuidanceLabel => 'OBJECTIF ACTIF';

  @override
  String get objectiveOverviewStrategicLabel => 'URGENT';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'PRESSION SCORE';

  @override
  String get objectiveOverviewScoreProtectLabel => 'DÉFENSE';

  @override
  String get objectiveOverviewDominationHoldLabel => 'DOMAINE';

  @override
  String get objectiveOverviewDominationThreatLabel =>
      'PROTECTION DE L\'INTÉRIEUR';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Priorité absolue: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Progrès $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Fondation';

  @override
  String get objectivePhaseExpansion => 'Expansion';

  @override
  String get objectivePhasePressure => 'Pression';

  @override
  String get objectivePhaseEndgame => 'Fin du jeu';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ tempo scientifique',
      'foundCapital': '+ base de production',
      'exploreNearby': '+ meilleures décisions',
      'queueWorker': '+ développement sur le terrain',
      'improveFirstHex': '+ une économie plus forte',
      'foundSecondCity': '+ échelle de l\'empire',
      'buildFirstBuilding': '+ avantage urbain durable',
      'improveThreeHexes': '+ revenu stable',
      'foundThirdCity': '+ échelle de carte',
      'exploreRegion': '+ plan stratégique',
      'buildCombatForce': '+ sécurité aux frontières',
      'raiseStability': '+ croissance régulière',
      'holdDomination': '+ victoire de carte',
      'breakDominationHold': '+ compte à rebours arrêté',
      'holdScoreLead': '+ gain de bonnet de score',
      'overtakeScoreLeader': '+ une chance de succès',
      'secureMapObjective': '+ récompenses objectives',
      'breakMapObjectiveHold': '+ Objectif refusé',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'La recherche tourne chaque tour suivant vers une voie de développement spécifique.',
      'foundCapital':
          'La capitale libère la production, la croissance et la portée territoriale.',
      'exploreNearby':
          'Le dépistage précoce aide à choisir les sites de la ville et à éviter les déplacements aveugles.',
      'queueWorker':
          'Un travailleur transforme de bonnes tuiles en croissance régulière des ressources.',
      'improveFirstHex':
          'La première amélioration montre quelle partie de l\'économie de la ville devrait connaître la croissance la plus rapide.',
      'foundSecondCity':
          'Une deuxième ville augmente le rythme de production sans attendre une capitale.',
      'buildFirstBuilding':
          'Les bâtiments restent dans la ville et s\'étendent sur de nombreux tours.',
      'improveThreeHexes':
          'Trois améliorations créent une base stable pour les armées, la recherche ou l\'expansion.',
      'foundThirdCity':
          'Une troisième ville vous donne un deuxième front de développement et plus de décisions à chaque tour.',
      'exploreRegion':
          'Une carte plus large révèle des rivaux, des ressources stratégiques et des frontières sûres.',
      'buildCombatForce':
          'Un écran permanent protège les colons, les travailleurs et les villes développées.',
      'raiseStability':
          'Les empires sous tension ou en proie aux troubles perdent la croissance des villes et une partie de leurs rendements jusqu\'au retour de la stabilité.',
      'holdDomination':
          'La domination termine le jeu avant le plafond de score si vous maintenez le pourcentage de carte requis pour des tours consécutifs.',
      'breakDominationHold':
          'Si un rival tombe au-dessous du seuil de contrôle, ses tours de maintien sont remis à zéro.',
      'holdScoreLead':
          'La limite de score détermine le partie lorsque la limite de tour passe, de sorte que le point d\'avance doit durer jusqu\'à la fin.',
      'overtakeScoreLeader':
          'Construire des villes, de la population, des technologies, des unités et des améliorations; si les scores sont égaux, le plafond se termine par un tirage au sort.',
      'secureMapObjective':
          'Les objectifs de la carte utilisent des marqueurs triangulaires et n\'accordent leurs points de victoire ou d\'or qu\'après un contrôle consécutif.',
      'breakMapObjectiveHold':
          'En passant à l\'objectif avec votre propre force conteste le contrôle et réinitialise le progrès du rival.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Choisir la recherche';

  @override
  String get objectiveChooseResearchHint =>
      'Réglez votre direction de développement avant la fin du premier tour.';

  @override
  String get objectiveFoundCapitalTitle => 'Trouvé ta première ville';

  @override
  String get objectiveFoundCapitalHint =>
      'Votre colon devrait rapidement transformer un bon terrain en capitale.';

  @override
  String get objectiveExploreNearbyTitle => 'Explorez les terres voisines';

  @override
  String get objectiveExploreNearbyHint =>
      'Votre guerrier devrait révéler les ressources et les sites de la ville.';

  @override
  String get objectiveQueueWorkerTitle => 'Demander un travailleur';

  @override
  String get objectiveQueueWorkerHint =>
      'Un travailleur transforme la nourriture et la production sur la carte en un véritable avantage.';

  @override
  String get objectiveImproveFirstHexTitle => 'Améliorez votre première tuile';

  @override
  String get objectiveImproveFirstHexHint =>
      'La première amélioration devrait soutenir la nourriture, la production ou l\'or.';

  @override
  String get objectiveFoundSecondCityTitle => 'Trouvé une deuxième ville';

  @override
  String get objectiveFoundSecondCityHint =>
      'Une seconde colonie ouvre l\'expansion sans inonder la carte avec des unités.';

  @override
  String get objectiveBuildFirstBuildingTitle =>
      'Construisez votre premier bâtiment';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'Le premier bâtiment devrait renforcer la nourriture, la production ou l\'or.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Améliorer trois tuiles';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Plusieurs améliorations transforment un camp de départ en économie.';

  @override
  String get objectiveFoundThirdCityTitle => 'Trouvé une troisième ville';

  @override
  String get objectiveFoundThirdCityHint =>
      'Une troisième colonie crée un véritable empire et une deuxième direction d\'expansion.';

  @override
  String get objectiveExploreRegionTitle => 'Explorer la région';

  @override
  String get objectiveExploreRegionHint =>
      'Une carte plus large révèle les ressources, les rivaux et les lieux à défendre.';

  @override
  String get objectiveBuildCombatForceTitle => 'Construire une force défensive';

  @override
  String get objectiveBuildCombatForceHint =>
      'Plusieurs soldats vous permettent de protéger les rivaux d\'expansion et de pression.';

  @override
  String get objectiveRaiseStabilityTitle => 'Rétablir la stabilité';

  @override
  String get objectiveRaiseStabilityHint =>
      'Votre empire est sous tension. Ajoutez des bâtiments d\'ordre, reliez des ressources de luxe ou consolidez-vous avant de sombrer dans les troubles.';

  @override
  String get objectiveHoldDominationTitle => 'Maintenez la domination';

  @override
  String get objectiveHoldDominationHint =>
      'Vous êtes au-dessus du seuil de la carte. Gardez le contrôle jusqu\'à la fin du compte à rebours.';

  @override
  String get objectiveBreakDominationHoldTitle =>
      'Briser la domination d\'un rival';

  @override
  String get objectiveBreakDominationHoldHint =>
      'Un rival est au-dessus du seuil de la carte. Prenez le territoire avant qu\'ils ne tiennent l\'objectif.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Tenez la tête';

  @override
  String get objectiveHoldScoreLeadHint =>
      'La limite de tour est proche. Protégez votre score et évitez de perdre votre avantage lors des derniers tours.';

  @override
  String get objectiveOvertakeScoreLeaderTitle => 'Attrapez le leader du score';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'La limite de tour est proche. Il faut une croissance rapide des scores ou un leader plus faible.';

  @override
  String get objectiveSecureMapObjectiveTitle =>
      'Sécuriser l\'objectif de la carte';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Maintenez une unité sur cette case ou contrôlez-la avec une ville pendant le nombre de tours requis.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle =>
      'Interrompre le contrôle adverse';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Occupez la case indiquée avant que votre adversaire ne reçoive la récompense.';

  @override
  String get helpPopupsTitle => 'Conseils';

  @override
  String get autoTurnHintTitle => 'Exécution automatique';

  @override
  String get autoTurnHintBody =>
      'L\'achèvement automatique du tour soumet le tour quand il ne reste pas d\'actions importantes. L\'achèvement de l\'action automatique peut être contrôlé séparément dans les options de carte.';

  @override
  String get autoTurnHintEnableAction => 'Activer';

  @override
  String get autoTurnHintDisableAction => 'Désactiver';

  @override
  String get autoTurnHintStatusOn => 'Activé';

  @override
  String get autoTurnHintStatusOff => 'Handicapé';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Toggle rapide pour le flux de tour automatique.';

  @override
  String get firstTurnTutorialPopupTitle => 'Tutoriel';

  @override
  String get firstTurnTutorialPopupSubtitle => 'Guide du premier tour';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Exploitation agricole',
      'riverFarm': 'Ferme fluviale',
      'mine': 'La mienne',
      'lumberMill': 'Usine de bois',
      'pasture': 'Pâturages',
      'camp': 'Camp',
      'quarry': 'Carrière',
      'fishingBoats': 'Bateaux de pêche',
      'orchard': 'verger',
      'plantation': 'Plantation',
      'vineyard': 'Vignoble',
      'tradingPost': 'Poste de négociation',
      'prospectorCamp': 'Camp de prospecteurs',
      'horseRanch': 'Ranche de chevaux',
      'pearlDivers': 'Perles plongeuses',
      'coalShaft': 'Arbres de charbon',
      'oilWell': 'Biens pétroliers',
      'bauxiteMine': 'Mine de bauxite',
      'uraniumMine': 'Mine d\'uranium',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Mode mouvement';

  @override
  String get cityProductionAvailableLabel => 'Disponible';

  @override
  String get cityProductionAvailableUnitLabel => 'Disponible';

  @override
  String cityProductionCostShort(int production) {
    return '$production prod.';
  }

  @override
  String cityProductionPaceShort(int production) {
    return '$production prod./tour';
  }

  @override
  String get productionButtonLocked => 'LOCÉ';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep or/tour';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'terrain',
      'fortification': 'fortifications',
      'technology': 'technologie',
      'counter': 'type d’adversaire',
      'troopComposition': 'composition des troupes',
      'veterancy': 'expérience',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => 'Pourquoi cette prévision?';

  @override
  String get combatPreviewNoSourcesLine =>
      'Aucune modification ne s\'applique: les statistiques des unités de base et le résultat du combat décident de cette prévision.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return 'Tuiles $movement/tour';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Ouvrez le panneau de l’ouvrier depuis la barre du bas. Choisissez un aménagement pour cette case et confirmez la construction.';

  @override
  String get modeBannerAttackTargetingTitle => 'Attaque';

  @override
  String get technologyEraFoundation => 'Fondation';

  @override
  String get technologyEraSettlement => 'Règlement';

  @override
  String get technologyEraExpansion => 'Expansion';

  @override
  String get technologyEraSpecialization => 'Spécialisation';

  @override
  String get technologyEraIndustry => 'Industrie';

  @override
  String get technologyEraStrategy => 'Stratégie';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return 'Production +$production pour chaque ressource contrôlée: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent or dans l\'économie urbaine';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount défense de la ville';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent production unitaire dans les villes';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return 'Force armée +$percent';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount territoire ville max';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount science par ville';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Avoir $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Contrôle $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'blé',
      'fish': 'poissons',
      'deer': 'Cerveau',
      'sheep': 'ovins',
      'rice': 'riz',
      'cow': 'bovins',
      'apple': 'Pommes',
      'banana': 'bananes',
      'citrus': 'agrumes',
      'gold': 'or',
      'silver': 'argent',
      'gems': 'gemmes',
      'silk': 'soie',
      'spices': 'épices',
      'cotton': 'coton',
      'grapes': 'raisins',
      'ivory': 'ivoire',
      'pearls': 'perles',
      'coffee': 'café',
      'cocoa': 'cacao',
      'tobacco': 'tabac',
      'sugar': 'sucre',
      'iron': 'fer',
      'coal': 'charbon',
      'oil': 'huile',
      'aluminium': 'aluminium',
      'uranium': 'uranium',
      'horses': 'chevaux',
      'marble': 'marbre',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Avoir ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Contrôle: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return 'Attaque $value';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return 'Défense $value';
  }

  @override
  String get technologyEffectNoArmyStatsBonus =>
      'Pas de bonus de statistiques de l\'armée';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts pour les armées';
  }

  @override
  String get technologyDetailsBoosts => 'Boosts';

  @override
  String get technologyDetailsNoBoosts => 'Pas de coup de pouce';

  @override
  String get technologyBoostActiveBest =>
      'Le meilleur boost disponible est actif.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (coût $discount)';
  }

  @override
  String get firstTurnMovementTip =>
      'Choisissez une case pour préparer le trajet.';
}
