part of 'worker_panel.dart';

final class _WorkerCommand {
  const _WorkerCommand(this.action, this.label, this.icon);

  final WorkerActionView action;
  final String label;
  final IconData icon;

  Key get key => action is PreviewRoadPlanActionView
      ? const ValueKey('worker-road-plan')
      : ValueKey(('worker-action', action.runtimeType, label));

  bool get canceling =>
      action is CancelWorkerJobActionView ||
      action is CancelWorkerAssignmentActionView;

  String? caption(AonwLocalizations l10n) => switch (action) {
    BuildRoadActionView() => l10n.selectionAction('road'),
    PreviewRoadPlanActionView() => label,
    AutomateWorkerActionView() => l10n.selectionAction('automate'),
    AssignWorkerToHexActionView() => l10n.selectionAction('assign'),
    _ => null,
  };

  AonwToolbarIconData get toolbarIcon => switch (action) {
    BuildRoadActionView() => AonwToolbarIconData.road,
    PreviewRoadPlanActionView() => AonwToolbarIconData.route,
    AutomateWorkerActionView() => AonwToolbarIconData.autoWork,
    AssignWorkerToHexActionView() => AonwToolbarIconData.workedHexes,
    _ => AonwToolbarIconData.close,
  };

  Color get toolbarColor => switch (action) {
    AutomateWorkerActionView() => AonwColorTokens.info,
    BuildRoadActionView() ||
    PreviewRoadPlanActionView() => AonwColorTokens.brand,
    _ => AonwColorTokens.success,
  };
}

List<_WorkerCommand> _workerCommands(
  WorkerCopy copy,
  WorkerOptionsView options,
  VisibleUnitView unit,
  int? movementUnitsPerPoint,
) => [
  if (unit.workerJob != null)
    _WorkerCommand(
      CancelWorkerJobActionView(unitId: options.unitId),
      copy.text(WorkerText.cancelJob),
      Icons.cancel_outlined,
    ),
  if (options.canAssign)
    _WorkerCommand(
      AssignWorkerToHexActionView(unitId: options.unitId),
      copy.text(WorkerText.assign),
      Icons.person_pin_circle_outlined,
    ),
  if (unit.workerAssignment != null)
    _WorkerCommand(
      CancelWorkerAssignmentActionView(unitId: options.unitId),
      copy.text(WorkerText.cancelAssignment),
      Icons.person_off_outlined,
    ),
  if (options.canBuildRoad)
    _WorkerCommand(
      BuildRoadActionView(unitId: options.unitId),
      [
        copy.text(WorkerText.buildRoad),
        if (options.roadBuildTurns case final turns?) copy.buildTime(turns),
      ].join(' · '),
      Icons.add_road,
    ),
  if (options.roadPlans.isNotEmpty &&
      options.canPreviewRoad(unit, options.roadPlans.first))
    _WorkerCommand(
      PreviewRoadPlanActionView(
        unitId: options.unitId,
        plan: options.roadPlans.first,
      ),
      copy.roadPlanLabel(options),
      Icons.route_outlined,
    ),
  if (options.automation case final automation?)
    _WorkerCommand(
      AutomateWorkerActionView(unitId: options.unitId, option: automation),
      [
        copy.text(WorkerText.automate),
        copy.direction(unit.coordinate, automation.target),
        copy.automationAction(automation.action),
        ?copy.automationCost(automation, movementUnitsPerPoint),
      ].join(' · '),
      Icons.auto_fix_high_outlined,
    ),
];

final class _AutomationPlan extends StatelessWidget {
  const _AutomationPlan({
    required this.execution,
    required this.origin,
    required this.movementUnitsPerPoint,
  });

  final WorkerAutomationExecutionView execution;
  final MapHexCoordinate origin;
  final int? movementUnitsPerPoint;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final option = execution.option;
    return Text(
      [
        '${copy.text(WorkerText.plannedWork)}: ${copy.automationAction(option.action)}',
        copy.direction(origin, option.target),
        ?copy.automationCost(option, movementUnitsPerPoint),
      ].join(' · '),
      key: const ValueKey('worker-automation-plan'),
    );
  }
}
