import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../combat/infrastructure/combat_target_view_mapper.dart';
import '../../combat/read_model/combat_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_attack_options_view.dart';

final class UnitAttackOptionsViewMapper {
  const UnitAttackOptionsViewMapper();

  UnitAttackOptionsView options(
    AonwUnitAttackOptions wire, {
    required MapView map,
    required PlayerMapView player,
  }) {
    final rejection = wire.rejectionCode;
    if (wire.canStartTargeting != (rejection == null) ||
        (wire.canStartTargeting && !wire.supportsAttack) ||
        !_attackBlockers.contains(rejection) ||
        (!wire.canStartTargeting && wire.targets.isNotEmpty)) {
      throw const FormatException('Inconsistent unit attack availability.');
    }
    final targets = <UnitAttackTargetView>[];
    final coordinates = <MapHexCoordinate>{};
    for (final target in wire.targets) {
      final coordinate = (
        col: target.coordinate.col,
        row: target.coordinate.row,
      );
      if (!coordinates.add(coordinate)) {
        throw const FormatException('Duplicate unit attack target.');
      }
      targets.add(
        UnitAttackTargetView(
          coordinate: coordinate,
          target: const CombatTargetViewMapper().target(
            target.target,
            map: map,
            player: player,
            coordinate: coordinate,
          ),
        ),
      );
    }
    return UnitAttackOptionsView(
      supportsAttack: wire.supportsAttack,
      canStartTargeting: wire.canStartTargeting,
      rejectionCode: rejection == null
          ? null
          : CombatRejectionCodeView.values.byName(rejection.name),
      targets: targets,
    );
  }
}

const _attackBlockers = <AonwCommandRejectionCode?>{
  null,
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.stateRevisionOverflow,
  AonwCommandRejectionCode.attackerNotControlled,
  AonwCommandRejectionCode.attackerUnavailable,
  AonwCommandRejectionCode.attackerExhausted,
  AonwCommandRejectionCode.attackerOutOfBounds,
  AonwCommandRejectionCode.attackerCannotAttack,
  AonwCommandRejectionCode.unitDefinitionMissing,
};
