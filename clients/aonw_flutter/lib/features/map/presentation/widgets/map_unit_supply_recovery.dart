part of 'map_selection_overlay.dart';

final class _UnitBypassStop extends StatelessWidget {
  const _UnitBypassStop({
    required this.stop,
    this.repair = false,
    this.field = false,
  });

  final bool repair;
  final bool field;

  final BypassStopView stop;

  @override
  Widget build(BuildContext context) => Column(
    key: ValueKey(
      field
          ? 'unit-improvement-repair-stop'
          : repair
          ? 'unit-repair-stop'
          : 'unit-bypass-stop',
    ),
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AonwSpacing.xs,
    children: [
      if (field)
        Text(
          context.aonwL10n.repairImprovement,
          style: AonwTextStyles.bodyStrong,
        ),
      Text(
        repair
            ? '${context.aonwL10n.roadRepairStopped} · (${stop.endpoint.col}, ${stop.endpoint.row})'
            : context.aonwL10n.workerBypassStoppedAt(
                stop.endpoint.col,
                stop.endpoint.row,
              ),
        style: AonwTextStyles.bodyStrong.copyWith(
          color: AonwColorTokens.warning,
        ),
      ),
      Text(
        context.aonwL10n.workerBypassStopReason(stop.reason.name),
        style: AonwTextStyles.body,
      ),
    ],
  );
}

final class _UnitReturnStop extends StatelessWidget {
  const _UnitReturnStop({required this.reason});

  final SupplyReturnStopView reason;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('unit-supply-return-stop'),
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AonwSpacing.xs,
    children: [
      Text(
        context.aonwL10n.supplyReturnStopped,
        style: AonwTextStyles.bodyStrong.copyWith(
          color: AonwColorTokens.warning,
        ),
      ),
      Text(
        context.aonwL10n.supplyReturnReason(reason.name),
        style: AonwTextStyles.body,
      ),
    ],
  );
}

String _recoveryStats(
  AonwLocalizations l10n,
  UnitActionOptionsView options,
  ArmySupplyRecoveryView plan,
) => l10n.supplyRecoveryStats(
  plan.estimatedTurns,
  _movementFormatter(l10n, options)(plan.totalCostUnits),
);

final class _UnitSupplyRecovery extends StatelessWidget {
  const _UnitSupplyRecovery({
    required this.controls,
    required this.options,
    required this.onClose,
  });

  final MapSupplyControls controls;
  final UnitActionOptionsView options;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final plan = controls.recovery;
    if (plan == null) {
      final blocked =
          options.movementUnits == 0 ||
          options.isTurnSkipped ||
          options.queuedMove != null ||
          options.activeOrder != null;
      return Text(
        blocked ? l10n.supplyRecoveryBlocked : l10n.supplyRecoveryNone,
        key: const ValueKey('supply-recovery-unavailable'),
        style: AonwTextStyles.body,
      );
    }
    final preview = controls.onRecover;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        Text(
          _recoveryStats(l10n, options, plan),
          style: AonwTextStyles.bodyStrong,
        ),
        Text(
          l10n.supplyRecoveryHealing(
            options.supply!.recoveryPerTurn,
            plan.recoveryPerTurn,
          ),
          style: AonwTextStyles.body,
        ),
        Text(l10n.supplyRecoveryHint, style: AonwTextStyles.body),
        TextButton.icon(
          key: const ValueKey('unit-details-supply-recovery'),
          icon: const Icon(Icons.alt_route),
          label: Text(l10n.supplyRecoveryPreview),
          onPressed: preview == null
              ? null
              : () {
                  onClose();
                  preview();
                },
        ),
      ],
    );
  }
}
