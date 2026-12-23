import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_modal_action.dart';
import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';

final class CombatConfirmation extends StatelessWidget {
  const CombatConfirmation({
    required this.state,
    required this.onConfirm,
    this.enabled = true,
    this.dialogLabel,
    super.key,
  });

  final CombatState state;
  final VoidCallback onConfirm;
  final bool enabled;
  final String? dialogLabel;

  @override
  Widget build(BuildContext context) {
    if (state.loading || state.preview == null || state.lastExecution != null) {
      return const SizedBox.shrink();
    }
    final action = enabled && !state.commandPending && state.failure == null
        ? onConfirm
        : null;
    if (dialogLabel case final label?) {
      if (state.preview?.target.kind == CombatTargetKindView.city &&
          state.cityConquestAction == CityConquestActionView.destroy) {
        return AonwButton(
          key: const ValueKey('confirm-combat-preview'),
          label: label,
          variant: AonwButtonVariant.destructive,
          icon: const Icon(Icons.warning_amber_rounded, size: 18),
          onPressed: action,
        );
      }
      return AonwModalAction(
        buttonKey: const ValueKey('confirm-combat-preview'),
        label: label,
        primary: true,
        onPressed: action,
      );
    }
    return AonwButton(
      key: const ValueKey('confirm-combat'),
      onPressed: action,
      icon: const Icon(Icons.flash_on_outlined),
      label: context.aonwL10n.turnText('combatConfirm'),
    );
  }
}
