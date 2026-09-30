import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';

final class CombatConfirmation extends StatelessWidget {
  const CombatConfirmation({
    required this.state,
    required this.onConfirm,
    this.enabled = true,
    super.key,
  });

  final CombatState state;
  final VoidCallback onConfirm;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (state.loading || state.preview == null || state.lastExecution != null) {
      return const SizedBox.shrink();
    }
    return FilledButton.icon(
      key: const ValueKey('confirm-combat'),
      onPressed: enabled && !state.commandPending ? onConfirm : null,
      icon: const Icon(Icons.flash_on_outlined),
      label: Text(context.aonwL10n.turnText('combatConfirm')),
    );
  }
}
