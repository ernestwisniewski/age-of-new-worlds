import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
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
  bool mapHud = false,
}) {
  if (options?.activeOrder case final order?) {
    return [
      _activeOrderButton(l10n, order, enabled, onCancelActiveOrder, mapHud),
    ];
  }
  final skip = _skipButton(l10n, options, enabled, onAction);
  final fortify = _fortifyButton(l10n, options, enabled, onAction, mapHud);
  return mapHud ? [fortify, skip] : [skip, fortify];
}

Widget _activeOrderButton(
  AonwLocalizations l10n,
  ActiveUnitOrderView order,
  bool enabled,
  VoidCallback? onCancel,
  bool mapHud,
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
      ActiveUnitOrderKindView.healing when mapHud =>
        AonwToolbarIconData.defense,
      ActiveUnitOrderKindView.healing => AonwToolbarIconData.heartPlus,
      ActiveUnitOrderKindView.fortification => AonwToolbarIconData.defense,
      _ => AonwToolbarIconData.close,
    },
    iconOverlay: mapHud && order.kind == ActiveUnitOrderKindView.healing
        ? _recoveryMark
        : null,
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

const _recoveryMark = Icon(
  Icons.add_rounded,
  color: AonwColorTokens.successLight,
  size: 13,
);

Widget _fortifyButton(
  AonwLocalizations l10n,
  UnitActionOptionsView? options,
  bool enabled,
  ValueChanged<UnitActionKindView> onAction,
  bool mapHud,
) {
  final healing = options?.canHeal ?? false;
  final healLabel = healing && !mapHud;
  final label = l10n.unitActionLabel(healLabel ? 'heal' : 'fortify');
  final available = enabled && options?.canFortify == true;
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'fortify')),
    label: label,
    tooltip: _fortificationTooltip(l10n, label, options, mapHud, available),
    icon: healLabel
        ? AonwToolbarIconData.heartPlus
        : AonwToolbarIconData.defense,
    iconOverlay: mapHud && healing ? _recoveryMark : null,
    onPressed: available ? () => onAction(UnitActionKindView.fortify) : null,
  );
}

String _fortificationTooltip(
  AonwLocalizations l10n,
  String label,
  UnitActionOptionsView? options,
  bool mapHud,
  bool available,
) {
  final blocker = options?.fortifyRejectionCode?.name;
  if (!mapHud || blocker != null) return _withBlocker(l10n, label, blocker);
  final hint = switch (options) {
    _ when !available => l10n.unitOrderHint('waiting'),
    UnitActionOptionsView(canHeal: true, :final supply) =>
      l10n.unitRecoveryHint(supply?.recoveryPerTurn ?? 1),
    _ => l10n.unitOrderHint('fortify'),
  };
  return '$label · $hint';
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
