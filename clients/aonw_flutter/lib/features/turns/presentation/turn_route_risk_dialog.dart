import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../l10n/l10n.dart';
import 'turn_risk_dialog.dart';
import 'turn_route_monitor.dart';

final class TurnRouteRiskDialog extends StatelessWidget {
  const TurnRouteRiskDialog({
    required this.risks,
    required this.onUnit,
    required this.onClose,
    super.key,
  });

  final List<TurnRouteRisk> risks;
  final ValueChanged<String> onUnit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return TurnRiskDialog(
      surfaceKey: const ValueKey('turn-route-risks'),
      listKey: const ValueKey('turn-route-risk-list'),
      title: l10n.turnRouteRiskTitle,
      help: l10n.turnRouteRiskHelp,
      onDismiss: onClose,
      rows: [
        for (final risk in risks)
          TurnRiskUnit(
            targetKey: ValueKey(('turn-route-unit', risk.unit.id)),
            unit: risk.unit,
            warnings: _warnings(l10n, risk),
            onTap: () => onUnit(risk.unit.id),
          ),
      ],
      actions: [
        AonwButton(
          key: const ValueKey('turn-route-close'),
          label: MaterialLocalizations.of(context).closeButtonTooltip,
          autofocus: true,
          onPressed: onClose,
        ),
      ],
    );
  }

  List<String> _warnings(AonwLocalizations l10n, TurnRouteRisk risk) => [
    if (risk.promise case final promise?)
      promise.destination
          ? l10n.turnRouteRiskDestination(
              promise.city,
              promise.turn,
              promise.due,
            )
          : l10n.turnRouteRiskStop(promise.city, promise.turn, promise.due),
    if (risk.threatTurn case final turn?) l10n.withdrawalPlanThreat(turn),
  ];
}
