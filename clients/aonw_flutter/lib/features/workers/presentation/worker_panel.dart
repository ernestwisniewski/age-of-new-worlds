import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/worker_state.dart';
import '../read_model/worker_view.dart';
import 'worker_copy.dart';
import 'worker_improvement_confirmation.dart';

part 'worker_improvement_selection.dart';

final class WorkerPanel extends StatelessWidget {
  const WorkerPanel({
    required this.state,
    this.readOnly = false,
    required this.unit,
    required this.onOpenChanged,
    required this.onPreview,
    required this.onAction,
    this.enabled = true,
    this.showCommands = true,
    this.showDecisionActions = true,
    super.key,
  });

  final bool readOnly;
  final WorkerState state;
  final VisibleUnitView unit;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<FieldImprovementKind> onPreview;
  final ValueChanged<WorkerActionView> onAction;
  final bool enabled;
  final bool showCommands;
  final bool showDecisionActions;

  /// Compact controls for the map's shared selection toolbar.
  static List<Widget> toolbarActions(
    BuildContext context, {
    required WorkerState state,
    required VisibleUnitView unit,
    required ValueChanged<bool> onOpenChanged,
    required ValueChanged<FieldImprovementKind> onPreview,
    required ValueChanged<WorkerActionView> onAction,
    bool readOnly = false,
    bool enabled = true,
  }) {
    final options = state.options;
    if (state.actionsOpen || options == null) return const [];
    return _WorkerActions(
      options: options,
      state: state,
      unit: unit,
      readOnly: readOnly,
      onOpenChanged: onOpenChanged,
      onPreview: onPreview,
      onAction: onAction,
      enabled: enabled && !state.loading && !state.commandPending,
      showCommands: true,
      showDecisionActions: false,
    ).toolbarActions(context);
  }

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: const EdgeInsets.only(top: AonwSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.sm,
          children: [
            ..._summary(context, copy),
            if (state.loading || state.options != null) _controls(copy),
            ..._status(context, copy),
          ],
        ),
      ),
    );
  }

  List<Widget> _summary(BuildContext context, WorkerCopy copy) => [
    Text(
      copy.text(WorkerText.title),
      style: Theme.of(context).textTheme.labelLarge,
    ),
    Text('${copy.text(WorkerText.buildCharges)}: ${unit.workerBuildCharges}'),
    if (unit.workerJob case final job?) _WorkerJobProgress(job: job),
    if (unit.workerAssignment case final assignment?)
      Text(
        '${copy.text(WorkerText.assigned)}: ${assignment.col}, ${assignment.row}',
      ),
  ];

  Widget _controls(WorkerCopy copy) {
    if (state.loading) {
      return AonwProgressIndicator(
        semanticLabel: copy.text(WorkerText.loading),
        compact: true,
      );
    }
    final options = state.options;
    if (options == null) return const SizedBox.shrink();
    return _WorkerActions(
      readOnly: readOnly,
      options: options,
      unit: unit,
      state: state,
      onOpenChanged: onOpenChanged,
      onPreview: onPreview,
      enabled: enabled && !state.commandPending,
      showCommands: showCommands,
      showDecisionActions: showDecisionActions,
      onAction: onAction,
    );
  }

  List<Widget> _status(BuildContext context, WorkerCopy copy) => [
    if (state.commandPending)
      AonwProgressIndicator(
        semanticLabel: copy.text(WorkerText.executing),
        compact: true,
      ),
    if (state.lastAutomation case final execution?)
      _AutomationPlan(execution: execution),
    if (state.failure case final failure?)
      Text(
        copy.failure(failure),
        key: const ValueKey('worker-error'),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
  ];
}

final class _WorkerJobProgress extends StatelessWidget {
  const _WorkerJobProgress({required this.job});

  final WorkerJobView job;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final complete = job.totalTurns - job.remainingTurns;
    return Semantics(
      label: copy.text(WorkerText.progress),
      value: '$complete / ${job.totalTurns}',
      child: Text(
        '${copy.text(WorkerText.progress)}: $complete / ${job.totalTurns}',
        key: const ValueKey('worker-job-progress'),
      ),
    );
  }
}

final class _WorkerActions extends StatelessWidget {
  const _WorkerActions({
    required this.options,
    required this.state,
    this.readOnly = false,
    required this.unit,
    required this.onOpenChanged,
    required this.onPreview,
    required this.enabled,
    required this.onAction,
    required this.showDecisionActions,
    required this.showCommands,
  });

