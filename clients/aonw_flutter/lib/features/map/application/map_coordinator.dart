import 'dart:async';

import '../../activity/application/activity_workflow.dart';
import '../../activity/read_model/activity_history_view.dart';
import '../../artifacts/application/artifact_state.dart';
import '../../artifacts/application/artifact_workflow.dart';
import '../../artifacts/read_model/artifact_view.dart';
import '../../cities/application/city_state.dart';
import '../../cities/application/city_workflow.dart';
import '../../cities/read_model/city_view.dart';
import '../../combat/application/combat_preview_identity.dart';
import '../../combat/application/combat_workflow.dart';
import '../../combat/read_model/combat_view.dart';
import '../../diplomacy/application/diplomacy_history_workflow.dart';
import '../../diplomacy/application/diplomacy_workflow.dart';
import '../../diplomacy/application/resource_trade_offers_workflow.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../empire/application/empire_overview_workflow.dart';
import '../../local_game/application/local_ai_turn_state.dart';
import '../../local_game/application/local_game_catalog.dart';
import '../../local_game/application/local_game_session_port.dart';
import '../../local_game/application/local_handoff_state.dart';
import '../../logistics/application/unit_logistics_options_freshness.dart';
import '../../logistics/application/unit_logistics_session_port.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../logistics/application/unit_logistics_workflow.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
import '../../multiplayer/application/online_archive_port.dart';
import '../../production/application/production_state.dart';
import '../../production/application/production_workflow.dart';
import '../../production/read_model/production_view.dart';
import '../../replay/application/replay_capture.dart';
import '../../research/application/research_state.dart';
import '../../research/application/research_workflow.dart';
import '../../research/read_model/research_view.dart';
import '../../save_game/application/local_save_state.dart';
import '../../save_game/application/local_save_store.dart';
import '../../save_game/application/local_save_summary.dart';
import '../../save_game/application/local_save_transfer.dart';
import '../../save_game/application/local_save_workflow.dart';
import '../../save_game/application/online_save_transfer_workflow.dart';
import '../../turns/application/automatic_turn_policy.dart';
import '../../turns/application/pending_turn_navigation.dart';
import '../../turns/application/turn_action_state.dart';
import '../../turns/application/turn_session_port.dart';
import '../../turns/application/turn_workflow.dart';
import '../../turns/read_model/pending_turn_actions_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';
import '../../unit_actions/application/action_deck_state.dart';
import '../../unit_actions/application/active_order_cancellation_intent.dart';
import '../../unit_actions/application/unit_action_command_runner.dart';
import '../../unit_actions/application/unit_action_intent.dart';
import '../../unit_actions/application/unit_action_options_workflow.dart';
import '../../unit_actions/application/unit_action_toolbar_ownership.dart';
import '../../unit_actions/read_model/unit_action_options_view.dart';
import '../../unit_actions/read_model/unit_action_view.dart';
import '../../workers/application/worker_state.dart';
import '../../workers/application/worker_workflow.dart';
import '../../workers/read_model/worker_view.dart';
import '../read_model/map_command_frame_view.dart';
import '../read_model/map_scene.dart';
import '../read_model/map_view.dart';
import '../read_model/map_view_mode.dart';
import '../read_model/movement_view.dart';
import '../read_model/pending_action_view.dart';
import '../read_model/player_map_view.dart';
import 'attack_selection_intent.dart';
import 'city_planning_session_port.dart';
import 'client_session_identity.dart';
import 'game_session_capabilities.dart';
import 'game_session_state.dart';
import 'hex_inspection_state.dart';
import 'hex_inspection_workflow.dart';
import 'map_interaction_state.dart';
import 'map_session_port.dart';
import 'movement_command_runner.dart';
import 'network_game_session_port.dart';
import 'unit_action_workflow.dart';

part 'map_coordinator_actions.dart';
part 'map_coordinator_attack_targeting.dart';
part 'map_coordinator_autosave.dart';
part 'map_coordinator_cancellation.dart';
part 'map_coordinator_city_inspection.dart';
part 'map_coordinator_combat_freshness.dart';
part 'map_coordinator_inspection.dart';
part 'map_coordinator_object_inspection.dart';
part 'map_coordinator_local_save.dart';
part 'map_coordinator_local_turns.dart';
part 'map_coordinator_merchant_order.dart';
part 'map_coordinator_merchant_selection.dart';
part 'map_coordinator_movement.dart';
part 'map_coordinator_network.dart';
part 'map_coordinator_production_inspection.dart';
part 'map_coordinator_route_change.dart';
part 'map_coordinator_selection.dart';
part 'map_coordinator_supply_recovery.dart';
part 'map_coordinator_targeting.dart';
part 'map_coordinator_turn_navigation.dart';
part 'map_coordinator_turn_primary.dart';
part 'map_coordinator_turn_work.dart';
part 'map_coordinator_view_mode.dart';
part 'map_coordinator_viewer.dart';
part 'map_coordinator_unit_action_options.dart';
part 'map_coordinator_unit_action_intents.dart';
part 'map_coordinator_unit_logistics_options.dart';
part 'map_coordinator_updates.dart';
part 'map_coordinator_withdrawal.dart';

