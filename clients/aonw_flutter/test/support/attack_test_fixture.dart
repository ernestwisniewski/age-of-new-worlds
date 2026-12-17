import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';

import 'map_test_fixture.dart';

UnitActionOptionsView attackTestOptions({
  String unitId = 'preview-commander',
  SessionStampView? stamp,
  bool supportsAttack = true,
  bool canStart = true,
  CombatRejectionCodeView? rejection,
  bool hasCancelableOrder = false,
  ActiveUnitOrderView? activeOrder,
  List<UnitAttackTargetView>? targets,
}) => UnitActionOptionsView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  canFortify: true,
  canSkip: true,
  canCancel: hasCancelableOrder,
  canHeal: false,
  activeOrders: [?activeOrder],
  movementUnitsPerPoint: 2,
  movementUnits: 12,
  maximumMovementUnits: 12,
  hasCancelableOrder: hasCancelableOrder,
  attack: UnitAttackOptionsView(
    supportsAttack: supportsAttack,
    canStartTargeting: canStart,
    rejectionCode: rejection,
    targets: targets ?? [attackTestTarget()],
  ),
);

UnitAttackTargetView attackTestTarget({
  MapHexCoordinate coordinate = const (col: 1, row: 0),
  CombatTargetKindView kind = CombatTargetKindView.unit,
  String id = 'defender',
}) => UnitAttackTargetView(
  coordinate: coordinate,
  target: CombatTargetView(kind: kind, id: id),
);

CombatPreviewView attackTestPreview({
  SessionStampView? stamp,
  CombatTargetKindView kind = CombatTargetKindView.unit,
  String targetId = 'defender',
}) {
  final value = testCombatPreviewView();
  return CombatPreviewView(
    stamp: stamp ?? value.stamp,
    attackerUnitId: value.attackerUnitId,
    defenderCoordinate: value.defenderCoordinate,
    target: CombatTargetView(kind: kind, id: targetId),
    distance: value.distance,
    attacker: value.attacker,
    defender: value.defender,
    outgoingDamageMin: value.outgoingDamageMin,
    outgoingDamageMax: value.outgoingDamageMax,
    retaliationDamageMin: value.retaliationDamageMin,
    retaliationDamageMax: value.retaliationDamageMax,
  );
}
