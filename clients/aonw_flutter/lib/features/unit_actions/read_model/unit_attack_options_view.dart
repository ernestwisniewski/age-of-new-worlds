import '../../combat/read_model/combat_view.dart';
import 'unit_attack_target_view.dart';

export 'unit_attack_target_view.dart';

final class UnitAttackOptionsView {
  UnitAttackOptionsView({
    required this.supportsAttack,
    required this.rejectionCode,
    required List<UnitAttackTargetView> targets,
  }) : targets = List.unmodifiable(targets);

  const UnitAttackOptionsView.unavailable()
    : supportsAttack = false,
      rejectionCode = CombatRejectionCodeView.attackerCannotAttack,
      targets = const [];

  final bool supportsAttack;
  final CombatRejectionCodeView? rejectionCode;
  final List<UnitAttackTargetView> targets;

  bool get canStartTargeting => supportsAttack && rejectionCode == null;
}
