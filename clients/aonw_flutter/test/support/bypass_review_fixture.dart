import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';

import 'map_test_fixture.dart';

const bypassTarget = (col: 1, row: 0);
const _site = (col: 0, row: 0);

const testBypassStop = BypassStopView(
  reason: BypassStopReasonView.enemyRange,
  endpoint: bypassTarget,
);

VisibleUnitView testBypassWorker({
  bool building = true,
  String id = 'crew',
  BypassStopView? stop,
  int movementUnits = 0,
}) => testVisibleUnit(
  id: id,
  name: 'Worker',
  kind: VisibleUnitKind.worker,
  movementUnits: movementUnits,
  bypassStop: stop,
  workerJob: building && stop == null
      ? const RoadConstructionJobView(
          target: _site,
          remainingTurns: 1,
          totalTurns: 3,
          destination: 'west',
          path: [_site, (col: 0, row: 1), bypassTarget],
          bypass: bypassTarget,
        )
      : null,
);

WorkerOptionsView testBypassOptions({
  int revision = 0,
  String id = 'crew',
  BypassReviewReasonView reason = BypassReviewReasonView.betterRoute,
  int proposedTurns = 3,
  bool stopped = false,
  bool offerOther = false,
}) => WorkerOptionsView(
  stamp: testSessionStamp(revision: revision),
  unitId: id,
  coordinate: _site,
  improvements: const [],
  canAssign: false,
  canBuildRoad: false,
  automation: null,
  bypassReview: stopped
      ? null
      : BypassReviewView(
          reason: reason,
          turns: 5,
          segments: 2,
          restoredUnits: reason == BypassReviewReasonView.betterRoute ? 1 : 0,
        ),
  roadPlans: [
    if (offerOther)
      RoadPlanView(
        destination: 'west',
        destinationName: 'Roma',
        bypass: (col: 0, row: 1),
        restoredUnits: 3,
        path: const [_site, (col: 0, row: 1)],
        buildHexes: const [(col: 0, row: 1)],
        turns: 2,
        gold: 0,
        supply: 0,
      ),
    if (reason == BypassReviewReasonView.betterRoute)
      RoadPlanView(
        destination: 'west',
        destinationName: 'Roma',
        bypass: bypassTarget,
        restoredUnits: 2,
        path: const [_site, bypassTarget],
        buildHexes: const [bypassTarget],
        turns: proposedTurns,
        gold: 0,
        supply: 0,
      ),
  ],
);

FakeActivitySession testWorkerActivity(FakeGameSession session) {
  final initial = session.scene!.player;
  final changed = session.workerResult!.player!;
  return FakeActivitySession(player: initial)
    ..onHistory = (revision, cursor, category) =>
        FakeActivitySession(
          player: revision == initial.stamp.revision ? initial : changed,
        ).activityHistory(
          expectedRevision: revision,
          beforeSequence: cursor,
          category: category,
        );
}
