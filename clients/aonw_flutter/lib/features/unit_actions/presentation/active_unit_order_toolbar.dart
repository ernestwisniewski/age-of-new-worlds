import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../l10n/l10n.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';

/// Presents native order descriptions without inspecting gameplay activity slots.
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
) => AonwToolbarButton(
  key: const ValueKey(('unit-action', 'cancel')),
  label: activeUnitOrderLabel(l10n, order.kind),
  tooltip: _withBlocker(
    l10n,
    activeUnitOrderLabel(l10n, order.kind),
    order.cancellationRejectionCode?.name,
  ),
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
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'skip')),
    tooltip: _withBlocker(l10n, l10n.unitActionLabel('skip'), rejection?.name),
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
  return AonwToolbarButton(
    key: const ValueKey(('unit-action', 'fortify')),
    tooltip: _withBlocker(
      l10n,
      l10n.unitActionLabel(healing ? 'heal' : 'fortify'),
      options?.fortifyRejectionCode?.name,
    ),
    icon: healing ? AonwToolbarIconData.heartPlus : AonwToolbarIconData.defense,
    onPressed: enabled && options?.canFortify == true
        ? () => onAction(UnitActionKindView.fortify)
        : null,
  );
}

String activeUnitOrderLabel(
  AonwLocalizations l10n,
  ActiveUnitOrderKindView kind,
) => switch (kind) {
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
  ActiveUnitOrderKindView.workerJob => l10n.workerText('cancelJob'),
  ActiveUnitOrderKindView.workerAssignment => l10n.workerText(
    'cancelAssignment',
  ),
  ActiveUnitOrderKindView.founding ||
  ActiveUnitOrderKindView.other => l10n.unitActionLabel('cancel'),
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
