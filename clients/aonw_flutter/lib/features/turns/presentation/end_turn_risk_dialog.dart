import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../l10n/l10n.dart';
import '../read_model/end_turn_risks.dart';
import '../read_model/end_turn_withdrawals.dart';
import 'turn_risk_dialog.dart';

final class EndTurnRiskDialog extends StatelessWidget {
  const EndTurnRiskDialog({
    required this.turn,
    required this.risks,
    required this.onUnit,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final int turn;
  final List<EndTurnRisk> risks;
  final ValueChanged<String> onUnit;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final (title, help) = _heading(l10n);
    return TurnRiskDialog(
      surfaceKey: const ValueKey('end-turn-withdrawal'),
      listKey: const ValueKey('end-turn-risks'),
      title: title,
      help: help,
      onDismiss: onCancel,
      rows: [
        for (final risk in risks)
          TurnRiskUnit(
            targetKey: ValueKey(('end-turn-unit', risk.unit.id)),
            unit: risk.unit,
            warnings: [
              if (risk.withdrawal case final withdrawal?)
                _summary(l10n, withdrawal),
              if (risk.wounds case final wounds?)
                [
                  l10n.supplyMapDestination('none'),
                  '${l10n.eventCombatStatHp} ${wounds.current}/${wounds.maximum}',
                ].join(' · '),
            ],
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

  (String, String) _heading(AonwLocalizations l10n) {
    final hasSupplyRisk = risks.any((risk) => risk.wounds != null);
    final hasPromise = risks.any((risk) => risk.withdrawal != null);
    return switch ((hasPromise, hasSupplyRisk)) {
      (true, true) => (
        l10n.endTurnCombinedRisk,
        [l10n.empireWithdrawalRule, l10n.endTurnSupplyHelp].join('\n'),
      ),
      (false, true) => (l10n.endTurnSupplyRisk, l10n.endTurnSupplyHelp),
      _ => (l10n.empireWithdrawalRisk, l10n.endTurnWithdrawalHelp),
    };
  }

  String _summary(AonwLocalizations l10n, EndTurnWithdrawal risk) => [
    if (risk.planned) l10n.endTurnPlannedStop,
    risk.cities.join(', '),
    risk.due <= turn
        ? l10n.empirePromiseActive
        : l10n.diplomacyPromiseDue(risk.due),
  ].join(' · ');
}
