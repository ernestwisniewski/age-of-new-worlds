import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';

import 'map_test_fixture.dart';

const bypassTarget = (col: 1, row: 0);
const _site = (col: 0, row: 0);

VisibleUnitView testBypassWorker({bool building = true, String id = 'crew'}) =>
    testVisibleUnit(
      id: id,
      name: 'Worker',
      kind: VisibleUnitKind.worker,
      movementUnits: 0,
      workerJob: building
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
}) => WorkerOptionsView(
  stamp: testSessionStamp(revision: revision),
  unitId: id,
  coordinate: _site,
  improvements: const [],
  canAssign: false,
  canBuildRoad: false,
  automation: null,
  bypassReview: BypassReviewView(
    reason: reason,
    turns: 5,
    segments: 2,
    restoredUnits: reason == BypassReviewReasonView.betterRoute ? 1 : 0,
  ),
  roadPlans: [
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
