import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../activity/application/road_damage_inbox.dart';
import '../../activity/read_model/activity_history_view.dart';
import '../../artifacts/read_model/artifact_view.dart';
import '../../audio/application/game_audio_port.dart';
import '../../cities/application/city_state.dart';
import '../../cities/read_model/city_view.dart';
import '../../combat/read_model/combat_view.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../local_game/application/local_game_catalog.dart';
import '../../local_game/application/local_game_session_port.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
import '../../multiplayer/application/online_archive_port.dart';
import '../../onboarding/application/first_turn_guide_progress.dart';
import '../../onboarding/application/first_turn_guide_workflow.dart';
import '../../production/read_model/production_view.dart';
import '../../replay/application/replay_capture.dart';
import '../../research/read_model/research_view.dart';
import '../../save_game/application/local_save_state.dart';
import '../../save_game/application/local_save_store.dart';
import '../../save_game/application/local_save_summary.dart';
import '../../save_game/application/local_save_transfer.dart';
import '../../turns/application/automatic_turn_policy.dart';
import '../../turns/read_model/pending_turn_actions_view.dart';
import '../../unit_actions/application/active_order_cancellation_intent.dart';
import '../../unit_actions/application/unit_action_intent.dart';
import '../../unit_actions/read_model/unit_action_options_view.dart';
import '../../unit_actions/read_model/unit_action_view.dart';
import '../../workers/read_model/worker_view.dart';
import '../application/city_planning_session_port.dart';
import '../application/client_session_identity.dart';
import '../application/game_session_capabilities.dart';
import '../application/game_session_state.dart';
import '../application/map_coordinator.dart';
import '../application/map_session_port.dart';
import '../application/network_game_session_port.dart';
import '../read_model/map_command_frame_view.dart';
import '../read_model/map_scene.dart';
import '../read_model/map_view.dart';
import '../read_model/map_view_mode.dart';
import '../read_model/movement_view.dart';
import '../read_model/pending_action_view.dart';
import 'map_interaction_audio.dart';

export '../application/map_coordinator.dart'
    show RouteChangeOptions, SupplyRecoveryResult, WithdrawalRouteResult;

part 'map_presentation_inspections.dart';
part 'map_presentation_merchant_selection.dart';
part 'map_presentation_unit_action_intents.dart';

final class MapPresentationController extends ChangeNotifier {
  MapPresentationController({
    required GameSessionCapabilities capabilities,
    LocalSaveStore? saveStore,
    LocalSaveTransferPort? saveTransfer,
    OnlineArchivePort? onlineArchive,
    ReplayCapture? replayCapture,
    FirstTurnGuideStore? guideStore,
    MapAssetPaths assets = MapAssetPaths.starter,
    MapDiagnosticReporter diagnosticReporter = _reportMapDiagnostic,
  }) : this.fromCoordinator(
         MapCoordinator(
           capabilities: capabilities,
           saveStore: saveStore,
           saveTransfer: saveTransfer,
           onlineArchive: onlineArchive,
           replayCapture: replayCapture,
           assets: assets,
           diagnosticReporter: diagnosticReporter,
         ),
         networkGame: capabilities.networkGame,
         guideStore: guideStore,
       );

  MapPresentationController.viewer({
    required GameSessionCapabilities capabilities,
    required MapScene scene,
    MapCommandFrameView? commandFrame,
    MapViewMode viewMode = MapViewMode.graphic,
  }) : this.fromCoordinator(
         createViewerMapCoordinator(
           capabilities: capabilities,
           scene: scene,
           commandFrame: commandFrame,
           viewMode: viewMode,
         ),
       );

  MapPresentationController.fromCoordinator(
    this._coordinator, {
    NetworkGameSessionPort? networkGame,
    FirstTurnGuideStore? guideStore,
  }) : _networkGame = networkGame {
    _firstTurnGuide = guideStore == null
        ? null
        : FirstTurnGuideWorkflow(
            store: guideStore,
            onChanged: () {
              if (!_disposed) notifyListeners();
            },
            onFailure: (error, stackTrace) => _reportMapDiagnostic(
              'guide_preferences_failed',
              error,
              stackTrace,
            ),
          );
    _observeGuideSession();
    _interactionAudio = MapInteractionAudio(
      readState: () => state,
      play: (cue) => _interactionSoundSink?.call(cue),
    );
    _subscription = _coordinator.changes.listen((state) {
      _observeGuideSession();
      _observeRoadDamage(state);
      _interactionAudio.observe(state);
      notifyListeners();
    });
    _networkSubscription = networkGame?.connectionChanges.listen((connection) {
      if (connection.blocksGameplay) _interactionAudio.cancelPending();
      notifyListeners();
    });
    _cursor = ValueNotifier<MapHexCoordinate?>(_coordinator.hovered);
    _cursorSubscription = _coordinator.cursorChanges.listen((value) {
      _cursor.value = value;
    });
  }

