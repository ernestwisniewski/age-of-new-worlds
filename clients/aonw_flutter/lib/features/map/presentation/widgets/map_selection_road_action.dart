part of 'map_selection_overlay.dart';

String _roadLabel(AonwLocalizations l10n, UnitActionKindView action) =>
    action == UnitActionKindView.pillageRoad
    ? l10n.pillageRoad
    : l10n.repairRoad;

extension _RoadToolbar on _MapSelectionPanel {
  AonwToolbarButton _roadButton(
    AonwLocalizations l10n,
    UnitActionKindView action,
  ) {
    final pillage = action == UnitActionKindView.pillageRoad;
    final label = _roadLabel(l10n, action);
    return AonwToolbarButton(
      key: ValueKey(('unit-action', action.name)),
      label: label,
      tooltip: label,
      icon: AonwToolbarIconData.road,
      iconOverlay: Icon(pillage ? Icons.close : Icons.build, size: 13),
      danger: pillage,
      color: pillage ? AonwColorTokens.danger : AonwColorTokens.successLight,
      onPressed: _commandsEnabled ? () => onUnitAction(action) : null,
    );
  }
}

extension _RoadConfirmation on _MapSelectionOverlayState {
  Future<void> _confirmRoadAction(UnitActionIntent intent) async {
    final owner = controller;
    final unit = _selectedUnit;
    if (_confirmingRoad ||
        unit?.id != intent.unitId ||
        !owner.canExecuteUnitActionIntent(intent)) {
      return;
    }
    _confirmingRoad = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ListenableBuilder(
          listenable: owner,
          builder: (_, _) => _RoadActionDialog(
            intent: intent,
            coordinate: unit!.coordinate,
            current:
                mounted &&
                identical(controller, owner) &&
                owner.canExecuteUnitActionIntent(intent),
          ),
        ),
      );
      // Recheck the captured revision, seat, selection and query at dispatch.
      if (confirmed == true && mounted && identical(owner, controller)) {
        owner.executeUnitActionIntent(intent: intent);
      }
    } finally {
      _confirmingRoad = false;
    }
  }
}

final class _RoadActionDialog extends StatelessWidget {
  const _RoadActionDialog({
    required this.intent,
    required this.coordinate,
    required this.current,
  });

  final UnitActionIntent intent;
  final MapHexCoordinate coordinate;
  final bool current;

  Widget _header(BuildContext context, bool pillage) => AonwDialogHeader(
    title: _roadLabel(context.aonwL10n, intent.action),
    closeKey: const ValueKey('road-action-close'),
    closeTooltip: context.aonwL10n.cancelDialog,
    onClose: () => Navigator.pop(context, false),
    accent: pillage ? AonwColorTokens.warning : AonwColorTokens.brand,
    subtitle: Text('(${coordinate.col}, ${coordinate.row})'),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final pillage = intent.action == UnitActionKindView.pillageRoad;
    final label = _roadLabel(l10n, intent.action);
    final points = _movementFormatter(l10n, intent.options);
    final moves = points(intent.options.movementUnits);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AonwSpacing.md),
      constraints: const BoxConstraints(maxWidth: 384),
      child: AonwModalSurface(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AonwSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AonwSpacing.sm,
            children: [
              _header(context, pillage),
              if (current) ...[
                Text(pillage ? l10n.pillageRoadEffect : l10n.repairRoadEffect),
                _RoadImpact(
                  pillage: pillage,
                  impact: intent.options.roadImpact!,
                ),
                Text(
                  '${l10n.unitDetailsMovement} · $moves → 0',
                  style: AonwTextStyles.commandLabel,
                ),
                AonwButton(
                  key: const ValueKey('road-action-confirm'),
                  label: label,
                  variant: pillage
                      ? AonwButtonVariant.destructive
                      : AonwButtonVariant.primary,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ] else
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.unitActionFailure('stale')),
                ),
              AonwButton(
                key: const ValueKey('road-action-cancel'),
                label: l10n.cancelDialog,
                autofocus: true,
                variant: AonwButtonVariant.quiet,
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _RoadImpact extends StatelessWidget {
  const _RoadImpact({required this.pillage, required this.impact});

  final bool pillage;
  final ({int cities, int units}) impact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final accent = pillage
        ? AonwColorTokens.warning
        : AonwColorTokens.successLight;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final unknown = pillage && impact.cities == 0 && impact.units == 0;
    return Container(
      padding: const EdgeInsets.all(AonwSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        color: accent.withAlpha(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.xs,
        children: [
          Text(
            pillage ? l10n.roadPillageImpact : l10n.roadRepairImpact,
            style: AonwTextStyles.commandLabel.copyWith(color: accent),
          ),
          if (unknown)
            Text(l10n.roadImpactUnknown, style: AonwTextStyles.bodySmall)
          else ...[
            _metric(l10n.roadImpactCities, impact.cities, number, accent),
            _metric(l10n.roadImpactUnits, impact.units, number, accent),
            if (pillage)
              Text(l10n.roadImpactEstimate, style: AonwTextStyles.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, int count, NumberFormat number, Color accent) {
    final sign = count == 0 ? '' : (pillage ? '−' : '+');
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(child: Text(label, style: AonwTextStyles.bodySmall)),
          const SizedBox(width: AonwSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 105),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$sign${number.format(count)}',
                style: AonwTextStyles.bodyStrong.copyWith(color: accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