  final WorkerOptionsView options;
  final bool readOnly;
  final WorkerState state;
  final VisibleUnitView unit;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<FieldImprovementKind> onPreview;
  final bool enabled;
  final ValueChanged<WorkerActionView> onAction;
  final bool showDecisionActions;
  final bool showCommands;

  bool get _commandsEnabled => enabled && !readOnly;

  List<Widget> toolbarActions(BuildContext context) {
    final copy = WorkerCopy.of(context);
    var order = 20.0;
    return [
      if (unit.workerJob == null && options.improvements.isNotEmpty)
        FocusTraversalOrder(
          order: NumericFocusOrder(order++),
          child: AonwToolbarButton(
            key: const ValueKey('worker-actions-toggle'),
            tooltip: copy.text(WorkerText.openActions),
            icon: AonwToolbarIconData.production,
            color: AonwColorTokens.success,
            prominent: enabled,
            onPressed: enabled ? () => onOpenChanged(true) : null,
          ),
        ),
      for (final command in _workerCommands(copy, options, unit))
        FocusTraversalOrder(
          order: NumericFocusOrder(order++),
          child: AonwToolbarButton(
            key: command.key,
            tooltip: command.label,
            icon: command.toolbarIcon,
            color: command.toolbarColor,
            selected: command.canceling,
            danger: command.canceling,
            showLabel: command.canceling,
            onPressed: _commandsEnabled ? () => onAction(command.action) : null,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final buttons = <Widget>[];
    var order = 20.0;
    if (unit.workerJob == null &&
        options.improvements.isNotEmpty &&
        (showCommands || state.actionsOpen)) {
      buttons.add(_improvementSelection());
    }
    if (showCommands) {
      for (final command in _workerCommands(copy, options, unit)) {
        buttons.add(
          FocusTraversalOrder(
            order: NumericFocusOrder(order++),
            child: OutlinedButton.icon(
              key: command.key,
              onPressed: _commandsEnabled
                  ? () => onAction(command.action)
                  : null,
              icon: Icon(command.icon),
              label: Text(command.label),
            ),
          ),
        );
      }
    }
    return buttons.isEmpty
        ? showCommands
              ? Text(copy.text(WorkerText.empty))
              : const SizedBox.shrink()
        : Wrap(
            spacing: AonwSpacing.sm,
            runSpacing: AonwSpacing.sm,
            children: buttons,
          );
  }

  Widget _improvementSelection() => _WorkerImprovementSelection(
    readOnly: readOnly,
    state: state,
    options: options,
    enabled: enabled,
    onOpenChanged: onOpenChanged,
    onPreview: onPreview,
    onAction: onAction,
    showDecisionActions: showDecisionActions,
    showCommands: showCommands,
  );
}

final class _WorkerCommand {
  const _WorkerCommand(this.action, this.label, this.icon);

  final WorkerActionView action;
  final String label;
  final IconData icon;

  Key get key => ValueKey(('worker-action', action.runtimeType, label));

  bool get canceling =>
      action is CancelWorkerJobActionView ||
      action is CancelWorkerAssignmentActionView;

  AonwToolbarIconData get toolbarIcon => switch (action) {
    BuildRoadActionView() => AonwToolbarIconData.road,
    AutomateWorkerActionView() => AonwToolbarIconData.autoWork,
    AssignWorkerToHexActionView() => AonwToolbarIconData.workedHexes,
    _ => AonwToolbarIconData.close,
  };

  Color get toolbarColor => switch (action) {
    AutomateWorkerActionView() => AonwColorTokens.info,
    BuildRoadActionView() => AonwColorTokens.brand,
    _ => AonwColorTokens.success,
  };
}

List<_WorkerCommand> _workerCommands(
  WorkerCopy copy,
  WorkerOptionsView options,
  VisibleUnitView unit,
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
      copy.text(WorkerText.buildRoad),
      Icons.add_road,
    ),
  if (options.automation case final automation?)
    _WorkerCommand(
      AutomateWorkerActionView(unitId: options.unitId, option: automation),
      '${copy.text(WorkerText.automate)} · '
      '${automation.target.col}, ${automation.target.row} · '
      '${copy.automationAction(automation.action)}',
      Icons.auto_fix_high_outlined,
    ),
];

final class _AutomationPlan extends StatelessWidget {
  const _AutomationPlan({required this.execution});

  final WorkerAutomationExecutionView execution;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final option = execution.option;
    return Text(
      '${copy.text(WorkerText.plannedWork)}: '
      '${copy.automationAction(option.action)} · '
      '${option.target.col}, ${option.target.row}',
      key: const ValueKey('worker-automation-plan'),
    );
  }
}
