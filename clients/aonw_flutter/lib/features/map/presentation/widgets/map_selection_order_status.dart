part of 'map_selection_overlay.dart';

extension _MapSelectionOrderStatus on _MapSelectionPanel {
  String? _orderStatus(BuildContext context) {
    final selected = unit;
    if (selected == null || !AonwHudFrame.reservesMenu(context)) return null;
    final options = _unitOptions(selected, player, interaction);
    if (options == null) return null;
    final l10n = context.aonwL10n;
    // Match the order owned by the cancel button. A queued move and a
    // reversible skip have independent controls and can coexist.
    if (options.activeOrder case final order?) {
      return _activeStatus(l10n, order.kind, options.supply);
    }
    final labels = [
      if (options.isTurnSkipped) l10n.unitOrderStatus('skipped'),
      if (options.queuedMove != null) l10n.empireText('enRoute'),
      if (options.queuedMove?.futureTurns case final turns?)
        options.isTurnSkipped
            ? l10n.resourceTurnsCompact(turns)
            : l10n.moveTurnCost(turns),
    ];
    return labels.isEmpty ? null : labels.join(' · ');
  }

  String _activeStatus(
    AonwLocalizations l10n,
    ActiveUnitOrderKindView kind,
    ArmySupplyView? supply,
  ) => switch (kind) {
    ActiveUnitOrderKindView.fortification => l10n.empireText('fortified'),
    ActiveUnitOrderKindView.healing => l10n.unitRecoveryStatus(
      supply?.recoveryPerTurn ?? 1,
    ),
    ActiveUnitOrderKindView.other => l10n.unitOrderStatus(kind.name),
    ActiveUnitOrderKindView.autoExplore => l10n.empireText('autoExploring'),
    ActiveUnitOrderKindView.autoWork => l10n.empireText('autoWorking'),
    ActiveUnitOrderKindView.workerJob => l10n.empireText('building'),
    ActiveUnitOrderKindView.workerAssignment => l10n.empireText('working'),
    ActiveUnitOrderKindView.founding => l10n.empireText('founding'),
    ActiveUnitOrderKindView.excavation => l10n.empireText('excavating'),
  };
}