typedef MapDiagnosticReporter =
    void Function(String code, Object error, StackTrace stackTrace);

final class MapCoordinator {
  Future<void> Function()? waitForCommandEffects;
  MapViewModeReader? readInitialMapViewMode;
  LocalAiRuntimeProfileView aiRuntimeProfile =
      LocalAiRuntimeProfileView.standard;
  MapCoordinator({
    required GameSessionCapabilities capabilities,
    LocalSaveStore? saveStore,
    LocalSaveTransferPort? saveTransfer,
    OnlineArchivePort? onlineArchive,
    ReplayCapture? replayCapture,
    this.assets = MapAssetPaths.starter,
    MapDiagnosticReporter? diagnosticReporter,
  }) : _session = capabilities.map,
       _movement = MovementCommandRunner(
         session: capabilities.movement,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _cities = CityWorkflow(
         session: capabilities.cities,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _logistics = UnitLogisticsWorkflow(
         session: capabilities.logistics,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _workers = WorkerWorkflow(
         session: capabilities.workers,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _production = ProductionWorkflow(
         session: capabilities.production,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _artifacts = ArtifactWorkflow(
         session: capabilities.artifacts,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _research = ResearchWorkflow(
         session: capabilities.research,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _diplomacy = DiplomacyWorkflow(
         session: capabilities.diplomacy,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _unitActions = _unitActionWorkflow(capabilities, diagnosticReporter),
       _turns = TurnWorkflow(
         session: capabilities.turns,
         diagnosticReporter: diagnosticReporter ?? _ignoreDiagnostic,
       ),
       _capabilities = capabilities,
       _saveWorkflow = _createSaveWorkflow(
         capabilities,
         saveStore,
         saveTransfer,
         onlineArchive,
         diagnosticReporter,
       ),
       _replayCapture = replayCapture,
       _diagnosticReporter = diagnosticReporter ?? _ignoreDiagnostic;

  late final PendingTurnNavigation _turnNavigation = PendingTurnNavigation(
    session: _capabilities.turns,
    readState: _turnNavigationState,
    readScope: _turnNavigationScope,
    focus: _focusTurnAction,
    endTurn: endTurn,
    onFailure: _turnNavigationFailure,
    onWork: _acceptTurnWork,
  );
  final MapSessionPort _session;
  late final ActivityWorkflow _activity = ActivityWorkflow(
    session: _capabilities.activity,
    diagnosticReporter: _diagnosticReporter,
  );
  late final EmpireOverviewWorkflow _empire = EmpireOverviewWorkflow(
    session: _capabilities.empire,
    diagnosticReporter: _diagnosticReporter,
  );
  late final HexInspectionWorkflow _hexInspection = HexInspectionWorkflow(
    session: _capabilities.hexInspection,
    diagnosticReporter: _diagnosticReporter,
  );
  LocalGameCatalogEntryView? _localGameEntry;
  LocalSaveSlotView? _localSaveSlot;
  ClientSessionIdentity? _clientSessionIdentity;
  ClientSessionIdentity? get clientSessionIdentity => _clientSessionIdentity;
  LocalMatchControlPlanView? _localControlPlan;
  final MovementCommandRunner _movement;
  late final CombatWorkflow _combat = CombatWorkflow(
    session: _capabilities.combat,
    diagnosticReporter: _diagnosticReporter,
    readScope: _unitActionOptionsScope,
  );
  final CityWorkflow _cities;
  final UnitLogisticsWorkflow _logistics;
  final WorkerWorkflow _workers;
  final ProductionWorkflow _production;
  final ArtifactWorkflow _artifacts;
  final ResearchWorkflow _research;
  final DiplomacyWorkflow _diplomacy;
  late final DiplomacyHistoryWorkflow _diplomacyHistory =
      DiplomacyHistoryWorkflow(
        session: _capabilities.diplomacy,
        diagnosticReporter: _diagnosticReporter,
      );

  late final ResourceTradeOffersWorkflow _resourceTradeOffers =
      ResourceTradeOffersWorkflow(
        session: _capabilities.diplomacy,
        diagnosticReporter: _diagnosticReporter,
      );

  final UnitActionWorkflow _unitActions;
  late final UnitActionOptionsWorkflow _unitActionOptions =
      UnitActionOptionsWorkflow(
        session: _capabilities.unitActions,
        diagnosticReporter: _diagnosticReporter,
      );
  final TurnWorkflow _turns;
  CityPlanningSessionPort get cityPlanningSession => _capabilities.cityPlanning;
  final GameSessionCapabilities _capabilities;
  final LocalSaveWorkflow _saveWorkflow;
  final ReplayCapture? _replayCapture;
  final MapDiagnosticReporter _diagnosticReporter;
  final MapAssetPaths assets;
  final StreamController<GameSessionState> _changes =
      StreamController<GameSessionState>.broadcast(sync: true);
  final StreamController<MapHexCoordinate?> _cursorChanges =
      StreamController<MapHexCoordinate?>.broadcast(sync: true);
  GameSessionState _state = const GameSessionLoading();
  MapHexCoordinate? _hovered;
  var _disposed = false;
  var _loadGeneration = 0;
  var _networkResync = 0;
  var _interactionGeneration = 0;
  int? _routeSearchGeneration;
  var _turnWorkRequestId = 0;

  bool get readOnly => _capabilities.readOnly;

  GameSessionState get state => _state;

  Stream<GameSessionState> get changes => _changes.stream;

  MapHexCoordinate? get hovered => _hovered;

  Stream<MapHexCoordinate?> get cursorChanges => _cursorChanges.stream;

  Future<void> load() async {
    await _openSession(
      () => _session.load(assets),
      localGameEntry: null,
      controlPlan: null,
    );
  }

  Future<bool> startLocalMatch(
    LocalGameCatalogEntryView entry,
    LocalMatchSetupView setup,
  ) {
    if (readOnly) return Future.value(false);
    _validateCatalogSetup(entry, setup);
    return _openSession(
      () {
        final localGame = _capabilities.localGame;
        if (localGame == null) {
          throw const LocalGameSessionException(
            code: 'local_game_unavailable',
            message: 'The local game session is unavailable.',
          );
        }
        return localGame.startLocalMatch(setup);
      },
      localGameEntry: entry,
      controlPlan: setup.controlPlan,
    );
  }

  Future<bool> _openSession(
    Future<MapScene> Function() open, {
    required LocalGameCatalogEntryView? localGameEntry,
    required LocalMatchControlPlanView? controlPlan,
    String? presentationRestoreKey,
  }) async {
    if (_disposed) return false;
    final generation = ++_loadGeneration;
    _interactionGeneration += 1;
    _setCursor(null);
    _setState(const GameSessionLoading());
    try {
      final opened = await _openPreferredScene(open, generation);
      if (opened == null) return false;
      _clientSessionIdentity = ClientSessionIdentity(
        restoreKey: presentationRestoreKey,
      );
      _localGameEntry = localGameEntry;
      _localSaveSlot = null;
      _localControlPlan = controlPlan;
      _setState(
        GameSessionReady.initial(opened.scene, viewMode: opened.viewMode),
      );
      return true;
    } on MapLoadException catch (error, stackTrace) {
      if (!_isCurrent(generation)) return false;
      final cause = error.diagnosticCause;
      if (cause != null) {
        _diagnosticReporter(
          error.code,
          cause,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      _setState(GameSessionFailure(code: _loadFailureCode(error.code)));
      return false;
    } on LocalGameSessionException catch (error, stackTrace) {
      if (!_isCurrent(generation)) return false;
      final cause = error.diagnosticCause;
      if (cause != null) {
        _diagnosticReporter(
          error.code,
          cause,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      _setState(
        const GameSessionFailure(code: MapLoadFailureViewCode.mapUnavailable),
      );
      return false;
    } on Object catch (error, stackTrace) {
      if (!_isCurrent(generation)) return false;
      _diagnosticReporter('unexpected_map_failure', error, stackTrace);
      _setState(
        const GameSessionFailure(code: MapLoadFailureViewCode.mapUnavailable),
      );
      return false;
    }
  }

  void hover(MapHexCoordinate? coordinate) {
    final current = _state;
    if (current is! GameSessionReady || current.localHandoff.blocksGameplay) {
      return;
    }
    final next = coordinate != null && current.scene.map.contains(coordinate)
        ? coordinate
        : null;
    _setCursor(next);
  }

  void select(MapHexCoordinate? coordinate, {String? preferredCityId}) {
    if (preferredCityId != null) {
      if (coordinate != null) {
        _selectCityById(preferredCityId, tappedAt: coordinate);
      }
      return;
    }
    unawaited(_select(coordinate));
  }

  void selectUnit(String unitId, {MapHexCoordinate? expectedCoordinate}) {
    unawaited(_selectUnitById(unitId, expectedCoordinate: expectedCoordinate));
  }

  void selectCity(String cityId) {
    _selectCityById(cityId);
  }

  void confirmMove() {
    unawaited(_confirmMove());
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _loadGeneration += 1;
    _interactionGeneration += 1;
    unawaited(_session.close());
    scheduleMicrotask(() {
      unawaited(_changes.close());
      unawaited(_cursorChanges.close());
    });
  }

  bool _isCurrent(int generation) =>
      !_disposed && generation == _loadGeneration;

  bool _gameplayActive() => !readOnly && _inspectionActive();

  bool _inspectionActive() {
    final current = _state;
    return current is GameSessionReady &&
        !(_capabilities.networkGame?.connection.blocksGameplay ?? false) &&
        (readOnly || !current.recipient.turnView.outcome.isTerminal) &&
        !current.localAiTurn.blocksGameplay &&
        !current.localHandoff.blocksGameplay &&
        !current.localSave.inFlight;
  }

  GameSessionReady? _currentInteraction(int generation) {
    if (_disposed || generation != _interactionGeneration) return null;
    final current = _state;
    return current is GameSessionReady ? current : null;
  }

  void _setState(GameSessionState value) => _publishState(value);

  void _setCursor(MapHexCoordinate? value) {
    if (_disposed || value == _hovered) return;
    _hovered = value;
    _cursorChanges.add(value);
  }
}

void _ignoreDiagnostic(String code, Object error, StackTrace stackTrace) {}

GameSessionReady _setMapViewModeState(
  GameSessionReady current,
  MapViewMode mode,
) => current.withInteraction(current.interaction.copyWith(viewMode: mode));

GameSessionReady _movementFailureState<T>(
  GameSessionReady current,
  MovementCommandCompletion<T> completion,
) {
  final player = completion.resyncedPlayer;
  final synchronized = player == null ? current : current.withRecipient(player);
  return synchronized.withInteraction(
    synchronized.interaction.copyWith(
      movementPending: false,
      movementError: completion.failure!,
    ),
  );
}

bool _interactionBusy(
  MapInteractionState interaction, {
  bool allowCityReads = false,
}) =>
    interaction.movementPending ||
    (interaction.combat?.commandPending ?? false) ||
    (interaction.combat?.loading ?? false) ||
    (interaction.city?.commandPending ?? false) ||
    (!allowCityReads && _cityReadsPending(interaction)) ||
    (interaction.actionDeck?.commandPending ?? false) ||
    (interaction.unitLogistics?.commandPending ?? false) ||
    (interaction.worker?.commandPending ?? false) ||
    (interaction.worker?.loading ?? false) ||
    (interaction.production?.commandPending ?? false) ||
    (interaction.artifact?.commandPending ?? false);

void _validateCatalogSetup(
  LocalGameCatalogEntryView entry,
  LocalMatchSetupView setup,
) {
  if (entry.assets.document != setup.assets.document ||
      entry.assets.bundleManifest != setup.assets.bundleManifest ||
      entry.assets.scenarioDocument != setup.assets.scenarioDocument ||
      entry.assets.actorPlayerId != setup.assets.actorPlayerId) {
    throw ArgumentError.value(
      setup.assets,
      'setup.assets',
      'must match the selected catalog entry',
    );
  }
  final participantIds = [
    for (final participant in setup.participants) participant.id,
  ];
  if (participantIds.length < 2 ||
      participantIds.length > entry.maximumPlayers ||
      !participantIds.every(entry.participantIds.contains)) {
    throw ArgumentError.value(
      participantIds,
      'setup.participants',
      'at least two participants must occupy seats on the selected map',
    );
  }
}

MapLoadFailureViewCode _loadFailureCode(String code) => switch (code) {
  'engine_adapter_unavailable' ||
  'engine_unavailable' => MapLoadFailureViewCode.adapterUnavailable,
  'engine_capability_mismatch' ||
  'invalid_map_protocol' => MapLoadFailureViewCode.incompatibleClient,
  'map_load_superseded' => MapLoadFailureViewCode.loadSuperseded,
  _ => MapLoadFailureViewCode.mapUnavailable,
};
