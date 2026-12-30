import '../../research/read_model/research_view.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_command_frame_view.dart';
import '../read_model/map_reference_bundle.dart';
import '../read_model/map_view.dart';
import '../read_model/map_view_mode.dart';
import '../read_model/player_map_view.dart';
import 'map_action_palette_view.dart';
import 'map_feedback_labels.dart';
import 'map_route_review.dart';

final class MapRenderSnapshot {
  const MapRenderSnapshot({
    required this.map,
    required this.interaction,
    required this.reference,
    required this.player,
    this.hiddenMapResources = const {},
    this.actionPalette,
    this.routeReview,
    this.showSupply = false,
    this.feedbackLabels = const MapFeedbackLabels.empty(),
    this.commandFrame,
    this.effectEpoch = 0,
  });

  final MapView map;
  final MapInteractionState interaction;
  final MapReferenceBundle reference;
  final PlayerMapView player;
  final Set<MapResource> hiddenMapResources;
  final MapActionPaletteView? actionPalette;
  final MapRouteReview? routeReview;
  final bool showSupply;
  final MapFeedbackLabels feedbackLabels;
  final MapCommandFrameView? commandFrame;
  final int effectEpoch;

  MapViewMode get effectiveViewMode => interaction.viewMode.effectiveFor(
    hasReference: reference.pages.isNotEmpty,
  );
}

/// Authored deposits are in the packaged map even when their resource is
/// unknown. Generated deposits have already been filtered by the engine.
Set<MapResource> hiddenMapResourcesFor(
  PlayerMapView player,
  ResearchOptionsView? catalog,
) {
  final stamp = player.stamp;
  if (catalog != null &&
      catalog.playerId == player.actorPlayerId &&
      catalog.stamp.revision == stamp.revision &&
      catalog.stamp.stateDigest == stamp.stateDigest &&
      catalog.stamp.mapHash == stamp.mapHash &&
      catalog.stamp.rulesetHash == stamp.rulesetHash) {
    return catalog.unrevealedResources;
  }

  // Never reuse another recipient's unlocks during a load or handoff.
  return {
    for (final balance in player.economy.strategicResourceInventory.balances)
      balance.resource,
  };
}
