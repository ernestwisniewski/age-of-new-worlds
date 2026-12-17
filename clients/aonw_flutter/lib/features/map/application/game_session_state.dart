import '../../activity/application/activity_state.dart';
import '../../diplomacy/application/diplomacy_state.dart';
import '../../empire/application/empire_overview_state.dart';
import '../../local_game/application/local_ai_turn_state.dart';
import '../../local_game/application/local_handoff_state.dart';
import '../../research/application/research_state.dart';
import '../../save_game/application/local_save_state.dart';
import '../../turns/application/turn_action_state.dart';
import '../../turns/application/turn_presentation_queue.dart';
import '../read_model/map_command_frame_view.dart';
import '../read_model/map_scene.dart';
import '../read_model/map_view_mode.dart';
import '../read_model/pending_action_view.dart';
import '../read_model/player_map_view.dart';
import 'hex_inspection_state.dart';
import 'map_interaction_state.dart';

sealed class GameSessionState {
  const GameSessionState();
}

final class GameSessionLoading extends GameSessionState {
  const GameSessionLoading();
}

final class GameSessionReady extends GameSessionState {
  const GameSessionReady({
    required this.scene,
    required this.interaction,
    required this.turnPresentations,
    required this.turnAction,
    required this.research,
    required this.diplomacy,
    required this.localAiTurn,
    required this.localHandoff,
    required this.localSave,
    this.commandFrame,
    this.inspection,
    this.empireOverview,
    this.activity,
  });

  factory GameSessionReady.initial(
    MapScene scene, {
    MapViewMode viewMode = MapViewMode.graphic,
  }) => GameSessionReady(
    scene: scene,
    interaction: MapInteractionState(
      viewMode: viewMode,
      researchFocused:
          scene.player.pendingAction is PendingResearchSelectionView,
    ),
    turnPresentations: TurnPresentationQueue.start(scene.player.turn),
    turnAction: const TurnActionState(),
    research: ResearchState.loading(scene.player.stamp.revision),
    diplomacy: const DiplomacyState(),
    localAiTurn: const LocalAiTurnState.idle(),
    localHandoff: const LocalHandoffState.idle(),
    localSave: const LocalSaveState.idle(),
  );

  final HexInspectionState? inspection;
  final EmpireOverviewState? empireOverview;
  final ActivityState? activity;
  final MapScene scene;
  final MapInteractionState interaction;
  final TurnPresentationQueue turnPresentations;
  final TurnActionState turnAction;
  final ResearchState research;
  final DiplomacyState diplomacy;
  final LocalAiTurnState localAiTurn;
  final LocalHandoffState localHandoff;
  final LocalSaveState localSave;
  final MapCommandFrameView? commandFrame;

  PlayerMapView get recipient => scene.player;

  GameSessionReady withActivity(ActivityState? value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: turnAction,
    research: research,
    diplomacy: diplomacy,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    localSave: localSave,
    commandFrame: commandFrame,
    inspection: inspection,
    empireOverview: empireOverview,
    activity: value,
  );

  GameSessionReady withEmpireOverview(EmpireOverviewState? value) =>
      GameSessionReady(
        scene: scene,
        interaction: interaction,
        turnPresentations: turnPresentations,
        turnAction: turnAction,
        research: research,
        diplomacy: diplomacy,
        localAiTurn: localAiTurn,
        localHandoff: localHandoff,
        localSave: localSave,
        commandFrame: commandFrame,
        inspection: inspection,
        empireOverview: value,
        activity: activity,
      );

  GameSessionReady withInspection(HexInspectionState? value) =>
      GameSessionReady(
        scene: scene,
        interaction: interaction,
        turnPresentations: turnPresentations,
        turnAction: turnAction,
        research: research,
        diplomacy: diplomacy,
        localAiTurn: localAiTurn,
        localHandoff: localHandoff,
        localSave: localSave,
        commandFrame: commandFrame,
        inspection: value,
        empireOverview: empireOverview,
        activity: activity,
      );

  GameSessionReady withInteraction(MapInteractionState value) =>
      GameSessionReady(
        scene: scene,
        interaction: value,
        turnPresentations: turnPresentations,
        turnAction: turnAction,
        research: research,
        diplomacy: diplomacy,
        localAiTurn: localAiTurn,
        localHandoff: localHandoff,
        localSave: localSave,
        commandFrame: commandFrame,
        inspection: inspection,
        empireOverview: empireOverview,
        activity: activity,
      );

  GameSessionReady withRecipient(
    PlayerMapView value, {
    MapCommandFrameView? commandFrame,
  }) {
    final identityChanged =
        _recipientIdentity(value) != _recipientIdentity(recipient);
    return GameSessionReady(
      scene: scene.withPlayer(value),
      interaction: _recipientInteraction(value, identityChanged),
      turnPresentations: turnPresentations.observe(value.turn),
      turnAction: turnAction,
      research: identityChanged
          ? ResearchState.loading(value.stamp.revision)
          : research,
      diplomacy: identityChanged ? const DiplomacyState() : diplomacy,
      localAiTurn: localAiTurn,
      localHandoff: localHandoff,
      localSave: localSave,
      commandFrame: commandFrame,
      inspection: identityChanged ? null : inspection,
      empireOverview: identityChanged ? null : empireOverview,
      activity: identityChanged ? null : activity,
    );
  }

