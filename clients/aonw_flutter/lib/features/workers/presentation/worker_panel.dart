import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/worker_state.dart';
import '../read_model/worker_view.dart';
import 'worker_copy.dart';
import 'worker_improvement_confirmation.dart';

part 'worker_commands.dart';
part 'worker_improvement_card.dart';
part 'worker_improvement_selection.dart';
part 'worker_road_picker.dart';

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
    this.movementUnitsPerPoint,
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
  final int? movementUnitsPerPoint;

  /// Compact controls for the map's shared selection toolbar.
  static List<Widget> toolbarActions(
    BuildContext context, {
    required WorkerState state,
    required VisibleUnitView unit,
    required ValueChanged<bool> onOpenChanged,
    required ValueChanged<FieldImprovementKind> onPreview,
    required ValueChanged<WorkerActionView> onAction,
    bool replacementOnly = false,
    bool readOnly = false,
    bool enabled = true,
    int? movementUnitsPerPoint,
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
      movementUnitsPerPoint: movementUnitsPerPoint,
    ).toolbarActions(context, replacementOnly: replacementOnly);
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
            if (state.previewedRoad == null) ..._summary(context, copy),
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
    if (unit.workerJob case RoadConstructionJobView(
      repair: true,
      :final path,
    ) when path.isNotEmpty)
      Text(
        '${context.aonwL10n.roadRepairActive} · (${path.last.col}, ${path.last.row})',
        key: const ValueKey('worker-repair-active'),
        style: AonwTextStyles.bodyStrong,
      ),
    if (state.options?.activeRoadCity case final name?)
      Text(
        copy.activeRoadTarget(name, unit.workerJob),
        key: const ValueKey('worker-road-active'),
        style: AonwTextStyles.bodyStrong,
      ),
    if (unit.workerJob case final job?) _WorkerJobProgress(job: job),
    if (state.options?.bypassReview case final review?)
      _BypassReviewSummary(review: review),
    if (!readOnly && !state.actionsOpen && state.options?.showRoadHint == true)
      Text(
        context.aonwL10n.workerRoadHint,
        key: const ValueKey('worker-road-hint'),
        style: AonwTextStyles.body,
      ),
    if (unit.workerAssignment case final assignment?)
      Text(
        '${copy.text(WorkerText.assigned)}: ${copy.direction(unit.coordinate, assignment)}',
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
      movementUnitsPerPoint: movementUnitsPerPoint,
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
      _AutomationPlan(
        execution: execution,
        origin: unit.coordinate,
        movementUnitsPerPoint: movementUnitsPerPoint,
      ),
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
    required this.movementUnitsPerPoint,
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
  final int? movementUnitsPerPoint;

  bool get _commandsEnabled => enabled && !readOnly;

  List<Widget> toolbarActions(
    BuildContext context, {
    required bool replacementOnly,
  }) {
    final copy = WorkerCopy.of(context);
    var order = 20.0;
    final available = options.improvements.isNotEmpty;
    return [
      if (!replacementOnly &&
          unit.workerJob == null &&
          options.hasImprovementChoices)
        FocusTraversalOrder(
          order: NumericFocusOrder(order++),
          child: AonwToolbarButton(
            key: const ValueKey('worker-actions-toggle'),
            label: context.aonwL10n.selectionAction('improve'),
            tooltip: available
                ? copy.text(WorkerText.openActions)
                : '${copy.text(WorkerText.openActions)} · ${copy.text(WorkerText.blocked)}',
            icon: AonwToolbarIconData.production,
            color: available
                ? AonwColorTokens.success
                : AonwColorTokens.textSecondary,
            prominent: enabled && available,
            onPressed: enabled ? () => onOpenChanged(true) : null,
          ),
        ),
      for (final command
          in _workerCommands(copy, options, unit, movementUnitsPerPoint).where(
            (command) =>
                !replacementOnly || command.action is PreviewRoadPlanActionView,
          ))
        FocusTraversalOrder(
          order: NumericFocusOrder(order++),
          child: AonwToolbarButton(
            key: command.key,
            tooltip: command.label,
            label: command.caption(context.aonwL10n),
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
    if (state.previewedRoad case final plan? when state.actionsOpen) {
      return _WorkerRoadPicker(
        selected: plan,
        state: state,
        options: options,
        enabled: _commandsEnabled,
        onAction: onAction,
        onOpenChanged: onOpenChanged,
        showDecisionActions: showDecisionActions,
      );
    }
    return _ordinaryActions(context);
  }

  Widget _ordinaryActions(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final buttons = <Widget>[];
    var order = 20.0;
    if (unit.workerJob == null &&
        options.hasImprovementChoices &&
        (showCommands || state.actionsOpen)) {
      buttons.add(_improvementSelection());
    }
    if (showCommands) {
      for (final command in _workerCommands(
        copy,
        options,
        unit,
        movementUnitsPerPoint,
      )) {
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