  CityPlanningSessionPort get cityPlanningSession =>
      _coordinator.cityPlanningSession;
  late final FirstTurnGuideWorkflow? _firstTurnGuide;
  FirstTurnGuideWorkflow? get firstTurnGuide => _firstTurnGuide;
  void _observeGuideSession() {
    final identity = _coordinator.clientSessionIdentity;
    if (identity != null) unawaited(_firstTurnGuide?.observe(identity));
  }

  final MapCoordinator _coordinator;
  final roadDamageInbox = RoadDamageInbox();
  final NetworkGameSessionPort? _networkGame;
  late final StreamSubscription<GameSessionState> _subscription;
  StreamSubscription<NetworkGameConnectionView>? _networkSubscription;
  late final ValueNotifier<MapHexCoordinate?> _cursor;
  late final StreamSubscription<MapHexCoordinate?> _cursorSubscription;
  var _disposed = false;
  late final MapInteractionAudio _interactionAudio;
  void Function(GameSoundCue)? _interactionSoundSink;

  void bindInteractionSounds(void Function(GameSoundCue)? sink) {
    _interactionAudio.cancelPending();
    _interactionSoundSink = _disposed ? null : sink;
  }

  void silencePendingInteractionSounds() => _interactionAudio.cancelPending();

  void bindInitialMapViewMode(MapViewModeReader? read) {
    if (!_disposed) _coordinator.readInitialMapViewMode = read;
  }

  void configureAiRuntimeProfile(LocalAiRuntimeProfileView profile) {
    if (!_disposed) _coordinator.aiRuntimeProfile = profile;
  }

  bool get readOnly => _coordinator.readOnly;

  ClientSessionIdentity? get clientSessionIdentity =>
      _coordinator.clientSessionIdentity;

  GameSessionState get state => _coordinator.state;

  void bindCommandEffects(Future<void> Function()? wait) {
    _coordinator.waitForCommandEffects = wait;
  }

  int get networkResync => _coordinator.networkResync;

  NetworkGameConnectionView get networkConnection =>
      _networkGame?.connection ?? NetworkGameConnectionView.inactive;

  ValueListenable<MapHexCoordinate?> get cursor => _cursor;

  Future<void> load() => _coordinator.load();

  Future<bool> startLocalMatch(
    LocalGameCatalogEntryView entry,
    LocalMatchSetupView setup,
  ) => _coordinator.startLocalMatch(entry, setup);

  Future<bool> startNetworkMatch(NetworkMatchSetupView setup) =>
      _coordinator.startNetworkMatch(setup);

  Future<bool> reconnectNetworkMatch() => _coordinator.reconnectNetworkMatch();

  Future<bool> hasLocalSave() => _coordinator.hasLocalSave();

  Future<List<LocalSaveSummaryView>> listLocalSaves() =>
      _coordinator.listLocalSaves();

  bool get canTransferLocalSaves => _coordinator.canTransferLocalSaves;

  bool get canTransferOnlineSaves => _coordinator.canTransferOnlineSaves;
  Future<LocalSaveTransferResultView> exportOnlineSave(String matchId) =>
      _coordinator.exportOnlineSave(matchId);

  Future<LocalSaveTransferResultView> importLocalSave() =>
      _coordinator.importLocalSave();

  Future<LocalSaveTransferResultView> exportLocalSave(LocalSaveSlotView slot) =>
      _coordinator.exportLocalSave(slot);

  Future<LocalResumeResultView> resumeLocalGame(LocalSaveSlotView slot) =>
      _coordinator.resumeLocalGame(slot);

  Future<LocalResumeResultView> resumeLatestLocalGame() =>
      _coordinator.resumeLatestLocalGame();

  void saveLocalGame() => _coordinator.saveLocalGame();

