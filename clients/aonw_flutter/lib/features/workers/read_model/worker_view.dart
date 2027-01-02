import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/player_map_view.dart';

final class WorkerImprovementOptionView {
  const WorkerImprovementOptionView({
    required this.improvement,
    required this.buildTurns,
    this.yieldDelta,
    this.recommended = false,
  });

  final FieldImprovementKind improvement;
  final int buildTurns;
  final YieldValueView? yieldDelta;
  final bool recommended;
}

enum WorkerImprovementBlockView {
  unavailable,
  notControlled,
  cityCenter,
  alreadyImproved,
  requiresResearch,
  requiresTerrain,
  requiresRiver,
  requiresResource,
}

final class WorkerBlockedImprovementView {
  const WorkerBlockedImprovementView({
    required this.improvement,
    required this.reason,
  });

  final FieldImprovementKind improvement;
  final WorkerImprovementBlockView reason;
}

sealed class WorkerAutomationActionView {
  const WorkerAutomationActionView();
}

final class ImproveWorkerAutomationActionView
    extends WorkerAutomationActionView {
  const ImproveWorkerAutomationActionView({required this.improvement});

  final FieldImprovementKind improvement;
}

final class AssignWorkerAutomationActionView
    extends WorkerAutomationActionView {
  const AssignWorkerAutomationActionView();
}

final class WorkerAutomationMetricsView {
  const WorkerAutomationMetricsView({
    required this.tilesExamined,
    required this.legalityEvaluations,
    required this.routesPlanned,
  });

  final int tilesExamined;
  final int legalityEvaluations;
  final int routesPlanned;
}

final class WorkerAutomationOptionView {
  const WorkerAutomationOptionView({
    required this.target,
    required this.action,
    required this.movementCostUnits,
    required this.metrics,
  });

  final MapHexCoordinate target;
  final WorkerAutomationActionView action;
  final int movementCostUnits;
  final WorkerAutomationMetricsView metrics;
}

/// Structural equality keeps the exact benefit forecast bound to a preview.
typedef FieldRepairView = ({
  FieldImprovementKind improvement,
  int food,
  int production,
  int gold,
  int defense,
  MapResource? resource,
  int amountPerTurn,
  bool shortage,
});

final class RoadPlanView {
  RoadPlanView({
    required String this.destination,
    required this.destinationName,
    this.bypass,
    this.restoredUnits = 0,
    required List<MapHexCoordinate> path,
    required List<MapHexCoordinate> buildHexes,
    required this.turns,
    required this.gold,
    required this.supply,
  }) : restoredCities = 0,
       fieldRepair = null,
       path = List.unmodifiable(path),
       buildHexes = List.unmodifiable(buildHexes) {
    if (path.isEmpty || buildHexes.isEmpty) {
      throw const FormatException(
        'Road plans need a path and construction sites.',
      );
    }
    if (bypass != null && (path.last != bypass || buildHexes.last != bypass)) {
      throw const FormatException('Invalid bypass endpoint.');
    }
    if (restoredUnits < 0 || (bypass == null && restoredUnits != 0)) {
      throw const FormatException('Invalid supply forecast.');
    }
  }

  RoadPlanView.repair({
    required List<MapHexCoordinate> path,
    required this.turns,
    required this.restoredUnits,
    required this.restoredCities,
    this.fieldRepair,
  }) : path = List.unmodifiable(path),
       buildHexes = List.unmodifiable([path.last]),
       destination = null,
       destinationName = '(${path.last.col}, ${path.last.row})',
       bypass = null,
       gold = 0,
       supply = 0;

  /// A repair needs only the damaged endpoint, with no city anchor.
  final String? destination;
  MapHexCoordinate? get repair => destination == null ? path.last : null;
  final int restoredCities;
  final FieldRepairView? fieldRepair;
  int get tileBonus {
    final field = fieldRepair;
    if (field == null) return 0;
    return field.food + field.production + field.gold + field.defense;
  }

  final String destinationName;
  final MapHexCoordinate? bypass;
  final int restoredUnits;
  final List<MapHexCoordinate> path;
  final List<MapHexCoordinate> buildHexes;
  final int turns;
  final int gold;
  final int supply;
}

enum BypassReviewReasonView { onTrack, unsafe, unneeded, betterRoute }

/// Current estimate for finishing the existing order from its current site.
final class BypassReviewView {
  const BypassReviewView({
    required this.reason,
    required this.turns,
    required this.restoredUnits,
    required this.segments,
  });

  final BypassReviewReasonView reason;
  final int turns;
  final int restoredUnits;
  final int segments;
}

final class WorkerOptionsView {
  WorkerOptionsView({
    required this.stamp,
    required this.unitId,
    required this.coordinate,
    required List<WorkerImprovementOptionView> improvements,
    List<WorkerBlockedImprovementView> blockedImprovements = const [],
    required this.canAssign,
    required this.canBuildRoad,
    this.roadBuildTurns,
    this.roadRejectionCode,
    List<RoadPlanView> roadPlans = const [],
    this.activeRoadCity,
    this.bypassReview,
    this.showRoadHint = false,
    required this.automation,
  }) : roadPlans = List.unmodifiable(roadPlans),
       improvements = List.unmodifiable(improvements),
       blockedImprovements = List.unmodifiable(blockedImprovements);

  final SessionStampView stamp;
  final String unitId;
  final MapHexCoordinate coordinate;
  final List<WorkerImprovementOptionView> improvements;
  final List<WorkerBlockedImprovementView> blockedImprovements;
  bool get hasImprovementChoices =>
      improvements.isNotEmpty || blockedImprovements.isNotEmpty;
  final bool canAssign;
  final bool canBuildRoad;
  final List<RoadPlanView> roadPlans;
  final String? activeRoadCity;
  final BypassReviewView? bypassReview;
  final bool showRoadHint;
  final int? roadBuildTurns;
  final WorkerRejectionCodeView? roadRejectionCode;
  final WorkerAutomationOptionView? automation;