  MapInteractionState _recipientInteraction(
    PlayerMapView value,
    bool identityChanged,
  ) => identityChanged
      ? interaction.copyWith(
          clearCity:
              recipient.actorPlayerId != value.actorPlayerId ||
              (interaction.city?.cityId != null &&
                  value.controlledCityById(interaction.city!.cityId!) == null),
          city: interaction.city?.copyWith(
            clearInspection: true,
            loading: interaction.city?.cityId == null
                ? interaction.city?.loading
                : false,
          ),
          production: interaction.production?.invalidateInspection(
            clear:
                recipient.actorPlayerId != value.actorPlayerId ||
                value.controlledCityById(interaction.production!.cityId) ==
                    null,
          ),
          moveTargeting: false,
          researchFocused: _researchFocusFor(value),
          worker: interaction.worker?.copyWith(
            actionsOpen: false,
            clearPreview: true,
          ),
        )
      : interaction;

  // A new decision opens once. Updates to the same turn must respect a
  // local dismissal, even when a different command changed the revision.
  bool _researchFocusFor(PlayerMapView value) {
    if (value.pendingAction is! PendingResearchSelectionView) return false;
    return recipient.actorPlayerId != value.actorPlayerId ||
        recipient.turn != value.turn ||
        recipient.pendingAction is! PendingResearchSelectionView ||
        interaction.researchFocused;
  }

  GameSessionReady withTurnPresentations(TurnPresentationQueue value) =>
      GameSessionReady(
        scene: scene,
        interaction: interaction,
        turnPresentations: value,
        turnAction: turnAction,
        research: research,
        diplomacy: diplomacy,
        localAiTurn: localAiTurn,
        localHandoff: localHandoff,
        localSave: localSave,
        commandFrame: commandFrame,
        inspection: inspection,
        empireOverview: empireOverview,
        activity: activity,
      );

  GameSessionReady withTurnAction(TurnActionState value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: value,
    research: research,
    diplomacy: diplomacy,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    localSave: localSave,
    commandFrame: commandFrame,
    inspection: inspection,
    empireOverview: empireOverview,
    activity: activity,
  );

  GameSessionReady withResearch(ResearchState value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: turnAction,
    research: value,
    diplomacy: diplomacy,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    localSave: localSave,
    commandFrame: commandFrame,
    inspection: inspection,
    empireOverview: empireOverview,
    activity: activity,
  );

  GameSessionReady withDiplomacy(DiplomacyState value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: turnAction,
    research: research,
    diplomacy: value,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    localSave: localSave,
    commandFrame: commandFrame,
    inspection: inspection,
    empireOverview: empireOverview,
    activity: activity,
  );

  GameSessionReady withLocalAiTurn(LocalAiTurnState value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: turnAction,
    research: research,
    diplomacy: value.blocksGameplay
        ? diplomacy.withoutInspections()
        : diplomacy,
    localAiTurn: value,
    localHandoff: localHandoff,
    localSave: localSave,
    commandFrame: commandFrame,
    inspection: value.blocksGameplay ? null : inspection,
    empireOverview: value.blocksGameplay ? null : empireOverview,
    activity: value.blocksGameplay ? null : activity,
  );

  GameSessionReady withLocalHandoff(LocalHandoffState value) =>
      GameSessionReady(
        scene: scene,
        interaction: interaction,
        turnPresentations: turnPresentations,
        turnAction: turnAction,
        research: research,
        diplomacy: value.blocksGameplay
            ? diplomacy.withoutInspections()
            : diplomacy,
        localAiTurn: localAiTurn,
        localHandoff: value,
        localSave: localSave,
        commandFrame: commandFrame,
        inspection: value.blocksGameplay ? null : inspection,
        empireOverview: value.blocksGameplay ? null : empireOverview,
        activity: value.blocksGameplay ? null : activity,
      );

  GameSessionReady withLocalSave(LocalSaveState value) => GameSessionReady(
    scene: scene,
    interaction: interaction,
    turnPresentations: turnPresentations,
    turnAction: turnAction,
    research: research,
    diplomacy: diplomacy,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    localSave: value,
    commandFrame: commandFrame,
    inspection: inspection,
    empireOverview: empireOverview,
    activity: activity,
  );

  GameSessionReady completeTurnPresentation() =>
      withTurnPresentations(turnPresentations.completeActive());
}

enum MapLoadFailureViewCode {
  adapterUnavailable,
  incompatibleClient,
  loadSuperseded,
  mapUnavailable,
}

final class GameSessionFailure extends GameSessionState {
  const GameSessionFailure({required this.code});

  final MapLoadFailureViewCode code;
}

(String, int, String, String, String) _recipientIdentity(PlayerMapView value) =>
    (
      value.actorPlayerId,
      value.stamp.revision,
      value.stamp.stateDigest,
      value.stamp.mapHash,
      value.stamp.rulesetHash,
    );
