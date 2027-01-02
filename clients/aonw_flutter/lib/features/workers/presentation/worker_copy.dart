import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../cities/read_model/city_view.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/read_model/map_view.dart';
import '../application/worker_state.dart';
import '../read_model/worker_view.dart';

enum WorkerText {
  title,
  loading,
  empty,
  executing,
  buildCharges,
  progress,
  assigned,
  openActions,
  closeActions,
  selectImprovement,
  confirmImprovement,
  cancelJob,
  assign,
  cancelAssignment,
  buildRoad,
  automate,
  plannedWork,
  selected,
  recommended,
  blocked,
  noChange,
}

final class WorkerCopy {
  const WorkerCopy.fromLocalizations(this._l10n);

  factory WorkerCopy.of(BuildContext context) =>
      WorkerCopy.fromLocalizations(context.aonwL10n);

  final AonwLocalizations _l10n;

  String text(WorkerText key) => _l10n.workerText(key.name);

  String direction(MapHexCoordinate origin, MapHexCoordinate target) =>
      locationDirection(_l10n, origin, target);

  String failure(WorkerFailureView failure) {
    final key = failure.rejectionCode?.name ?? failure.code.name;
    return _l10n.workerFailure(key);
  }

  String improvement(String name) => _l10n.presentationName(name);

  String roadPlanLabel(WorkerOptionsView options) {
    if (options.bypassReview != null) return _l10n.workerBypassChange;
    final plans = options.roadPlans;
    if (plans.any((plan) => plan.repair != null)) {
      return plans.every((plan) => plan.repair != null)
          ? _l10n.roadRepairFind
          : _l10n.workerRoadRoutes;
    }
    if (!plans.any((plan) => plan.bypass != null)) return _l10n.workerRoadPlan;
    if (plans.every((plan) => plan.bypass != null)) {
      return _l10n.workerBypassPlan;
    }
    return _l10n.workerRoadRoutes;
  }

  String roadConfirmationLabel(WorkerOptionsView options, RoadPlanView plan) {
    if (plan.repair != null) {
      if (plan.turns > 0) return _l10n.roadRepairConfirm;
      return plan.fieldRepair == null
          ? _l10n.repairRoad
          : _l10n.repairImprovement;
    }
    if (options.bypassReview != null) return _l10n.workerBypassReplace;
    return plan.bypass == null
        ? _l10n.workerRoadConfirm
        : _l10n.workerBypassConfirm;
  }

  String activeRepairTarget(RoadConstructionJobView job) => [
    _l10n.roadRepairActive,
    if (job.repairedImprovement case final kind?) improvement(kind.name),
    '(${job.path.last.col}, ${job.path.last.row})',
  ].join(' · ');

  String roadTarget(RoadPlanView plan) {
    if (plan.fieldRepair case final field?) {
      return '${improvement(field.improvement.name)} ${plan.destinationName}';
    }
    return plan.repair == null
        ? _roadTarget(plan.destinationName, plan.bypass)
        : '${_l10n.repairRoad} ${plan.destinationName}';
  }

  String roadTime(RoadPlanView plan) => plan.repair != null && plan.turns == 0
      ? _l10n.roadRepairNow
      : _l10n.turnCountLabel(plan.turns);

  String roadSafety(RoadPlanView plan) {
    if (plan.repair != null) {
      if (plan.fieldRepair != null) {
        return [
          if (plan.turns > 0) _l10n.roadRepairSafety,
          _l10n.repairImprovementEffect,
        ].join(' ');
      }
      return plan.turns == 0 ? _l10n.repairRoadEffect : _l10n.roadRepairSafety;
    }
    return plan.bypass == null
        ? _l10n.workerRoadSafety
        : _l10n.workerBypassSafety;
  }

  List<String> repairBenefits(RoadPlanView plan) => [
    if (plan.fieldRepair case final field?) ...[
      if (field.shortage) _l10n.repairRelievesShortage,
      if (field.resource case final resource?)
        '${_l10n.improvementPerTurn(_l10n.presentationName(resource.name))} +${field.amountPerTurn}',
      if (plan.tileBonus != 0 || field.resource == null)
        ...benefits(
          YieldValueView(
            food: field.food,
            production: field.production,
            gold: field.gold,
            defense: field.defense,
          ),
        ),
    ] else ...[
      _l10n.workerBypassRestored(plan.restoredUnits),
      '${_l10n.roadRepairCities} · ${plan.restoredCities}',
    ],
  ];

  String activeRoadTarget(String city, WorkerJobView? job) =>
      _roadTarget(city, job is RoadConstructionJobView ? job.bypass : null);

  String _roadTarget(String city, MapHexCoordinate? bypass) => bypass == null
      ? _l10n.workerRoadActive(city)
      : _l10n.workerBypassTarget(city, bypass.col, bypass.row);

  String buildTime(int turns) => _l10n.turnCountLabel(turns);

  String blocked(WorkerImprovementBlockView reason) =>
      _l10n.workerImprovementBlock(reason.name);

  List<String> benefits(YieldValueView delta) {
    final formatter = NumberFormat.decimalPattern(_l10n.localeName);
    final labels = [
      for (final (resource, amount) in [
        ('food', delta.food),
        ('production', delta.production),
        ('gold', delta.gold),
        ('defense', delta.defense),
      ])
        if (amount != 0)
          '${_l10n.cityText(resource)} ${amount > 0 ? '+' : ''}${formatter.format(amount)}',
    ];
    return labels.isEmpty ? [text(WorkerText.noChange)] : labels;
  }

  String? automationCost(
    WorkerAutomationOptionView option,
    int? unitsPerPoint,
  ) {
    if (unitsPerPoint == null || unitsPerPoint <= 0) return null;
    final points = NumberFormat(
      '0.#',
      _l10n.localeName,
    ).format(option.movementCostUnits / unitsPerPoint);
    return _l10n.merchantDestinationCost(points);
  }

  String automationAction(WorkerAutomationActionView action) =>
      switch (action) {
        ImproveWorkerAutomationActionView(improvement: final kind) =>
          improvement(kind.name),
        AssignWorkerAutomationActionView() => text(WorkerText.assign),
      };
}
