import '../../../l10n/generated/aonw_localizations.dart';
import '../../workers/application/worker_state.dart';
import '../../workers/presentation/worker_copy.dart';
import '../../workers/read_model/worker_view.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/pending_action_view.dart';
import '../read_model/player_map_view.dart';
import 'route_withdrawal_risk.dart';

sealed class MapActionPaletteView {
  const MapActionPaletteView({required this.coordinate});

  final MapHexCoordinate coordinate;
}

final class MapMovePreviewPillView extends MapActionPaletteView {
  const MapMovePreviewPillView({
    required super.coordinate,
    required this.label,
    required this.warning,
    this.promiseAtRisk = false,
  });

  final String label;
  final bool warning;
  final bool promiseAtRisk;
}

final class MapWorkerImprovementOptionView {
  const MapWorkerImprovementOptionView({
    required this.improvement,
    required this.label,
    required this.turnLabel,
    this.benefitLabel,
    this.recommended = false,
  });

  final FieldImprovementKind improvement;
  final String label;
  final String turnLabel;
  final String? benefitLabel;
  final bool recommended;
}

final class MapWorkerActionPaletteView extends MapActionPaletteView {
  MapWorkerActionPaletteView({
    required super.coordinate,
    required this.enabled,
    required this.unitId,
    required List<MapWorkerImprovementOptionView> options,
    required FieldImprovementKind? previewedImprovement,
    required this.confirmLabel,
  }) : options = List.unmodifiable(options),
       previewedOption = options
           .where((option) => option.improvement == previewedImprovement)
           .firstOrNull;

  final bool enabled;
  final String unitId;
  final List<MapWorkerImprovementOptionView> options;
  final MapWorkerImprovementOptionView? previewedOption;
  FieldImprovementKind? get previewedImprovement =>
      previewedOption?.improvement;
  final String confirmLabel;
}

MapActionPaletteView? buildMapActionPaletteView({
  required MapInteractionState interaction,
  required PlayerMapView player,
  required AonwLocalizations l10n,
}) {
  if (interaction.city?.founderUnitId != null ||
      interaction.city?.managementMode != null) {
    return null;
  }
  if (interaction.worker?.actionsOpen ?? false) {
    if (interaction.worker?.previewedRoad != null) return null;
    return _buildWorkerPalette(interaction, player, l10n);
  }
  return _buildMovePalette(interaction, player, l10n);
}

MapWorkerActionPaletteView? _buildWorkerPalette(
  MapInteractionState interaction,
  PlayerMapView player,
  AonwLocalizations l10n,
) {
  final worker = interaction.worker;
  final workerOptions = worker?.options;
  if (worker != null &&
      workerOptions != null &&
      _workerPaletteAvailable(worker, workerOptions, interaction, player)) {
    final options = _localizedWorkerOptions(
      workerOptions.improvements,
      WorkerCopy.fromLocalizations(l10n),
    );
    final preview = options
        .where((option) => option.improvement == worker.previewedImprovement)
        .firstOrNull;
    return MapWorkerActionPaletteView(
      coordinate: workerOptions.coordinate,
      enabled: !worker.loading && !_hasPendingCommand(interaction),
      unitId: workerOptions.unitId,
      options: options,
      previewedImprovement: preview?.improvement,
      confirmLabel: _workerConfirmLabel(preview?.label, l10n),
    );
  }

  return null;
}

bool _workerPaletteAvailable(
  WorkerState worker,
  WorkerOptionsView options,
  MapInteractionState interaction,
  PlayerMapView player,
) {
  final unit = player.controlledUnitById(worker.unitId);
  return worker.actionsOpen &&
      worker.unitId == interaction.selectedUnitId &&
      options.isCurrentFor(player, worker.unitId) &&
      options.improvements.isNotEmpty &&
      unit?.workerJob == null;
}

List<MapWorkerImprovementOptionView> _localizedWorkerOptions(
  Iterable<WorkerImprovementOptionView> options,
  WorkerCopy copy,
) => [
  for (final option in options)
    MapWorkerImprovementOptionView(
      improvement: option.improvement,
      label: copy.improvement(option.improvement.name),
      turnLabel: copy.buildTime(option.buildTurns),
      benefitLabel: option.yieldDelta == null
          ? null
          : copy.benefits(option.yieldDelta!).join(' · '),
      recommended: option.recommended,
    ),
];

String _workerConfirmLabel(String? previewedLabel, AonwLocalizations l10n) =>
    previewedLabel == null
    ? l10n.workerText('selectImprovement')
    : '${l10n.workerText('confirmImprovement')} · $previewedLabel';

MapMovePreviewPillView? _buildMovePalette(
  MapInteractionState interaction,
  PlayerMapView player,
  AonwLocalizations l10n,
) {
  final route = interaction.currentRouteFor(player);
  if (route == null) return null;
  final risk = routeWithdrawalRisk(interaction, player);
  return MapMovePreviewPillView(
    coordinate: route.destination,
    label: l10n.moveTurnCost(route.estimatedTurns),
    warning: route.estimatedTurns > 1 || risk != null,
    promiseAtRisk: risk != null,
  );
}

bool _hasPendingCommand(MapInteractionState interaction) =>
    interaction.movementPending ||
    (interaction.actionDeck?.commandPending ?? false) ||
    (interaction.unitLogistics?.commandPending ?? false) ||
    (interaction.worker?.commandPending ?? false) ||
    (interaction.production?.commandPending ?? false) ||
    (interaction.artifact?.commandPending ?? false);
