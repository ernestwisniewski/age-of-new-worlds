part of 'map_selection_overlay.dart';

final class _SelectedUnitControls extends StatelessWidget {
  const _SelectedUnitControls({
    required this.cityNames,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.routeOptions,
    required this.onUnitAction,
    required this.onUnitLogistics,
    required this.onWorkerAction,
    required this.onWorkerOpenChanged,
    required this.onWorkerPreview,
  });

  final Map<String, String> cityNames;
  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final UnitActionOptionsView? routeOptions;
  final ValueChanged<UnitActionKindView> onUnitAction;
  final ValueChanged<UnitLogisticsActionView> onUnitLogistics;
  final ValueChanged<WorkerActionView> onWorkerAction;
  final ValueChanged<bool> onWorkerOpenChanged;
  final ValueChanged<FieldImprovementKind> onWorkerPreview;

  @override
  Widget build(BuildContext context) {
    final foundingActive = interaction.city?.founderUnitId != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AonwSpacing.xs),
        _SelectedUnitMovement(
          options: routeOptions,
          interaction: interaction,
          foundingActive: foundingActive,
        ),
        _SelectedUnitActionDeck(
          cityNames: cityNames,
          readOnly: readOnly,
          interaction: interaction,
          foundingActive: foundingActive,
          onAction: onUnitAction,
          onLogisticsAction: onUnitLogistics,
        ),
        _SelectedWorkerControls(
          readOnly: readOnly,
          interaction: interaction,
          unit: unit,
          foundingActive: foundingActive,
          onAction: onWorkerAction,
          onOpenChanged: onWorkerOpenChanged,
          onPreview: onWorkerPreview,
        ),
      ],
    );
  }
}

final class _SelectedUnitActionDeck extends StatelessWidget {
  const _SelectedUnitActionDeck({
    required this.interaction,
    required this.readOnly,
    required this.foundingActive,
    required this.onAction,
    required this.onLogisticsAction,
    required this.cityNames,
  });

  final bool readOnly;
  final MapInteractionState interaction;
  final bool foundingActive;
  final ValueChanged<UnitActionKindView> onAction;
  final ValueChanged<UnitLogisticsActionView> onLogisticsAction;
  final Map<String, String> cityNames;

  @override
  Widget build(BuildContext context) {
    final actionDeck = interaction.actionDeck;
    if (foundingActive || actionDeck == null) return const SizedBox.shrink();
    return UnitActionDeck(
      showCommands: false,
      state: actionDeck,
      logistics: interaction.unitLogistics,
      cityNames: cityNames,
      enabled:
          !readOnly &&
          !interaction.movementPending &&
          !(interaction.worker?.commandPending ?? false) &&
          !(interaction.production?.commandPending ?? false) &&
          !(interaction.artifact?.commandPending ?? false),
      onAction: onAction,
      onLogisticsAction: onLogisticsAction,
    );
  }
}

final class _SelectedWorkerControls extends StatelessWidget {
  const _SelectedWorkerControls({
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.onOpenChanged,
    required this.onPreview,
    required this.foundingActive,
    required this.onAction,
  });

  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<FieldImprovementKind> onPreview;
  final bool foundingActive;
  final ValueChanged<WorkerActionView> onAction;

  @override
  Widget build(BuildContext context) {
    final worker = interaction.worker;
    final selectedUnit = unit;
    if (foundingActive || worker == null || selectedUnit == null) {
      return const SizedBox.shrink();
    }
    return WorkerPanel(
      showCommands: false,
      showDecisionActions: false,
      readOnly: readOnly,
      state: worker,
      unit: selectedUnit,
      onOpenChanged: onOpenChanged,
      onPreview: onPreview,
      enabled:
          !interaction.movementPending &&
          !(interaction.actionDeck?.commandPending ?? false) &&
          !(interaction.unitLogistics?.commandPending ?? false) &&
          !(interaction.production?.commandPending ?? false) &&
          !(interaction.artifact?.commandPending ?? false),
      onAction: onAction,
    );
  }
}

final class _MovementFeedback extends StatelessWidget {
  const _MovementFeedback({required this.interaction});

  final MapInteractionState interaction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (interaction.movementPending) ...[
          const SizedBox(height: AonwSpacing.sm),
          AonwProgressIndicator(semanticLabel: l10n.movingUnit, compact: true),
        ],
        if (interaction.movementError case final message?) ...[
          const SizedBox(height: AonwSpacing.sm),
          Text(
            movementFailureMessage(l10n, message),
            key: const ValueKey('movement-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
