import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/visible_unit_view.dart';
import 'active_unit_order_view.dart';

/// The archived HUD shows the first candidate even when its command is blocked.
/// Movement, reversible skip and saved trade routes keep their ordinary controls.
List<ActiveUnitOrderView> activeUnitOrders({
  required VisibleUnitView unit,
  required PendingActionView? pendingAction,
  required String? founderUnitId,
  required bool canHeal,
  required ActiveUnitOrderCancellationRejectionCodeView? unitCancelRejection,
  required ActiveUnitOrderCancellationRejectionCodeView? jobCancelRejection,
  required ActiveUnitOrderCancellationRejectionCodeView?
  assignmentCancelRejection,
}) {
  ActiveUnitOrderView cancel(
    ActiveUnitOrderKindView kind, {
    PendingActionView? selection,
  }) => ActiveUnitOrderView(
    kind: kind,
    pendingSelection: selection,
    cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
    cancellationRejectionCode: unitCancelRejection,
  );

  final worker = unit.kind == VisibleUnitKind.worker;
  final work = _workerOrders(
    unit,
    jobCancelRejection,
    assignmentCancelRejection,
  );
  final automation = _automation(unit);
  return List.unmodifiable([
    if (_selectionUnit(pendingAction) == unit.id)
      cancel(ActiveUnitOrderKindView.other, selection: pendingAction),
    if (_founding(unit, founderUnitId))
      cancel(ActiveUnitOrderKindView.founding),
    if (automation != null && automation != ActiveUnitOrderKindView.other)
      cancel(automation),
    if (worker) ...work,
    if (unit.excavatingArtifactId != null)
      cancel(ActiveUnitOrderKindView.excavation),
    if (unit.posture == VisibleUnitPosture.fortified) cancel(_defense(canHeal)),
    // Imported units can have work or a posture outside their usual role.
    if (!worker) ...work,
    if (automation == ActiveUnitOrderKindView.other)
      cancel(ActiveUnitOrderKindView.other),
  ]);
}

bool _founding(VisibleUnitView unit, String? founderUnitId) =>
    unit.cityFoundingRemainingTurns != null || founderUnitId == unit.id;

String? _selectionUnit(PendingActionView? action) => switch (action) {
  PendingAttackTargetingView(:final unitId) ||
  PendingWorkerActionSelectionView(:final unitId) ||
  PendingMerchantTradeRouteSelectionView(:final unitId) ||
  PendingMerchantMoveToCitySelectionView(:final unitId) ||
  PendingCommanderMergeSelectionView(:final unitId) => unitId,
  _ => null,
};

List<ActiveUnitOrderView> _workerOrders(
  VisibleUnitView unit,
  ActiveUnitOrderCancellationRejectionCodeView? jobCancelRejection,
  ActiveUnitOrderCancellationRejectionCodeView? assignmentCancelRejection,
) => [
  if (unit.workerJob != null)
    ActiveUnitOrderView(
      kind: ActiveUnitOrderKindView.workerJob,
      cancelCommand: ActiveUnitOrderCancelCommandView.workerJobCancel,
      cancellationRejectionCode: jobCancelRejection,
    ),
  if (unit.workerAssignment != null)
    ActiveUnitOrderView(
      kind: ActiveUnitOrderKindView.workerAssignment,
      cancelCommand: ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
      cancellationRejectionCode: assignmentCancelRejection,
    ),
];

ActiveUnitOrderKindView _defense(bool canHeal) => canHeal
    ? ActiveUnitOrderKindView.healing
    : ActiveUnitOrderKindView.fortification;

ActiveUnitOrderKindView? _automation(VisibleUnitView unit) =>
    switch ((unit.posture, unit.kind)) {
      (VisibleUnitPosture.autoExploring, VisibleUnitKind.scout) =>
        ActiveUnitOrderKindView.autoExplore,
      (VisibleUnitPosture.autoWorking, VisibleUnitKind.worker) =>
        ActiveUnitOrderKindView.autoWork,
      (VisibleUnitPosture.autoExploring || VisibleUnitPosture.autoWorking, _) =>
        ActiveUnitOrderKindView.other,
      _ => null,
    };