  Future<bool> saveLocalGameAndWait() => _coordinator.saveLocalGameAndWait();

  void hover(MapHexCoordinate? coordinate) => _coordinator.hover(coordinate);

  void select(MapHexCoordinate? coordinate, {String? preferredCityId}) =>
      _interactionAudio.perform(
        MapInteractionAudioAction.selectHex,
        () => _coordinator.select(coordinate, preferredCityId: preferredCityId),
      );

  void selectUnit(String unitId, {MapHexCoordinate? expectedCoordinate}) =>
      _coordinator.selectUnit(unitId, expectedCoordinate: expectedCoordinate);

  void selectCity(String cityId) => _interactionAudio.perform(
    MapInteractionAudioAction.selectCity,
    () => _coordinator.selectCity(cityId),
  );

  bool get canConfirmMove => _coordinator.canConfirmMove;

  void confirmMove() => _coordinator.confirmMove();

  void cancelInteraction() => _coordinator.cancelInteraction();

  bool get canCancelInteraction => _coordinator.canCancelInteraction;

  bool get canToggleMoveTargeting => _coordinator.canToggleMoveTargeting;

  bool get canStartAttackTargeting => _coordinator.canStartAttackTargeting;

  bool get canConfirmCombat => _coordinator.canConfirmCombat;

  void startAttackTargeting() => _coordinator.startAttackTargeting();

  void cancelAttackTargeting() => _coordinator.cancelAttackTargeting();

  void toggleMoveTargeting() => _coordinator.toggleMoveTargeting();

  void moveMapCursor(MapHexCoordinate coordinate) =>
      _coordinator.moveMapCursor(coordinate);

  void executeUnitAction(UnitActionKindView action) =>
      _coordinator.executeUnitAction(action);

  void executeUnitLogistics(UnitLogisticsActionView action) =>
      _coordinator.executeUnitLogistics(action);

  void setWorkerActionsOpen(bool open) => _interactionAudio.perform(
    MapInteractionAudioAction.workerActions,
    () => _coordinator.setWorkerActionsOpen(open),
  );

  void previewWorkerImprovement(
    String unitId,
    FieldImprovementKind improvement,
  ) => _coordinator.previewWorkerImprovement(unitId, improvement);

  void executeWorkerAction(WorkerActionView action) =>
      _coordinator.executeWorkerAction(action);

  void inspectProduction(ProductionTargetView? target) =>
      _coordinator.inspectProduction(target);

  void setProductionCatalogOpen(bool open) =>
      _coordinator.setProductionCatalogOpen(open);

  void executeProductionAction(ProductionActionView action) =>
      _coordinator.executeProductionAction(action);

  void executeArtifactAction(ArtifactActionView action) =>
      _coordinator.executeArtifactAction(action);

  void cancelResearchSelection() => _coordinator.cancelResearchSelection();

  void selectTechnology(TechnologyIdView technology) =>
      _coordinator.selectTechnology(technology);

  void refreshResearch() => _coordinator.refreshResearch();

  void executeDiplomacyAction(DiplomacyActionView action) =>
      _coordinator.executeDiplomacyAction(action);

  void confirmCombat() => _coordinator.confirmCombat();

  void setCityConquestAction(CityConquestActionView action) =>
      _coordinator.setCityConquestAction(action);

  void inspectSelectedCity(String cityId) => _interactionAudio.perform(
    MapInteractionAudioAction.selectCity,
    () => _coordinator.inspectSelectedCity(cityId),
  );

  void openCityFounding() => _interactionAudio.perform(
    MapInteractionAudioAction.foundCity,
    _coordinator.openCityFounding,
  );

  void toggleCityFoundingHex(
    MapHexCoordinate coordinate, [
    CityState? expected,
  ]) => _coordinator.toggleCityFoundingHex(coordinate, expected);

  void cancelCityFounding([CityState? expected]) =>
      _coordinator.cancelCityFounding(expected);

  void confirmCityFounding([CityState? expected]) =>
      _coordinator.confirmCityFounding(expected);

  void startCityManagement(CityManagementMode mode) =>
      _interactionAudio.perform(
        MapInteractionAudioAction.manageCity,
        () => _coordinator.startCityManagement(mode),
      );

  void cancelCityManagement() => _coordinator.cancelCityManagement();

  void executeCityAction(CityActionView action) =>
      _coordinator.executeCityAction(action);

