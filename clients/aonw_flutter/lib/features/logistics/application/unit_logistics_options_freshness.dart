import '../../map/read_model/player_map_view.dart';
import 'unit_logistics_state.dart';

bool unitLogisticsOptionsAreCurrent(
  UnitLogisticsState? state,
  PlayerMapView player,
  String unitId,
) {
  final options = state?.options;
  return state != null &&
      !state.loading &&
      !state.commandPending &&
      state.failure == null &&
      state.unitId == unitId &&
      options != null &&
      options.unitId == unitId &&
      player.controlledUnitById(unitId) != null &&
      (
            options.stamp.revision,
            options.stamp.stateDigest,
            options.stamp.mapHash,
            options.stamp.rulesetHash,
          ) ==
          (
            player.stamp.revision,
            player.stamp.stateDigest,
            player.stamp.mapHash,
            player.stamp.rulesetHash,
          );
}
