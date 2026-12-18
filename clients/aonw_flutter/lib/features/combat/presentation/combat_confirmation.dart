import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';

final class CombatConfirmation extends StatelessWidget {
  const CombatConfirmation({
    required this.state,
    required this.onConfirm,
    this.enabled = true,
    this.label,
    this.icon = const Icon(Icons.flash_on_outlined),
    this.buttonKey = const ValueKey('confirm-combat'),
    super.key,
  });

  final CombatState state;
  final VoidCallback onConfirm;
  final bool enabled;
  final String? label;
  final Widget? icon;
  final Key buttonKey;

  @override
  Widget build(BuildContext context) {
    if (state.loading || state.preview == null || state.lastExecution != null) {
      return const SizedBox.shrink();
    }
    return AonwButton(
      key: buttonKey,
      onPressed: enabled && !state.commandPending ? onConfirm : null,
      icon: icon,
      label: label ?? context.aonwL10n.turnText('combatConfirm'),
    );
  }
}