  /// A worker already building a bypass may only revise the unfinished route.
  bool canPreviewRoad(VisibleUnitView unit, RoadPlanView plan) {
    if (!roadPlans.contains(plan)) return false;
    final job = unit.workerJob;
    if (job == null) return bypassReview == null;
    return job is RoadConstructionJobView &&
        job.bypass != null &&
        plan.bypass != null &&
        bypassReview != null &&
        bypassReview!.reason != BypassReviewReasonView.onTrack;
  }

  bool isCurrentFor(PlayerMapView player, String selectedUnitId) {
    final unit = player.controlledUnitById(selectedUnitId);
    final current = player.stamp;
    return unitId == selectedUnitId &&
        unit?.kind == VisibleUnitKind.worker &&
        unit?.coordinate == coordinate &&
        player.fog.visibilityAt(coordinate) == MapFogVisibilityView.visible &&
        stamp.revision == current.revision &&
        stamp.stateDigest == current.stateDigest &&
        stamp.mapHash == current.mapHash &&
        stamp.rulesetHash == current.rulesetHash;
  }

  bool get isEmpty =>
      improvements.isEmpty &&
      !canAssign &&
      !canBuildRoad &&
      roadPlans.isEmpty &&
      automation == null;
}

sealed class WorkerJobView {
  const WorkerJobView({
    required this.target,
    required this.remainingTurns,
    required this.totalTurns,
  });

  final MapHexCoordinate target;
  final int remainingTurns;
  final int totalTurns;
}

final class FieldImprovementJobView extends WorkerJobView {
  const FieldImprovementJobView({
    required super.target,
    required this.improvement,
    required super.remainingTurns,
    required super.totalTurns,
  });

  final FieldImprovementKind improvement;
}

final class RoadConstructionJobView extends WorkerJobView {
  const RoadConstructionJobView({
    required super.target,
    required super.remainingTurns,
    required super.totalTurns,
    this.destination,
    bool repair = false,
    this.repairedImprovement,
    this.bypass,
    this.path = const [],
  }) : repair = repair || repairedImprovement != null;

  final String? destination;
  final bool repair;
  MapHexCoordinate? get repairEndpoint => repair ? path.lastOrNull : null;
  final FieldImprovementKind? repairedImprovement;
  final MapHexCoordinate? bypass;
  final List<MapHexCoordinate> path;
}

enum TransportConditionView { operational, pillaged }

final class FieldImprovementView {
  const FieldImprovementView({
    required this.coordinate,
    required this.improvement,
    this.eraColumn = 0,
    this.ownedByRecipient = false,
    this.pillaged = false,
  });

  final MapHexCoordinate coordinate;
  final FieldImprovementKind improvement;
  final int eraColumn;
  final bool ownedByRecipient;
  final bool pillaged;
}

enum RoadNetworkStatusView { connected, blockaded, isolated }

final class RoadView {
  const RoadView({
    required this.coordinate,
    required this.condition,
    this.network,
    this.ownedDamage = false,
  });

  final MapHexCoordinate coordinate;
  final TransportConditionView condition;
  final RoadNetworkStatusView? network;
  final bool ownedDamage;
}

sealed class WorkerActionView {
  const WorkerActionView({required this.unitId});

  final String unitId;
}

final class ConfirmWorkerImprovementActionView extends WorkerActionView {
  const ConfirmWorkerImprovementActionView({
    required super.unitId,
    required this.improvement,
  });

  final FieldImprovementKind improvement;
}

final class CancelWorkerJobActionView extends WorkerActionView {
  const CancelWorkerJobActionView({required super.unitId});
}

final class AssignWorkerToHexActionView extends WorkerActionView {
  const AssignWorkerToHexActionView({required super.unitId});
}

final class CancelWorkerAssignmentActionView extends WorkerActionView {
  const CancelWorkerAssignmentActionView({required super.unitId});
}

/// Local-only selection. This action never goes to the engine.
final class PreviewRoadPlanActionView extends WorkerActionView {
  const PreviewRoadPlanActionView({required super.unitId, required this.plan});

  final RoadPlanView plan;
}

final class BuildRoadActionView extends WorkerActionView {
  const BuildRoadActionView({required super.unitId, this.plan});

  final RoadPlanView? plan;
}

final class AutomateWorkerActionView extends WorkerActionView {
  const AutomateWorkerActionView({required super.unitId, required this.option});

  final WorkerAutomationOptionView option;
}

enum WorkerRejectionCodeView {
  staleRevision,
  matchFinished,
  workerNotFound,
  workerNotControlled,
  workerUnavailable,
  workerNoMovementPoints,
  workerQueuedPathActive,
  workerImprovementNotSelected,
  workerActionNotControlled,
  workerImprovementUnavailable,
  workerJobNotActive,
  workerAssignmentUnavailable,
  workerAssignmentNotActive,
  workerRoadUnavailable,
  roadConstructionExistingRoad,
  roadConstructionCity,
  roadConstructionEnemyTerritory,
  roadConstructionImpassableTerrain,
  workerAutomationNotActive,
  workerAutomationNoTarget,
  stateRevisionOverflow,
}

final class WorkerAutomationExecutionView {
  const WorkerAutomationExecutionView({
    required this.option,
    required this.moved,
  });

  final WorkerAutomationOptionView option;
  final bool moved;
}
