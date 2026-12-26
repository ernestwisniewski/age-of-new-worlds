part of 'map_selection_overlay.dart';

String? _customUnitName(VisibleUnitView unit, String kind) {
  final name = unit.name.trim();
  final isDefault =
      name.isEmpty ||
      name == kind ||
      name.replaceAll(' ', '').toLowerCase() == unit.kind.name.toLowerCase();
  return isDefault ? null : name;
}

(int?, int?) _unitHealth(
  VisibleUnitView unit,
  UnitActionOptionsView? options,
) => switch ((options?.hitPoints, options?.maximumHitPoints)) {
  (final current?, final maximum?) => (current, maximum),
  _ => (unit.hitPoints, unit.maximumHitPoints),
};

UnitActionOptionsView? _unitOptions(
  VisibleUnitView value,
  PlayerMapView player,
  MapInteractionState interaction,
) {
  final deck = interaction.actionDeck;
  final options = deck?.options;
  if (deck == null || deck.loading || options == null) return null;
  if (deck.unitId != value.id ||
      options.unitId != value.id ||
      value.ownerPlayerId != player.actorPlayerId) {
    return null;
  }
  return _matchesPlayer(options.stamp, player) ? options : null;
}

bool _matchesPlayer(SessionStampView stamp, PlayerMapView player) =>
    stamp.matches(player.stamp);

String _movementLabel(AonwLocalizations l10n, UnitActionOptionsView? options) {
  if (options == null) return '—';
  final points = _movementFormatter(l10n, options);
  final current = points(options.movementUnits);
  final maximum = options.maximumMovementUnits;
  return maximum == null ? current : '$current/${points(maximum)}';
}

final class _SelectedUnitControls extends StatelessWidget {
  const _SelectedUnitControls({
    required this.cityNames,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.routeOptions,
    required this.movementUnitsPerPoint,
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
  final int? movementUnitsPerPoint;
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
          movementUnitsPerPoint: movementUnitsPerPoint,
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
    required this.movementUnitsPerPoint,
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
  final int? movementUnitsPerPoint;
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
      movementUnitsPerPoint: movementUnitsPerPoint,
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
  const _MovementFeedback({required this.interaction, required this.player});

  final PlayerMapView player;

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
        if (_failure(l10n) case final message?) ...[
          const SizedBox(height: AonwSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              key: const ValueKey('movement-error'),
              style: AonwTextStyles.bodySmall.copyWith(
                color: AonwMapStyle.dangerText,
              ),
            ),
          ),
        ],
      ],
    );
  }

  String? _failure(AonwLocalizations l10n) {
    final error = interaction.movementError;
    if (error != null) return movementFailureMessage(l10n, error);
    if (interaction.route != null &&
        interaction.currentRouteFor(player) == null) {
      return l10n.moveRejectedStale;
    }
    return null;
  }
}