  Future<void> navigateTurnActions({
    required int step,
    PendingTurnActionView? target,
    bool endWhenEmpty = false,
    void Function()? onEndTurn,
    AutomaticTurnPolicyBuilder? automatic,
    required bool Function() inputAvailable,
    bool Function()? focusAvailable,
    void Function(MapHexCoordinate)? onFocus,
  }) => _coordinator.navigateTurnActions(
    step: step,
    target: target,
    endWhenEmpty: endWhenEmpty,
    onEndTurn: onEndTurn,
    automatic: automatic,
    inputAvailable: inputAvailable,
    focusAvailable: focusAvailable,
    onFocused: (action) {
      switch (action) {
        case PendingUnitTurnActionView(:final coordinate):
          onFocus?.call(coordinate);
        case PendingCityProductionTurnActionView(:final coordinate):
          _interactionSoundSink?.call(GameSoundCue.city);
          onFocus?.call(coordinate);
        case PendingResearchTurnActionView():
          break;
      }
    },
  );

  bool get hasPrimaryManualDecision => _coordinator.hasPrimaryManualDecision;

  void reopenTurnResearch() => _coordinator.reopenTurnResearch();

  void closeTurnResearch() => _coordinator.closeTurnResearch();

  void endTurn() => _coordinator.endTurn();

  void confirmLocalHandoff() => _coordinator.confirmLocalHandoff();

  void retryLocalHandoff() => _coordinator.retryLocalHandoff();

  void toggleMapViewMode() => _coordinator.toggleMapViewMode();

  void setMapViewMode(MapViewMode mode) => _coordinator.setMapViewMode(mode);

  void completeTurnPresentation() => _coordinator.completeTurnPresentation();

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _firstTurnGuide?.dispose();
    bindInteractionSounds(null);
    unawaited(_subscription.cancel());
    unawaited(_networkSubscription?.cancel());
    unawaited(_cursorSubscription.cancel());
    _cursor.dispose();
    _coordinator.dispose();
    super.dispose();
  }
}

extension MapPresentationMovePreviews on MapPresentationController {
  Future<RouteChangeOptions?> probeRouteChange(
    GameSessionReady expected,
    String unitId,
    List<MapHexCoordinate> targets,
    bool Function() active,
  ) => _coordinator.probeRouteChange(expected, unitId, targets, active);

  Future<bool> confirmRouteChange(
    RouteChangeOptions options, {
    RoutePlanView? route,
    String? cityId,
  }) => _coordinator.confirmRouteChange(options, route: route, cityId: cityId);

  Future<bool> previewReachableMove(
    GameSessionReady expected,
    MapHexCoordinate target,
  ) => _coordinator.previewReachableMove(expected, target);

  Future<WorkerOptionsView?> inspectBypass(
    GameSessionReady expected,
    String id,
    bool Function() active,
  ) => _coordinator.inspectBypass(expected, id, active);

  Future<bool> resolveBypass(
    GameSessionReady expected,
    String id,
    BypassReviewView? review, {
    required bool cancel,
    required RoadPlanView? alternative,
    required bool Function() active,
  }) => _coordinator.resolveBypass(
    expected,
    id,
    review,
    cancel: cancel,
    alternative: alternative,
    active: active,
  );

  Future<SupplyBypassResult?> findSupplyBypasses(
    GameSessionReady expected,
    bool Function() active,
    SupplyBypassResult? previous,
  ) => _coordinator.findSupplyBypasses(expected, active, previous);

  Future<bool> previewSupplyBypass(
    GameSessionReady expected,
    SupplyBypassChoice choice,
  ) => _coordinator.previewSupplyBypass(expected, choice);

  Future<SupplyRecoveryResult> previewSupplyRecovery(
    GameSessionReady expected, {
    bool Function()? active,
  }) => _coordinator.previewSupplyRecovery(expected, active: active);

  Future<WithdrawalRouteResult> previewWithdrawalRoute(
    GameSessionReady expected,
    List<MapHexCoordinate> targets,
    Comparator<RoutePlanView> compare,
  ) => _coordinator.previewWithdrawalRoute(expected, targets, compare);
}

void _reportMapDiagnostic(String code, Object error, StackTrace stackTrace) {
  debugPrintStack(
    label: 'Map diagnostic [$code]: $error',
    stackTrace: stackTrace,
  );
}
