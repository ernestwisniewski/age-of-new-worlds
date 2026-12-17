import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/visible_unit_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/active_unit_order_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/active_unit_orders.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

typedef _Kind = ActiveUnitOrderKindView;
typedef _Command = ActiveUnitOrderCancelCommandView;
typedef _Block = ActiveUnitOrderCancellationRejectionCodeView;

const _target = (col: 0, row: 0);
const _job = RoadConstructionJobView(
  target: _target,
  remainingTurns: 1,
  totalTurns: 2,
);

void main() {
  test('only the selected unit owns an interaction or draft', () {
    final unit = testVisibleUnit(
      id: 'a',
      kind: VisibleUnitKind.worker,
      posture: VisibleUnitPosture.autoWorking,
      workerJob: _job,
    );
    for (final selection in const [
      PendingAttackTargetingView(unitId: 'a', defender: null),
      PendingWorkerActionSelectionView(unitId: 'a', improvement: null),
      PendingMerchantTradeRouteSelectionView(unitId: 'a'),
      PendingMerchantMoveToCitySelectionView(unitId: 'a'),
      PendingCommanderMergeSelectionView(unitId: 'a'),
    ]) {
      final orders = _orders(unit, selection: selection, founder: 'a');
      expect(orders.first.pendingSelection, same(selection));
      expect(orders.map((order) => order.kind), [
        _Kind.other,
        _Kind.founding,
        _Kind.autoWork,
        _Kind.workerJob,
      ]);
      expect(
        _orders(
          testVisibleUnit(id: 'b'),
          selection: selection,
          founder: 'a',
        ),
        isEmpty,
      );
    }
    const skip = PendingUnitTurnSkipView(unitId: 'a', restoreMovementUnits: 4);
    expect(_orders(unit, selection: skip).first.kind, _Kind.autoWork);
    expect(_orders(testVisibleUnit(id: 'a'), selection: skip), isEmpty);
  });

  test('a saved founding job precedes exploration and imported work', () {
    final unit = testVisibleUnit(
      kind: VisibleUnitKind.scout,
      posture: VisibleUnitPosture.autoExploring,
      cityFoundingRemainingTurns: 2,
      workerJob: _job,
      excavatingArtifactId: 'dig',
    );
    expect(_orders(unit).map((order) => order.kind), [
      _Kind.founding,
      _Kind.autoExplore,
      _Kind.excavation,
      _Kind.workerJob,
    ]);
  });

  test(
    'a blocked job retains its place and never inherits generic cancellation',
    () {
      final unit = testVisibleUnit(
        kind: VisibleUnitKind.worker,
        posture: VisibleUnitPosture.fortified,
        workerJob: _job,
        workerAssignment: _target,
        excavatingArtifactId: 'dig',
      );
      final orders = _orders(
        unit,
        jobBlock: _Block.turnPlayerNotActive,
        injured: true,
      );
      expect(orders.map((order) => order.kind), [
        _Kind.workerJob,
        _Kind.workerAssignment,
        _Kind.excavation,
        _Kind.healing,
      ]);
      expect(orders.first.cancelCommand, _Command.workerJobCancel);
      expect(orders.first.canCancel, isFalse);
      expect(orders[1].cancelCommand, _Command.workerAssignmentCancel);
      expect(orders[1].canCancel, isTrue);
      expect(orders.last.cancelCommand, _Command.unitCancel);
      expect(orders.last.canCancel, isTrue);
      expect(orders.clear, throwsUnsupportedError);
    },
  );

  test('imported slots keep typed commands after posture and excavation', () {
    final unit = testVisibleUnit(
      kind: VisibleUnitKind.warrior,
      posture: VisibleUnitPosture.fortified,
      workerJob: _job,
      workerAssignment: _target,
      excavatingArtifactId: 'dig',
    );
    final orders = _orders(unit, unitBlock: _Block.unitDefinitionMissing);
    expect(orders.map((order) => order.kind), [
      _Kind.excavation,
      _Kind.fortification,
      _Kind.workerJob,
      _Kind.workerAssignment,
    ]);
    expect(
      orders
          .where((order) => order.canCancel)
          .map((order) => order.cancelCommand),
      [_Command.workerJobCancel, _Command.workerAssignmentCancel],
    );
    expect(
      _orders(
        testVisibleUnit(posture: VisibleUnitPosture.autoWorking),
      ).single.kind,
      _Kind.other,
    );
  });
}

List<ActiveUnitOrderView> _orders(
  VisibleUnitView unit, {
  PendingActionView? selection,
  String? founder,
  bool injured = false,
  _Block? jobBlock,
  _Block? unitBlock,
}) => activeUnitOrders(
  unit: unit,
  pendingAction: selection,
  founderUnitId: founder,
  canHeal: injured,
  unitCancelRejection: unitBlock,
  jobCancelRejection: jobBlock,
  assignmentCancelRejection: null,
);
