import 'package:aonw_flutter/features/activity/application/activity_state.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_fact_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_timeline_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';

import '../../support/map_test_fixture.dart';

ActivityState populatedActivity() {
  final stamp = testSessionStamp(revision: 100);
  return ActivityState(
    history: ActivityHistoryView(
      stamp: stamp,
      recipientPlayerId: 'player-1',
      currentTurn: 8,
      startedAtRevision: 0,
      truncated: false,
      category: null,
      nextBeforeSequence: 1,
      entries: [
        ActivityEntryView(
          sequence: 4,
          revision: 100,
          turn: 8,
          category: ActivityCategoryView.combat,
          kind: TurnActivityKindView.unitKilled,
          subjects: [
            const ActivitySubjectView(
              id: 'fallen',
              ownerPlayerId: 'player-1',
              name: 'Royal guard',
              coordinate: (col: 1, row: 0),
              unitKind: VisibleUnitKind.warrior,
            ),
          ],
        ),
        ActivityEntryView(
          sequence: 3,
          revision: 90,
          turn: 7,
          category: ActivityCategoryView.city,
          kind: TurnActivityKindView.cityBuiltBuilding,
          subjects: [
            const ActivitySubjectView(
              id: 'capital',
              ownerPlayerId: 'player-1',
              name: 'Nova Cracovia',
              coordinate: (col: 0, row: 0),
            ),
          ],
          facts: [
            const ActivityContentFact(ActivityContentKind.building, 'granary'),
          ],
        ),
        ActivityEntryView(
          sequence: 2,
          revision: 80,
          turn: 6,
          category: ActivityCategoryView.diplomacy,
          kind: TurnActivityKindView.diplomaticProposalResponded,
          subjects: [],
          facts: [
            const ActivityPlayerFact('player-1'),
            const ActivityPlayerFact('player-2'),
            const ActivityContentFact(
              ActivityContentKind.proposal,
              'friendship',
            ),
            const ActivityDecisionFact(true),
          ],
        ),
        ActivityEntryView(
          sequence: 1,
          revision: 70,
          turn: 5,
          category: ActivityCategoryView.technology,
          kind: TurnActivityKindView.technologyResearched,
          subjects: [],
          facts: [
            const ActivityPlayerFact('player-1'),
            const ActivityContentFact(
              ActivityContentKind.technology,
              'agriculture',
            ),
          ],
        ),
      ],
    ),
    timeline: ActivityTimelineView(
      stamp: stamp,
      recipientPlayerId: 'player-1',
      currentTurn: 8,
      startedAtRevision: 0,
      truncated: false,
      points: [
        for (final (turn, counts) in [
          (5, [0, 1, 0, 1, 0]),
          (6, [1, 2, 3, 0, 0]),
          (7, [0, 2, 1, 0, 1]),
          (8, [3, 1, 0, 1, 0]),
        ])
          ActivityTimelinePointView(
            turn: turn,
            counts: {
              for (var i = 0; i < counts.length; i++)
                ActivityCategoryView.values[i]: counts[i],
            },
          ),
      ],
    ),
  );
}
