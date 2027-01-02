import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_map_decision.dart';
import '../../../l10n/l10n.dart';
import '../application/worker_state.dart';
import '../read_model/worker_view.dart';
import 'worker_copy.dart';

/// One confirmation control shared by the inline editor and the map dock.
/// The action always carries the current option's unit and improvement identity.
final class WorkerImprovementConfirmation extends StatelessWidget {
  const WorkerImprovementConfirmation({
    required this.state,
    required this.onAction,
    this.enabled = true,
    this.readOnly = false,
    this.mapCancel,
    super.key,
  });

  final WorkerState state;
  final ValueChanged<WorkerActionView> onAction;
  final bool enabled;
  final bool readOnly;
  final Widget? mapCancel;

  Widget _confirmRoad(BuildContext context, RoadPlanView plan) {
    final options = state.options;
    if (!state.actionsOpen ||
        options == null ||
        options.unitId != state.unitId ||
        !options.roadPlans.contains(plan)) {
      return mapCancel ?? const SizedBox.shrink();
    }
    final l10n = context.aonwL10n;
    final copy = WorkerCopy.fromLocalizations(l10n);
    final label = copy.roadConfirmationLabel(options, plan);
    final confirm = AonwMapDecision.confirmButton(
      key: const ValueKey('worker-road-confirm'),
      label: label,
      description: [
        label,
        if (plan.bypass == null && plan.repair == null)
          plan.destinationName
        else
          copy.roadTarget(plan),
        copy.roadTime(plan),
      ].join(' · '),
      onPressed: _acceptsInput
          ? () => onAction(
              BuildRoadActionView(unitId: options.unitId, plan: plan),
            )
          : null,
    );
    final cancel = mapCancel;
    return cancel == null
        ? confirm
        : AonwMapDecision(cancel: cancel, confirm: confirm);
  }

  bool get _acceptsInput =>
      enabled && !readOnly && !state.loading && !state.commandPending;

  @override
  Widget build(BuildContext context) {
    if (state.previewedRoad case final plan?) {
      return _confirmRoad(context, plan);
    }
    return _confirmImprovement(context);
  }

  Widget _confirmImprovement(BuildContext context) {
    final options = state.options;
    final kind = state.previewedImprovement;
    final selected = options?.improvements
        .where((option) => option.improvement == kind)
        .firstOrNull;
    if (!state.actionsOpen ||
        options == null ||
        kind == null ||
        options.unitId != state.unitId ||
        selected == null) {
      return mapCancel ?? const SizedBox.shrink();
    }
    final copy = WorkerCopy.of(context);
    final label = copy.text(WorkerText.confirmImprovement);
    final fullLabel = '$label · ${copy.improvement(kind.name)}';
    const key = ValueKey('worker-improvement-confirm');
    void submit() => onAction(
      ConfirmWorkerImprovementActionView(
        unitId: options.unitId,
        improvement: kind,
      ),
    );
    final confirm = _acceptsInput ? submit : null;
    final cancel = mapCancel;
    final button = cancel == null
        ? OutlinedButton.icon(
            key: key,
            onPressed: confirm,
            icon: const Icon(Icons.check_circle_outline),
            label: Text(fullLabel),
          )
        : AonwMapDecision.confirmButton(
            key: key,
            label: fullLabel,
            onPressed: confirm,
          );
    final delta = selected.yieldDelta;
    final action = delta == null
        ? button
        : Tooltip(
            message: [
              fullLabel,
              copy.buildTime(selected.buildTurns),
              ...copy.benefits(delta),
            ].join(' · '),
            child: button,
          );
    return cancel == null
        ? action
        : AonwMapDecision(cancel: cancel, confirm: action);
  }
}
