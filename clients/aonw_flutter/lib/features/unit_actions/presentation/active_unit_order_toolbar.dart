import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/pending_action_view.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';

/// An active order replaces the routine skip and fortify controls.
List<Widget> routineUnitToolbarButtons(
  AonwLocalizations l10n,
  UnitActionOptionsView? options,
  bool enabled,
  ValueChanged<UnitActionKindView> onAction, {
  VoidCallback? onCancelActiveOrder,
}) {
  if (options?.activeOrder case final order?) {
    return [_activeOrderButton(l10n, order, enabled, onCancelActiveOrder)];
  }
  return [
    _skipButton(l10n, options, enabled, onAction),
    _fortifyButton(l10n, options, enabled, onAction),
  ];
}

Widget _activeOrderButton(
  AonwLocalizations l10n,
  ActiveUnitOrderView order,
  bool enabled,
  VoidCallback? onCancel,
) {
  final label = activeUnitOrderLabel(
    l10n,
    order.kind,
    pendingSelection: order.pendingSelection,
  );
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'cancel')),
    label: label,
    tooltip: _withBlocker(l10n, label, order.cancellationRejectionCode?.name),
    icon: switch (order.kind) {
      ActiveUnitOrderKindView.healing => AonwToolbarIconData.heartPlus,
      ActiveUnitOrderKindView.fortification => AonwToolbarIconData.defense,
      _ => AonwToolbarIconData.close,
    },
    selected: true,
    danger: true,
    showLabel: true,
    onPressed: enabled && order.canCancel ? onCancel : null,
  );
}

Widget _skipButton(
  AonwLocalizations l10n,
  UnitActionOptionsView? options,
  bool enabled,
  ValueChanged<UnitActionKindView> onAction,
) {
  final skipped = options?.isTurnSkipped ?? false;
  final available = skipped ? options?.canCancel : options?.canSkip;
  final rejection = skipped
      ? options?.cancelRejectionCode
      : options?.skipRejectionCode;
  final label = skipped
      ? l10n.selectionAction('undoSkip')
      : l10n.unitActionLabel('skip');
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'skip')),
    label: label,
    tooltip: _withBlocker(l10n, label, rejection?.name),
    icon: AonwToolbarIconData.skipTurn,
    selected: skipped,
    danger: skipped,
    onPressed: enabled && available == true
        ? () => onAction(
            skipped ? UnitActionKindView.cancel : UnitActionKindView.skip,
          )
        : null,
  );
}

Widget _fortifyButton(
  AonwLocalizations l10n,
  UnitActionOptionsView? options,
  bool enabled,
  ValueChanged<UnitActionKindView> onAction,
) {
  final healing = options?.canHeal ?? false;
  final label = l10n.unitActionLabel(healing ? 'heal' : 'fortify');
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'fortify')),
    label: label,
    tooltip: _withBlocker(l10n, label, options?.fortifyRejectionCode?.name),
    icon: healing ? AonwToolbarIconData.heartPlus : AonwToolbarIconData.defense,
    onPressed: enabled && options?.canFortify == true
        ? () => onAction(UnitActionKindView.fortify)
        : null,
  );
}

String activeUnitOrderLabel(
  AonwLocalizations l10n,
  ActiveUnitOrderKindView kind, {
  PendingActionView? pendingSelection,
}) => switch (kind) {
  ActiveUnitOrderKindView.healing => l10n.unitActionLabel('stopHealing'),
  ActiveUnitOrderKindView.fortification => l10n.unitActionLabel(
    'stopFortifying',
  ),
  ActiveUnitOrderKindView.autoExplore => l10n.unitActionLabel(
    'cancelAutoExplore',
  ),
  ActiveUnitOrderKindView.autoWork => l10n.unitActionLabel('cancelAutoWork'),
  ActiveUnitOrderKindView.excavation => l10n.unitActionLabel(
    'cancelExcavation',
  ),
  ActiveUnitOrderKindView.workerJob => l10n.unitActionLabel(
    'cancelWorkerBuild',
  ),
  ActiveUnitOrderKindView.workerAssignment => l10n.unitActionLabel(
    'endWorkerAssignment',
  ),
  ActiveUnitOrderKindView.founding => l10n.cancelDialog,
  ActiveUnitOrderKindView.other => _selectionLabel(l10n, pendingSelection),
};

String _selectionLabel(
  AonwLocalizations l10n,
  PendingActionView? pendingSelection,
) => switch (pendingSelection) {
  PendingAttackTargetingView() => l10n.unitActionLabel('cancelAttack'),
  PendingWorkerActionSelectionView() => l10n.unitActionLabel(
    'cancelWorkerBuild',
  ),
  PendingMerchantTradeRouteSelectionView() => l10n.unitActionLabel(
    'cancelTradeRouteSelection',
  ),
  PendingMerchantMoveToCitySelectionView() => l10n.unitActionLabel(
    'cancelMerchantMoveToCity',
  ),
  PendingCommanderMergeSelectionView() => l10n.unitActionLabel(
    'cancelCommanderMerge',
  ),
  _ => l10n.cancelDialog,
};

String _withBlocker(AonwLocalizations l10n, String label, String? rejection) {
  if (rejection == null) return label;
  final reason = l10n.unitActionFailure(switch (rejection) {
    'matchFinished' => 'matchFinished',
    'turnPlayerNotActive' || 'unitNotControlled' => 'unitUnavailable',
    'unitBusy' => 'unitBusy',
    _ => 'internal',
  });
  return '$label · $reason';
}
