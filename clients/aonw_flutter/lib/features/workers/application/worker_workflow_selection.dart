part of 'worker_workflow.dart';

extension WorkerWorkflowSelection on WorkerWorkflow {
  void setActionsOpen({
    required String unitId,
    required bool open,
    required WorkerStateReader readState,
    required WorkerStatePublisher publish,
  }) {
    final current = _selectedWorker(readState(), unitId);
    final worker = current?.interaction.worker;
    if (current == null || worker == null || worker.actionsOpen == open) return;
    if (worker.loading || worker.commandPending) return;
    if (open && !canOpenWorkerActions(current)) return;
    publish(
      current.withInteraction(
        current.interaction.copyWith(
          selected: open ? worker.options!.coordinate : null,
          moveTargeting: open ? false : null,
          clearRoute: open,
          clearCombat: open,
          worker: worker.copyWith(
            actionsOpen: open,
            clearPreview: true,
            clearFailure: true,
          ),
        ),
      ),
    );
  }

  void previewImprovement({
    required String unitId,
    required FieldImprovementKind improvement,
    required WorkerStateReader readState,
    required WorkerStatePublisher publish,
  }) {
    final current = _selectedWorker(readState(), unitId);
    if (current == null || !_canPreviewImprovement(current, improvement)) {
      return;
    }
    final worker = current.interaction.worker!;
    if (worker.previewedImprovement == improvement) return;
    publish(
      current.withInteraction(
        current.interaction.copyWith(
          worker: worker.copyWith(
            previewedImprovement: improvement,
            clearFailure: true,
          ),
        ),
      ),
    );
  }
}

bool canOpenWorkerActions(GameSessionReady current) {
  if (current.interaction.researchFocused) {
    return false;
  }
  final worker = current.interaction.worker;
  final options = worker?.options;
  if (worker == null ||
      worker.previewedRoad != null ||
      options == null ||
      !options.hasImprovementChoices) {
    return false;
  }
  return options.isCurrentFor(current.recipient, worker.unitId) &&
      current.recipient.controlledUnitById(worker.unitId)?.workerJob == null;
}

bool _canPreviewImprovement(
  GameSessionReady current,
  FieldImprovementKind kind,
) {
  final worker = current.interaction.worker;
  return worker != null &&
      worker.actionsOpen &&
      !worker.loading &&
      !worker.commandPending &&
      canOpenWorkerActions(current) &&
      worker.options!.improvements.any((option) => option.improvement == kind);
}

bool _canConfirmImprovement(
  GameSessionReady current,
  FieldImprovementKind kind,
) =>
    _canPreviewImprovement(current, kind) &&
    current.interaction.worker?.previewedImprovement == kind;

bool _validRoadPlan(
  GameSessionReady current,
  WorkerOptionsView options,
  VisibleUnitView unit,
  RoadPlanView plan,
) =>
    !current.interaction.selectionCommandPending &&
    !current.interaction.researchFocused &&
    current.recipient.pendingAction is! PendingWorkerActionSelectionView &&
    plan.path.isNotEmpty &&
    plan.path.first == unit.coordinate &&
    (plan.repair != null
        ? current.recipient.damagedRoads.contains(plan.repair) &&
              !current.recipient.repairWorkers.containsKey(plan.repair)
        : current.recipient.controlledCityById(plan.destination!) != null) &&
    options.canPreviewRoad(unit, plan);

GameSessionReady _previewRoad(GameSessionReady current, RoadPlanView plan) =>
    current.withInteraction(
      current.interaction.copyWith(
        selected: plan.path.first,
        moveTargeting: false,
        clearRoute: true,
        clearCombat: true,
        clearAttackTargeting: true,
        worker: current.interaction.worker!.copyWith(
          actionsOpen: true,
          previewedRoad: plan,
          clearFailure: true,
        ),
      ),
    );
