import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../l10n/l10n.dart';
import '../read_model/end_turn_withdrawals.dart';
import 'turn_risk_dialog.dart';

final class EndTurnWithdrawalDialog extends StatelessWidget {
  const EndTurnWithdrawalDialog({
    required this.turn,
    required this.risks,
    required this.onUnit,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final int turn;
  final List<EndTurnWithdrawal> risks;
  final ValueChanged<String> onUnit;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return TurnRiskDialog(
      surfaceKey: const ValueKey('end-turn-withdrawal'),
      listKey: const ValueKey('end-turn-risks'),
      title: l10n.empireWithdrawalRisk,
      help: l10n.endTurnWithdrawalHelp,
      onDismiss: onCancel,
      rows: [
        for (final risk in risks)
          TurnRiskUnit(
            targetKey: ValueKey(('end-turn-unit', risk.unit.id)),
            unit: risk.unit,
            warnings: [_summary(l10n, risk)],
            onTap: () => onUnit(risk.unit.id),
          ),
      ],
      actions: [
        AonwButton(
          key: const ValueKey('end-turn-cancel'),
          label: l10n.cancelDialog,
          variant: AonwButtonVariant.secondary,
          autofocus: true,
          onPressed: onCancel,
        ),
        AonwButton(
          key: const ValueKey('end-turn-anyway'),
          label: l10n.endTurnAnyway,
          variant: AonwButtonVariant.destructive,
          onPressed: onConfirm,
        ),
      ],
    );
  }

  String _summary(AonwLocalizations l10n, EndTurnWithdrawal risk) => [
    if (risk.planned) l10n.endTurnPlannedStop,
    risk.cities.join(', '),
    risk.due <= turn
        ? l10n.empirePromiseActive
        : l10n.diplomacyPromiseDue(risk.due),
  ].join(' · ');
}
