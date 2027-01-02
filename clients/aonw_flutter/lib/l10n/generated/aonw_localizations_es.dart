// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'aonw_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AonwLocalizationsEs extends AonwLocalizations {
  AonwLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get foundingChooseTiles => 'Elige las casillas resaltadas en el mapa.';

  @override
  String get foundingReady => 'Ya puedes fundar la ciudad.';

  @override
  String get foundingTileList => 'Lista de casillas';

  @override
  String locationDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'here': 'Aquí',
      'north': 'Norte',
      'northEast': 'Noreste',
      'east': 'Este',
      'southEast': 'Sureste',
      'south': 'Sur',
      'southWest': 'Suroeste',
      'west': 'Oeste',
      'northWest': 'Noroeste',
      'other': 'Aquí',
    });
    return '$_temp0';
  }

  @override
  String get combatAttackAction => 'Ataque';

  @override
  String get combatCancelAttack => 'Cancelar ataque';

  @override
  String get combatAttackInstructionEmpty =>
      'Selecciona un enemigo resaltado o su hexágono para ver la previsión del combate.';

  @override
  String get combatAttackInstructionSelected =>
      'Revisa la previsión del combate y confirma el ataque.';

  @override
  String get combatPreviewBody =>
      'El daño y la represalia se muestran como intervalos. Confirma para ordenar el ataque.';

  @override
  String get combatForecastTitle => 'Previsión del combate';

  @override
  String get combatAttackerLabel => 'Atacante';

  @override
  String get combatDefenderLabel => 'Defensor';

  @override
  String researchUnlockSource(String technology) {
    return 'Se desbloquea con: $technology';
  }

  @override
  String get moveTargeting => 'Mover';

  @override
  String get appTitle => 'Age of New Worlds';

  @override
  String get mainMenuTitle => 'Menú principal';

  @override
  String get mainMenuWelcome =>
      'Te damos la bienvenida a Age of New Worlds. Construye ciudades, lidera comandantes, descubre nuevas tierras y escribe la historia de tu civilización.';

  @override
  String get mainMenuSynopsisTitle => 'Construye · Investiga · Dirige';

  @override
  String get mainMenuWhatsNew => 'Novedades';

  @override
  String get singlePlayer => 'Un jugador';

  @override
  String get singlePlayerSublabel => 'Juega contra el ordenador';

  @override
  String get multiplayerSublabel => 'Juega en línea';

  @override
  String get hotseat => 'Hotseat';

  @override
  String get hotseatSublabel => 'Varios jugadores en un dispositivo';

  @override
  String get hotseatUnavailable =>
      'La configuración de Hotseat aún no está disponible.';

  @override
  String get hotseatHandoffTitle => 'Pasa el dispositivo';

  @override
  String hotseatHandoffBody(String name) {
    return 'Entrega el dispositivo a $name. Su mapa permanecerá oculto hasta que confirme.';
  }

  @override
  String hotseatContinueAs(String name) {
    return 'Continuar como $name';
  }

  @override
  String get hotseatHandoffSwitching => 'Preparando al siguiente jugador';

  @override
  String get hotseatHandoffFailure =>
      'No se ha podido abrir de forma segura la sesión del siguiente jugador local.';

  @override
  String get loadGame => 'Cargar partida';

  @override
  String get loadGameSublabel => 'Partidas guardadas y repeticiones';

  @override
  String get exitGame => 'Salir';

  @override
  String get instructions => 'Manual';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String creditsCreatedBy(String name) {
    return 'Creado por $name';
  }

  @override
  String get devlogLinkLabel => 'Diario de desarrollo: ernest.dev';

  @override
  String get feedbackTitle => 'Comentarios';

  @override
  String get feedbackDescription =>
      'Comparte ideas, informa de problemas y sigue el desarrollo con la comunidad de Age of New Worlds.';

  @override
  String get openFeedback => 'Abrir r/aonw';

  @override
  String get externalLinkUnavailable =>
      'Los enlaces externos no están disponibles en esta plataforma.';

  @override
  String get serverUpdateSoon =>
      'Hay una nueva versión lista que pronto estará disponible en esta plataforma. Vuelve a consultar tu tienda o lanzador en breve.';

  @override
  String get continueGame => 'Continuar';

  @override
  String get resumingGame => 'Reanudando la partida';

  @override
  String get newGame => 'Nueva partida';

  @override
  String get multiplayerTitle => 'Multijugador';

  @override
  String get multiplayerUnavailable =>
      'El modo multijugador no está disponible en esta versión.';

  @override
  String get loadingMultiplayer => 'Conectando al modo multijugador';

  @override
  String get multiplayerAuthenticationTitle => 'Cuenta de AoNW';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get displayNameLabel => 'Nombre visible';

  @override
  String get invalidEmail =>
      'Introduce una dirección de correo electrónico válida.';

  @override
  String get invalidPassword => 'Usa al menos 12 caracteres.';

  @override
  String get invalidDisplayName => 'Introduce un nombre visible.';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get createNewAccount => 'Crear una cuenta nueva';

  @override
  String get useExistingAccount => 'Usar una cuenta existente';

  @override
  String get multiplayerLobbyTitle => 'Sala de la partida';

  @override
  String signedInAccount(String userId) {
    return 'Cuenta: $userId';
  }

  @override
  String get multiplayerSetupTitle => 'Crear partida en línea';

  @override
  String get multiplayerSetupIntro =>
      'Elige tu civilización y el mapa antes de abrir la sala de espera gestionada por el servidor.';

  @override
  String get multiplayerTurnModeDescription =>
      'Todos los jugadores actúan durante un turno compartido. El motor lo resuelve tras recibir todas las confirmaciones necesarias o al vencer el plazo del servidor.';

  @override
  String get continueToLobby => 'Continuar a la sala';

  @override
  String get createMultiplayerMatch => 'Crear partida';

  @override
  String get joinMultiplayerMatch => 'Unirse a una partida';

  @override
  String get matchIdLabel => 'ID de la partida';

  @override
  String get playerSeatLabel => 'Plaza de jugador';

  @override
  String get playerSeatOne => 'Jugador uno';

  @override
  String get playerSeatTwo => 'Jugador dos';

  @override
  String playerSeatNumber(int number) {
    return 'Jugador $number';
  }

  @override
  String get refreshMatches => 'Actualizar partidas';

  @override
  String get yourMatches => 'Tus partidas';

  @override
  String get noMultiplayerMatches => 'Aún no te has unido a ninguna partida.';

  @override
  String matchRevision(int revision, int eventOffset) {
    return 'Revisión $revision · posición del evento $eventOffset';
  }

  @override
  String multiplayerMatchPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'lobby': 'sala de espera',
      'running': 'en curso',
      'finished': 'finalizada',
      'abandoned': 'abandonada',
      'other': 'desconocido',
    });
    return 'Estado: $_temp0';
  }

  @override
  String get multiplayerWaitingRoomTitle => 'Sala de espera de la partida';

  @override
  String multiplayerPresence(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'ready': 'Listo',
      'connected': 'Conectado',
      'connecting': 'Conectando',
      'reconnecting': 'Reconectando',
      'offline': 'Sin conexión',
      'open': 'Plaza libre',
      'other': 'Sin conexión',
    });
    return '$_temp0';
  }

  @override
  String get multiplayerReady => 'Listo';

  @override
  String get multiplayerNotReady => 'No está listo';

  @override
  String get multiplayerSeatOpen => 'Plaza de jugador libre';

  @override
  String get multiplayerHumanSeat => 'Humano';

  @override
  String get multiplayerAiSeat => 'Ordenador';

  @override
  String get multiplayerHost => 'Anfitrión';

  @override
  String get multiplayerCurrentPlayer => 'Tú';

  @override
  String get markReady => 'Marcar como listo';

  @override
  String get markNotReady => 'Retirar confirmación';

  @override
  String get waitingForPlayers =>
      'Todos los jugadores humanos deben estar conectados y listos antes de iniciar la partida.';

  @override
  String get refreshMatch => 'Actualizar partida';

  @override
  String get leaveMultiplayerMatch => 'Abandonar partida';

  @override
  String get multiplayerResignTitle => '¿Rendirse en esta partida?';

  @override
  String get multiplayerResignBody =>
      'Tu participación terminará de inmediato y esta acción no se puede deshacer.';

  @override
  String get multiplayerResignConfirm => 'Rendirse';

  @override
  String get multiplayerMatchTitle => 'Partida en línea';

  @override
  String get multiplayerParticipants => 'Participantes';

  @override
  String get multiplayerRemoveParticipant => 'Expulsar';

  @override
  String get multiplayerRemoveParticipantTitle => '¿Expulsar al participante?';

  @override
  String multiplayerRemoveParticipantBody(String name) {
    return '¿Expulsar a $name de esta partida? Ya no podrá volver a conectarse.';
  }

  @override
  String get cancelDialog => 'Cancelar';

  @override
  String matchIdentifier(String matchId) {
    return 'Partida: $matchId';
  }

  @override
  String playerIdentifier(String playerId) {
    return 'Jugador: $playerId';
  }

  @override
  String multiplayerTurn(int turn) {
    return 'Turno $turn';
  }

  @override
  String multiplayerSubmissionProgress(int submitted, int required) {
    return 'Confirmados: $submitted de $required';
  }

  @override
  String visibleUnits(int count) {
    return 'Unidades visibles: $count';
  }

  @override
  String networkPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'connecting': 'conectando',
      'ready': 'en línea',
      'reconnecting': 'reconectando',
      'resyncing': 'sincronizando',
      'failed': 'sin conexión',
      'closed': 'cerrada',
      'other': 'no disponible',
    });
    return 'Conexión: $_temp0';
  }

  @override
  String get submitTurn => 'Confirmar turno';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get backToLobby => 'Volver a la sala';

  @override
  String multiplayerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'client_update_required': 'Actualiza el cliente antes de conectarte.',
      'authentication_required': 'Vuelve a iniciar sesión para continuar.',
      'invalid_authentication_response':
          'La respuesta de autenticación no es válida.',
      'authentication_identity_changed':
          'La identidad de la cuenta ha cambiado durante la actualización.',
      'connection_interrupted':
          'La conexión se ha interrumpido. Vuelve a conectarte para sincronizar la partida.',
      'invalid_server_response':
          'La respuesta del servidor no ha superado la validación.',
      'invalid_command_sequence': 'La secuencia de órdenes no era continua.',
      'invalid_resync_sequence': 'El estado sincronizado ha retrocedido.',
      'invalid_match_lifecycle':
          'La respuesta sobre el ciclo de la partida era incoherente.',
      'match_not_found': 'No se ha encontrado la partida.',
      'match_not_started': 'El anfitrión aún no ha iniciado la partida.',
      'match_already_started': 'La partida ya ha comenzado.',
      'host_required': 'Solo el anfitrión puede realizar esta acción.',
      'lobby_not_ready':
          'Todos los jugadores humanos deben estar conectados y listos antes de iniciar la partida.',
      'participant_not_claimable':
          'No se pueden ocupar plazas controladas por el ordenador.',
      'participant_not_active': 'Ese participante ya no está activo.',
      'invalid_kick_target': 'El anfitrión no puede expulsarse a sí mismo.',
      'player_seat_taken': 'Esa plaza de jugador ya está ocupada.',
      'other': 'No se ha podido completar la solicitud multijugador.',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'Cómo jugar';

  @override
  String get helpIntroduction =>
      'Construye una civilización turno a turno. El motor aplica todas las reglas; esta guía explica las decisiones disponibles en el cliente.';

  @override
  String get helpObjectiveTitle => 'Persigue el objetivo';

  @override
  String get helpObjectiveBody =>
      'Expándete, desarrolla ciudades y cumple los objetivos del escenario antes que tu rival. Abre los objetivos estratégicos del mapa para consultar las metas establecidas.';

  @override
  String get helpMapTitle => 'Explora y dirige';

  @override
  String get helpMapBody =>
      'Selecciona un hexágono visible para inspeccionarlo. Selecciona tu unidad, elige un destino resaltado y confirma la ruta. El teclado, el mando y los controles táctiles usan las mismas órdenes.';

  @override
  String get helpDevelopmentTitle => 'Desarrolla tu civilización';

  @override
  String get helpDevelopmentBody =>
      'Usa los paneles de ciudad, investigación, producción, trabajadores, logística, artefactos y diplomacia cuando sus acciones estén disponibles.';

  @override
  String get helpTurnTitle => 'Termina el turno con criterio';

  @override
  String get helpTurnBody =>
      'Completa tus acciones y termina el turno. El ordenador completa su turno validado por el motor antes de devolverte el control.';

  @override
  String get helpSaveReplayTitle => 'Guarda y revisa';

  @override
  String get helpSaveReplayBody =>
      'Guarda desde el mapa. Continuar abre la última partida guardada válida y Repetición muestra el historial de órdenes confirmadas sin modificar la partida.';

  @override
  String get startOnboarding => 'Iniciar introducción guiada';

  @override
  String get onboardingTitle => 'Introducción guiada';

  @override
  String onboardingProgress(int step, int count) {
    return 'Paso $step de $count';
  }

  @override
  String get onboardingExploreTitle => 'Lee el mapa';

  @override
  String get onboardingExploreBody =>
      'El mapa solo muestra información visible para tu jugador. Selecciona hexágonos para inspeccionar el terreno, las ciudades y las unidades; después desplaza o amplía la vista para planificar tu siguiente acción.';

  @override
  String get onboardingCommandTitle => 'Da órdenes precisas';

  @override
  String get onboardingCommandBody =>
      'Los destinos y las acciones disponibles proceden del motor del juego. Elige una opción, revisa la vista previa y confirma; las órdenes rechazadas u obsoletas nunca modifican la partida.';

  @override
  String get onboardingDevelopTitle => 'Consigue una ventaja duradera';

  @override
  String get onboardingDevelopBody =>
      'Las ciudades, la producción, la investigación, los trabajadores, la logística, los artefactos y la diplomacia definen tu estrategia. Sus paneles solo muestran las acciones que permite el motor en ese momento.';

  @override
  String get onboardingContinueTitle => 'Continúa con confianza';

  @override
  String get onboardingContinueBody =>
      'Guarda el estado confirmado de la partida antes de salir. Continuar lo valida en una nueva sesión del motor, mientras que Repetición permite revisar el mismo historial sin modificarlo.';

  @override
  String get previousOnboardingStep => 'Anterior';

  @override
  String get nextOnboardingStep => 'Siguiente';

  @override
  String get skipOnboarding => 'Omitir';

  @override
  String get finishOnboarding => 'Crear una partida';

  @override
  String get newGameTitle => 'Crear partida local';

  @override
  String get singlePlayerSetupTitle => 'Jugar contra el ordenador';

  @override
  String get singlePlayerSetupIntro =>
      'Elige tu civilización y configura tu partida.';

  @override
  String get hotseatSetupTitle => 'Jugar en modo Hotseat';

  @override
  String get hotseatSetupIntro =>
      'Comparte un dispositivo. La vista de cada jugador humano permanece oculta hasta que el siguiente jugador confirma el relevo.';

  @override
  String get chooseCivilizationTitle => 'Elegir civilización';

  @override
  String get gameSetupTitle => 'Configuración de la partida';

  @override
  String get gamePaceTitle => 'Ritmo de juego';

  @override
  String gamePaceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'standard60': '≈ 60 min',
      'normal90': '≈ 90 min',
      'long120': '≈ 120 min',
      'unlimited': 'Sin límite',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String get turnModeTitle => 'Modo de turnos';

  @override
  String turnModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'sequential': 'Tradicional',
      'simultaneous': 'Simultáneo',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String get turnModeSequentialDescription =>
      'Las civilizaciones completan y resuelven sus turnos una tras otra.';

  @override
  String get turnModeSimultaneousDescription =>
      'Tú y el ordenador actuáis durante un turno compartido antes de que el motor resuelva sus fases comunes.';

  @override
  String get opponentsTitle => 'Rivales';

  @override
  String get opponentControlLabel => 'Control del rival';

  @override
  String opponentNumberLabel(int number) {
    return 'Rival $number';
  }

  @override
  String get humanOpponent => 'Jugador humano';

  @override
  String get aiOpponent => 'Ordenador';

  @override
  String get mapSetupTitle => 'Mapa';

  @override
  String get mapSetupBody =>
      'Un mapa diseñado de 7 × 7 casillas para una partida compacta entre dos civilizaciones.';

  @override
  String mapSetupDetails(String mapName, int columns, int rows, int players) {
    return '$mapName · $columns × $rows · $players civilizaciones';
  }

  @override
  String get victoryPathsTitle => 'Vías de victoria';

  @override
  String get victoryPathsBody =>
      'El motor del juego resuelve las victorias por conquista, dominación, cultura y puntuación.';

  @override
  String get settlementToEmpireTitle => 'Del asentamiento al imperio';

  @override
  String get settlementToEmpireBody =>
      'Explora, funda ciudades, investiga, crea ejércitos y consigue ventajas duraderas.';

  @override
  String get continueToSummary => 'Continuar al resumen';

  @override
  String get gameSummaryTitle => 'Expedición lista';

  @override
  String get gameSummaryIntro =>
      'Revisa todos los participantes locales antes de crear la partida.';

  @override
  String get summaryModeLabel => 'Modo';

  @override
  String get summaryTurnModeLabel => 'Turnos';

  @override
  String get summaryCivilizationLabel => 'Tu civilización';

  @override
  String get summaryOpponentLabel => 'Rival';

  @override
  String get summaryMapLabel => 'Mapa';

  @override
  String get summaryFogLabel => 'Niebla de guerra';

  @override
  String get summaryAiLabel => 'Perfil del ordenador';

  @override
  String get changeSetup => 'Cambiar configuración';

  @override
  String localModeName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'singlePlayer': 'Un jugador',
      'hotseat': 'Hotseat',
      'other': 'Partida local',
    });
    return '$_temp0';
  }

  @override
  String participantControlName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'human': 'Humano',
      'ai': 'Ordenador',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String fogSettingName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'enabled': 'Activada',
      'disabled': 'Desactivada',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String get defaultSecondPlayerName => 'Jugador 2';

  @override
  String defaultNumberedPlayerName(int number) {
    return 'Jugador $number';
  }

  @override
  String defaultNumberedAiName(int number) {
    return 'Ordenador $number';
  }

  @override
  String get scenarioLabel => 'Mapa';

  @override
  String localScenarioName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'starterDuel': 'Inicial',
      'dravonia': 'Dravonia',
      'myranth': 'Myranth',
      'terenos': 'Terenos',
      'verdantia': 'Verdantia',
      'other': 'Mapa local',
    });
    return '$_temp0';
  }

  @override
  String get humanCountryLabel => 'Tu país';

  @override
  String get aiCountryLabel => 'País de la IA';

  @override
  String get aiDifficultyLabel => 'Dificultad de la IA';

  @override
  String get aiPersonaLabel => 'Personalidad de la IA';

  @override
  String get fogOfWarLabel => 'Niebla de guerra';

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get startingGame => 'Iniciando la partida';

  @override
  String get localGameStartFailed =>
      'No se ha podido iniciar la partida local.';

  @override
  String get saveGame => 'Guardar partida';

  @override
  String get savingGame => 'Guardando la partida';

  @override
  String get gameSaved => 'Partida guardada';

  @override
  String saveFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable': 'No se puede guardar en esta sesión.',
      'exportFailed': 'No se ha podido exportar la partida.',
      'writeFailed': 'No se ha podido almacenar el archivo de la partida.',
      'other': 'No se ha podido guardar la partida.',
    });
    return '$_temp0';
  }

  @override
  String resumeFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'Las partidas guardadas no están disponibles en esta plataforma.',
      'missing': 'No se ha encontrado ninguna partida guardada.',
      'unreadable': 'No se ha podido leer la partida guardada.',
      'incompatible':
          'La partida guardada no es válida o no es compatible con el juego actual.',
      'other': 'No se ha podido reanudar la partida guardada.',
    });
    return '$_temp0';
  }

  @override
  String get loadGameTitle => 'Cargar partida';

  @override
  String get loadGameEmpty => 'No se han encontrado partidas guardadas.';

  @override
  String loadGameSingleLabel(String scenario) {
    return 'Un jugador · $scenario';
  }

  @override
  String get importSave => 'Importar partida';

  @override
  String get exportSave => 'Exportar';

  @override
  String get saveTransferUnavailable =>
      'La importación y exportación de partidas no están disponibles en esta plataforma.';

  @override
  String saveImportCompleted(String map) {
    return 'Se ha importado $map como una partida guardada independiente.';
  }

  @override
  String saveExportCompleted(String map) {
    return 'Se ha exportado $map.';
  }

  @override
  String saveTransferFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'La transferencia de partidas no está disponible en esta plataforma.',
      'unreadable': 'No se ha podido leer el archivo de partida seleccionado.',
      'tooLarge':
          'El archivo de partida seleccionado supera el límite de 16 MiB.',
      'incompatible':
          'La partida seleccionada no es válida o no coincide con un mapa, conjunto de reglas o versión del motor instalados.',
      'missing': 'La partida guardada seleccionada ya no existe.',
      'writeFailed': 'No se ha podido almacenar la partida importada.',
      'exportFailed': 'No se ha podido exportar el archivo de la partida.',
      'other': 'No se ha podido completar la transferencia de la partida.',
    });
    return '$_temp0';
  }

  @override
  String get replayTitle => 'Repetición';

  @override
  String get loadingReplay => 'Cargando la repetición';

  @override
  String get replayUnavailable =>
      'La reproducción de repeticiones no está disponible.';

  @override
  String replayFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unavailable':
          'La reproducción de repeticiones no está disponible en esta plataforma.',
      'missing':
          'No se ha encontrado ninguna repetición. Guarda primero una partida local.',
      'unreadable': 'No se ha podido leer el archivo de la repetición.',
      'incompatible':
          'La repetición no es válida o no es compatible con el juego actual.',
      'seekFailed':
          'No se ha podido cargar el paso solicitado de la repetición.',
      'other': 'No se ha podido abrir la repetición.',
    });
    return '$_temp0';
  }

  @override
  String get replayMapLabel => 'Mapa de la repetición';

  @override
  String get replayControls => 'Controles de repetición';

  @override
  String get playReplay => 'Reproducir repetición';

  @override
  String get pauseReplay => 'Pausar repetición';

  @override
  String get saveAndExit => 'Guardar y salir';

  @override
  String get exitWithoutSaving => 'Salir sin guardar';

  @override
  String get unsavedGameWarning =>
      'Si sales sin guardar, perderás los cambios desde la última partida guardada.';

  @override
  String get gameMenuTitle => 'Menú del juego';

  @override
  String get mapLayersTitle => 'Capas del mapa';

  @override
  String get backToMenu => 'Volver al menú principal';

  @override
  String replayProgress(int position, int entryCount) {
    return '$position de $entryCount';
  }

  @override
  String replaySpeed(String value) {
    return 'Velocidad $value×';
  }

  @override
  String get aiTurnRunning => 'El ordenador está jugando su turno.';

  @override
  String aiTurnFailure(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'requestFailed': 'No se ha podido completar el turno del ordenador.',
      'responseIncompatible':
          'La respuesta del turno del ordenador no es compatible con este cliente.',
      'incomplete':
          'El ordenador no ha completado su turno dentro del límite seguro de órdenes.',
      'other': 'No se ha podido completar el turno del ordenador.',
    });
    return '$_temp0';
  }

  @override
  String get defaultPlayerName => 'Jugador';

  @override
  String get defaultAiName => 'Ordenador';

  @override
  String countryName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Polonia',
      'ukraine': 'Ucrania',
      'germany': 'Alemania',
      'france': 'Francia',
      'unitedKingdom': 'Reino Unido',
      'italy': 'Italia',
      'spain': 'España',
      'netherlands': 'Países Bajos',
      'sweden': 'Suecia',
      'russia': 'Rusia',
      'unitedStates': 'Estados Unidos',
      'canada': 'Canadá',
      'china': 'China',
      'korea': 'Corea',
      'japan': 'Japón',
      'portugal': 'Portugal',
      'india': 'India',
      'brazil': 'Brasil',
      'indonesia': 'Indonesia',
      'mexico': 'México',
      'turkey': 'Turquía',
      'saudiArabia': 'Arabia Saudí',
      'egypt': 'Egipto',
      'greece': 'Grecia',
      'other': 'País desconocido',
    });
    return '$_temp0';
  }

  @override
  String aiDifficultyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'easy': 'Fácil',
      'normal': 'Normal',
      'hard': 'Difícil',
      'veryHard': 'Muy difícil',
      'other': 'Dificultad desconocida',
    });
    return '$_temp0';
  }

  @override
  String aiPersonaName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'balanced': 'Equilibrada',
      'aggressive': 'Agresiva',
      'expansive': 'Expansionista',
      'economic': 'Económica',
      'scientific': 'Científica',
      'other': 'Personalidad desconocida',
    });
    return '$_temp0';
  }

  @override
  String get unknownRouteLabel => 'Página desconocida';

  @override
  String get pageUnavailable => 'Página no disponible';

  @override
  String unknownRouteMessage(String location) {
    return 'Página desconocida: $location';
  }

  @override
  String get missingRouteLocation => '(falta)';

  @override
  String mapSemanticsLabel(String mapId, int cols, int rows) {
    return 'Mapa $mapId, $cols por $rows hexágonos';
  }

  @override
  String get mapInputHint =>
      'Usa WASD o las flechas para desplazar la cámara, Intro para seleccionar, M para mover, I para inspeccionar, R para cambiar la vista del mapa, los corchetes para las acciones pendientes y Espacio para la siguiente acción o para terminar el turno. Usa Tab para enfocar los controles. Mantén pulsada una casilla para elegir un objeto. Ejecuta el movimiento de la vista previa con Confirmar; activa el botón con Tab e Intro.';

  @override
  String locationOption(int index) {
    return 'Destino $index';
  }

  @override
  String get tileDetails => 'Detalles de la casilla';

  @override
  String get unexploredTile => 'Casilla sin explorar';

  @override
  String get turnNextUnit => 'Siguiente unidad';

  @override
  String get turnChooseProduction => 'Elegir producción';

  @override
  String get turnSelectUnit => 'Elegir unidad';

  @override
  String get artifactOnMap => 'En el mapa';

  @override
  String artifactExcavation(int remainingTurns) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingTurns,
      locale: localeName,
      other: '$remainingTurns turnos restantes',
      one: '1 turno restante',
    );
    return 'Excavación · $_temp0';
  }

  @override
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn) {
    return 'Turnos de control necesarios: $holdTurns · Puntos de victoria: $victoryPoints · Oro por turno: $goldPerTurn';
  }

  @override
  String get noHexSelected => 'Ningún hexágono seleccionado';

  @override
  String get mapViewModeTooltip => 'Cambiar vista del mapa';

  @override
  String get mapViewGraphicUnavailable =>
      'La vista gráfica no está disponible para este mapa.';

  @override
  String get mapViewModeGraphic => 'Gráfica';

  @override
  String get mapViewModeTiles => 'Casillas';

  @override
  String get selectionTerrain => 'Terreno';

  @override
  String unitLabel(String unitId) {
    return 'Unidad $unitId';
  }

  @override
  String withdrawalTileCount(int count) {
    return 'Casillas de retirada · $count';
  }

  @override
  String withdrawalTilePosition(int index, int count) {
    return 'Casilla de retirada · $index/$count';
  }

  @override
  String get withdrawalPreviewFirst =>
      'Mostrar la ruta de retirada de menor coste';

  @override
  String get withdrawalPreviewNext => 'Mostrar la siguiente ruta de retirada';

  @override
  String get withdrawalPreviewFocus =>
      'Centrar el mapa en la casilla de retirada';

  @override
  String get withdrawalNoTile => 'Sin casillas de retirada este turno';

  @override
  String withdrawalBlockReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noVisibleMove': 'Ninguna casilla libre y visible al alcance',
      'promise':
          'Casillas demasiado cerca de ciudades incluidas en tus promesas',
      'threat': 'Todas las casillas están al alcance de enemigos visibles',
      'mixed': 'Casillas demasiado cerca de ciudades o al alcance del enemigo',
      'other': 'Ninguna casilla segura al alcance',
    });
    return '$_temp0';
  }

  @override
  String get withdrawalFindRoute => 'Buscar una ruta más larga';

  @override
  String get withdrawalFindingRoute => 'Comprobando rutas…';

  @override
  String get withdrawalNoRoute =>
      'No se encontró una ruta a casillas visibles cercanas';

  @override
  String get withdrawalRouteFailed =>
      'No se pudieron comprobar las rutas. Inténtalo de nuevo.';

  @override
  String withdrawalPlanRisk(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Ruta sugerida · riesgo bajo',
      'tight': 'Ruta sugerida · plazo ajustado',
      'high': 'Ruta sugerida · riesgo alto',
      'other': 'Ruta sugerida',
    });
    return '$_temp0';
  }

  @override
  String withdrawalPlanTiming(String city, int exitTurn, int due) {
    return '$city · salida de la zona en el turno $exitTurn · límite en el turno $due';
  }

  @override
  String withdrawalPlanThreat(int turn) {
    return 'Parada al alcance del enemigo en el turno $turn';
  }

  @override
  String get withdrawalPlanHelp =>
      'Compara hasta ocho destinos cercanos. El riesgo de incumplir una promesa se calcula según las paradas previstas y las ciudades visibles. La situación puede cambiar antes de llegar.';

  @override
  String get withdrawalTileHelp =>
      'Busca casillas accesibles este turno, fuera del alcance de enemigos visibles y a más de 2 casillas de las ciudades visibles incluidas en tus promesas.';

  @override
  String routeWithdrawalDestination(String city) {
    return 'Destino cerca de $city';
  }

  @override
  String routeWithdrawalStop(String city, int stop) {
    return 'Parada cerca de $city en el turno $stop';
  }

  @override
  String routeWithdrawalDistance(int turn) {
    return 'A partir del turno $turn, mantén una distancia de más de 2 casillas.';
  }

  @override
  String routeSummary(String totalCost, String remaining) {
    return 'Coste de ruta $totalCost · saldo $remaining';
  }

  @override
  String get confirmMove => 'Confirmar movimiento';

  @override
  String moveTurnCost(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turnos',
      one: '1 turno',
    );
    return '$_temp0';
  }

  @override
  String get chooseHighlightedDestination =>
      'Elige un destino. Las marcas indican el alcance de este turno.';

  @override
  String get movingUnit => 'Moviendo la unidad';

  @override
  String unitActionLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(label, {
      'title': 'Acciones de unidad',
      'fortify': 'Fortificar',
      'skip': 'Omitir',
      'cancel': 'Cancelar acción',
      'executing': 'Ejecutando acción de unidad',
      'logisticsTitle': 'Logística',
      'logisticsLoading': 'Cargando opciones de logística',
      'logisticsEmpty':
          'No hay acciones de logística disponibles en este momento.',
      'autoExplore': 'Exploración automática',
      'merchantRoute': 'Asignar ruta comercial',
      'merchantTravel': 'Mover a una ciudad',
      'detachTroop': 'Separar tropa',
      'heal': 'Curar',
      'stopHealing': 'Dejar de curarse',
      'stopFortifying': 'Dejar de fortificar',
      'cancelAutoExplore': 'Cancelar exploración',
      'cancelAutoWork': 'Cancelar trabajo automático',
      'cancelExcavation': 'Cancelar excavación de artefacto',
      'cancelAttack': 'Cancelar ataque',
      'cancelWorkerBuild': 'Cancelar mejora',
      'endWorkerAssignment': 'Terminar trabajo',
      'cancelTradeRouteSelection': 'Cancelar selección de ruta comercial',
      'cancelMerchantMoveToCity': 'Cancelar viaje a la ciudad',
      'cancelCommanderMerge': 'Cancelar fusión de tropas',
      'cancelMove': 'Cancelar movimiento',
      'other': 'Acción de unidad',
    });
    return '$_temp0';
  }

  @override
  String unitActionFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed':
          'No se ha podido completar la solicitud de acción de unidad.',
      'responseIncompatible':
          'La respuesta de la acción de unidad no es compatible con este cliente.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'stale':
          'El estado del juego ha cambiado. Revisa la unidad e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'unitUnavailable':
          'Esa unidad ya no está disponible para recibir órdenes.',
      'unitBusy':
          'Esa unidad está ocupada y no puede realizar esta acción ahora.',
      'internal':
          'No se ha podido aplicar la acción de unidad. Inténtalo de nuevo.',
      'logisticsRequestFailed':
          'No se ha podido completar la solicitud de logística.',
      'logisticsResponseIncompatible':
          'La respuesta de logística no es compatible con este cliente.',
      'logisticsOptionUnavailable':
          'Esa opción de logística ya no está disponible.',
      'combatFailureRequestFailed':
          'No se ha podido completar la solicitud de combate.',
      'combatFailureResponseIncompatible':
          'La respuesta de combate no es compatible con este cliente.',
      'combatFailureSessionUnavailable':
          'La sesión de juego local no está disponible.',
      'combatFailureTargetUnavailable':
          'No hay una vista previa de ataque disponible para ese objetivo.',
      'combatFailureStaleRevision':
          'El estado del juego ha cambiado. Revísalo e inténtalo de nuevo.',
      'combatFailureMatchFinished': 'La partida ya ha terminado.',
      'combatFailureAttackerNotFound':
          'La unidad atacante ya no está disponible.',
      'combatFailureAttackerNotControlled':
          'Este jugador no controla la unidad atacante.',
      'combatFailureAttackerUnavailable':
          'La unidad atacante no está disponible.',
      'combatFailureAttackerExhausted': 'La unidad atacante está agotada.',
      'combatFailureAttackerOutOfBounds':
          'La unidad atacante está fuera del mapa.',
      'combatFailureAttackerCannotAttack': 'Esa unidad no puede atacar.',
      'combatFailureAttackTargetNotVisible': 'El objetivo no es visible.',
      'combatFailureAttackTargetOutOfBounds':
          'El objetivo está fuera del mapa.',
      'combatFailureAttackTargetNotFound': 'No hay ningún objetivo allí.',
      'combatFailureAttackTargetNotEnemy': 'Ese objetivo no es un enemigo.',
      'combatFailureAttackTargetProtectedByTreaty':
          'Un tratado protege ese objetivo.',
      'combatFailureAttackTargetOutOfRange':
          'El objetivo está fuera de alcance.',
      'combatFailureAttackCityHasNoHealth': 'No se puede atacar esa ciudad.',
      'combatFailureTurnPlayerNotActive': 'Este jugador no puede actuar ahora.',
      'combatFailureStateRevisionOverflow':
          'El estado del juego no puede avanzar más.',
      'combatFailureUnitDefinitionMissing':
          'Esta unidad no tiene una definición de combate.',
      'other': 'No se ha podido completar la acción de unidad.',
    });
    return '$_temp0';
  }

  @override
  String activityNotificationGroup(int count) {
    return 'Nuevos sucesos · $count';
  }

  @override
  String completedTurnSummary(int turn) {
    return 'Resumen del turno $turn';
  }

  @override
  String completedTurnCount(int count) {
    return 'Sucesos registrados · $count';
  }

  @override
  String get completedTurnEmpty => 'No se registraron sucesos en este turno.';

  @override
  String turnActionWithdrawalDue(int turn) {
    return 'Retirada antes de que termine el turno $turn';
  }

  @override
  String get turnActionForeignContact => 'Unidad extranjera a la vista';

  @override
  String get turnActionAwaitingOrders => 'A la espera de órdenes';

  @override
  String turnSummary(String kind, int turn, int submitted, int required) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'label': 'TURNO $turn',
      'progress': 'Listos: $submitted de $required',
      'other': 'TURNO $turn',
    });
    return '$_temp0';
  }

  @override
  String turnText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'statusActive': 'Tu turno',
      'statusFinished': 'Turno terminado',
      'statusSubmitted': 'Turno confirmado',
      'statusWaiting': 'Esperando',
      'statusPendingAction': 'Acción necesaria',
      'actionEnd': 'Terminar turno',
      'actionSubmit': 'Confirmar turno',
      'actionSubmitting': 'Confirmando turno',
      'actionEnding': 'Terminando el turno',
      'outcomeConquest': 'Victoria por conquista',
      'outcomeDomination': 'Victoria por dominación',
      'outcomeCultural': 'Victoria cultural',
      'outcomeScore': 'Victoria por puntuación',
      'outcomeResignation': 'Partida terminada por rendición',
      'outcomeDraw': 'Empate',
      'outcomeOngoing': 'Partida en curso',
      'activityTitle': 'Actividad',
      'activityArtifact': 'Actividad de artefactos',
      'activityCity': 'Actividad de ciudades',
      'activityResearch': 'Progreso de investigación',
      'activityObjective': 'Objetivo estratégico actualizado',
      'activityOutcome': 'Resultado de la partida actualizado',
      'activityCombat': 'Actividad de combate',
      'activityDiplomacy': 'Actividad diplomática',
      'activityUnit': 'Actividad de unidades',
      'activityTurn': 'Turno actualizado',
      'activityWorker': 'Trabajo del trabajador completado',
      'combatTitle': 'Combate',
      'combatLoading': 'Cargando vista previa del combate',
      'combatTarget': 'Objetivo',
      'combatDistance': 'Distancia',
      'combatOutgoing': 'Daño infligido',
      'combatRetaliation': 'Daño del contraataque',
      'combatNone': 'Ninguno',
      'combatCapture': 'Capturar ciudad',
      'combatDestroy': 'Destruir ciudad',
      'combatConfirm': 'Confirmar ataque',
      'combatExecuting': 'Resolviendo el combate',
      'combatResolved': 'Combate resuelto',
      'combatAttackerHp': 'Salud del atacante',
      'combatDefenderHp': 'Salud del defensor',
      'combatEventUnitAttacked': 'Unidad atacada',
      'combatEventCityAttacked': 'Ciudad atacada',
      'combatEventCombatResolved': 'Combate resuelto',
      'combatEventUnitGainedExperience': 'La unidad ha ganado experiencia',
      'combatEventUnitKilled': 'Unidad derrotada',
      'combatEventUnitRetreated': 'Unidad retirada',
      'combatEventCityCaptured': 'Ciudad capturada',
      'combatEventCityDestroyed': 'Ciudad destruida',
      'combatEventDiplomaticScoreChanged': 'Relación diplomática modificada',
      'other': 'Actividad del juego',
    });
    return '$_temp0';
  }

  @override
  String turnFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'requestFailed': 'No se ha podido completar la solicitud de turno.',
      'responseIncompatible':
          'La respuesta del turno no es compatible con este cliente.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'stale_revision':
          'El estado del juego ha cambiado. Revísalo e inténtalo de nuevo.',
      'match_finished': 'La partida ya ha terminado.',
      'turn_player_not_controlled':
          'Este jugador no puede terminar el turno actual.',
      'turn_player_not_active': 'Este jugador no está activo.',
      'turn_scope_invalid': 'El ámbito del turno actual no es válido.',
      'turn_processor_unsupported':
          'Un proceso necesario para el turno no está disponible.',
      'turn_number_overflow':
          'El siguiente número de turno supera el límite permitido.',
      'state_revision_overflow': 'La revisión del juego no puede avanzar.',
      'other': 'No se ha podido completar el turno.',
    });
    return '$_temp0';
  }

  @override
  String get loadingMap => 'Cargando el mapa';

  @override
  String get mapLoadingFailed => 'Error al cargar el mapa';

  @override
  String get mapUnavailable => 'Mapa no disponible';

  @override
  String get mapAdapterUnavailable =>
      'El adaptador nativo del juego no está disponible en esta plataforma.';

  @override
  String get mapClientIncompatible =>
      'El adaptador nativo del juego no es compatible con este cliente.';

  @override
  String get mapLoadSuperseded =>
      'Una solicitud de mapa más reciente ha sustituido a esta.';

  @override
  String get mapLoadFailure => 'No se ha podido cargar el mapa.';

  @override
  String get movementRequestFailed =>
      'No se ha podido completar la solicitud de movimiento.';

  @override
  String get movementResponseIncompatible =>
      'La respuesta de movimiento no es compatible con este cliente.';

  @override
  String get movementSessionUnavailable =>
      'La sesión de juego local no está disponible.';

  @override
  String get moveRejectedStale =>
      'El estado del juego ha cambiado. Revisa la posición actual e inténtalo de nuevo.';

  @override
  String get moveRejectedUnitUnavailable =>
      'Esa unidad ya no está disponible para moverse.';

  @override
  String get moveRejectedUnitBusy =>
      'Esa unidad está ocupada y no puede moverse ahora.';

  @override
  String get moveRejectedTargetUnavailable => 'Ese destino no está disponible.';

  @override
  String get moveRejectedMovementInsufficient =>
      'La unidad no tiene suficientes puntos de movimiento restantes.';

  @override
  String get moveRejectedPathUnavailable =>
      'No hay ninguna ruta válida hacia ese destino.';

  @override
  String get moveRejectedInternal =>
      'No se ha podido aplicar el movimiento. Inténtalo de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get audioSettings => 'Audio';

  @override
  String get cameraSettings => 'Cámara';

  @override
  String get cameraSensitivity => 'Sensibilidad del zoom';

  @override
  String get animationSettings => 'Animaciones';

  @override
  String get showUnitMovementAnimations =>
      'Mostrar animaciones de movimiento de unidades';

  @override
  String get showUnitIdleAnimations =>
      'Mostrar animaciones de unidades en reposo';

  @override
  String get showRouteAnimations => 'Mostrar animaciones de rutas planificadas';

  @override
  String get showCombatAnimations => 'Mostrar animaciones de combate';

  @override
  String get cinematicCamera => 'Cámara cinematográfica';

  @override
  String get smoothCameraMovement => 'Movimiento suave de la cámara';

  @override
  String get mapSettings => 'Mapa';

  @override
  String get mapGrid => 'Bordes de hexágonos';

  @override
  String get mapGridDescription =>
      'Mostrar bordes negros alrededor de los hexágonos del mapa.';

  @override
  String get mapResourceIcons => 'Iconos de recursos';

  @override
  String get mapResourceIconsDescription =>
      'Mostrar los recursos disponibles en los hexágonos del mapa.';

  @override
  String get mapTerrainIcons => 'Iconos de terreno';

  @override
  String get mapTerrainIconsDescription =>
      'Mostrar las características del terreno de cada hexágono.';

  @override
  String get mapHeightBadges => 'Etiquetas de altura';

  @override
  String get mapHeightBadgesDescription =>
      'Mostrar la altura definida para los hexágonos elevados.';

  @override
  String get mapElevationWalls => 'Paredes de elevación';

  @override
  String get mapElevationWallsDescription =>
      'Mostrar la profundidad de los hexágonos elevados teniendo en cuenta sus vecinos.';

  @override
  String get accessibilitySettings => 'Accesibilidad';

  @override
  String get reducedMotion => 'Reducir movimiento';

  @override
  String get reducedMotionDescription =>
      'Evitar animaciones y transiciones que no sean esenciales.';

  @override
  String get highContrast => 'Alto contraste';

  @override
  String get highContrastDescription =>
      'Aumentar el contraste de la interfaz de la aplicación.';

  @override
  String get resetSettings => 'Restaurar valores predeterminados';

  @override
  String get objectivesTitle => 'Objetivos estratégicos';

  @override
  String get openObjectives => 'Abrir objetivos';

  @override
  String get closeObjectives => 'Cerrar objetivos';

  @override
  String get objectivesEmpty => 'Este mapa no tiene objetivos.';

  @override
  String objectiveControlProgress(String player, int turns, int required) {
    return 'Controlado por $player\nProgreso de control: $turns / $required';
  }

  @override
  String get objectiveControlUnknown => 'No se conoce quién lo controla';

  @override
  String get objectivesAuthoredRules =>
      'Controla estos lugares durante el número de turnos requerido.';

  @override
  String objectiveType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ruins': 'Ruinas',
      'strategicPass': 'Paso estratégico',
      'holySite': 'Lugar sagrado',
      'legendaryResource': 'Recurso legendario',
      'other': 'Objetivo estratégico',
    });
    return '$_temp0';
  }

  @override
  String get matchFinishedTitle => 'Partida terminada';

  @override
  String outcomeWinner(String playerId) {
    return 'Ganador: $playerId';
  }

  @override
  String get outcomeNoWinner => 'Sin ganador';

  @override
  String get outcomeFinalScore => 'Puntuación final';

  @override
  String outcomeScoreLine(String playerId, int score) {
    return '$playerId: $score';
  }

  @override
  String cityEconomyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Balance de la ciudad',
      'sources': 'Fuentes de rendimiento',
      'gross': 'Antes de ajustes',
      'net': 'Rendimiento final',
      'growth': 'Crecimiento de población',
      'storedFood': 'Comida almacenada',
      'growthCost': 'Comida necesaria para crecer',
      'populationUpkeep': 'Mantenimiento de población',
      'netFood': 'Excedente de comida',
      'foodAfterBuildings': 'Comida tras edificios',
      'stabilityFoodBonus': 'Bonificación de comida por estabilidad',
      'foodDeposit': 'Comida almacenada por turno',
      'growthHalted': 'Crecimiento detenido',
      'noGrowthEstimate': 'Sin crecimiento al ritmo actual',
      'estimateHint':
          'La estimación supone que se mantiene el depósito de comida actual.',
      'science': 'Ciencia por turno',
      'base': 'Ciencia base',
      'buildings': 'Edificios',
      'specialization': 'Especialización',
      'technology': 'Tecnología',
      'capAdjustment': 'Ajuste del límite científico',
      'artifacts': 'Artefactos',
      'wonders': 'Maravillas',
      'project': 'Proyecto activo',
      'total': 'Total',
      'cohesion': 'Cohesión',
      'coreCity': 'Ciudad central',
      'distance': 'Distancia al centro',
      'connected': 'Conectada a la ciudad central',
      'disconnected': 'Desconectada de la ciudad central',
      'cohesionCost': 'Coste de cohesión',
      'projectProduction': 'Producción convertida',
      'projectOutput': 'Resultado del proyecto',
      'before': 'Base',
      'adjustment': 'Ajustes',
      'after': 'Neto',
      'growthStabilityShort': 'Estabilidad baja',
      'growthFoodShort': 'Sin crecimiento',
      'growthStabilityHint':
          'La baja estabilidad impide almacenar alimentos. Mejora la estabilidad del imperio para volver a acumular reservas.',
      'growthFoodHint':
          'No se almacenan alimentos. Asigna habitantes a casillas que produzcan más alimentos.',
      'growthEstimateUnavailable': 'Sin previsión de crecimiento',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomySource(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'center': 'Centro de la ciudad',
      'population': 'Trabajo de población',
      'worker': 'Trabajo de unidades',
      'passiveImprovement': 'Mejoras pasivas',
      'artifact': 'Artefactos',
      'buildings': 'Edificios',
      'wonders': 'Maravillas',
      'technology': 'Tecnología',
      'specialization': 'Especialización',
      'technologyGoldBonus': 'Bonificación de oro por tecnología',
      'wonderGoldBonus': 'Bonificación de oro por maravillas',
      'stability': 'Ajuste de estabilidad',
      'wonderProductionBonus': 'Bonificación de producción por maravillas',
      'populationUpkeep': 'Mantenimiento de población',
      'wealthProject': 'Proyecto de riqueza',
      'roadConnection': 'Conexión por carretera',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String cityEconomyGrowthTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Crecimiento en $turns turnos a este ritmo',
      one: 'Crecimiento en 1 turno a este ritmo',
    );
    return '$_temp0';
  }

  @override
  String cityText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Ciudad',
      'foundingTitle': 'Fundar una ciudad',
      'loading': 'Cargando detalles de la ciudad',
      'owner': 'Propietario',
      'unknownOwner': 'Propietario desconocido',
      'completedStructures': 'Edificios y maravillas',
      'noCompletedStructures': 'No hay edificios ni maravillas completados.',
      'health': 'Salud',
      'population': 'Población',
      'territory': 'Territorio',
      'foundingSelection': 'Territorio inicial',
      'foundingConfirm': 'Fundar ciudad',
      'foundingCancel': 'Cancelar',
      'foundingLocked': 'No puedes emitir órdenes ahora.',
      'foundingIncomplete': 'Elige primero casillas de ciudad válidas.',
      'executing': 'Aplicando acción de ciudad',
      'cityYield': 'Rendimiento',
      'food': 'Alimentos',
      'production': 'Producción',
      'gold': 'Oro',
      'defense': 'Defensa',
      'workedHexes': 'Hexágonos trabajados',
      'workedHexSelect': 'Gestionar hexágonos trabajados',
      'workedHexHint':
          'Selecciona un hexágono controlado y resaltado en el mapa.',
      'expansion': 'Expansión preferida',
      'expansionSelect': 'Elegir expansión',
      'expansionHint':
          'Selecciona un hexágono de expansión resaltado en el mapa.',
      'managementCancel': 'Terminar selección en el mapa',
      'pinned': 'Fijadas',
      'automatic': 'Automáticas',
      'pinTiles':
          'Selecciona una casilla para fijarla. Vuelve a seleccionarla para liberarla.',
      'pinLimit': 'Libera una casilla antes de asignar otra.',
      'noTiles': 'Aún no hay casillas para asignar.',
      'finish': 'Listo',
      'perTurn': 'Por turno',
      'tilePinned': 'Casilla fijada',
      'tileUnpinned': 'Casilla liberada',
      'outputUnchanged': 'El rendimiento de la ciudad no ha cambiado',
      'currentTileOutput':
          'Los números de las casillas indican su contribución actual.',
      'other': 'Ciudad',
    });
    return '$_temp0';
  }

  @override
  String cityFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'No se ha podido completar la solicitud de ciudad.',
      'responseIncompatible':
          'La respuesta de ciudad no es compatible con este cliente.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'El estado del juego ha cambiado. Revisa la ciudad e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'cityFounderNotFound': 'La unidad fundadora ya no está disponible.',
      'cityFounderNotControlled':
          'Este jugador no controla la unidad fundadora.',
      'cityFounderBusy': 'La unidad fundadora está ocupada.',
      'cityFounderInvalid': 'Esa unidad no puede fundar una ciudad.',
      'cityFounderNoSettlers': 'La unidad fundadora no tiene colonos.',
      'citySiteInvalid': 'No se puede fundar una ciudad en ese lugar.',
      'cityCenterOccupied': 'El centro de la ciudad está ocupado.',
      'cityCenterClaimed': 'El centro de la ciudad ya ha sido reclamado.',
      'cityCenterTooClose':
          'El centro de la ciudad está demasiado cerca de otra ciudad.',
      'cityControlledHexesInvalid':
          'El territorio inicial seleccionado no es válido.',
      'cityNotFound': 'Esa ciudad ya no está disponible.',
      'cityNotControlled': 'Este jugador no controla esa ciudad.',
      'workedHexUnavailable': 'Ese hexágono trabajado no está disponible.',
      'workedHexLimitReached':
          'La ciudad ha alcanzado su límite de hexágonos trabajados.',
      'cityExpansionHexUnavailable':
          'Ese hexágono de expansión no está disponible.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud de ciudad.',
    });
    return '$_temp0';
  }

  @override
  String workerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Trabajador',
      'loading': 'Cargando opciones del trabajador',
      'empty': 'No hay acciones de trabajador disponibles en este momento.',
      'executing': 'Aplicando acción de trabajador',
      'buildCharges': 'Cargas de construcción',
      'progress': 'Progreso',
      'assigned': 'Hexágono asignado',
      'openActions': 'Mejorar hexágono',
      'closeActions': 'Cancelar selección',
      'selectImprovement': 'Seleccionar',
      'confirmImprovement': 'Confirmar mejora',
      'cancelJob': 'Cancelar construcción',
      'assign': 'Asignar a un hexágono',
      'cancelAssignment': 'Cancelar asignación',
      'buildRoad': 'Construir camino',
      'automate': 'Automatizar',
      'plannedWork': 'Trabajo previsto',
      'recommended': 'Recomendado',
      'selected': 'Seleccionado',
      'blocked': 'No disponible',
      'noChange': 'Sin cambios en el rendimiento',
      'other': 'Trabajador',
    });
    return '$_temp0';
  }

  @override
  String workerImprovementBlock(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unavailable': 'No disponible aquí',
      'notControlled': 'Fuera del territorio de la ciudad',
      'cityCenter': 'Centro urbano',
      'alreadyImproved': 'Casilla ya mejorada',
      'requiresResearch': 'Requiere investigación',
      'requiresTerrain': 'Terreno inadecuado',
      'requiresRiver': 'Requiere un río',
      'requiresResource': 'Falta el recurso necesario',
      'other': 'No disponible aquí',
    });
    return '$_temp0';
  }

  @override
  String get roadPillageImpact => 'Posibles pérdidas tras la retirada';

  @override
  String get roadRepairImpact => 'Efecto de la reparación';

  @override
  String get roadImpactCities => 'Ciudades con bonificación por conexión';

  @override
  String get roadImpactUnits => 'Unidades abastecidas';

  @override
  String get roadImpactEstimate =>
      'La estimación solo tiene en cuenta las carreteras y fuerzas enemigas visibles. Puede haber otras rutas.';

  @override
  String get roadImpactUnknown =>
      'Las carreteras visibles no permiten confirmar pérdidas.';

  @override
  String roadDamageCount(int count) {
    return 'Carreteras dañadas · $count';
  }

  @override
  String roadDamageFocus(int col, int row) {
    return 'Mostrar daños en $col, $row';
  }

  @override
  String get roadDamageHint =>
      'Una rotura de color ámbar indica una carretera dañada. Envía un trabajador allí para repararla.';

  @override
  String get roadRepairFind => 'Planificar reparaciones';

  @override
  String get roadRepairPriorityArmy => 'Ejército';

  @override
  String get repairPriorityShortage => 'Escasez';

  @override
  String get repairRelievesShortage => 'Ayuda a reducir la escasez';

  @override
  String get roadRepairPriorityEconomy => 'Economía';

  @override
  String get roadRepairUnavailable =>
      'No hay una ruta segura hasta la zona dañada. Comprueba la visibilidad y los enemigos cercanos.';

  @override
  String get roadRepairActive => 'Reparaciones en curso';

  @override
  String get roadRepairStopped => 'Reparación interrumpida';

  @override
  String get roadRepairConfirm => 'Enviar trabajador';

  @override
  String get roadRepairSafety =>
      'El trabajador avanza una casilla por turno y hace la reparación en el turno siguiente a su llegada. Si hay peligro, interrumpe la tarea.';

  @override
  String get roadRepairCities => 'Bonificaciones de ciudades recuperadas';

  @override
  String get roadRepairNow => 'Este turno';

  @override
  String get roadRepairAllAssigned =>
      'Todas las zonas dañadas ya tienen un trabajador asignado.';

  @override
  String get pillageImprovement => 'Saquear mejora';

  @override
  String get repairImprovement => 'Reparar mejora';

  @override
  String get pillageImprovementEffect =>
      'La casilla pierde su bonificación y se detiene cualquier extracción hasta la reparación. La pérdida de la ciudad depende del uso de la casilla.';

  @override
  String get repairImprovementEffect =>
      'Recupera la bonificación sin gastar una carga de construcción. El beneficio para la ciudad depende del uso de la casilla.';

  @override
  String improvementPerTurn(String resource) {
    return '$resource por turno';
  }

  @override
  String get improvementDamageStatus => 'Saqueado';

  @override
  String get pillagedImprovement =>
      'Mejora saqueada. La bonificación volverá cuando un trabajador la repare.';

  @override
  String improvementDamageCount(int count) {
    return 'Mejoras dañadas · $count';
  }

  @override
  String get improvementDamageHint =>
      'Envía un trabajador a la casilla para reparar los daños.';

  @override
  String get pillageRoad => 'Saquear carretera';

  @override
  String get repairRoad => 'Reparar carretera';

  @override
  String get pillageRoadEffect =>
      'Hasta que se repare, este tramo dejará de acelerar el movimiento y de transportar suministros. El enemigo aún puede recibirlos por otras rutas. Las mejoras de la casilla quedarán intactas.';

  @override
  String get repairRoadEffect =>
      'Este tramo volverá a acelerar el movimiento. Los suministros podrán llegar si hay una ruta abierta a tu ciudad.';

  @override
  String get workerRoadPlan => 'Planear carretera a una ciudad';

  @override
  String get workerRoadChoose => 'Elige el destino';

  @override
  String get workerRoadConfirm => 'Iniciar construcción';

  @override
  String workerRoadSegments(int count) {
    return 'Tramos nuevos · $count';
  }

  @override
  String get workerRoadSafety =>
      'El trabajador se detendrá si hay peligro. El suministro se muestra antes de aplicar el límite del mapa.';

  @override
  String workerRoadActive(String city) {
    return 'Carretera a $city';
  }

  @override
  String get workerRoadHint =>
      'Empieza en tu ciudad, junto a ella o en una carretera conectada. Explora una ruta segura hasta otra ciudad.';

  @override
  String workerFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'No se ha podido completar la solicitud del trabajador.',
      'responseIncompatible':
          'La respuesta del trabajador no es compatible con este cliente.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'El estado del juego ha cambiado. Revisa el trabajador e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'workerNotFound': 'El trabajador ya no está disponible.',
      'workerNotControlled': 'Este jugador no controla al trabajador.',
      'workerUnavailable': 'El trabajador no está disponible.',
      'workerNoMovementPoints': 'El trabajador no tiene puntos de movimiento.',
      'workerQueuedPathActive':
          'El trabajador tiene una orden de movimiento activa.',
      'workerImprovementNotSelected': 'Selecciona primero una mejora.',
      'workerActionNotControlled':
          'Este jugador no controla la acción pendiente del trabajador.',
      'workerImprovementUnavailable': 'Esa mejora no está disponible.',
      'workerJobNotActive':
          'El trabajador no tiene ninguna construcción activa.',
      'workerAssignmentUnavailable': 'No se puede asignar al trabajador aquí.',
      'workerAssignmentNotActive':
          'El trabajador no tiene ninguna asignación activa.',
      'workerRoadUnavailable': 'No se puede construir un camino aquí.',
      'roadConstructionExistingRoad': 'Ya existe un camino aquí.',
      'roadConstructionCity':
          'No se puede construir un camino en el centro de una ciudad.',
      'roadConstructionEnemyTerritory':
          'No se puede construir un camino en territorio enemigo.',
      'roadConstructionImpassableTerrain':
          'No se puede construir un camino en este terreno.',
      'workerAutomationNotActive':
          'La automatización del trabajador no está activa.',
      'workerAutomationNoTarget':
          'La automatización del trabajador no ha encontrado un objetivo.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud del trabajador.',
    });
    return '$_temp0';
  }

  @override
  String get productionOneTimeCost => 'Coste único';

  @override
  String productionOilUpkeep(int amount) {
    return 'Mantenimiento · $amount de petróleo/turno';
  }

  @override
  String productionText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Producción y recursos',
      'loading': 'Cargando opciones de producción',
      'executing': 'Actualizando la producción de la ciudad',
      'current': 'Producción actual',
      'invested': 'Invertido',
      'overflow': 'Excedente',
      'resources': 'Recursos estratégicos',
      'buildings': 'Edificios',
      'units': 'Unidades',
      'projects': 'Proyectos',
      'wonders': 'Maravillas',
      'specializations': 'Especializaciones',
      'rush': 'Acelerar producción',
      'cost': 'coste',
      'requires': 'requiere',
      'empty': 'No hay opciones disponibles en este momento.',
      'choose': 'Elige una producción para esta ciudad.',
      'ready': 'Listo para terminar',
      'spawnBlocked': 'Esperando una casilla libre',
      'noEstimate': 'Sin estimación de tiempo',
      'continuous': 'Proyecto continuo',
      'futureBuildings': 'Edificios futuros',
      'futureBuildingsHint':
          'Desbloquea estos edificios mediante la investigación.',
      'completedBuildings': 'Edificios terminados',
      'produce': 'Producir',
      'inProgress': 'En curso',
      'details': 'Detalles',
      'completed': 'Completado en esta ciudad',
      'search': 'Buscar producción',
      'clearSearch': 'Borrar búsqueda',
      'noSearchResults': 'No hay producción coincidente',
      'other': 'Producción',
    });
    return '$_temp0';
  }

  @override
  String productionFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'No se ha podido completar la solicitud de producción.',
      'responseIncompatible': 'La respuesta de producción no es compatible.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'La ciudad ha cambiado. Revisa la producción e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'cityNotFound': 'La ciudad ya no está disponible.',
      'cityNotControlled': 'Este jugador no controla la ciudad.',
      'buildingNotAvailable': 'Este edificio no está disponible.',
      'unitProductionInvalidResourceOption':
          'Esa opción de recursos no es válida.',
      'unitProductionNotAvailable': 'Esta unidad no está disponible.',
      'unitProductionRequiresResource': 'Selecciona una opción de recursos.',
      'unitProductionMissingStrategicResource': 'Faltan recursos necesarios.',
      'unitProductionRequiresCoast': 'Esta unidad requiere una ciudad costera.',
      'unitSupplyLimitReached':
          'Se ha alcanzado el límite de suministro de unidades.',
      'wonderNotAvailable': 'Esta maravilla no está disponible.',
      'citySpecializationLocked': 'Esta especialización está bloqueada.',
      'citySpecializationUnchanged': 'Esta especialización ya está activa.',
      'citySpecializationMissingBuilding': 'Falta un edificio necesario.',
      'productionQueueEmpty': 'La cola de producción está vacía.',
      'projectCannotBeRushed': 'No se puede acelerar un proyecto continuo.',
      'rushProductionUnavailable': 'No se puede acelerar la producción.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud de producción.',
    });
    return '$_temp0';
  }

  @override
  String artifactText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Artefactos del mundo',
      'executing': 'Aplicando acción de artefacto',
      'startExcavation': 'Iniciar excavación',
      'storeInCity': 'Almacenar en ciudad',
      'targetPlayer': 'Jugador destinatario',
      'onMap': 'En el mapa en',
      'carried': 'Transportado por',
      'stored': 'Almacenado en',
      'excavation': 'Excavación en',
      'turnsRemaining': 'turnos restantes',
      'excavateStep': 'Excavar',
      'carryStep': 'Transportar',
      'storeStep': 'Guardar',
      'bonus': 'Bonificación en la ciudad',
      'distinct': 'Artefactos distintos',
      'unknownUnit': 'Unidad desconocida',
      'unknownCity': 'Ciudad desconocida',
      'trade': 'Transferir artefacto',
      'offeredGold': 'Oro que se incluye',
      'other': 'Artefacto',
    });
    return '$_temp0';
  }

  @override
  String artifactName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Antigua corona imperial',
      'astronomersTablets': 'Tablillas del astrónomo',
      'prophetMask': 'Máscara del profeta',
      'heroSword': 'Espada del héroe',
      'merchantsSeal': 'Sello del mercader',
      'firstPeoplesChronicle': 'Crónica del primer pueblo',
      'templeReliquary': 'Relicario del templo',
      'queensMirror': 'Espejo de la reina',
      'other': 'Artefacto del mundo',
    });
    return '$_temp0';
  }

  @override
  String artifactDescription(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': 'Símbolo del poder de una dinastía perdida.',
      'astronomersTablets': 'Antiguos mapas del cielo grabados en piedra.',
      'prophetMask': 'Máscara ceremonial de los antiguos oráculos.',
      'heroSword': 'El arma de un comandante legendario.',
      'merchantsSeal': 'Emblema de los primeros gremios de mercaderes.',
      'firstPeoplesChronicle':
          'Crónica de los asentamientos y las fronteras más antiguos.',
      'templeReliquary': 'Recipiente sagrado de un templo desaparecido.',
      'queensMirror':
          'Tesoro transmitido durante generaciones en la corte real.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactStorageBonus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ancientImperialCrown': '+1 de defensa',
      'astronomersTablets': '+1 de ciencia',
      'prophetMask': '+1 de oro',
      'heroSword': '+2 XP para las unidades entrenadas aquí',
      'merchantsSeal': '+2 de oro',
      'firstPeoplesChronicle': '+1 de alimento',
      'templeReliquary': '+1 de alimento y +1 de defensa',
      'queensMirror': '+1 de oro',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String artifactTransferSummary(String recipient, String artifact, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: ' y $gold de oro',
      zero: '',
    );
    return '$recipient recibe de inmediato «$artifact»$_temp0.';
  }

  @override
  String artifactCarriedBy(String unitName) {
    return 'Transportado por $unitName';
  }

  @override
  String artifactStoredIn(String cityName) {
    return 'Almacenado en $cityName';
  }

  @override
  String artifactFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'No se ha podido completar la solicitud de artefacto.',
      'responseIncompatible': 'La respuesta de artefacto no es compatible.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'El estado del juego ha cambiado. Revisa el artefacto e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'unitNotFound': 'La unidad ya no está disponible.',
      'unitNotControlled': 'Este jugador no controla la unidad.',
      'unitUnavailable': 'La unidad no está disponible.',
      'unitAlreadyCarryingArtifact': 'La unidad ya transporta un artefacto.',
      'artifactNotFound': 'El artefacto ya no está disponible.',
      'unitNotCarryingArtifact': 'La unidad no transporta ningún artefacto.',
      'cityNotFound': 'La ciudad ya no está disponible.',
      'cityNotControlled': 'Este jugador no controla la ciudad.',
      'unitNotInCity': 'La unidad no está en esa ciudad.',
      'cityArtifactSlotFull':
          'El espacio para artefactos de la ciudad está lleno.',
      'artifactTradeActorUnavailable':
          'Este jugador no puede comerciar con artefactos.',
      'artifactTradeTargetInvalid': 'El jugador destinatario no es válido.',
      'artifactTradeGoldInvalid': 'La oferta de oro no es válida.',
      'artifactTradeBlockedByWar':
          'La guerra impide el comercio de artefactos.',
      'artifactTradeGoldUnavailable': 'El oro ofrecido no está disponible.',
      'offeredArtifactUnavailable': 'El artefacto ofrecido no está disponible.',
      'targetArtifactSlotUnavailable':
          'El destinatario no tiene espacio para un artefacto.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud de artefacto.',
    });
    return '$_temp0';
  }

  @override
  String get researchLocateActive => 'Mostrar investigación activa';

  @override
  String get researchLocateSelection => 'Mostrar tecnología seleccionada';

  @override
  String researchText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'recommendations': 'Recomendaciones',
      'title': 'Investigación',
      'open': 'Abrir investigación',
      'close': 'Cerrar investigación',
      'loading': 'Cargando opciones de investigación',
      'retry': 'Reintentar',
      'selecting': 'Seleccionando tecnología',
      'selectionRequired': 'Selecciona una tecnología para continuar',
      'sciencePerTurn': 'Ciencia por turno',
      'overflow': 'Ciencia almacenada',
      'active': 'Tecnología activa',
      'none': 'Ninguna',
      'cost': 'Coste',
      'progress': 'Progreso',
      'boost': 'Descuento por impulso',
      'prerequisites': 'Requisitos previos',
      'blockedBy': 'Bloqueada por',
      'unlocks': 'Desbloquea',
      'choose': 'Seleccionar',
      'tree': 'Árbol tecnológico',
      'catalog': 'Catálogo de investigación',
      'backToTree': 'Volver al árbol',
      'treeUnavailable': 'El diagrama de dependencias no está disponible.',
      'other': 'Investigación',
    });
    return '$_temp0';
  }

  @override
  String researchAvailability(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'unlocked': 'Investigada',
      'active': 'Activa',
      'available': 'Disponible',
      'lockedByPrerequisites': 'Requisitos previos necesarios',
      'lockedByTechnology': 'Bloqueada por tecnología',
      'other': 'No disponible',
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
          'No se ha podido completar la solicitud de investigación.',
      'responseIncompatible': 'La respuesta de investigación no es compatible.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'La investigación ha cambiado. Revisa las opciones e inténtalo de nuevo.',
      'technologyPlayerNotControlled':
          'Este jugador no puede seleccionar una investigación.',
      'technologyNotAvailable': 'Esta tecnología no está disponible.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud de investigación.',
    });
    return '$_temp0';
  }

  @override
  String diplomacyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Diplomacia',
      'open': 'Abrir diplomacia',
      'close': 'Cerrar diplomacia',
      'noContacts': 'Sin contactos',
      'compose': 'Nueva acción',
      'target': 'Interlocutor',
      'action': 'Acción',
      'send': 'Enviar',
      'invalid': 'Revisa las condiciones del formulario.',
      'pending': 'Enviando acción diplomática',
      'relations': 'Relaciones',
      'proposals': 'Propuestas',
      'messages': 'Mensajes privados',
      'agreements': 'Acuerdos de recursos',
      'accept': 'Aceptar',
      'reject': 'Rechazar',
      'amount': 'Cantidad',
      'goldPerTurn': 'Oro por turno',
      'duration': 'Turnos',
      'resource': 'Recurso',
      'offered': 'Recurso ofrecido',
      'requested': 'Recurso solicitado',
      'topic': 'Tema',
      'other': 'Diplomacia',
    });
    return '$_temp0';
  }

  @override
  String diplomacyFailure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'requestFailed': 'No se ha podido completar la solicitud de diplomacia.',
      'responseIncompatible': 'La respuesta de diplomacia no es compatible.',
      'sessionUnavailable': 'La sesión de juego local no está disponible.',
      'staleRevision':
          'La diplomacia ha cambiado. Revisa el estado actual e inténtalo de nuevo.',
      'matchFinished': 'La partida ya ha terminado.',
      'diplomacyPlayerNotControlled':
          'Este jugador no puede realizar acciones diplomáticas.',
      'diplomacyTargetNotDiscovered': 'Este interlocutor no está disponible.',
      'diplomacyProposalNotAllowed': 'Esta propuesta no está permitida.',
      'diplomacyDuplicateProposal': 'Esta propuesta ya existe.',
      'diplomacyProposalNotFound': 'Esta propuesta ya no existe.',
      'diplomacyProposalPaymentUnavailable':
          'El pago de la propuesta no está disponible.',
      'diplomacyMessageCooldown':
          'Se ha enviado un mensaje similar hace muy poco.',
      'diplomacyDuplicateMessage': 'Este mensaje ya existe.',
      'diplomacyMessageNotFound': 'Este mensaje ya no existe.',
      'diplomacyMessageUnavailable': 'Este mensaje no se puede usar ahora.',
      'diplomacyTruceActive': 'Hay una tregua activa.',
      'diplomacyWarAlreadyActive': 'Ya hay una guerra activa.',
      'diplomacyInvalidGoldAmount': 'La cantidad de oro no es válida.',
      'diplomacyGoldGiftBlockedByRelation':
          'Esta relación impide los regalos de oro.',
      'diplomacyGoldUnavailable': 'El oro necesario no está disponible.',
      'diplomacyGoldGiftUnavailable': 'Este regalo de oro no está disponible.',
      'invalidResourceTradeTarget':
          'El destinatario del comercio de recursos no es válido.',
      'invalidResourceTradeResource': 'El recurso seleccionado no es válido.',
      'invalidResourceTradeTerms':
          'Las condiciones del comercio de recursos no son válidas.',
      'resourceTradeBlockedByWar':
          'La guerra impide este comercio de recursos.',
      'resourceTradeGoldUnavailable':
          'El oro para el comercio no está disponible.',
      'resourceTradeAlreadyActive': 'Este comercio de recursos ya está activo.',
      'invalidResourceTradeAgreementId':
          'El identificador del acuerdo no es válido.',
      'resourceTradeAgreementIdConflict':
          'El identificador del acuerdo entra en conflicto.',
      'resourceTradeExportUnavailable':
          'La exportación del recurso no está disponible.',
      'resourceTradeOfferUnavailable':
          'El recurso ofrecido no está disponible.',
      'resourceTradeRequestUnavailable':
          'El recurso solicitado no está disponible.',
      'stateRevisionOverflow': 'El estado del juego no puede avanzar más.',
      'other': 'No se ha podido completar la solicitud de diplomacia.',
    });
    return '$_temp0';
  }

  @override
  String presentationName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Granja',
      'riverFarm': 'Granja fluvial',
      'mine': 'Mina',
      'lumberMill': 'Aserradero',
      'pasture': 'Pastizal',
      'camp': 'Campamento',
      'quarry': 'Cantera',
      'fishingBoats': 'Barcos de pesca',
      'orchard': 'Huerto',
      'plantation': 'Plantación',
      'vineyard': 'Viñedo',
      'tradingPost': 'Puesto comercial',
      'prospectorCamp': 'Campamento de prospección',
      'horseRanch': 'Criadero de caballos',
      'pearlDivers': 'Buceadores de perlas',
      'coalShaft': 'Pozo de carbón',
      'oilWell': 'Pozo de petróleo',
      'bauxiteMine': 'Mina de bauxita',
      'uraniumMine': 'Mina de uranio',
      'wheat': 'Trigo',
      'fish': 'Pescado',
      'deer': 'Ciervo',
      'sheep': 'Oveja',
      'rice': 'Arroz',
      'cow': 'Vaca',
      'apple': 'Manzana',
      'banana': 'Plátano',
      'citrus': 'Cítricos',
      'gold': 'Oro',
      'silver': 'Plata',
      'gems': 'Gemas',
      'silk': 'Seda',
      'spices': 'Especias',
      'cotton': 'Algodón',
      'grapes': 'Uvas',
      'ivory': 'Marfil',
      'pearls': 'Perlas',
      'coffee': 'Café',
      'cocoa': 'Cacao',
      'tobacco': 'Tabaco',
      'sugar': 'Azúcar',
      'iron': 'Hierro',
      'coal': 'Carbón',
      'oil': 'Petróleo',
      'aluminium': 'Aluminio',
      'uranium': 'Uranio',
      'horses': 'Caballos',
      'marble': 'Mármol',
      'commander': 'Comandante',
      'warrior': 'Guerrero',
      'archer': 'Arquero',
      'settler': 'Colono',
      'worker': 'Trabajador',
      'merchant': 'Mercader',
      'scout': 'Explorador',
      'spearman': 'Lancero',
      'cavalry': 'Caballería',
      'catapult': 'Catapulta',
      'heavyInfantry': 'Infantería pesada',
      'fieldCannon': 'Cañón de campaña',
      'rifleman': 'Fusilero',
      'tank': 'Tanque',
      'scoutShip': 'Barco explorador',
      'warship': 'Buque de guerra',
      'reconPlane': 'Avión de reconocimiento',
      'building': 'Edificio',
      'improvement': 'Mejora',
      'resourceVisibility': 'Visibilidad de recursos',
      'unit': 'Unidad',
      'wonder': 'Maravilla',
      'friendly': 'Amistosa',
      'neutral': 'Neutral',
      'hostile': 'Hostil',
      'truce': 'Tregua',
      'war': 'Guerra',
      'warning': 'Advertencia',
      'complaint': 'Queja',
      'request': 'Petición',
      'praise': 'Elogio',
      'threat': 'Amenaza',
      'cooperation': 'Cooperación',
      'troopsNearCities': 'Tropas cerca de ciudades',
      'citiesTooClose': 'Ciudades demasiado cercanas',
      'blockedRoutes': 'Rutas bloqueadas',
      'withdrawScouts': 'Retirar exploradores',
      'avoidEscalation': 'Evitar una escalada',
      'commonEnemy': 'Enemigo común',
      'expansionProvocation': 'Provocación por expansión',
      'peacefulPraise': 'Elogio por conducta pacífica',
      'conciliatory': 'Conciliador',
      'evasive': 'Evasivo',
      'aggressive': 'Agresivo',
      'declareWar': 'Declarar la guerra',
      'goldGift': 'Regalo de oro',
      'friendshipProposal': 'Propuesta de amistad',
      'truceProposal': 'Propuesta de tregua',
      'message': 'Mensaje',
      'resourceTrade': 'Comercio de recursos',
      'resourceExchange': 'Intercambio de recursos',
      'granary': 'Granero',
      'workshop': 'Taller',
      'industry': 'Industria',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'agriculture': 'Agricultura',
      'woodworking': 'Trabajo de la madera',
      'mining': 'Minería',
      'animalHusbandry': 'Ganadería',
      'hunting': 'Caza',
      'fishing': 'Pesca',
      'craftsmanship': 'Artesanía',
      'trade': 'Comercio',
      'storage': 'Almacenamiento',
      'waterEngineering': 'Ingeniería hidráulica',
      'stoneworking': 'Trabajo de la piedra',
      'militaryOrganization': 'Organización militar',
      'advancedTrade': 'Comercio avanzado',
      'construction': 'Construcción',
      'navigation': 'Navegación',
      'irrigation': 'Riego',
      'banking': 'Banca',
      'engineering': 'Ingeniería',
      'metallurgy': 'Metalurgia',
      'horsebackRiding': 'Equitación',
      'ironWorking': 'Trabajo del hierro',
      'coalMining': 'Minería del carbón',
      'machinery': 'Maquinaria',
      'administration': 'Administración',
      'logistics': 'Logística',
      'shipbuilding': 'Construcción naval',
      'tactics': 'Táctica',
      'economy': 'Economía',
      'urbanization': 'Urbanización',
      'fortifications': 'Fortificaciones',
      'strategy': 'Estrategia',
      'specialization': 'Especialización',
      'writing': 'Escritura',
      'mathematics': 'Matemáticas',
      'medicine': 'Medicina',
      'civilService': 'Administración pública',
      'siegecraft': 'Técnicas de asedio',
      'cartography': 'Cartografía',
      'guilds': 'Gremios',
      'law': 'Derecho',
      'education': 'Educación',
      'urbanPlanning': 'Urbanismo',
      'navalDoctrine': 'Doctrina naval',
      'steel': 'Acero',
      'bureaucracy': 'Burocracia',
      'nationalism': 'Nacionalismo',
      'scientificMethod': 'Método científico',
      'steamPower': 'Máquina de vapor',
      'electricity': 'Electricidad',
      'combustion': 'Combustión',
      'flight': 'Aviación',
      'massProduction': 'Producción en masa',
      'radio': 'Radio',
      'nuclearPhysics': 'Física nuclear',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String cityContentName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'growth': 'Crecimiento',
      'industry': 'Industria',
      'commerce': 'Comercio',
      'science': 'Ciencia',
      'military': 'Militar',
      'wealth': 'Riqueza',
      'research': 'Investigación',
      'granary': 'Granero',
      'waterMill': 'Molino de agua',
      'workshop': 'Taller',
      'storehouse': 'Almacén',
      'housing': 'Viviendas',
      'merchantHall': 'Lonja de mercaderes',
      'stonemason': 'Cantero',
      'barracks': 'Cuartel',
      'marketplace': 'Mercado',
      'port': 'Puerto',
      'aqueduct': 'Acueducto',
      'forge': 'Forja',
      'stable': 'Establo',
      'bank': 'Banco',
      'buildersGuild': 'Gremio de constructores',
      'factory': 'Fábrica',
      'lighthouse': 'Faro',
      'trainingGrounds': 'Campo de entrenamiento',
      'townHall': 'Ayuntamiento',
      'monument': 'Monumento',
      'archive': 'Archivo',
      'academy': 'Academia',
      'university': 'Universidad',
      'observatory': 'Observatorio',
      'laboratory': 'Laboratorio',
      'reactor': 'Reactor',
      'courthouse': 'Palacio de justicia',
      'court': 'Corte',
      'governorsOffice': 'Oficina del gobernador',
      'surveyorsOffice': 'Oficina de topografía',
      'planningOffice': 'Oficina de planificación',
      'apothecary': 'Botica',
      'publicBaths': 'Baños públicos',
      'hospital': 'Hospital',
      'ministries': 'Ministerios',
      'walls': 'Murallas',
      'armory': 'Armería',
      'siegeWorkshop': 'Taller de asedio',
      'citadel': 'Ciudadela',
      'warCollege': 'Escuela de guerra',
      'conscriptionOffice': 'Oficina de reclutamiento',
      'borderFort': 'Fuerte fronterizo',
      'airfield': 'Aeródromo',
      'artisansGuild': 'Gremio de artesanos',
      'masterWorkshop': 'Taller maestro',
      'steelworks': 'Acería',
      'railDepot': 'Depósito ferroviario',
      'powerPlant': 'Central eléctrica',
      'assemblyPlant': 'Planta de montaje',
      'refinery': 'Refinería',
      'mapRoom': 'Sala de mapas',
      'shipyard': 'Astillero',
      'dryDock': 'Dique seco',
      'navalAcademy': 'Academia naval',
      'harborCustoms': 'Aduana portuaria',
      'museum': 'Museo',
      'parliament': 'Parlamento',
      'broadcastTower': 'Torre de radiodifusión',
      'worldFairGrounds': 'Recinto de la exposición universal',
      'greatLibrary': 'Gran Biblioteca',
      'hangingGardens': 'Jardines Colgantes',
      'greatWall': 'Gran Muralla',
      'petra': 'Petra',
      'centralBank': 'Banco Central',
      'imperialUniversity': 'Universidad Imperial',
      'grandCathedral': 'Gran Catedral',
      'motherFactory': 'Fábrica Matriz',
      'nationalObservatory': 'Observatorio Nacional',
      'svalbardSeedVault': 'Bóveda de Semillas de Svalbard',
      'grandExposition': 'Gran Exposición',
      'other': 'Contenido de ciudad desconocido',
    });
    return '$_temp0';
  }

  @override
  String diplomaticProposalName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'friendship': 'Amistad',
      'truce': 'Tregua',
      'other': 'Propuesta desconocida',
    });
    return '$_temp0';
  }

  @override
  String mapFeedbackText(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'roadCompleted': '+Camino',
      'unitKilled': 'KO',
      'unitRetreated': 'Retirada',
      'artifactExcavationStarted': 'Excavación',
      'artifactCarried': 'Artefacto recogido',
      'artifactStored': 'Artefacto almacenado',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String mapYieldShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'food': 'ALIM',
      'production': 'PROD',
      'gold': 'ORO',
      'defense': 'DEF',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get focusOwnUnitMovement =>
      'Centrar la cámara en el movimiento de mis unidades';

  @override
  String get followOwnUnitMovement =>
      'Seguir el movimiento de mis unidades con la cámara';

  @override
  String get focusForeignUnitMovement =>
      'Centrar la cámara en el movimiento de unidades enemigas';

  @override
  String get followForeignUnitMovement =>
      'Seguir el movimiento de unidades enemigas con la cámara';

  @override
  String get gameSoundsLabel => 'Sonidos del juego';

  @override
  String get soundVolumeLabel => 'Volumen de los sonidos';

  @override
  String get gameMusicLabel => 'Música del juego';

  @override
  String get musicVolumeLabel => 'Volumen de la música';

  @override
  String get natureSoundsLabel => 'Sonidos de la naturaleza';

  @override
  String get natureVolumeLabel => 'Volumen de la naturaleza';

  @override
  String hexInspectionKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite': 'Lugar ideal para una ciudad',
      'goodCitySite': 'Buen lugar para una ciudad',
      'fertileField': 'Campo fértil',
      'fertilePlains': 'Llanuras fértiles',
      'richPlain': 'Llanura rica',
      'strategicBorderland': 'Frontera estratégica',
      'strategicField': 'Campo estratégico',
      'defensivePosition': 'Posición defensiva',
      'fertileForest': 'Bosque fértil',
      'forestBackline': 'Retaguardia boscosa',
      'forestForge': 'Bosque industrial',
      'wildLand': 'Tierra salvaje',
      'richWilds': 'Tierras salvajes ricas',
      'exoticBackline': 'Retaguardia exótica',
      'difficultStrategicTerrain': 'Terreno estratégico difícil',
      'highGround': 'Terreno elevado',
      'riverHills': 'Colinas fluviales',
      'industrialStronghold': 'Bastión industrial',
      'richHills': 'Colinas ricas',
      'barrenLand': 'Tierra estéril',
      'oasis': 'Oasis',
      'tradeOasis': 'Oasis comercial',
      'desertDeposits': 'Yacimientos del desierto',
      'harshLand': 'Tierra inhóspita',
      'coldPastures': 'Pastos fríos',
      'resourceOutpost': 'Puesto de recursos',
      'hostileLand': 'Tierra hostil',
      'arcticDeposits': 'Yacimientos árticos',
      'coast': 'Costa',
      'fishingCoast': 'Costa pesquera',
      'richCoast': 'Costa rica',
      'riverPort': 'Puerto fluvial',
      'regionalPortHeart': 'Centro portuario regional',
      'openSea': 'Mar abierto',
      'naturalBarrier': 'Barrera natural',
      'promisingLand': 'Tierra prometedora',
      'weakLand': 'Tierra poco productiva',
      'ordinaryLand': 'Tierra común',
      'mapTile': 'Casilla del mapa',
      'other': 'Casilla del mapa',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionDescription(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'idealCitySite':
          'Una casilla de gran valor para asentarse, con alimentos, crecimiento y potencial de expansión.',
      'goodCitySite':
          'Terreno sólido para un centro urbano, con suficiente valor básico para favorecer el crecimiento inicial.',
      'fertileField':
          'Pradera regada por un río que favorece los alimentos, el crecimiento de la población y las mejoras de los trabajadores.',
      'fertilePlains':
          'Llanuras abiertas junto a un río, útiles para equilibrar alimentos y producción.',
      'richPlain':
          'Una casilla abierta valiosa con recursos de lujo o valor comercial que merece quedar dentro de las fronteras.',
      'strategicBorderland':
          'Buena tierra con valor estratégico, útil para expandirse antes de que la reclamen los rivales.',
      'strategicField':
          'Una casilla de llanura vinculada a recursos estratégicos o a la presión sobre la frontera.',
      'defensivePosition':
          'Terreno que refuerza el control defensivo y ayuda a proteger los accesos cercanos.',
      'fertileForest':
          'Un bosque junto a un río que combina potencial de crecimiento con cobertura natural.',
      'forestBackline':
          'Una casilla de bosque más segura que puede favorecer el crecimiento o las mejoras de caza.',
      'forestForge':
          'Bosque con recursos industriales, prometedor para la producción una vez mejorado.',
      'wildLand':
          'Terreno denso y difícil, útil solo con un plan claro de trabajo o expansión.',
      'richWilds':
          'Terreno salvaje con suficiente fertilidad o recursos para justificar un desarrollo cuidadoso.',
      'exoticBackline':
          'Una casilla de selva o humedal con recursos de lujo para la expansión y el comercio posteriores.',
      'difficultStrategicTerrain':
          'Terreno difícil con recursos estratégicos, potente más adelante pero incómodo al principio.',
      'highGround':
          'Colinas que favorecen la defensa y el control del mapa más que el crecimiento rápido.',
      'riverHills':
          'Colinas junto a un río que combinan defensa con un mayor potencial económico.',
      'industrialStronghold':
          'Colinas con recursos industriales, un objetivo de producción sólido para una ciudad.',
      'richHills':
          'Colinas con recursos valiosos, útiles para una expansión centrada en el oro o la producción.',
      'barrenLand':
          'Tierra seca con poco valor inmediato, salvo que tecnologías posteriores o las fronteras cambien el plan.',
      'oasis':
          'Desierto suavizado por el acceso a un río, que convierte tierra pobre en una casilla útil para crecer.',
      'tradeOasis':
          'Un enclave comercial en el desierto que puede adquirir valor con la mejora adecuada.',
      'desertDeposits':
          'Terreno pobre para asentarse con un yacimiento estratégico más importante en épocas posteriores.',
      'harshLand':
          'Tierra fría o agreste con una economía inicial limitada y desarrollo lento.',
      'coldPastures':
          'Terreno frío con suficientes pastos para sostener una ciudad fronteriza.',
      'resourceOutpost':
          'Tierra fría y remota que merece reclamarse principalmente por el recurso que alberga.',
      'hostileLand':
          'Terreno hostil con poco valor para asentarse y escasos rendimientos inmediatos.',
      'arcticDeposits':
          'Tierra nevada con recursos, difícil de aprovechar pero con posible importancia estratégica.',
      'coast':
          'Terreno costero que permite acceso naval y un crecimiento urbano flexible.',
      'fishingCoast':
          'Costa con valor alimentario, un buen motivo para trabajar o asentarse junto al agua.',
      'richCoast':
          'Recursos de lujo o valor comercial costero que merece la pena incluir en las fronteras de la ciudad.',
      'riverPort':
          'Una desembocadura con valor comercial y de movimiento para una ciudad costera.',
      'regionalPortHeart':
          'Un sólido centro costero donde se combinan el valor del río y los recursos.',
      'openSea':
          'Agua útil para barcos y exploración, pero no para asentamientos terrestres.',
      'naturalBarrier':
          'Terreno infranqueable que condiciona el movimiento y la defensa, más que la economía.',
      'promisingLand':
          'Una casilla generalmente útil con suficiente valor para inspeccionarla antes de seguir.',
      'weakLand':
          'Terreno de bajo rendimiento que rara vez merece tiempo de trabajo al principio.',
      'ordinaryLand':
          'Una casilla normal sin ventajas destacadas, útil cuando encaja en el plan de la ciudad.',
      'mapTile':
          'Una casilla sencilla del mapa sin información suficiente para una valoración clara.',
      'other':
          'Una casilla sencilla del mapa sin información suficiente para una valoración clara.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendation(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity': 'Buen lugar para desarrollar',
      'defendHere': 'Buena posición defensiva',
      'exploitEconomy': 'Merece aprovecharse',
      'avoid': 'Evitar sin un plan',
      'neutral': 'Inspeccionar antes de moverse',
      'other': 'Inspeccionar antes de moverse',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionRecommendationDetail(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'foundCity':
          'Si el terreno está libre de fronteras, considera fundar una ciudad o enviar aquí a un colono.',
      'defendHere':
          'Úsalo para posicionar unidades, proteger fronteras o cubrir ciudades cercanas.',
      'exploitEconomy':
          'Inclúyelo en tus fronteras y asigna un trabajador cuando la ciudad pueda beneficiarse.',
      'avoid':
          'Evítalo al principio, salvo que un recurso, una ruta o una necesidad militar cambien su valor.',
      'neutral':
          'Explora las casillas vecinas y compara recursos antes de asignar un trabajador o colono.',
      'other':
          'Explora las casillas vecinas y compara recursos antes de asignar un trabajador o colono.',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Inspección del hexágono',
      'close': 'Cerrar inspección',
      'loading': 'Inspeccionando hexágono…',
      'requestFailed':
          'No se ha podido inspeccionar el hexágono. Inténtalo de nuevo.',
      'responseIncompatible':
          'La respuesta de inspección del hexágono no es compatible.',
      'sessionUnavailable': 'La sesión de juego no está disponible.',
      'description': 'Descripción',
      'terrain': 'Terreno',
      'resources': 'Recursos',
      'none': 'Ninguno',
      'height': 'Altura',
      'improvements': 'Mejoras posibles',
      'noImprovements': 'No hay mejoras compatibles.',
      'fromStart': 'Disponible desde el principio',
      'unlocked': 'Tecnología desbloqueada',
      'locked': 'Tecnología necesaria',
      'riverBonus': 'Bonificación fluvial',
      'defenseBonus': 'Terreno defensivo',
      'outsideCity': 'Fuera de las fronteras controladas de la ciudad',
      'cityCenter': 'Centro de la ciudad',
      'alreadyImproved': 'Este hexágono ya está mejorado',
      'objective': 'Objetivo del mapa',
      'other': 'Inspección del hexágono',
    });
    return '$_temp0';
  }

  @override
  String hexInspectionCity(String city) {
    return 'Trabajado por $city';
  }

  @override
  String hexInspectionBuildTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turnos',
      one: '1 turno',
    );
    return 'Tiempo de construcción: $_temp0';
  }

  @override
  String hexInspectionTerrain(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'ocean': 'Océano',
      'coast': 'Costa',
      'lake': 'Lago',
      'plains': 'Llanuras',
      'grassland': 'Pradera',
      'desert': 'Desierto',
      'tundra': 'Tundra',
      'snow': 'Nieve',
      'mountain': 'Montaña',
      'hills': 'Colinas',
      'wetlands': 'Humedales',
      'jungle': 'Selva',
      'forest': 'Bosque',
      'river': 'Río',
      'other': 'Llanuras',
    });
    return '$_temp0';
  }

  @override
  String get gamepadSettings => 'Mando';

  @override
  String get gamepadEnabled => 'Entrada del mando';

  @override
  String get gamepadDeadzone => 'Zona muerta del mando';

  @override
  String get gamepadCameraSensitivity => 'Sensibilidad de la cámara con mando';

  @override
  String get gamepadInvertCameraY => 'Invertir eje Y de la cámara con mando';

  @override
  String get gamepadButtonBindings => 'Asignación de botones';

  @override
  String get gamepadAxisBindings => 'Asignación de ejes';

  @override
  String get gamepadResetBindings => 'Restablecer asignaciones';

  @override
  String get gamepadUnassigned => 'Sin asignar';

  @override
  String gamepadAssignedTo(String action) {
    return 'Asignado a: $action';
  }

  @override
  String get gamepadActionConfirm => 'Confirmar';

  @override
  String get gamepadActionCancel => 'Cancelar';

  @override
  String get gamepadActionMoveMode => 'Modo de movimiento';

  @override
  String get gamepadActionInspect => 'Inspeccionar hexágono';

  @override
  String get gamepadActionHudPrevious => 'Sección anterior de la interfaz';

  @override
  String get gamepadActionHudNext => 'Sección siguiente de la interfaz';

  @override
  String get gamepadActionPrevious => 'Acción pendiente anterior';

  @override
  String get gamepadActionNext => 'Acción pendiente siguiente';

  @override
  String get gamepadActionPrimary => 'Acción principal';

  @override
  String get gamepadActionUp => 'Cruceta arriba';

  @override
  String get gamepadActionDown => 'Cruceta abajo';

  @override
  String get gamepadActionLeft => 'Cruceta izquierda';

  @override
  String get gamepadActionRight => 'Cruceta derecha';

  @override
  String get gamepadActionZoomIn => 'Acercar';

  @override
  String get gamepadActionZoomOut => 'Alejar';

  @override
  String get gamepadActionCursorX => 'Cursor X';

  @override
  String get gamepadActionCursorY => 'Cursor Y';

  @override
  String get gamepadActionCameraX => 'Cámara X';

  @override
  String get gamepadActionCameraY => 'Cámara Y';

  @override
  String get gamepadControlHome => 'Inicio';

  @override
  String get gamepadControlTouchpad => 'Panel táctil';

  @override
  String get gamepadControlLeftStickX => 'Palanca izquierda X';

  @override
  String get gamepadControlLeftStickY => 'Palanca izquierda Y';

  @override
  String get gamepadControlRightStickX => 'Palanca derecha X';

  @override
  String get gamepadControlRightStickY => 'Palanca derecha Y';

  @override
  String get gamepadControlLeftTrigger => 'Gatillo izquierdo (LT)';

  @override
  String get gamepadControlRightTrigger => 'Gatillo derecho (RT)';

  @override
  String get keyboardSettings => 'Teclado';

  @override
  String get keyboardScope =>
      'Los atajos del mapa funcionan cuando el mapa tiene el foco del teclado. Haz clic en el mapa para devolverle el foco.';

  @override
  String get keyboardPanKeys => 'W / A / S / D o flechas';

  @override
  String get keyboardPan => 'Desplazar la cámara';

  @override
  String get keyboardSelect =>
      'Seleccionar el hexágono bajo el puntero o la selección actual';

  @override
  String get keyboardMove =>
      'Alternar la selección de destino de movimiento de la unidad seleccionada';

  @override
  String get keyboardInspect =>
      'Inspeccionar el hexágono bajo el puntero, el hexágono seleccionado o el centro de la vista';

  @override
  String get keyboardMapMode =>
      'Alternar entre la vista gráfica y la vista de casillas del mapa';

  @override
  String get keyboardPending =>
      'Acción pendiente anterior / siguiente del turno';

  @override
  String get keyboardSpace => 'Espacio';

  @override
  String get keyboardPrimary =>
      'Ir a la siguiente acción pendiente; terminar el turno cuando no quede ninguna';

  @override
  String get keyboardCancel =>
      'Cerrar el panel activo o cancelar la interacción actual';

  @override
  String get keyboardFocus => 'Enfocar el control siguiente / anterior';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get textSizeDescription =>
      'Se aplica además del tamaño de texto del sistema.';

  @override
  String get textScaleStandard => 'Estándar (100%)';

  @override
  String get textScaleLarge => 'Grande (115%)';

  @override
  String get textScaleExtraLarge => 'Muy grande (130%)';

  @override
  String get languageSettings => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get windowSettingsTitle => 'Ventana';

  @override
  String get windowModeFullscreen => 'Pantalla completa';

  @override
  String get windowModeWindowed => 'En ventana';

  @override
  String get windowSettingsBusy => 'Cambiando el modo de ventana…';

  @override
  String windowSettingsFailure(String failure) {
    String _temp0 = intl.Intl.selectLogic(failure, {
      'load':
          'No se han podido cargar las preferencias de ventana. Se ha solicitado el modo predeterminado.',
      'apply':
          'No se ha podido cambiar el modo de ventana. Vuelve a elegir un modo.',
      'save':
          'No se ha podido guardar la preferencia de ventana. Vuelve a elegir un modo.',
      'restore':
          'No se ha podido restaurar el modo de ventana anterior. Vuelve a elegir un modo.',
      'other': 'No se ha podido completar la operación de ventana.',
    });
    return '$_temp0';
  }

  @override
  String get automationSettings => 'Automatización';

  @override
  String get advanceActions => 'Pasar a la siguiente acción';

  @override
  String get advanceActionsDescription =>
      'Tras completar una acción, seleccionar la siguiente unidad, ciudad o investigación que requiera tu atención.';

  @override
  String get automaticEndTurn => 'Terminar turnos automáticamente';

  @override
  String get automaticEndTurnDescription =>
      'Terminar tu turno cuando no queden acciones. Las decisiones manuales y los paneles abiertos pausan la automatización.';

  @override
  String get performanceSettings => 'Rendimiento';

  @override
  String get showFps => 'Mostrar FPS';

  @override
  String get showFpsDescription =>
      'Mostrar los fotogramas por segundo en toda la aplicación.';

  @override
  String get showMapZoom => 'Mostrar zoom del mapa';

  @override
  String get showMapZoomDescription =>
      'Mostrar el zoom actual mientras el mapa está abierto.';

  @override
  String get aiSettings => 'IA';

  @override
  String get aiBatterySaver => 'Ahorro de batería de IA';

  @override
  String get aiBatterySaverDescription =>
      'Reduce la búsqueda táctica durante los turnos locales de la IA.';

  @override
  String get mapAppearanceSettings => 'Aspecto del mapa';

  @override
  String get mapMarkingsSettings => 'Marcadores del mapa';

  @override
  String get preferredMapViewMode => 'Vista predeterminada del mapa';

  @override
  String get preferredMapViewModeDescription =>
      'Se usa al abrir una partida o una repetición.';

  @override
  String get mapCitySites => 'Lugares para ciudades';

  @override
  String get mapCitySitesDescription =>
      'Mostrar posibles lugares para ciudades en terreno explorado.';

  @override
  String get mapCityGrowth => 'Expansión de ciudades';

  @override
  String get mapCityGrowthDescription =>
      'Mostrar casillas exploradas fuera del territorio de ciudades conocidas.';

  @override
  String resourceTurnsCompact(int turns) {
    return '${turns}T';
  }

  @override
  String resourceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'enabled': 'Activada',
      'gold': 'Oro',
      'science': 'Ciencia',
      'stability': 'Estabilidad',
      'resources': 'Recursos',
      'victory': 'Victoria',
      'turn': 'Turno',
      'close': 'Cerrar detalles',
      'treasury': 'Tesoro',
      'income': 'Ingresos',
      'cityIncome': 'Ingresos de ciudades',
      'projectIncome': 'Ingresos de proyectos',
      'upkeep': 'Mantenimiento de unidades',
      'netPerTurn': 'Por turno',
      'freeUnits': 'Unidades gratuitas',
      'paidUnits': 'Unidades de pago',
      'nextWorker': 'Mantenimiento del próximo trabajador',
      'activeResearch': 'Investigación activa',
      'overflow': 'Ciencia acumulada',
      'sources': 'Fuentes',
      'baseOrder': 'Orden básico',
      'buildings': 'Edificios',
      'luxuries': 'Bienes de lujo',
      'technologies': 'Tecnologías',
      'artifacts': 'Artefactos',
      'wonders': 'Maravillas',
      'cities': 'Ciudades',
      'population': 'Población',
      'cohesion': 'Cohesión',
      'conqueredCities': 'Ciudades conquistadas',
      'warWeariness': 'Desgaste de guerra',
      'hegemony': 'Impuesto de hegemonía',
      'relativeStanding': 'Posición relativa',
      'totalSources': 'Fuentes totales',
      'totalCosts': 'Costes totales',
      'stockpile': 'Reservas',
      'output': 'Producción por turno',
      'empty': 'Sin fuentes',
      'score': 'Puntuación',
      'conquest': 'Conquista',
      'domination': 'Dominación',
      'culture': 'Cultura',
      'holdTurns': 'Turnos mantenidos',
      'remainingTurns': 'Turnos restantes',
      'turnLimit': 'Límite de turnos',
      'submitted': 'Confirmados',
      'required': 'Confirmaciones requeridas',
      'content': 'Satisfecho',
      'stable': 'Estable',
      'strained': 'Tensionado',
      'unrest': 'Descontento',
      'warning': 'Advertencia',
      'negativeBalance': 'El tesoro tiene saldo negativo.',
      'deficitWithinThreeTurns':
          'Con los ingresos actuales, el tesoro será negativo en un plazo de tres turnos.',
      'shortage': 'Recursos insuficientes para las unidades desbloqueadas',
      'victoryCritical': 'Se acerca una condición de victoria.',
      'leader': 'Líder',
      'noVictory': 'Sin condición de victoria',
      'goalCompact': 'Objetivo',
      'scoreCapCompact': 'LÍMITE',
      'summary': 'Resumen',
      'projects': 'Proyectos',
      'wealth': 'Riqueza',
      'scienceTitle': 'Ciencia e investigación',
      'scienceRate': 'Ciencia / turno',
      'band': 'Estado actual',
      'netStability': 'Estabilidad neta',
      'costs': 'Costes',
      'empireSize': 'Tamaño del imperio',
      'frontier': 'Cohesión fronteriza',
      'hegemonyPressure': 'Presión hegemónica',
      'other': 'Recursos',
    });
    return '$_temp0';
  }

  @override
  String get automaticSave => 'Guardado automático';

  @override
  String playerText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Jugadores',
      'active': 'Activo',
      'finished': 'Turno terminado',
      'submitted': 'Confirmado',
      'waiting': 'En espera',
      'ended': 'Partida terminada',
      'privateStatus': 'El estado del turno es privado',
      'noContact': 'Sin contacto diplomático',
      'other': 'Jugadores',
    });
    return '$_temp0';
  }

  @override
  String historyText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Partidas en línea terminadas',
      'loading': 'Cargando historial de partidas',
      'empty': 'Todavía no hay partidas terminadas.',
      'failed': 'No se pudo cargar el historial. Intenta actualizar.',
      'refresh': 'Actualizar',
      'previous': 'Página anterior',
      'next': 'Página siguiente',
      'turn': 'Último turno',
      'won': 'Has ganado',
      'lost': 'Has perdido',
      'resigned': 'Has abandonado',
      'removed': 'Se te ha expulsado de la partida',
      'other': 'Partidas en línea terminadas',
    });
    return '$_temp0';
  }

  @override
  String profileText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'title': 'Tu perfil',
      'description':
          'Cambiar el nombre conserva tu cuenta y tus partidas multijugador.',
      'save': 'Guardar nombre',
      'saved': 'Nombre guardado.',
      'taken': 'Este nombre ya está en uso.',
      'changed': 'La cuenta ha cambiado. Vuelve a cargar el perfil.',
      'other': 'Tu perfil',
    });
    return '$_temp0';
  }

  @override
  String get researchDiscoveryTitle => 'Tecnología descubierta';

  @override
  String get showResearchDiscoveries => 'Mostrar descubrimientos tecnológicos';

  @override
  String get researchDiscoverySuppress => 'No volver a mostrar';

  @override
  String get researchDiscoveryMinimize => 'Minimizar';

  @override
  String get researchDiscoveryRestore => 'Restaurar descubrimiento';

  @override
  String get researchDiscoveryContinue => 'OK';

  @override
  String researchRecommendationRank(int rank) {
    return 'Recomendación $rank';
  }

  @override
  String researchRecommendationTurns(int turns) {
    return 'Turnos estimados: $turns';
  }

  @override
  String researchRecommendationReason(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'boost': 'Un impulso activo reduce el coste de investigación.',
      'workerYields':
          'Nuevas mejoras de casilla convierten recursos en rendimiento rápidamente.',
      'unlocks': 'Nuevos desbloqueos',
      'effects': 'Una bonificación permanente se aplica a toda la economía.',
      'nearCompletion': 'Cerca de completarse',
      'other': 'Recomendaciones',
    });
    return '$_temp0';
  }

  @override
  String technologyDescription(String technology) {
    String _temp0 = intl.Intl.selectLogic(technology, {
      'agriculture':
          'Abre la ruta básica de crecimiento. Las granjas y granjas fluviales permiten que la población crezca más rápido y estabilizan la primera ciudad.',
      'woodworking':
          'Desarrolla el lado productivo de la minería. Los aserraderos convierten los bosques en producción sin profundizar en la metalurgia.',
      'mining':
          'Abre la ruta de la industria y la infraestructura. Las minas son el primer gran salto en la producción urbana.',
      'animalHusbandry':
          'Fortalece el crecimiento mediante recursos animales. Los pastos construyen una economía alimentaria y preparan el camino hacia la equitación.',
      'hunting':
          'Abre la rama militar y de exploración. Proporciona campamentos y la primera unidad a distancia para la producción urbana.',
      'fishing':
          'Desarrolla ciudades cerca del agua. Los barcos pesqueros ayudan a las ciudades costeras a crecer más rápido y preparan el camino hacia el puerto.',
      'craftsmanship':
          'La primera mejora de producción urbana. El taller evita que edificios y unidades posteriores bloqueen la cola demasiado tiempo.',
      'trade':
          'El primer paso en la economía del oro. La lonja de mercaderes da a una ciudad una recompensa financiera sencilla tras elegir una rama de crecimiento.',
      'storage':
          'Estabiliza el crecimiento de la ciudad. El almacenamiento ayuda a mantener el ritmo de alimento y reduce el riesgo de estancamientos de desarrollo.',
      'waterEngineering':
          'Expande la ruta de crecimiento basada en agua. El molino de agua recompensa a las ciudades que controlan ríos.',
      'stoneworking':
          'Combina producción y defensa. Las canteras y el cantero fortalecen las ciudades en la rama de infraestructura.',
      'militaryOrganization':
          'Construye el primer núcleo militar de una ciudad. Los cuarteles fortalecen producción y defensa antes de que aparezcan bonificaciones militares posteriores.',
      'advancedTrade':
          'Desarrolla la economía tras el comercio. El mercado es un edificio de oro más fuerte y prepara el camino hacia la banca.',
      'construction':
          'Expande el territorio y la madurez urbana. Las viviendas aumentan el control de casillas y conducen a administración e ingeniería.',
      'navigation':
          'Abre una recompensa urbana para la costa. El puerto requiere acceso a costa u océano y recompensa las ciudades ribereñas con alimento y oro.',
      'irrigation':
          'Especializa el crecimiento basado en agua. El acueducto otorga una fuerte bonificación de alimento y control territorial adicional.',
      'banking':
          'Especializa la rama comercial. El banco convierte mercados anteriores en fuertes ingresos urbanos y desbloquea la economía más amplia.',
      'engineering':
          'Especialización de construcción. El gremio de constructores acelera la producción y aumenta el límite de casillas controladas.',
      'metallurgy':
          'Una fuerte recompensa industrial tras la cantería. La forja aumenta la producción y prepara el camino hacia el hierro y el carbón.',
      'horsebackRiding':
          'Una tecnología que vincula crecimiento y guerra. El establo apoya a las ciudades que invirtieron antes en animales y caza.',
      'ironWorking':
          'Un efecto de recurso industrial. Cada recurso de hierro controlado aumenta la producción de la ciudad.',
      'coalMining':
          'Un efecto de recurso industrial posterior. El carbón controlado aumenta la producción de la ciudad y apoya la ruta hacia la fábrica.',
      'machinery':
          'Una recompensa tardía de infraestructura. La fábrica da un gran aumento de producción a las ciudades que entraron en ingeniería.',
      'administration':
          'Vincula infraestructura y economía. Los ayuntamientos y monumentos fortalecen ciudades maduras y llevan a la urbanización.',
      'logistics':
          'Acelera la producción de unidades. Esta es la tecnología principal para jugadores que quieren desplegar ejércitos desde ciudades con más frecuencia.',
      'shipbuilding':
          'Desarrolla la subrama costera y de exploración. El faro requiere acceso costero y fortalece ciudades de ribera.',
      'tactics':
          'Especialización militar de ciudad. Los campos de entrenamiento añaden defensa y producción para centros militares.',
      'economy':
          'Una recompensa sistémica para la banca. Aumenta el oro generado por las economías urbanas.',
      'urbanization':
          'La dirección final para el crecimiento de grandes ciudades. Aumenta el límite de población cuando el sistema de población empieza a usar límites estrictos.',
      'fortifications':
          'Refuerza la defensa de la ciudad. Otorga una bonificación defensiva a la economía urbana, cuyo significado completo crece tras la expansión de combate y asedio.',
      'strategy':
          'La dirección militar final. Refuerza la efectividad del ejército como recompensa tardía tras la logística.',
      'specialization':
          'La recompensa cívica/económica final. Desbloquea especializaciones de ciudad, añade ciencia urbana y ayuda a terminar tecnologías tardías en partidas largas.',
      'writing':
          'El primer paso hacia ciencia, ley y administración. El archivo da a una ciudad una base permanente de investigación.',
      'mathematics':
          'Conecta la ciencia con la planificación territorial. La oficina de agrimensores ayuda a las ciudades a controlar fronteras con más eficacia.',
      'medicine':
          'Desarrolla salud y crecimiento a largo plazo en grandes ciudades mediante boticas, baños y hospitales.',
      'civilService':
          'Mejora la gestión de un gran imperio y desbloquea tribunales que estabilizan ciudades.',
      'siegecraft':
          'Abre la guerra de asedio. Las catapultas y los talleres de asedio rompen ciudades fortaleza.',
      'cartography':
          'Desarrolla exploración, mapas y costa. Otorga la sala de mapas y los primeros barcos exploradores.',
      'guilds':
          'Da a las ciudades productivas una etapa entre el taller y la industria.',
      'law': 'Introduce orden, políticas y gobierno civil mediante tribunales.',
      'education':
          'Construye la ruta científica completa para ciudades mediante academias y universidades.',
      'urbanPlanning':
          'Desarrolla grandes ciudades y control territorial mediante planificación espacial.',
      'navalDoctrine':
          'Convierte los puertos en centros de flotas, astilleros y proyección de fuerza marítima.',
      'steel':
          'Introduce industria pesada e infantería pesada para el frente posterior.',
      'bureaucracy':
          'Proporciona un gran objetivo cívico tras la administración: oficinas, ministerios, museos y parlamento.',
      'nationalism':
          'Combina defensa fronteriza, movilización e identidad imperial.',
      'scientificMethod':
          'Prepara la ciencia tardía, laboratorios, observatorios y proyectos tecnológicos.',
      'steamPower':
          'Abre el ferrocarril, logística más pesada e industria de vapor.',
      'electricity':
          'Introduce energía, infraestructura y alcance de información.',
      'combustion':
          'Da importancia al petróleo y desbloquea unidades modernas de primera línea.',
      'flight':
          'Introduce aviación, reconocimiento y proyección de fuerza sobre el frente.',
      'massProduction':
          'Desarrolla la producción industrial final, tanques y plantas de ensamblaje.',
      'radio':
          'Fortalece la comunicación, la visibilidad y la influencia del imperio mediante torres de radiodifusión.',
      'nuclearPhysics':
          'Abre el reactor, el uranio y proyectos tardíos de final de partida.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gameOutcomeVictoryTitle => 'Victoria';

  @override
  String get gameOutcomeDefeatTitle => 'Derrota';

  @override
  String get gameOutcomeDrawTitle => 'Empate';

  @override
  String get gameOutcomeCompleteTitle => 'Fin de la partida';

  @override
  String get gameOutcomeConditionConquest => 'Conquista';

  @override
  String get gameOutcomeConditionScore => 'Puntuación';

  @override
  String get gameOutcomeConditionScoreDraw => 'Empate por puntuación';

  @override
  String get gameOutcomeConditionDomination => 'Dominación';

  @override
  String get gameOutcomeConditionResignation => 'Rendición';

  @override
  String get gameOutcomeConquestNoWinner => 'Queda un imperio en el mapa.';

  @override
  String gameOutcomeConquestWinner(String winner) {
    return '$winner es el último imperio en el mapa.';
  }

  @override
  String get gameOutcomeScoreNoWinner =>
      'El límite de turnos decidió el resultado.';

  @override
  String gameOutcomeScoreWinner(String winner) {
    return '$winner gana tras el límite de turnos.';
  }

  @override
  String get gameOutcomeScoreDrawSubtitle =>
      'Límite de turnos alcanzado. La puntuación más alta está empatada.';

  @override
  String get gameOutcomeDominationNoWinner => 'Se mantuvo el control del mapa.';

  @override
  String gameOutcomeDominationWinner(String winner) {
    return '$winner mantiene la dominación territorial.';
  }

  @override
  String get gameOutcomeResignationNoWinner =>
      'La partida terminó por rendición.';

  @override
  String gameOutcomeResignationWinner(String winner) {
    return '$winner gana tras la rendición de los demás imperios.';
  }

  @override
  String get gameOutcomeWinnerMetric => 'Ganador';

  @override
  String get gameOutcomeConditionMetric => 'Condición';

  @override
  String get gameOutcomeEliminationMetric => 'Eliminación';

  @override
  String get gameOutcomeMapControlMetric => 'Control del mapa';

  @override
  String get gameOutcomeHoldMetric => 'Mantenimiento';

  @override
  String get gameOutcomeThresholdMetric => 'Umbral';

  @override
  String gameOutcomeTurnsValue(int held, int required) {
    return '$held/$required turnos';
  }

  @override
  String get returnToMenuAction => 'Volver al menú';

  @override
  String get researchDetails => 'Detalles';

  @override
  String get gameOutcomeExhibition => 'Gran Exposición del Patrimonio';

  @override
  String gameOutcomeCulturalWinner(String winner) {
    return '$winner ha completado la Gran Exposición del Patrimonio.';
  }

  @override
  String get gameOutcomeCulturalNoWinner =>
      'La Gran Exposición del Patrimonio ha concluido.';

  @override
  String outcomePresentationText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'victory': 'Victoria',
      'defeat': 'Derrota',
      'draw': 'Empate',
      'complete': 'Partida terminada',
      'control': 'Control del mapa',
      'threshold': 'Control requerido',
      'other': 'Partida terminada',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'barter': 'trueque',
      'importDirection': 'Importas',
      'exportDirection': 'Exportas',
      'title': 'Economía estratégica',
      'healthy': 'El suministro estratégico es estable.',
      'resources': 'Recursos estratégicos',
      'alerts': 'Alertas económicas',
      'allocations': 'Asignaciones de producción',
      'noAllocations': 'No hay recursos estratégicos asignados.',
      'sources': 'Fuentes',
      'noSources': 'No hay fuentes activas de recursos estratégicos.',
      'agreements': 'Acuerdos activos',
      'noAgreements': 'No hay acuerdos de recursos activos.',
      'partners': 'Socios comerciales',
      'noPartners':
          'No hay ninguna civilización conocida disponible para comerciar recursos.',
      'openTrade': 'Abrir comercio',
      'goToCity': 'Ir a la ciudad',
      'stored': 'Reserva',
      'allocated': 'Asignado',
      'controlled': 'Depósitos controlados',
      'available': 'Disponible',
      'production': 'Producción nacional',
      'imports': 'Importaciones',
      'exports': 'Exportaciones',
      'tankDemand': 'Combustible de tanques / turno',
      'fuelCoverage': 'Reservas de combustible',
      'sustained': 'Estables',
      'fuelShortfall': 'Déficit el próximo turno',
      'fuelForecast':
          'La previsión supone que la cantidad de tanques, la producción y las entregas de petróleo se mantienen.',
      'fuelAdvice':
          'Si falta petróleo tras el comercio, cada uno de tus tanques pierde 1 punto de movimiento durante ese turno.',
      'fuelRecovery':
          'Asegúrate de producir o importar suficiente petróleo para recuperar toda la movilidad en el próximo turno.',
      'fuelLimited':
          'Cada uno de tus tanques tiene 1 punto de movimiento menos este turno.',
      'inspectOil': 'Ver yacimiento',
      'importOil': 'Negociar importación',
      'net': 'Neto / turno',
      'stockWarningDetail':
          'La nueva producción que requiere este recurso está bloqueada.',
      'tradeWarningDetail':
          'Revisa el acuerdo antes de que cambie el flujo estratégico.',
      'other': 'Economía estratégica',
    });
    return '$_temp0';
  }

  @override
  String resourceInventoryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas requieren atención.',
      one: '1 problema requiere atención.',
    );
    return '$_temp0';
  }

  @override
  String resourceInventoryFuelGap(int amount) {
    return 'Déficit de combustible para tanques el próximo turno · $amount de petróleo';
  }

  @override
  String resourceInventoryNoFreeStock(String resourceName) {
    return 'No hay $resourceName libre';
  }

  @override
  String resourceInventoryInsufficientStock(String resourceName) {
    return 'No hay suficiente $resourceName libre';
  }

  @override
  String resourceInventoryTradeExpiring(String resourceName, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turnos',
      one: '1 turno',
    );
    return 'El acuerdo de $resourceName vence en $_temp0';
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
      other: 'quedan $remainingTurns turnos',
      one: 'queda 1 turno',
    );
    return '$direction: $amount $resourceName/turno · $price · $_temp0';
  }

  @override
  String resourceInventoryTradeGold(int goldPerTurn) {
    return '$goldPerTurn de oro/turno';
  }

  @override
  String productionBuildableNow(int count) {
    return 'Para construir ($count)';
  }

  @override
  String get productionStabilityBuildings =>
      'Edificios que mejoran la estabilidad';

  @override
  String get productionStabilityEmpty =>
      'Ahora mismo no puedes construir en esta ciudad ningún edificio que mejore la estabilidad.';

  @override
  String get productionShowFullCatalog => 'Mostrar catálogo completo';

  @override
  String get productionShowAllBuildings => 'Ver todos los edificios';

  @override
  String get productionComparisonTitle => 'Comparación de edificios';

  @override
  String get productionComparisonReference => 'Fijado';

  @override
  String get productionComparisonCandidate => 'Seleccionado';

  @override
  String get productionPinBuilding => 'Comparar con otro edificio';

  @override
  String get productionClearComparison => 'Finalizar comparación';

  @override
  String productionProgress(int invested, int cost) {
    return '$invested / $cost de producción';
  }

  @override
  String productionRate(int amount) {
    return '$amount de producción / turno';
  }

  @override
  String get cityProductionChangeTitle => '¿Cambiar la producción?';

  @override
  String get cityProductionChangeWarning =>
      'El objetivo de producción actual será reemplazado. Todo el progreso se transferirá al nuevo objetivo.';

  @override
  String cityProductionChangeRelease(String resources) {
    return 'Libera: $resources';
  }

  @override
  String cityProductionChangeAllocate(String resources) {
    return 'Asigna: $resources';
  }

  @override
  String cityProductionChangeFreeAfter(String resources) {
    return 'Libre tras el cambio: $resources';
  }

  @override
  String get cityProductionChangeAction => 'Cambiar producción';

  @override
  String productionRushPrice(int production, int gold) {
    return 'Acelerar en $production · $gold de oro';
  }

  @override
  String productionTreasury(int gold) {
    return 'Oro disponible: $gold';
  }

  @override
  String productionTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Aproximadamente $turns turnos',
      one: 'Aproximadamente 1 turno',
    );
    return '$_temp0';
  }

  @override
  String productionGoldOutput(int amount) {
    return '$amount de oro / turno';
  }

  @override
  String productionScienceOutput(int amount) {
    return '$amount de ciencia / turno';
  }

  @override
  String productionBuildingDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'academy':
          'Refuerza las ciudades científicas y prepara el camino hacia la educación superior.',
      'airfield':
          'Un aeródromo militar para aviación, reconocimiento y proyección de fuerza moderna.',
      'apothecary':
          'Salud urbana temprana que ayuda a mantener un crecimiento estable.',
      'aqueduct':
          'Suministra agua, apoyando el crecimiento y una mayor expansión urbana.',
      'archive':
          'El primer edificio de conocimiento, que organiza registros y apoya la investigación.',
      'armory': 'Un mejor centro de reclutamiento y equipamiento para tropas.',
      'artisansGuild':
          'Una etapa de producción anterior a la fábrica, basada en oficios y talleres.',
      'assemblyPlant':
          'Un edificio industrial de final de partida para producción en masa.',
      'bank':
          'Centraliza las finanzas y aumenta significativamente los ingresos de la ciudad.',
      'barracks': 'Proporciona infraestructura militar y defensa adicional.',
      'borderFort':
          'Refuerza la defensa y la visibilidad en las fronteras del imperio.',
      'broadcastTower':
          'Fortalece la influencia, la visibilidad y la comunicación del imperio.',
      'buildersGuild':
          'Reúne especialistas en construcción, acelerando la producción y el crecimiento territorial.',
      'citadel':
          'Defensa estratégica tardía para ciudades en fronteras importantes.',
      'conscriptionOffice':
          'Moviliza el ejército y acelera la preparación de nuevas tropas.',
      'court': 'Desarrolla la ley, las políticas urbanas y el control civil.',
      'courthouse':
          'Estabiliza ciudades grandes o capturadas mediante administración legal.',
      'dryDock': 'Un puerto naval tardío para buques de guerra mayores.',
      'factory':
          'Un edificio industrial de fase tardía que otorga una gran bonificación de producción.',
      'forge': 'Concentra la metalurgia y aumenta mucho la producción.',
      'governorsOffice':
          'Fortalece la especialización de la ciudad y la gestión territorial.',
      'granary':
          'Un edificio temprano de alimento que estabiliza el crecimiento de la ciudad.',
      'harborCustoms':
          'Una oficina portuaria que fortalece el comercio y el control costero.',
      'hospital':
          'Infraestructura de población tardía para desarrollo a largo plazo.',
      'housing':
          'Amplía el espacio habitable y permite que la ciudad controle más casillas.',
      'laboratory':
          'Apoyo para proyectos tecnológicos tardíos y ciencia moderna.',
      'lighthouse':
          'Fortalece la economía costera mediante navegación y comercio.',
      'mapRoom':
          'Apoya la exploración, la visibilidad y la planificación de expediciones.',
      'marketplace':
          'Desarrolla el comercio urbano y aumenta mucho los ingresos de oro.',
      'masterWorkshop':
          'Un taller especializado para ciudades centradas en la producción.',
      'merchantHall':
          'Organiza el comercio local y aumenta los ingresos de la ciudad.',
      'ministries':
          'Un edificio de imperio limitado que fortalece la administración y el oro.',
      'monument':
          'Un símbolo de prestigio urbano que proporciona oro y defensa.',
      'museum':
          'Un prestigioso edificio imperial que fortalece la influencia de la ciudad.',
      'navalAcademy': 'Una academia militar naval para puertos especializados.',
      'observatory':
          'Conecta la geografía con la ciencia y apoya la investigación avanzada.',
      'parliament': 'Un edificio cívico limitado para un estado maduro.',
      'planningOffice':
          'Desarrolla la ciudad mediante planificación, producción y control territorial.',
      'port': 'Abre la ciudad al comercio marítimo y al alimento costero.',
      'powerPlant':
          'Infraestructura energética tardía para una fuerte producción industrial.',
      'publicBaths':
          'Mejoran la estabilidad y el crecimiento en ciudades más grandes.',
      'railDepot':
          'Un depósito ferroviario que mejora la logística y la movilidad entre ciudades.',
      'reactor':
          'Un poderoso edificio de final de partida que requiere uranio e infraestructura sólida.',
      'refinery':
          'Procesa petróleo para ejércitos modernos y proyectos tardíos.',
      'shipyard': 'Desarrolla flotas y producción en ciudades portuarias.',
      'siegeWorkshop':
          'Produce y mantiene la base de apoyo para máquinas de asedio.',
      'stable':
          'Apoya la cría y la logística, añadiendo alimento y producción.',
      'steelworks': 'Industria pesada basada en hierro o carbón.',
      'stonemason':
          'Refuerza la construcción de la ciudad y su base defensiva.',
      'storehouse':
          'Mejora el almacenamiento de cosechas y aumenta el alimento almacenado.',
      'surveyorsOffice':
          'Facilita la planificación de fronteras y aumenta el alcance de control de la ciudad.',
      'townHall':
          'El centro administrativo de la ciudad, que fortalece la economía y el control territorial.',
      'trainingGrounds':
          'Desarrolla el entrenamiento militar y mejora la defensa de la ciudad.',
      'university':
          'Un edificio científico posterior para ciudades grandes y desarrolladas.',
      'walls': 'Defensa temprana de ciudad contra los primeros ataques.',
      'warCollege':
          'Una academia militar que fortalece la coordinación del ejército y los generales.',
      'waterMill':
          'Usa casillas de río controladas para aumentar el alimento de la ciudad.',
      'workshop':
          'Un centro artesanal básico que eleva la producción de la ciudad.',
      'worldFairGrounds':
          'Un proyecto pacífico de prestigio para una ciudad rica y desarrollada.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String productionUnitDescription(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'archer':
          'Una unidad a distancia que ataca desde más lejos pero se defiende mal en combate cuerpo a cuerpo.',
      'catapult':
          'Una máquina de asedio de mayor alcance, efectiva contra fortificaciones.',
      'cavalry':
          'Una unidad de golpe móvil que responde rápidamente a puntos débiles del frente.',
      'commander':
          'Un general comanda un ejército, dirige el reconocimiento y puede actuar más rápido que las tropas regulares.',
      'fieldCannon':
          'Artillería de campaña moderna para bombardeo a distancia.',
      'heavyInfantry':
          'Infantería resistente de primera línea con alta defensa y ataque sólido.',
      'merchant':
          'Viaja automáticamente entre tus ciudades por una ruta comercial y puede entrar en centros de ciudad aliados ocupados.',
      'reconPlane':
          'Una aeronave de reconocimiento con gran alcance de visión y movilidad muy alta.',
      'rifleman': 'Infantería de línea moderna, estable en ataque y defensa.',
      'scout':
          'Una unidad de reconocimiento rápida para explorar el mapa y detectar amenazas.',
      'scoutShip':
          'Un barco ligero para reconocimiento costero y protección de rutas marítimas tempranas.',
      'settler':
          'Funda nuevas ciudades y expande el imperio, pero necesita protección en el camino.',
      'spearman':
          'Infantería defensiva temprana, buena para cubrir ciudades y detener cargas.',
      'tank': 'Una unidad blindada pesada con gran fuerza y alta movilidad.',
      'warrior':
          'Una unidad de combate básica para la defensa de ciudades y la lucha cuerpo a cuerpo.',
      'warship':
          'Un fuerte buque de combate para control marítimo y bombardeo a distancia.',
      'worker':
          'Mejora casillas alrededor de ciudades, aumentando alimento, producción y oro.',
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
  String get cityProductionSortLabel => 'Ordenar';

  @override
  String get cityBuildingSortRecommended => 'Recomendado';

  @override
  String get cityBuildingSortFastestImpact => 'Impacto más rápido';

  @override
  String get cityBuildingSortBestReturn => 'Mejor retorno';

  @override
  String get cityBuildingSortGrowth => 'Crecimiento';

  @override
  String get cityBuildingSortIndustry => 'Industria';

  @override
  String get cityBuildingSortScience => 'Ciencia';

  @override
  String get cityBuildingSortDefenseMilitary => 'Defensa / militar';

  @override
  String get cityBuildingSortEconomy => 'Economía';

  @override
  String get technologyDetailsStatus => 'Estado';

  @override
  String get technologyDetailsCost => 'Coste';

  @override
  String get technologyDetailsProgress => 'Progreso';

  @override
  String get technologyDetailsPrerequisites => 'Requisitos';

  @override
  String get technologyDetailsEffects => 'Efectos';

  @override
  String get technologyDetailsNoEffects => 'Sin efectos pasivos';

  @override
  String commonListOr(String first, String last) {
    return '$first o $last';
  }

  @override
  String get buildingDetailsNoRequirements => 'Ninguno';

  @override
  String get buildingDetailsYieldImpact => 'Impacto en la ciudad';

  @override
  String buildingDetailsRequirementTechnology(String technology) {
    return 'Tecnología: $technology';
  }

  @override
  String get buildingDetailsRequirementCoastalAccess => 'Acceso costero';

  @override
  String buildingDetailsRequirementResources(String resources) {
    return 'Recurso: $resources';
  }

  @override
  String buildingDetailsFlatYieldEffect(String yield) {
    return '$yield al rendimiento de la ciudad';
  }

  @override
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  ) {
    return '$yield por casilla de río controlada (máx. $maxApplications)';
  }

  @override
  String buildingDetailsMaxControlledHexesEffect(int amount) {
    return '+$amount límite de casillas controladas por la ciudad';
  }

  @override
  String buildingDetailsFoodDepositMultiplierEffect(String percent) {
    return '+$percent% alimento almacenado después del turno';
  }

  @override
  String buildingDetailsYieldFood(String value) {
    return '$value alimento';
  }

  @override
  String buildingDetailsYieldProduction(String value) {
    return '$value producción';
  }

  @override
  String buildingDetailsYieldGold(String value) {
    return '$value oro';
  }

  @override
  String buildingDetailsYieldDefense(String value) {
    return '$value defensa';
  }

  @override
  String buildingDetailsYieldScience(String value) {
    return '$value ciencia';
  }

  @override
  String get buildingDetailsNoYieldChange => 'Sin cambio de recursos';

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
    return 'Mover $movement';
  }

  @override
  String unitOrderStatus(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'skipped': 'Turno omitido',
      'other': 'Orden activa',
    });
    return '$_temp0';
  }

  @override
  String unitOrderHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fortify': 'Mantén la posición hasta cancelar la orden.',
      'cancelFirst': 'Cancela primero la orden actual.',
      'noTarget': 'No hay objetivos al alcance.',
      'waiting': 'Espera a que termine la acción actual.',
      'other': 'Orden no disponible.',
    });
    return '$_temp0';
  }

  @override
  String selectionAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'production': 'Producción',
      'economy': 'Economía',
      'buildings': 'Edificios',
      'artifacts': 'Artefactos',
      'objectives': 'Objetivos',
      'tiles': 'Casillas',
      'expand': 'Expandir',
      'improve': 'Mejorar',
      'road': 'Camino',
      'assign': 'Asignar',
      'automate': 'Auto',
      'explore': 'Explorar',
      'trade': 'Comercio',
      'travel': 'Viajar',
      'stop': 'Detener',
      'excavate': 'Excavar',
      'store': 'Guardar',
      'units': 'Unidades',
      'undoSkip': 'Deshacer',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String get moreUnitActions => 'Más';

  @override
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp) {
    return 'Mover $movement • PV $hp/$maxHp';
  }

  @override
  String unitRecoveryStatus(int amount) {
    return 'Curación · +$amount PV/turno';
  }

  @override
  String unitRecoveryHint(int amount) {
    return 'Mantén la posición y recupera $amount PV por turno hasta sanar por completo.';
  }

  @override
  String get endTurnSupplyRisk => 'Unidades heridas sin suministro';

  @override
  String get endTurnSupplyHelp =>
      'Sin suministro, las unidades fortificadas se curan más despacio. Selecciona una unidad para ver la ruta de regreso al suministro.';

  @override
  String get endTurnCombinedRisk => 'Antes de terminar el turno';

  @override
  String get supplyRecoveryTitle => 'Reabastecer';

  @override
  String get supplyRecoveryPreview => 'Ver ruta de reabastecimiento';

  @override
  String supplyRecoveryStats(int turns, String cost) {
    return 'Turnos · $turns   Coste de movimiento · $cost';
  }

  @override
  String supplyRecoveryHealing(int here, int there) {
    return 'Curación al fortificarse · +$here → +$there PV/turno';
  }

  @override
  String get supplyRecoveryNone =>
      'No hay una ruta segura por las casillas visibles.';

  @override
  String get supplyRecoveryBlocked =>
      'La unidad no puede moverse o ya tiene órdenes.';

  @override
  String get supplyRecoveryChanged =>
      'La ruta ha cambiado. Vuelve a seleccionar la unidad.';

  @override
  String get supplyRecoveryHint =>
      'Antes de moverse en cada turno, la unidad comprueba la ruta. Se detiene si deja de ser segura o el destino pierde el suministro.';

  @override
  String get supplyReturnStopped => 'Regreso al suministro interrumpido';

  @override
  String get supplyReturnStoppedHelp =>
      'Selecciona una unidad para ver otra ruta. La unidad espera tu orden.';

  @override
  String supplyReturnReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Parte de la ruta quedó fuera de la vista.',
      'occupied': 'Una casilla de la ruta estaba ocupada.',
      'blockade': 'Un bloqueo cortó la ruta de regreso.',
      'threatenedRoad': 'Un tramo de carretera de la ruta quedó amenazado.',
      'enemyRange': 'Parte de la ruta quedó al alcance de un ataque enemigo.',
      'supplyLost': 'El destino perdió el suministro.',
      'routeUnavailable': 'La unidad ya no podía seguir la ruta.',
      'other': 'La unidad ya no podía seguir la ruta.',
    });
    return '$_temp0';
  }

  @override
  String get supplyReturnFind => 'Buscar otra ruta al suministro';

  @override
  String get supplyReturnGuard => 'Ruta revisada cada turno';

  @override
  String unitSupplyLost(int count) {
    return 'Suministro perdido · $count';
  }

  @override
  String unitSupplyRestored(int count) {
    return 'Suministro recuperado · $count';
  }

  @override
  String get workerBypassPlan => 'Planificar desvío';

  @override
  String get workerRoadRoutes => 'Planificar ruta';

  @override
  String workerBypassTarget(String city, int col, int row) {
    return 'Desvío ($col, $row) · $city';
  }

  @override
  String workerBypassRestored(int count) {
    return 'Unidades reabastecidas · $count';
  }

  @override
  String get workerBypassChange => 'Cambiar desvío';

  @override
  String get workerBypassReplace => 'Confirmar nueva ruta';

  @override
  String get workerBypassCurrent => 'Ruta actual';

  @override
  String get workerBypassAlternative => 'Ruta alternativa';

  @override
  String get turnBypassTitle => 'Construcción de desvíos';

  @override
  String get turnBypassHelp =>
      'Selecciona un trabajador para revisar la carretera. Al cerrar se mantienen las órdenes actuales.';

  @override
  String get turnBypassStop => 'Detener construcción';

  @override
  String get turnBypassStopConfirm =>
      '¿Detener la construcción del desvío? Se conservarán los tramos terminados. Se perderá el progreso del tramo sin terminar.';

  @override
  String get turnBypassKeep => 'Seguir construyendo';

  @override
  String get turnBypassPreview => 'Ver alternativa';

  @override
  String workerBypassStopReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'lostSight': 'Se perdió la visibilidad de parte de la ruta.',
      'occupied': 'Una casilla de la ruta estaba ocupada.',
      'blockade': 'Un bloqueo cortó la carretera.',
      'enemyRange': 'La ruta quedó al alcance de un ataque enemigo.',
      'anchorLost': 'Se perdió la ciudad de abastecimiento.',
      'routeUnavailable': 'El trabajador ya no pudo seguir la ruta.',
      'displaced': 'El trabajador tuvo que abandonar la obra.',
      'other': 'El trabajador ya no pudo seguir la ruta.',
    });
    return '$_temp0';
  }

  @override
  String workerBypassStoppedAt(int col, int row) {
    return 'Desvío interrumpido · destino ($col, $row)';
  }

  @override
  String get turnBypassResume => 'Ver ruta al destino original';

  @override
  String get turnBypassUnavailable => 'No hay un desvío seguro desde aquí.';

  @override
  String get turnBypassNoMoves =>
      'El trabajador necesita puntos de movimiento para iniciar otra ruta.';

  @override
  String workerBypassReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'onTrack': 'La construcción sigue según lo previsto.',
      'unsafe': 'El resto de la ruta podría ser peligroso.',
      'unneeded': 'El desvío ya no mejora el suministro.',
      'betterRoute': 'Hay un desvío mejor disponible.',
      'interrupted': 'La construcción se detuvo antes de completar el desvío.',
      'other':
          'No se pudo comprobar la ruta. Selecciona al trabajador para volver a intentarlo.',
    });
    return '$_temp0';
  }

  @override
  String get workerBypassActive => 'Construcción del desvío';

  @override
  String get workerBypassConfirm => 'Construir desvío';

  @override
  String get workerBypassSafety =>
      'La previsión supone que las unidades y los bloqueos permanecen en su sitio. El trabajador se detendrá si la ruta deja de ser segura. El suministro se muestra antes de aplicar el límite del mapa.';

  @override
  String get supplyBypassFind => 'Buscar desvío';

  @override
  String get supplyBypassMore => 'Comprobar más trabajadores';

  @override
  String get supplyBypassWorkers => 'Elige un trabajador para ver la ruta';

  @override
  String get supplyBypassUnavailable =>
      'No se encontró un desvío seguro. Explora los alrededores del bloqueo y sitúa a un trabajador cerca de una carretera conectada.';

  @override
  String get supplyBypassChanged =>
      'No se pudo verificar el desvío. Revisa la red de carreteras y vuelve a intentarlo.';

  @override
  String get supplyBypassNoWorkers =>
      'No hay trabajadores libres con puntos de movimiento este turno.';

  @override
  String get supplyDisruptions => 'Cortes de suministro';

  @override
  String get supplyPathBlockades => 'Bloqueos en esta ruta';

  @override
  String get supplyDispatch => 'Salida de la ciudad';

  @override
  String get supplyOtherBlockades => 'Otros bloqueos';

  @override
  String get supplyCutUnits => 'Unidades aisladas';

  @override
  String get supplyDisconnectedRoads => 'Caminos desconectados';

  @override
  String get supplyThreatenedRoads => 'Caminos amenazados';

  @override
  String get supplyClearHint =>
      'Elimina los bloqueos marcados para reabrir esta ruta o retira la unidad a una zona abastecida.';

  @override
  String get supplyThreatHint =>
      'Estos caminos aún llevan suministros. Protégelos de los enemigos cercanos.';

  @override
  String get supplyDetourHint =>
      'Elimina el bloqueo para reabrir el camino. Un desvío puede restablecer el suministro a las unidades aisladas.';

  @override
  String get supplyMapTitle => 'Suministro';

  @override
  String get supplyMapShow => 'Mostrar suministro en el mapa';

  @override
  String get supplyMapHide => 'Ocultar suministro en el mapa';

  @override
  String supplyMapKey(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Ciudad',
      'road': 'Carretera',
      'blockade': 'Bloqueo',
      'threat': 'Peligro',
      'other': 'Destino',
    });
    return '$_temp0';
  }

  @override
  String supplyMapDestination(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'city': 'Desde la ciudad',
      'road': 'Por carretera',
      'none': 'Sin suministro',
      'lost': 'Suministro perdido',
      'restored': 'Suministro recuperado',
      'other': 'Suministro desconocido',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'city': 'Suministros de la ciudad',
      'road': 'Suministros por carretera',
      'cut': 'Suministros cortados por un bloqueo enemigo',
      'noRoad':
          'El suministro requiere una carretera propia abierta junto al centro de la ciudad',
      'outOfRange': 'Fuera del alcance de los suministros',
      'other': 'Fuera del alcance de los suministros',
    });
    return '$_temp0';
  }

  @override
  String unitSupplyRange(int col, int row, int distance, int range) {
    return 'Casilla ($col, $row) · Distancia $distance · Alcance $range';
  }

  @override
  String unitFortifiedRecovery(int amount) {
    return 'Al fortificarse · +$amount PV/turno';
  }

  @override
  String get unitDetailsMovement => 'Movimiento';

  @override
  String get unitDetailsCombat => 'Combate';

  @override
  String get unitDetailsPace => 'Ritmo';

  @override
  String get visualCurrentLabel => 'Ahora';

  @override
  String get visualAfterLabel => 'Tras el cambio';

  @override
  String get eventCombatStatAttack => 'ataque';

  @override
  String get eventCombatStatDefense => 'defensa';

  @override
  String get eventCombatStatHp => 'PV';

  @override
  String get eventCombatStatRange => 'alcance';

  @override
  String productionDetailText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'storedFood': 'Comida almacenada por turno',
      'tileLimit': 'Límite de casillas controladas',
      'base': 'Base',
      'effective': 'Con tecnología',
      'upkeep': 'Mantenimiento base / turno',
      'supplyUsed': 'Suministro utilizado (sin esta cola)',
      'supplyCost': 'Coste de suministro',
      'resourceOptions': 'Alternativas de recursos estratégicos',
      'riverApplications': 'Casillas de río aplicadas',
      'movement': 'Puntos de movimiento / turno',
      'other': 'Base',
    });
    return '$_temp0';
  }

  @override
  String objectiveStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'neutral': 'Sin control',
      'contested': 'En disputa',
      'holding': 'En mantenimiento',
      'completed': 'Completado',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get undisclosedParticipant => 'Participante no revelado';

  @override
  String diplomacyRelationScore(int score) {
    return 'Relaciones: $score';
  }

  @override
  String diplomacyScoreChange(int score) {
    return 'Cambio de relaciones: $score';
  }

  @override
  String diplomacyExpires(int turn) {
    return 'Caduca en el turno $turn';
  }

  @override
  String diplomacyPeriod(int created, int expires) {
    return 'Creación: turno $created · Caducidad: turno $expires';
  }

  @override
  String diplomacyDirectory(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'contacts': 'Contactos',
      'replies': 'Por responder',
      'wars': 'En guerra',
      'treaties': 'Tratados',
      'trade': 'Acuerdos comerciales',
      'search': 'Buscar contacto',
      'clear': 'Borrar búsqueda',
      'empty': 'No hay contactos coincidentes',
      'back': 'Volver a la negociación',
      'due': 'Respuestas pendientes',
      'next': 'Próximo vencimiento',
      'free': 'Sin pago en oro',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyReview(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'La guerra pone fin al comercio mutuo y borra vuestras propuestas y mensajes. Los contactos comunes podrían volverse en tu contra.',
      'gift': 'El oro se transfiere de inmediato.',
      'friendship': 'Si se acepta, las relaciones pasan a ser amistosas.',
      'truce':
          'Si se acepta, comienza una tregua temporal y pagas el oro ofrecido.',
      'message':
          'La otra parte puede responder. Su respuesta puede cambiar las relaciones.',
      'needConflict': 'Una tregua requiere hostilidad o guerra.',
      'needPeace':
          'La amistad requiere relaciones neutrales u hostiles, o una tregua.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyConfirmWar(String name) {
    return '¿Declarar la guerra a $name?';
  }

  @override
  String diplomacyReceiveGold(int gold) {
    return 'Si aceptas, recibirás $gold de oro.';
  }

  @override
  String diplomacyPayGold(int gold) {
    return 'Si la otra parte acepta, pagarás $gold de oro.';
  }

  @override
  String get diplomacyNeutralReply => 'Neutral';

  @override
  String diplomacyReplyEffect(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'truce':
          'Comienza una tregua temporal. Ambas partes cancelan los ataques previstos entre sí.',
      'friendship':
          'Las relaciones pasan a ser amistosas. Ambas partes cancelan los ataques previstos entre sí.',
      'decline': 'Las relaciones empeoran. No se transfiere oro.',
      'conciliatory': 'Las relaciones mejoran mucho.',
      'neutral': 'Las relaciones mejoran ligeramente.',
      'evasive': 'Las relaciones empeoran.',
      'aggressive': 'Las relaciones empeoran mucho.',
      'withdrawal':
          'Con una respuesta conciliadora prometes mantener todas tus unidades a más de 2 casillas de las ciudades del remitente. Incumplir la promesa deteriora las relaciones.',
      'later': 'Puedes responder en Diplomacia hasta que venza el plazo.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyTradeTerms(int amount, int gold, int turns) {
    return 'Unidades por turno: $amount · Oro por turno: $gold · Turnos restantes: $turns';
  }

  @override
  String get diplomacyAwaitingResponse => 'Esperando respuesta';

  @override
  String get cityStoredArtifacts => 'Artefactos almacenados';

  @override
  String get cityArtifactContribution =>
      'Aporte de los artefactos a esta ciudad';

  @override
  String get commonEmpire => 'Imperio';

  @override
  String get globalHudCloseEmpire => 'Cerrar imperio';

  @override
  String get unitsSection => 'Unidades';

  @override
  String get commonCities => 'Ciudades';

  @override
  String get empireReturn => 'Volver al imperio';

  @override
  String get empirePriorities => 'Prioridades';

  @override
  String get empireNoPriorities => 'No hay asuntos urgentes en este informe.';

  @override
  String get empireMorePriorities => 'Más prioridades';

  @override
  String get empireFewerPriorities => 'Mostrar menos';

  @override
  String get empireCommitments => 'Compromisos';

  @override
  String get saferRouteFind => 'Buscar una ruta más segura';

  @override
  String get saferRouteTitle => 'Comparar rutas';

  @override
  String get saferRouteCurrent => 'Orden actual';

  @override
  String get saferRouteProposed => 'Ruta propuesta';

  @override
  String get saferRouteChanged =>
      'El destino cambiará. La unidad se detendrá en el nuevo destino.';

  @override
  String get saferRouteSame =>
      'La ruta cambiará y el destino seguirá siendo el mismo.';

  @override
  String get saferRouteTrade => 'La ruta comercial llevará a otra ciudad.';

  @override
  String get saferRouteLower =>
      'Sin riesgos conocidos en las paradas previstas';

  @override
  String get saferRouteNone =>
      'No se encontró una ruta más segura a las casillas visibles cercanas. La orden sigue en vigor.';

  @override
  String get saferRouteMerchantNone =>
      'No hay un trayecto directo seguro a otra ciudad. La orden del comerciante sigue en vigor.';

  @override
  String get saferRouteConfirm => 'Cambiar orden';

  @override
  String get saferRouteBack => 'Volver';

  @override
  String get saferRouteInfo =>
      'Compara el tiempo de viaje restante y el coste de movimiento. La evaluación tiene en cuenta las amenazas visibles y las promesas vigentes.';

  @override
  String get saferRouteChangeTarget => 'Cambiar destino';

  @override
  String get saferRouteMapKey => 'Destino actual y destino propuesto';

  @override
  String get routePrioritySafety => 'Seguridad';

  @override
  String get routePrioritySpeed => 'Rapidez';

  @override
  String get routePriorityCost => 'Coste de movimiento';

  @override
  String get routePriorityLabel => 'Prioridad';

  @override
  String get routePriorityHint =>
      'Las rutas más seguras tienen menos paradas dentro o junto a zonas de retirada o justo fuera del alcance enemigo.';

  @override
  String routeNearDanger(int count) {
    return 'Paradas cerca del peligro · $count';
  }

  @override
  String routeTargetDistance(int count) {
    return 'Casillas hasta el destino original · $count';
  }

  @override
  String get routeSameTarget => 'Mismo destino';

  @override
  String routeSelected(int number) {
    return 'Ruta elegida $number';
  }

  @override
  String get routeRecommended => 'Recomendada';

  @override
  String routeAlternatives(int count) {
    return 'Alternativas · $count';
  }

  @override
  String get routeShowMap => 'Ver en el mapa';

  @override
  String get routeMapAdd => 'Añadir ruta';

  @override
  String get routeMapRemove => 'Quitar segunda ruta';

  @override
  String routeMapSwap(int number) {
    return 'Elegir ruta $number';
  }

  @override
  String routeMapNumber(int number) {
    return 'Ruta $number';
  }

  @override
  String get routeMapShared => 'Tramo común';

  @override
  String get routeMapEqual => 'Misma duración';

  @override
  String get routeMapClear => 'Sin peligro conocido';

  @override
  String get routeMapNearby => 'Peligro cercano';

  @override
  String get routeMapBoth => 'Ambas rutas';

  @override
  String get routeMapNextComparison => 'Siguiente ruta para comparar';

  @override
  String get routeMapPreviousComparison => 'Ruta anterior para comparar';

  @override
  String get routeMapBack => 'Comparar';

  @override
  String get routeMapThreat => 'Alcance enemigo';

  @override
  String get routeMapWithdrawal => 'Zona de retirada';

  @override
  String get routeMapAll => 'Ruta completa';

  @override
  String routeMapStop(int number, int total) {
    return 'Parada $number de $total';
  }

  @override
  String get routeMapNext => 'Siguiente parada';

  @override
  String get routeMapPrevious => 'Parada anterior';

  @override
  String get routeMapNextRoute => 'Siguiente ruta';

  @override
  String get routeMapPreviousRoute => 'Ruta anterior';

  @override
  String get routeMapMerchant => 'Solo se conoce la ciudad de destino.';

  @override
  String get routeMapTurns => 'Los números indican los turnos de llegada.';

  @override
  String get routeMapDestination => 'Destino';

  @override
  String get routeTimeline => 'Cronología';

  @override
  String get routeTimelineEvents => 'Eventos clave';

  @override
  String get routeTimelineDanger => 'Primer peligro';

  @override
  String get routeTimelineClear => 'Fuera de peligro';

  @override
  String get routeTimelineDeadline => 'Plazo de retirada';

  @override
  String get routeTimelineArrival => 'Llegada';

  @override
  String get routeTimelineDeparture => 'Salida de la zona de retirada';

  @override
  String get routeTimelinePast => 'Turno pasado';

  @override
  String get routeTimelinePlay => 'Reproducir simulación';

  @override
  String get routeTimelinePause => 'Pausar simulación';

  @override
  String get routeTimelineRestart => 'Repetir simulación';

  @override
  String get routeTimelineNext => 'Turno siguiente';

  @override
  String get routeTimelinePrevious => 'Turno anterior';

  @override
  String get routeTimelineBack => 'Volver a las rutas';

  @override
  String routeTimelineTurn(int turn) {
    return 'Fin del turno $turn';
  }

  @override
  String routeTimelineExit(int turn) {
    return 'Fuera de peligro en el turno $turn';
  }

  @override
  String get routeTimelineAvoided => 'Evita la zona de retirada';

  @override
  String get routeTimelineOutside => 'Fuera de peligro conocido';

  @override
  String routeTimelineMargin(String duration) {
    return 'Margen · $duration';
  }

  @override
  String get routeTimelineTight => 'Sin margen de tiempo';

  @override
  String routeTimelineLate(String duration) {
    return 'Retraso · $duration';
  }

  @override
  String routeTimelineDue(String city, int turn) {
    return '$city · límite en el turno $turn';
  }

  @override
  String routeTimelinePosition(int col, int row) {
    return 'Casilla ($col, $row)';
  }

  @override
  String get turnRouteRiskTitle => 'Rutas en riesgo';

  @override
  String get turnRouteRiskHelp =>
      'Una parada prevista podría dejar a una unidad al alcance del enemigo o incumplir una promesa de retirada. Selecciona una unidad para revisar su ruta en el mapa.';

  @override
  String turnRouteRiskStop(String city, int turn, int due) {
    return '$city · parada prevista en el turno $turn · límite de retirada en el turno $due';
  }

  @override
  String turnRouteRiskDestination(String city, int turn, int due) {
    return '$city · llegada al destino en el turno $turn · límite de retirada en el turno $due';
  }

  @override
  String get endTurnWithdrawalHelp =>
      'Mantén a las unidades a más de 2 casillas de estas ciudades para no perjudicar las relaciones. Selecciona una unidad para verla en el mapa.';

  @override
  String get endTurnAnyway => 'Terminar de todos modos';

  @override
  String get endTurnPlannedStop => 'Parada prevista';

  @override
  String get empireWithdrawalRisk => 'Promesa en riesgo';

  @override
  String get empireWithdrawalRule =>
      'A partir del turno indicado, mantén todas tus unidades a más de 2 casillas de las ciudades de la otra parte. Solo se muestran avisos para ciudades visibles.';

  @override
  String get empireWithdrawalClear =>
      'No hay unidades cerca de las ciudades visibles cubiertas por una promesa.';

  @override
  String get empirePromiseActive => 'En vigor';

  @override
  String get empireByPartner => 'Por socio';

  @override
  String get empireExposure => 'Al alcance del enemigo';

  @override
  String get empireExposureHint =>
      'Estas casillas están al alcance de las unidades enemigas visibles. Selecciona una ciudad o unidad para verla en el mapa.';

  @override
  String get empireTreasuryNegative => 'Tesoro en déficit';

  @override
  String get empireTreasuryRisk => 'Déficit previsto en 3 turnos o menos';

  @override
  String get empireResourceShortage => 'Escasez de recursos';

  @override
  String get empireStatsTitle => 'Estado del imperio';

  @override
  String get empireStatsSubtitle =>
      'Una lectura rápida de preparación, composición y crecimiento urbano';

  @override
  String get empireStatsReadinessTitle => 'Preparación de unidades';

  @override
  String get empireStatsUnitCompositionTitle => 'Composición de unidades';

  @override
  String get empireStatsCityComparisonTitle => 'Comparación de ciudades';

  @override
  String get empireStatsOrders => 'Con órdenes';

  @override
  String get empireStatsNoMovement => 'Sin movimiento';

  @override
  String get empireStatsAveragePopulation => 'Pob. media';

  @override
  String get empireStatsTotalBuildings => 'Edificios';

  @override
  String get empireStatsStoredArtifacts => 'Artefactos';

  @override
  String get empireStatsTerritory => 'Territorio';

  @override
  String get empireStatsCitiesProducing => 'Producción';

  @override
  String get empireStatsOther => 'Otro';

  @override
  String get empireStatsEmptyUnits => 'No hay unidades que analizar';

  @override
  String get empireStatsEmptyCities => 'No hay ciudades que analizar';

  @override
  String get empireStatsMetricPopulation => 'Pob.';

  @override
  String get empireStatsMetricProduction => 'Prod.';

  @override
  String get empireStatsMetricFood => 'Alimento';

  @override
  String get empireStatsMetricGold => 'Oro';

  @override
  String get empireUnitsEmptyTitle => 'Sin unidades';

  @override
  String get empireUnitsEmptyBody =>
      'Las nuevas unidades aparecerán aquí tras la producción de ciudad o el reclutamiento por evento.';

  @override
  String get empireCitiesEmptyTitle => 'Sin ciudades';

  @override
  String get empireCitiesEmptyBody =>
      'Funda tu primera ciudad con un colono para desbloquear producción, ciencia y fronteras del imperio.';

  @override
  String get empireShowUnitTooltip => 'Mostrar unidad en el mapa';

  @override
  String get empireShowCityTooltip => 'Mostrar ciudad en el mapa';

  @override
  String get empireNoFoodDeposit => 'Sin aumento de reservas';

  @override
  String get empireChooseProduction => 'Elegir producción';

  @override
  String get empireCityGrowth => 'Crecimiento (alimentos/turno)';

  @override
  String get empireSearchUnits => 'Buscar por nombre o tipo';

  @override
  String get empireNoMatchingUnits => 'No se encontraron unidades';

  @override
  String get empireAllUnits => 'Todas las unidades';

  @override
  String get empireUnitStatus => 'Estado de la unidad';

  @override
  String get empireGoldSources => 'Ingresos y gastos';

  @override
  String get empireRoadNetwork => 'Red de carreteras';

  @override
  String empireRoadBenefit(int gold, int supply) {
    return '+$gold de oro/turno · +$supply de suministro';
  }

  @override
  String get empireRoadIsolated => 'Sin conexión';

  @override
  String empireRoadBlockades(int count) {
    return 'Bloqueos · $count';
  }

  @override
  String empireRoadFocus(int col, int row) {
    return 'Ver bloqueo en $col, $row';
  }

  @override
  String get empireRoadLegend =>
      'Une tus ciudades con tus propias carreteras. Las líneas doradas indican la red y las barras rojas los bloqueos enemigos. Cada ciudad recibe una sola bonificación. El suministro se muestra antes de aplicar el límite del mapa.';

  @override
  String get empireGoldBalance => 'Oro por turno';

  @override
  String get empireReviewCities => 'Ciudades por revisar';

  @override
  String get empireNoCityIssues => 'No hay ciudades por revisar.';

  @override
  String get empireNoProductionOutput => 'Sin producción por turno';

  @override
  String get empireGoldNet => 'Saldo neto';

  @override
  String get empireStabilityResearch =>
      'Investigaciones que mejoran la estabilidad';

  @override
  String get empireStabilityTruce => 'Negociar una tregua';

  @override
  String get empireStabilityCityChoice =>
      'Elige una ciudad para ver qué puedes construir.';

  @override
  String get empireStabilityApplied =>
      'Estabilidad aplicada a los rendimientos actuales de las ciudades';

  @override
  String get empireStabilityAdvice => 'Cómo mantener la estabilidad';

  @override
  String get empireStabilityForecast => 'Previsión de estabilidad';

  @override
  String empireStabilityEffect(String band) {
    String _temp0 = intl.Intl.selectLogic(band, {
      'content': 'Con este nivel, cada ciudad almacenaría más comida.',
      'stable': 'Este nivel no altera el rendimiento de las ciudades.',
      'strained':
          'Con este nivel, las ciudades ganarían menos oro y dejarían de almacenar comida.',
      'unrest':
          'Con este nivel, las ciudades ganarían menos oro, producirían menos y dejarían de almacenar comida.',
      'other':
          'Se desconoce el efecto de este nivel en el rendimiento de las ciudades.',
    });
    return '$_temp0';
  }

  @override
  String empireStabilityHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'war':
          'Considera una tregua. El desgaste de guerra disminuye cuando terminan todas las guerras.',
      'peace':
          'En tiempos de paz, el desgaste de guerra disminuye automáticamente cada turno.',
      'frontier':
          'Funda ciudades cerca de la ciudad central. Mantén unido el territorio de cada ciudad.',
      'conqueredCities':
          'Las ciudades conquistadas cuestan más estabilidad. Refuerza el orden antes de la próxima conquista.',
      'empireSize':
          'Cada ciudad adicional cuesta estabilidad. Desarrolla tus ciudades antes de expandirte.',
      'population':
          'Las grandes ciudades cuestan estabilidad. Construye edificios que refuercen el orden.',
      'hegemonyPressure':
          'Controlas gran parte del territorio. Aplaza la expansión.',
      'relativeStanding':
          'Una cuota de territorio superior a la media reduce la estabilidad. Refuerza el orden para compensarlo.',
      'buildings': 'Si es posible, construye un ayuntamiento o un monumento.',
      'luxuries':
          'Ocupa una casilla con un nuevo tipo de bien de lujo. Cada tipo solo cuenta una vez.',
      'research': 'Comprueba si puedes investigar Derecho o Administración.',
      'other': 'Comprueba qué reduce más la estabilidad.',
    });
    return '$_temp0';
  }

  @override
  String get empireSearchCities => 'Buscar ciudad';

  @override
  String get empireNoMatchingCities => 'No se encontraron ciudades';

  @override
  String get empireSortAscending => 'Orden ascendente';

  @override
  String get empireSortDescending => 'Orden descendente';

  @override
  String empireText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Cargando el resumen del imperio',
      'failed': 'No se pudo cargar el resumen del imperio.',
      'ready': 'Listas',
      'population': 'Población',
      'science': 'Ciencia',
      'defense': 'Defensa',
      'producing': 'Produciendo',
      'idle': 'Inactiva',
      'readyUnits': 'Unidades listas',
      'idleCities': 'Ciudades sin producción',
      'fortified': 'Fortificación',
      'autoExploring': 'Exploración automática',
      'autoWorking': 'Trabajo automático',
      'building': 'Construcción',
      'working': 'Trabajo en la casilla',
      'enRoute': 'En camino',
      'founding': 'Fundación de ciudad',
      'excavating': 'Excavación',
      'other': 'Imperio',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Historial de relaciones',
      'loading': 'Cargando historial de relaciones',
      'retry': 'Reintentar',
      'empty': 'No hay cambios registrados.',
      'earlier': 'Cambios anteriores',
      'changes': 'Mostrar cambios',
      'score': 'Puntuación',
      'other': 'Historial de relaciones',
    });
    return '$_temp0';
  }

  @override
  String diplomacyScoreReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'manual': 'Ajuste registrado',
      'unitAttack': 'Ataque a una unidad',
      'cityAttack': 'Ataque a una ciudad',
      'declarationOfWar': 'Declaración de guerra',
      'warmongerPenalty': 'Penalización por belicismo',
      'proposalAccepted': 'Propuesta aceptada',
      'proposalRejected': 'Propuesta rechazada',
      'messageResponse': 'Respuesta a un mensaje',
      'commonEnemyCooperation': 'Cooperación contra un enemigo común',
      'goldGift': 'Regalo de oro',
      'promiseBroken': 'Promesa incumplida',
      'other': 'Ajuste registrado',
    });
    return '$_temp0';
  }

  @override
  String diplomacyHistoryEntry(int turn, int delta, int score) {
    return 'Turno $turn · cambio $delta · puntuación $score';
  }

  @override
  String diplomacyHistoryTurns(int first, int last) {
    return 'Turnos $first–$last';
  }

  @override
  String diplomacyNoticeText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Solicitud diplomática',
      'minimize': 'Minimizar',
      'later': 'Más tarde',
      'expired': 'Plazo de respuesta cerrado',
      'other': 'Solicitud diplomática',
    });
    return '$_temp0';
  }

  @override
  String diplomacyNoticeCount(int count) {
    return 'Diplomacia ($count)';
  }

  @override
  String diplomacyEventText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Noticias diplomáticas',
      'contact': 'Has establecido contacto con esta civilización.',
      'accepted': 'Propuesta aceptada',
      'rejected': 'Propuesta rechazada',
      'expired': 'Propuesta caducada',
      'promiseBroken': 'Promesa incumplida',
      'close': 'Cerrar',
      'truceExpired': 'Tregua caducada',
      'other': 'Noticias diplomáticas',
    });
    return '$_temp0';
  }

  @override
  String diplomacyPromiseDue(int turn) {
    return 'Plazo de la promesa: turno $turn';
  }

  @override
  String diplomacyObservedTurn(int turn) {
    return 'Recibido: turno $turn';
  }

  @override
  String victoryGuidanceText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'goal': 'Tu próximo objetivo',
      'threat': 'Presión territorial',
      'other': 'Tu próximo objetivo',
    });
    return '$_temp0';
  }

  @override
  String victoryGuidanceGoal(String goal, int remaining) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'none': 'No hay un objetivo de victoria activo.',
      'conquest': 'Elimina a los adversarios restantes.',
      'expandTerritory':
          'Casillas transitables adicionales que controlar: $remaining.',
      'holdTerritory': 'Turnos consecutivos de control restantes: $remaining.',
      'collectArtifacts':
          'Tipos distintos de artefactos adicionales que almacenar: $remaining.',
      'holdArtifacts':
          'Turnos consecutivos restantes para mantener la colección: $remaining.',
      'awaitScore': 'Turnos hasta la resolución por puntos: $remaining.',
      'ready': 'Se han cumplido el umbral y la duración de control.',
      'other': 'No hay un objetivo de victoria activo.',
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
          '$player se acerca al umbral de control. Casillas que faltan: $hexes.',
      'holding':
          '$player mantiene el umbral de control. Rompe su control antes de $turns turnos.',
      'imminent':
          '$player amenaza con una victoria por dominación inminente. Turnos de control restantes: $turns.',
      'other':
          '$player se acerca al umbral de control. Casillas que faltan: $hexes.',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeOfferText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'loading': 'Cargando ofertas comerciales',
      'retry': 'Reintentar',
      'war': 'El comercio no está disponible durante la guerra.',
      'noPurchases': 'No hay recursos disponibles para comprar.',
      'noExchanges': 'No hay intercambios de recursos disponibles.',
      'exchange': 'Intercambio de recursos',
      'other': 'Intercambio de recursos',
    });
    return '$_temp0';
  }

  @override
  String resourceTradeExchangePair(String offered, String requested) {
    return 'Ofrecer $offered por $requested';
  }

  @override
  String resourceTradeUnavailable(String resourceName) {
    return 'Este socio no ofrece $resourceName en este momento. Elige otro socio u otro recurso.';
  }

  @override
  String resourceTradeGoldLimit(int gold) {
    return 'Pago máximo: $gold de oro por turno';
  }

  @override
  String firstTurnGuideTitle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection': 'Tu selección',
      'resources': 'Recursos y objetivos',
      'menu': 'Menú del juego',
      'orders': 'Órdenes de unidades',
      'research': 'Investigación',
      'city': 'Ciudades y producción',
      'nextAction': 'Siguiente acción',
      'endTurn': 'Terminar tu turno',
      'other': 'Tu selección',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideBody(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'selection':
          'Selecciona una unidad o ciudad para ver sus acciones. Mantén pulsada una casilla o usa Inspeccionar para elegir entre sus unidades, ciudad y terreno.',
      'resources':
          'Abre un recurso de la barra superior para consultar su desglose. El panel de objetivos muestra las condiciones de victoria y tu progreso actual.',
      'menu':
          'En el menú de arriba a la izquierda puedes guardar una partida local y acceder a la diplomacia, las capas del mapa y los ajustes. Los iconos de la izquierda abren los objetivos, la investigación y tu imperio.',
      'orders':
          'Elige una casilla para ver la ruta. Vuelve a elegirla o confirma el movimiento para avanzar. Para cerrar la vista previa, pulsa Cancelar o Esc.',
      'research':
          'Abre la investigación para consultar tecnologías, requisitos y recomendaciones. Elige una tecnología disponible cuando haga falta una decisión.',
      'city':
          'Selecciona una de tus ciudades para consultar su economía y producción. Revisa los proyectos disponibles y sus costes antes de confirmar.',
      'nextAction':
          'Usa el botón de turno para pasar a la siguiente unidad, ciudad o investigación pendiente. Elige el contador para ver todas las acciones pendientes.',
      'endTurn':
          'Cuando estés listo, usa el botón de turno. Termina tu turno o envía las órdenes para su resolución simultánea. El botón de ayuda vuelve a abrir esta guía.',
      'other':
          'Selecciona una de tus unidades o ciudades. El panel de selección muestra sus detalles y las acciones disponibles.',
    });
    return '$_temp0';
  }

  @override
  String firstTurnGuideText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'restore': 'Abrir la guía del primer turno',
      'minimize': 'Minimizar la guía',
      'previous': 'Anterior',
      'next': 'Siguiente',
      'done': 'Finalizar',
      'skip': 'Omitir la guía',
      'disable': 'Desactivar la guía',
      'other': 'Abrir la guía del primer turno',
    });
    return '$_temp0';
  }

  @override
  String activityText(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'road': 'Carretera',
      'title': 'Registro de actividad',
      'close': 'Cerrar registro',
      'loading': 'Cargando actividad…',
      'failed': 'No se pudo cargar la actividad.',
      'empty': 'No hay actividad registrada en esta categoría.',
      'earlier': 'Actividad anterior',
      'all': 'Todo',
      'combat': 'Combate',
      'city': 'Ciudades',
      'diplomacy': 'Diplomacia',
      'technology': 'Tecnología',
      'artifactExcavationStarted': 'Excavación iniciada',
      'artifactCarried': 'Artefacto recogido',
      'artifactStored': 'Artefacto depositado',
      'other': 'Otros',
      'timeline': 'Actividad por turno',
      'details': 'Detalles',
      'focus': 'Mostrar ubicación registrada',
      'truncated': 'Solo se conserva la actividad más reciente.',
      'partial':
          'La actividad anterior no está disponible en esta partida guardada.',
      'production': 'Producción reembolsada',
      'delta': 'Cambio de relación',
      'score': 'Puntuación de relación',
      'expires': 'Caduca en el turno',
      'net': 'Balance de estabilidad',
      'holdTurns': 'Turnos mantenidos',
      'requiredHoldTurns': 'Turnos necesarios',
      'victoryPoints': 'Puntos de victoria',
      'goldPerTurn': 'Oro por turno',
      'controlPercent': 'Control del territorio (%)',
      'requiredControlPercent': 'Control necesario (%)',
      'unknownPlayer': 'Participante desconocido',
      'accepted': 'Aceptado',
      'rejected': 'Rechazado',
      'combatResolved': 'Combate resuelto',
      'unitKilled': 'Unidad derrotada',
      'unitRetreated': 'Unidad retirada',
      'cityFounded': 'Ciudad fundada',
      'cityBuiltBuilding': 'Edificio terminado',
      'cityProducedUnit': 'Unidad producida',
      'cityBuiltWonder': 'Maravilla terminada',
      'wonderProductionRefunded': 'Producción de maravilla reembolsada',
      'cityClaimedHex': 'Ciudad ampliada',
      'cityCaptured': 'Ciudad capturada',
      'cityDestroyed': 'Ciudad destruida',
      'workerCompletedJob': 'Trabajo del obrero terminado',
      'technologyResearched': 'Tecnología descubierta',
      'diplomaticScoreChanged': 'Relaciones diplomáticas cambiadas',
      'diplomaticProposalSent': 'Propuesta diplomática enviada',
      'diplomaticProposalResponded': 'Propuesta diplomática respondida',
      'diplomaticProposalExpired': 'Propuesta diplomática caducada',
      'diplomaticMessageSent': 'Mensaje diplomático enviado',
      'diplomaticMessageResponded': 'Mensaje diplomático respondido',
      'diplomaticPromiseBroken': 'Promesa diplomática incumplida',
      'diplomaticRelationChanged': 'Estado diplomático cambiado',
      'stabilityBandChanged': 'Estabilidad cambiada',
      'mapObjectiveSecured': 'Objetivo del mapa asegurado',
      'dominationThresholdReached': 'Umbral de dominación alcanzado',
      'matchEnded': 'Partida terminada',
      'allPlayersSubmitted': 'Todos los turnos enviados',
      'playerTimedOut': 'Tiempo del turno agotado',
      'playerKicked': 'Participante expulsado',
      'playerResigned': 'Participante retirado',
    });
    return '$_temp0';
  }

  @override
  String activityTurn(int turn) {
    return 'Turno $turn';
  }

  @override
  String lobbyFlow(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'quickplay': 'Partida rápida',
      'publicBrowse': 'Explorar partidas públicas',
      'publicHost': 'Crear partida pública',
      'privateHost': 'Crear partida privada',
      'privateJoin': 'Unirse a una partida privada',
      'other': 'Partida rápida',
    });
    return '$_temp0';
  }

  @override
  String lobbyCopy(String message) {
    String _temp0 = intl.Intl.selectLogic(message, {
      'modeLabel': 'Modo multijugador',
      'name': 'Nombre de la partida',
      'publicEmpty': 'No hay partidas públicas disponibles.',
      'publicTitle': 'Partidas públicas',
      'more': 'Más partidas',
      'code': 'Código de invitación',
      'joinPrivate': 'Unirse con invitación',
      'copy': 'Copiar invitación',
      'copied': 'Invitación copiada.',
      'copyFailed': 'No se pudo copiar la invitación.',
      'inviteIntro': 'Comparte este código con tus amigos.',
      'quickWait':
          'Esperando jugadores. La partida comienza automáticamente cuando todos estén conectados.',
      'quickJoin': 'Buscar partida',
      'quickPreferred':
          'Se elegirá tu civilización preferida si está disponible.',
      'unnamed': 'Partida pública',
      'privateDenied':
          'La invitación no es válida o esta sala ya no está disponible.',
      'full': 'La sala está llena. Actualiza la lista.',
      'other': 'Partidas públicas',
    });
    return '$_temp0';
  }

  @override
  String lobbySeatCount(int occupied, int total) {
    return '$occupied / $total jugadores';
  }

  @override
  String get onlineReferenceHelp =>
      'Referencia en línea: inicia sesión con la misma cuenta y servidor para continuar o ver la repetición.';

  @override
  String get onlineReferenceCompleted =>
      'La referencia de la partida en línea está lista.';

  @override
  String get onlineReferenceAuthenticationRequired =>
      'Inicia sesión con la cuenta y el servidor correspondientes antes de importar esta referencia.';

  @override
  String get turnActionButtonLabel => 'Acción';

  @override
  String get endTurnButtonLabel => 'Terminar turno';

  @override
  String get waitingTurnButtonLabel => 'Esperando';

  @override
  String get waitingForPlayersTooltip => 'Esperando a otros jugadores';

  @override
  String submitTurnTooltip(int turn) {
    return 'Enviar preparación en el turno $turn';
  }

  @override
  String endTurnTooltip(int turn) {
    return 'Terminar turno $turn';
  }

  @override
  String get nextActionTooltip => 'Ir a la siguiente acción';

  @override
  String nextActionWithCountTooltip(int count) {
    return 'Ir a la siguiente acción ($count restantes)';
  }

  @override
  String get turnActionListTooltip => 'Elige una acción de la lista';

  @override
  String get turnActionUnitKind => 'Unidad';

  @override
  String get turnActionCityProductionKind => 'Ciudad';

  @override
  String get turnActionResearchKind => 'Investigación';

  @override
  String turnActionCityProductionLabel(String cityName) {
    return 'producción de $cityName';
  }

  @override
  String get turnActionResearchLabel => 'Elegir investigación';

  @override
  String get turnWorkLoadingTooltip => 'Cargando acciones del turno';

  @override
  String get bottomToolbarResolvingTurn => 'Resolviendo turno';

  @override
  String get armyTitle => 'Ejército';

  @override
  String get armyEmpty => 'Este ejército no tiene tropas.';

  @override
  String get armyUndisclosed =>
      'La composición del ejército no se ha revelado.';

  @override
  String get armyUnknownTroop => 'Tropa desconocida';

  @override
  String get armyClose => 'Volver a la unidad';

  @override
  String armyDetachTroop(String troop) {
    return 'Separar: $troop';
  }

  @override
  String armyTroopCount(String troop, String count) {
    return '$troop: $count';
  }

  @override
  String merchantText(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'routeTitle': 'Ruta comercial',
      'travelTitle': 'Viajar a una ciudad',
      'routeInstruction':
          'Elige la ciudad de destino en el mapa o abajo. El mercader regresa automáticamente a la ciudad inicial tras llegar.',
      'travelInstruction':
          'Elige la ciudad de destino en el mapa o abajo. Este viaje termina en su centro.',
      'cancelRoute': 'Cancelar selección de ruta',
      'cancelTravel': 'Cancelar selección de viaje',
      'empty': 'No hay ciudades de destino accesibles.',
      'cancelRouteOrder': 'Cancelar ruta comercial',
      'cancelTravelOrder': 'Cancelar viaje actual',
      'sortName': 'Nombre de la ciudad',
      'sortTime': 'Tiempo de viaje',
      'sortCost': 'Coste de movimiento',
      'other': 'Mercader',
    });
    return '$_temp0';
  }

  @override
  String merchantAvailabilityReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'working': 'Esta unidad está trabajando.',
      'fortified': 'Cancela primero la fortificación.',
      'routeConflict': 'Cancela primero la ruta comercial actual.',
      'merchantNotInCity': 'Inicia la ruta en el centro de una ciudad propia.',
      'noDestination': 'No hay otra ciudad de destino.',
      'noPath': 'No hay camino a una ciudad de destino.',
      'matchFinished': 'La partida ha terminado.',
      'turnPlayerNotActive': 'Espera tu turno.',
      'stateRevisionOverflow': 'Esta acción no está disponible.',
      'other': 'Esta acción no está disponible.',
    });
    return '$_temp0';
  }

  @override
  String merchantDestinationCost(String points) {
    return '$points puntos de movimiento';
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
      other: '$turns turnos',
      one: '1 turno',
    );
    return '$_temp0';
  }

  @override
  String get diplomacyIncomingProposalTitle => 'Nueva propuesta';

  @override
  String get diplomacyIncomingMessageTitle => 'Nuevo despacho';

  @override
  String diplomacyIncomingFrom(String playerName) {
    return 'De: $playerName';
  }

  @override
  String get diplomacyEncounterEyebrow => 'Civilización encontrada';

  @override
  String diplomacyEncounterBody(String civilizationName) {
    return 'La civilización de $civilizationName ha aparecido en el horizonte. Un nuevo vecino, rival o futuro aliado forma ahora parte de tu mundo.';
  }

  @override
  String get diplomacyNoticeOk => 'OK';

  @override
  String get diplomacyHideEncounters => 'Ocultar encuentros en esta partida';

  @override
  String diplomacyEncounterLeader(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'poland': 'Casimiro III el Grande',
      'ukraine': 'Yaroslav el Sabio',
      'germany': 'Otto von Bismarck',
      'france': 'Napoleón Bonaparte',
      'unitedKingdom': 'Reina Victoria',
      'italy': 'Julio César',
      'spain': 'Isabel I',
      'netherlands': 'Guillermo de Orange',
      'sweden': 'Gustavo Adolfo',
      'russia': 'Catalina la Grande',
      'unitedStates': 'Abraham Lincoln',
      'canada': 'Wilfrid Laurier',
      'china': 'Qin Shi Huang',
      'korea': 'Sejong el Grande',
      'japan': 'Tokugawa Ieyasu',
      'portugal': 'Enrique el Navegante',
      'india': 'Ashoka',
      'brazil': 'Pedro II',
      'indonesia': 'Gajah Mada',
      'mexico': 'Benito Juárez',
      'turkey': 'Solimán el Magnífico',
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
      'truce': 'Propuesta de tregua',
      'friendship': 'Propuesta de amistad',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String diplomacyDispatchBody(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'troopsNearCities':
          'Hay demasiadas tropas posicionadas cerca de mis ciudades.',
      'citiesTooClose':
          'Estás fundando ciudades demasiado cerca de mis fronteras.',
      'blockedRoutes': 'Tus unidades están bloqueando mis rutas.',
      'withdrawScouts':
          'Retira a tus exploradores de mi territorio, por favor.',
      'avoidEscalation':
          'Nuestras civilizaciones deberían evitar una mayor escalada.',
      'commonEnemy': 'Un enemigo común nos amenaza a ambos.',
      'expansionProvocation': 'Tu expansión se considera una provocación.',
      'peacefulPraise':
          'Valoramos las relaciones pacíficas entre nuestros pueblos.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String turnCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turnos',
      one: '1 turno',
      zero: '0 turnos',
    );
    return '$_temp0';
  }

  @override
  String get commonReady => 'Listo';

  @override
  String get turnEtaNoProgress => 'sin progreso';

  @override
  String get technologyUnlockEffect => 'Efecto';

  @override
  String get technologyButtonResearched => 'INVESTIGADA';

  @override
  String get technologyButtonActive => 'ACTIVA';

  @override
  String get technologyButtonResearch => 'INVESTIGAR';

  @override
  String get technologyButtonLocked => 'BLOQUEADA';

  @override
  String get technologyTreeTitle => 'ÁRBOL TECNOLÓGICO';

  @override
  String get technologyRecommendationsTitle => 'Investigación recomendada';

  @override
  String technologyShowTreeCountAction(int count) {
    return 'Mostrar árbol ($count)';
  }

  @override
  String get technologyRecommendationReasonSection => 'Por qué ahora';

  @override
  String get technologyFullTreeTitle => 'Árbol tecnológico completo';

  @override
  String get technologyRecommendationsBackAction => 'Recomendaciones';

  @override
  String get technologyPrerequisitesNone => 'Ninguno';

  @override
  String get technologyStateCompleted => 'Completada';

  @override
  String get technologyStateInProgress => 'En progreso';

  @override
  String get technologyStateAvailable => 'Disponible';

  @override
  String get technologyDetailsUnlocks => 'Desbloquea';

  @override
  String get technologyUnlockFieldImprovementCategory => 'Mejora de casilla';

  @override
  String technologyBlockedBy(String technology) {
    return 'Bloqueada por: $technology';
  }

  @override
  String requirementTechnologyName(String technology) {
    return 'Requiere: $technology';
  }

  @override
  String get productionCategoryBuilding => 'Edificio';

  @override
  String get productionCategoryUnit => 'Unidad';

  @override
  String get productionCategoryWonder => 'Maravilla';

  @override
  String get technologyUnlocksNone => 'Sin desbloqueos directos';

  @override
  String get objectivesMenuClosePrefix => 'Cerrar objetivos';

  @override
  String get objectivesMenuOpenPrefix => 'Objetivos';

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
      other: '$count objetivos',
      one: '1 objetivo',
    );
    return '$_temp0';
  }

  @override
  String get objectivesMenuBadgeScore => 'PTS';

  @override
  String get objectivesMenuBadgeDomination => 'DOM';

  @override
  String get objectivesMenuDescriptorDomination => 'dominación';

  @override
  String get objectivesMenuDescriptorDominationThreat =>
      'amenaza de dominación';

  @override
  String get objectivesMenuDescriptorScoreLead => 'defensa del liderazgo';

  @override
  String get objectivesMenuDescriptorScorePressure => 'presión de puntuación';

  @override
  String get objectivesMenuDescriptorActiveObjective => 'objetivo activo';

  @override
  String get objectivesPanelTitle => 'OBJETIVOS';

  @override
  String get objectiveMicroTooltipLabel => 'Por qué';

  @override
  String get objectiveOverviewGuidanceLabel => 'OBJETIVO ACTIVO';

  @override
  String get objectiveOverviewStrategicLabel => 'URGENTE';

  @override
  String get objectiveOverviewScoreCatchUpLabel => 'PRESIÓN DE PUNTUACIÓN';

  @override
  String get objectiveOverviewScoreProtectLabel => 'DEFENDER LIDERAZGO';

  @override
  String get objectiveOverviewDominationHoldLabel => 'DOMINACIÓN';

  @override
  String get objectiveOverviewDominationThreatLabel => 'AMENAZA DE DOMINACIÓN';

  @override
  String objectiveOverviewTitleLabel(String title) {
    return 'Prioridad principal: $title';
  }

  @override
  String objectiveOverviewProgressLabel(String progress) {
    return 'Progreso $progress';
  }

  @override
  String get objectivePhaseFoundation => 'Fundación';

  @override
  String get objectivePhaseExpansion => 'Expansión';

  @override
  String get objectivePhasePressure => 'Presión';

  @override
  String get objectivePhaseEndgame => 'Final de partida';

  @override
  String objectiveBenefit(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch': '+ ritmo de ciencia',
      'foundCapital': '+ base de producción',
      'exploreNearby': '+ mejores decisiones',
      'queueWorker': '+ desarrollo del terreno',
      'improveFirstHex': '+ economía más fuerte',
      'foundSecondCity': '+ escala de imperio',
      'buildFirstBuilding': '+ ventaja urbana duradera',
      'improveThreeHexes': '+ ingresos estables',
      'foundThirdCity': '+ escala de mapa',
      'exploreRegion': '+ plan estratégico',
      'buildCombatForce': '+ seguridad fronteriza',
      'raiseStability': '+ crecimiento constante',
      'holdDomination': '+ victoria de mapa',
      'breakDominationHold': '+ cuenta atrás detenida',
      'holdScoreLead': '+ victoria por límite de puntuación',
      'overtakeScoreLeader': '+ opción de victoria por puntuación',
      'secureMapObjective': '+ recompensas del objetivo',
      'breakMapObjectiveHold': '+ objetivo negado',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String objectiveExplanation(String task) {
    String _temp0 = intl.Intl.selectLogic(task, {
      'chooseResearch':
          'La investigación orienta cada turno siguiente hacia una ruta de desarrollo concreta.',
      'foundCapital':
          'La capital desbloquea producción, crecimiento y alcance territorial.',
      'exploreNearby':
          'La exploración temprana ayuda a elegir sitios de ciudad y evitar movimientos a ciegas.',
      'queueWorker':
          'Un trabajador convierte buenas casillas en crecimiento estable de recursos.',
      'improveFirstHex':
          'La primera mejora muestra qué parte de la economía de la ciudad debería crecer más rápido.',
      'foundSecondCity':
          'Una segunda ciudad aumenta el ritmo de producción sin depender de una sola capital.',
      'buildFirstBuilding':
          'Los edificios permanecen en la ciudad y escalan durante muchos turnos.',
      'improveThreeHexes':
          'Tres mejoras crean una base estable para ejércitos, investigación o expansión.',
      'foundThirdCity':
          'Una tercera ciudad te da un segundo frente de desarrollo y más decisiones cada turno.',
      'exploreRegion':
          'Un mapa más amplio revela rivales, recursos estratégicos y fronteras seguras.',
      'buildCombatForce':
          'Una pantalla constante protege colonos, trabajadores y ciudades desarrolladas.',
      'raiseStability':
          'Los imperios tensionados y en descontento pierden crecimiento de las ciudades y parte de sus rendimientos hasta recuperar la estabilidad.',
      'holdDomination':
          'La dominación termina la partida antes del límite de puntuación si mantienes el porcentaje de mapa requerido durante turnos consecutivos.',
      'breakDominationHold':
          'Si un rival cae por debajo del umbral de control, sus turnos de mantenimiento se reinician a cero.',
      'holdScoreLead':
          'El límite de puntuación decide la partida cuando se supera el límite de turnos, así que la ventaja de puntos debe durar hasta el final.',
      'overtakeScoreLeader':
          'Construye ciudades, población, tecnologías, unidades y mejoras; si las puntuaciones empatan, el límite de puntuación acaba en empate.',
      'secureMapObjective':
          'Los objetivos del mapa usan marcadores triangulares y conceden puntos de victoria u oro solo tras control consecutivo.',
      'breakMapObjectiveHold':
          'Mover una fuerza propia al objetivo disputa el control y reinicia el progreso rival.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get objectiveChooseResearchTitle => 'Elegir investigación';

  @override
  String get objectiveChooseResearchHint =>
      'Define tu dirección de desarrollo antes de que termine el primer turno.';

  @override
  String get objectiveFoundCapitalTitle => 'Funda tu primera ciudad';

  @override
  String get objectiveFoundCapitalHint =>
      'Tu colono debería convertir pronto buen terreno en una capital.';

  @override
  String get objectiveExploreNearbyTitle => 'Explora las tierras cercanas';

  @override
  String get objectiveExploreNearbyHint =>
      'Tu guerrero debería revelar recursos cercanos y sitios de ciudad.';

  @override
  String get objectiveQueueWorkerTitle => 'Poner un trabajador en cola';

  @override
  String get objectiveQueueWorkerHint =>
      'Un trabajador convierte alimento y producción del mapa en una ventaja real.';

  @override
  String get objectiveImproveFirstHexTitle => 'Mejora tu primera casilla';

  @override
  String get objectiveImproveFirstHexHint =>
      'La primera mejora debería apoyar alimento, producción u oro.';

  @override
  String get objectiveFoundSecondCityTitle => 'Funda una segunda ciudad';

  @override
  String get objectiveFoundSecondCityHint =>
      'Un segundo asentamiento abre la expansión sin llenar el mapa de unidades.';

  @override
  String get objectiveBuildFirstBuildingTitle => 'Construye tu primer edificio';

  @override
  String get objectiveBuildFirstBuildingHint =>
      'El primer edificio debería fortalecer alimento, producción u oro.';

  @override
  String get objectiveImproveThreeHexesTitle => 'Mejora tres casillas';

  @override
  String get objectiveImproveThreeHexesHint =>
      'Varias mejoras convierten un campamento inicial en una economía.';

  @override
  String get objectiveFoundThirdCityTitle => 'Funda una tercera ciudad';

  @override
  String get objectiveFoundThirdCityHint =>
      'Un tercer asentamiento crea un verdadero imperio y una segunda dirección de expansión.';

  @override
  String get objectiveExploreRegionTitle => 'Explora la región';

  @override
  String get objectiveExploreRegionHint =>
      'Un mapa más amplio revela recursos, rivales y lugares que merece la pena defender.';

  @override
  String get objectiveBuildCombatForceTitle => 'Forma una fuerza defensiva';

  @override
  String get objectiveBuildCombatForceHint =>
      'Varias tropas te permiten proteger la expansión y presionar a los rivales.';

  @override
  String get objectiveRaiseStabilityTitle => 'Restaura la estabilidad';

  @override
  String get objectiveRaiseStabilityHint =>
      'Tu imperio está tensionado. Añade edificios de orden, conecta lujos o consolídate antes de caer en el descontento.';

  @override
  String get objectiveHoldDominationTitle => 'Mantén la dominación';

  @override
  String get objectiveHoldDominationHint =>
      'Estás por encima del umbral del mapa. Mantén el control hasta que termine la cuenta atrás.';

  @override
  String get objectiveBreakDominationHoldTitle =>
      'Rompe la dominación de un rival';

  @override
  String get objectiveBreakDominationHoldHint =>
      'Un rival está por encima del umbral del mapa. Toma territorio antes de que mantenga el objetivo.';

  @override
  String get objectiveHoldScoreLeadTitle => 'Mantén el liderazgo';

  @override
  String get objectiveHoldScoreLeadHint =>
      'El límite de turnos está cerca. Protege tu puntuación y evita perder tu ventaja en los turnos finales.';

  @override
  String get objectiveOvertakeScoreLeaderTitle =>
      'Alcanza al líder en puntuación';

  @override
  String get objectiveOvertakeScoreLeaderHint =>
      'El límite de turnos está cerca. Necesitas crecimiento rápido de puntuación o un líder más débil.';

  @override
  String get objectiveSecureMapObjectiveTitle => 'Asegura el objetivo del mapa';

  @override
  String get objectiveSecureMapObjectiveHint =>
      'Mantén una unidad en esta casilla o contrólala con una ciudad durante los turnos necesarios.';

  @override
  String get objectiveBreakMapObjectiveHoldTitle =>
      'Interrumpe el control rival';

  @override
  String get objectiveBreakMapObjectiveHoldHint =>
      'Entra en la casilla marcada antes de que tu rival obtenga la recompensa.';

  @override
  String get helpPopupsTitle => 'Consejos';

  @override
  String get autoTurnHintTitle => 'Terminar turnos automáticamente';

  @override
  String get autoTurnHintBody =>
      'La finalización automática de turnos envía el turno cuando no quedan acciones importantes. Puedes controlar la finalización automática de acciones por separado en las opciones del mapa.';

  @override
  String get autoTurnHintEnableAction => 'Activar';

  @override
  String get autoTurnHintDisableAction => 'Desactivar';

  @override
  String get autoTurnHintStatusOn => 'Activado';

  @override
  String get autoTurnHintStatusOff => 'Desactivado';

  @override
  String get autoTurnHintMinimizedSubtitle =>
      'Conmutador rápido para el flujo de turnos automático.';

  @override
  String get firstTurnTutorialPopupTitle => 'Tutorial';

  @override
  String get firstTurnTutorialPopupSubtitle => 'Guía del primer turno';

  @override
  String researchImprovementName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'farm': 'Granja',
      'riverFarm': 'Granja fluvial',
      'mine': 'Mina',
      'lumberMill': 'Aserradero',
      'pasture': 'Pasto',
      'camp': 'Campamento',
      'quarry': 'Cantera',
      'fishingBoats': 'Barcos pesqueros',
      'orchard': 'Huerto',
      'plantation': 'Plantación',
      'vineyard': 'Viñedo',
      'tradingPost': 'Puesto comercial',
      'prospectorCamp': 'Campamento de prospección',
      'horseRanch': 'Rancho de caballos',
      'pearlDivers': 'Buzos de perlas',
      'coalShaft': 'Pozo de carbón',
      'oilWell': 'Pozo petrolífero',
      'bauxiteMine': 'Mina de bauxita',
      'uraniumMine': 'Mina de uranio',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get modeBannerMoveTargetingTitle => 'Modo de movimiento';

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
    return '$production prod./turno';
  }

  @override
  String get productionButtonLocked => 'BLOQUEADA';

  @override
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep) {
    return '-$upkeep oro/turno';
  }

  @override
  String combatModifierSource(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'terrain': 'terreno',
      'fortification': 'fortificación',
      'technology': 'tecnología',
      'counter': 'tipo de rival',
      'troopComposition': 'composición de las tropas',
      'veterancy': 'experiencia',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get combatPreviewAdvantageTitle => '¿Por qué esta previsión?';

  @override
  String get combatPreviewNoSourcesLine =>
      'No se aplican modificadores: las estadísticas base de la unidad y el resultado de combate deciden esta previsión.';

  @override
  String unitDetailsMovementPerTurn(String movement) {
    return '$movement casillas/turno';
  }

  @override
  String get modeBannerWorkerImproveTileInstruction =>
      'Abre el panel del trabajador desde la barra inferior. Elige una mejora para esta casilla y confirma la construcción.';

  @override
  String get modeBannerAttackTargetingTitle => 'Ataque';

  @override
  String get technologyEraFoundation => 'Fundación';

  @override
  String get technologyEraSettlement => 'Asentamiento';

  @override
  String get technologyEraExpansion => 'Expansión';

  @override
  String get technologyEraSpecialization => 'Especialización';

  @override
  String get technologyEraIndustry => 'Industria';

  @override
  String get technologyEraStrategy => 'Estrategia';

  @override
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  ) {
    return '+$production producción por cada recurso controlado: $resource';
  }

  @override
  String technologyEffectGlobalGoldMultiplier(String percent) {
    return '+$percent oro en la economía urbana';
  }

  @override
  String technologyEffectCityDefenseBonus(int amount) {
    return '+$amount defensa de ciudad';
  }

  @override
  String technologyEffectArmyProductionMultiplier(String percent) {
    return '+$percent producción de unidades en ciudades';
  }

  @override
  String technologyEffectArmyStrengthMultiplier(String percent) {
    return '+$percent fuerza del ejército';
  }

  @override
  String technologyEffectMaxControlledHexesBonus(int amount) {
    return '+$amount territorio máximo de ciudad';
  }

  @override
  String technologyEffectCityScienceBonus(int amount) {
    return '+$amount ciencia por ciudad';
  }

  @override
  String technologyBoostConditionHasImprovement(String improvement) {
    return 'Tener $improvement';
  }

  @override
  String technologyBoostConditionControlsResource(String resource) {
    return 'Controlar $resource';
  }

  @override
  String technologyResourceName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'wheat': 'trigo',
      'fish': 'pescado',
      'deer': 'ciervos',
      'sheep': 'ovejas',
      'rice': 'arroz',
      'cow': 'ganado',
      'apple': 'manzanas',
      'banana': 'bananas',
      'citrus': 'cítricos',
      'gold': 'oro',
      'silver': 'plata',
      'gems': 'gemas',
      'silk': 'seda',
      'spices': 'especias',
      'cotton': 'algodón',
      'grapes': 'uvas',
      'ivory': 'marfil',
      'pearls': 'perlas',
      'coffee': 'café',
      'cocoa': 'cacao',
      'tobacco': 'tabaco',
      'sugar': 'azúcar',
      'iron': 'hierro',
      'coal': 'carbón',
      'oil': 'petróleo',
      'aluminium': 'aluminio',
      'uranium': 'uranio',
      'horses': 'caballos',
      'marble': 'mármol',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  ) {
    return 'Tener ${count}x $improvement';
  }

  @override
  String technologyBoostConditionControlsAnyResource(String resources) {
    return 'Controlar: $resources';
  }

  @override
  String technologyEffectAttackBonus(String value) {
    return '$value ataque';
  }

  @override
  String technologyEffectDefenseBonus(String value) {
    return '$value defensa';
  }

  @override
  String get technologyEffectNoArmyStatsBonus =>
      'Sin bonificación de estadísticas de ejército';

  @override
  String technologyEffectArmyStatsBonus(String parts) {
    return '$parts para ejércitos';
  }

  @override
  String get technologyDetailsBoosts => 'Impulsos';

  @override
  String get technologyDetailsNoBoosts => 'Sin impulsos';

  @override
  String get technologyBoostActiveBest =>
      'El mejor impulso disponible está activo.';

  @override
  String technologyBoostLine(String condition, String discount) {
    return '$condition (-$discount coste)';
  }

  @override
  String get firstTurnMovementTip =>
      'Elige una casilla para planear el movimiento.';
}
