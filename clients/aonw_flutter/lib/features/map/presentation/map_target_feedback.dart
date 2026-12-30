import '../../cities/application/city_state.dart';
import '../../cities/read_model/city_view.dart';
import '../../combat/application/combat_preview_identity.dart';
import '../../combat/application/combat_state.dart';
import '../../combat/read_model/combat_view.dart';
import '../../diplomacy/read_model/withdrawal_promises.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';
import '../../unit_actions/read_model/unit_attack_target_view.dart';
import '../../workers/application/worker_state.dart';
import '../../workers/read_model/worker_view.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';
import '../read_model/pending_action_view.dart';
import '../read_model/player_map_view.dart';
import '../read_model/visible_hostile_threats.dart';

part 'map_target_feedback_attack.dart';
part 'map_target_feedback_city.dart';
part 'map_target_feedback_merchant.dart';
part 'map_target_feedback_move.dart';
part 'map_target_feedback_unit.dart';

enum MapTargetFeedbackKind {
  inspect,
  move,
  attack,
  founding,
  expansion,
  workedHex,
  worker,
  trade,
}

/// Informational feedback never promises that a command is legal or that
/// clicking the map will execute it. Availability comes from current queries.
enum MapTargetFeedbackStatus {
  informational,
  available,
  selected,
  pending,
  blocked,
}

final class MapTargetFeedbackView {
  const MapTargetFeedbackView({
    required this.coordinate,
    required this.kind,
    required this.status,
    this.costUnits,
    this.turns,
  });

  final MapHexCoordinate coordinate;
  final MapTargetFeedbackKind kind;
  final MapTargetFeedbackStatus status;
  final int? costUnits;
  final int? turns;
}

/// Projects disclosed affordances only; it does not pathfind or evaluate rules.
/// With no pointer, the explicit preview stays visible for touch and keyboard.
MapTargetFeedbackView? projectMapTargetFeedback({
  required MapView map,
  required PlayerMapView player,
  required MapInteractionState interaction,
  MapHexCoordinate? cursor,
  MapHexCoordinate? inspectionCoordinate,
}) {
  if (inspectionCoordinate == null) {
    if (interaction.worker?.previewedRoad != null) return null;
    final suggestion = cursor == null
        ? _workerSuggestion(map, player, interaction)
        : null;
    if (suggestion != null) return suggestion;
  }
  final coordinate =
      inspectionCoordinate ?? cursor ?? _previewCoordinate(interaction);
  if (coordinate == null || !_disclosed(map, player, coordinate)) return null;
  final context = _TargetFeedbackContext(player, interaction, coordinate);
  if (inspectionCoordinate != null ||
      player.fog.visibilityAt(coordinate) == MapFogVisibilityView.discovered) {
    return context.feedback(MapTargetFeedbackKind.inspect);
  }
  return context.attackSelectionFeedback(map) ??
      context.cityFeedback() ??
      context.unitFeedback() ??
      context.feedback(MapTargetFeedbackKind.inspect);
}

MapHexCoordinate? _previewCoordinate(MapInteractionState interaction) {
  final city = interaction.city;
  if (city?.foundingOptions != null) return city!.foundingOptions!.center;
  if (city?.managementMode == CityManagementMode.expansion) {
    return city?.inspection?.expansion.preferredHex ?? interaction.selected;
  }
  final worker = interaction.worker;
  if (worker?.actionsOpen == true) return worker?.options?.coordinate;
  return interaction.combat?.defenderCoordinate ?? interaction.selected;
}

final class _TargetFeedbackContext {
  const _TargetFeedbackContext(this.player, this.interaction, this.coordinate);

  final PlayerMapView player;
  final MapInteractionState interaction;
  final MapHexCoordinate coordinate;

  bool current(SessionStampView stamp) => stamp.matches(player.stamp);

  MapTargetFeedbackView feedback(
    MapTargetFeedbackKind kind, {
    MapTargetFeedbackStatus status = MapTargetFeedbackStatus.informational,
    int? costUnits,
    int? turns,
  }) => MapTargetFeedbackView(
    coordinate: coordinate,
    kind: kind,
    status: status,
    costUnits: costUnits,
    turns: turns,
  );
}

bool _disclosed(
  MapView map,
  PlayerMapView player,
  MapHexCoordinate coordinate,
) =>
    map.contains(coordinate) &&
    player.fog.visibilityAt(coordinate) != MapFogVisibilityView.hidden;
