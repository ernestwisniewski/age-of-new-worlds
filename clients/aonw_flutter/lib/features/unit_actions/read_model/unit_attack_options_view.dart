import '../../combat/read_model/combat_view.dart';
import 'unit_attack_target_view.dart';

export 'unit_attack_target_view.dart';

final class UnitAttackOptionsView {
  UnitAttackOptionsView({
    required this.supportsAttack,
    required this.canStartTargeting,
    required this.rejectionCode,
    required List<UnitAttackTargetView> targets,
  }) : targets = List.unmodifiable(targets);

  const UnitAttackOptionsView.unavailable()
    : supportsAttack = false,
      canStartTargeting = false,
      rejectionCode = CombatRejectionCodeView.attackerCannotAttack,
      targets = const [];

  final bool supportsAttack;
  final bool canStartTargeting;
  final CombatRejectionCodeView? rejectionCode;
  final List<UnitAttackTargetView> targets;
}
