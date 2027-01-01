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
              AonwDialogHeader(
                title: label,
                closeKey: const ValueKey('road-action-close'),
                closeTooltip: l10n.cancelDialog,
                onClose: () => Navigator.pop(context, false),
                accent: pillage
                    ? AonwColorTokens.warning
                    : AonwColorTokens.brand,
                subtitle: Text('(${coordinate.col}, ${coordinate.row})'),
              ),
              if (current) ...[
                Text(pillage ? l10n.pillageRoadEffect : l10n.repairRoadEffect),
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
