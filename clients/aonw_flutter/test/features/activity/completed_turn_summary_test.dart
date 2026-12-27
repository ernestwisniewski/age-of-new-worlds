import 'package:aonw_flutter/features/activity/application/activity_state.dart';
import 'package:aonw_flutter/features/activity/application/completed_turn_summary.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_timeline_chart.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_timeline_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';
import 'activity_notification_fixture.dart';
import 'activity_panel_fixture.dart';

void main() {
  final player = notificationPlayer(100);
  final data = populatedActivity();
  final city = data.history!.entries[1];
  final technology = data.history!.entries.last;

  test('count comes from the timeline even before the previous page loads', () {
    final state = _snapshot(
      entries: [data.history!.entries.first],
      turns: [7, 8],
      cursor: 4,
    );
    final recap = CompletedTurnSummary.forPlayer(player, state)!;
    expect(recap.turn, 7);
    expect(recap.count, 4);
    expect(recap.highlights, isEmpty);
  });

  test('shows the two newest distinct event kinds from the exact turn', () {
    final state = _snapshot(
      turns: [6, 7, 8],
      entries: [
        data.history!.entries.first,
        city,
        _entry(2, TurnActivityKindView.cityBuiltBuilding),
        _entry(1, TurnActivityKindView.diplomaticProposalSent),
        _entry(0, TurnActivityKindView.mapObjectiveSecured),
      ],
    );
    final recap = CompletedTurnSummary.forPlayer(player, state)!;
    expect(recap.highlights.map((entry) => entry.sequence), [3, 1]);
    expect(recap.count, 4);
  });

  test(
    'missing coverage never becomes an empty turn or an older highlight',
    () {
      for (final state in [
        _snapshot(turns: [8], truncated: true),
        _snapshot(started: 100),
        _snapshot(turns: [8], entries: [city]),
      ]) {
        expect(CompletedTurnSummary.forPlayer(player, state), isNull);
      }
      final gap = _snapshot(
        turns: [5, 8],
        entries: [technology],
        truncated: true,
      );
      final recap = CompletedTurnSummary.forPlayer(player, gap)!;
      expect(recap.turn, 7);
      expect(recap.count, 0);
      expect(recap.highlights, isEmpty);
    },
  );

  test('ignores loading, failed, filtered and stale activity snapshots', () {
    for (final state in [
      null,
      ActivityState(history: data.history),
      ActivityState(timeline: data.timeline),
      ActivityState(
        history: data.history,
        timeline: data.timeline,
        loading: true,
      ),
      ActivityState(
        history: data.history,
        timeline: data.timeline,
        failure: ActivityFailureCode.requestFailed,
      ),
      ActivityState(
        history: data.history,
        timeline: data.timeline,
        category: ActivityCategoryView.city,
      ),
      _snapshot(timelineActor: 'another'),
      _snapshot(timelineTurn: 9),
      _snapshot(
        timelineStamp: testSessionStamp(revision: 100, stateDigest: 'a' * 64),
      ),
      ActivityState(
        history: data.history,
        timeline: _snapshot(truncated: true).timeline,
      ),
    ]) {
      expect(CompletedTurnSummary.forPlayer(player, state), isNull);
    }
    for (final actor in [
      notificationPlayer(101),
      notificationPlayer(100, actor: 'other'),
    ]) {
      expect(CompletedTurnSummary.forPlayer(actor, data), isNull);
    }
    final firstTurn = PlayerMapView.preview(
      actorPlayerId: player.actorPlayerId,
      stamp: player.stamp,
      turn: 1,
      pendingAction: null,
      units: const [],
    );
    expect(
      CompletedTurnSummary.forPlayer(firstTurn, _snapshot(turn: 1)),
      isNull,
    );
  });

  testWidgets('empty and partial records have distinct messages', (
    tester,
  ) async {
    Future<void> show(ActivityState state) => tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: TurnTimelinePreview(
              player: player,
              state: state,
              onRetry: () {},
              onHistory: () {},
            ),
          ),
        ),
      ),
    );
    final empty = find.text('No events recorded for this turn.');
    await show(_snapshot());
    expect(empty, findsOneWidget);
    expect(find.text('No recorded activity in this category.'), findsNothing);
    await show(_snapshot(started: 100));
    expect(empty, findsNothing);
    expect(
      find.text('Earlier activity is unavailable for this save.'),
      findsOneWidget,
    );
    await show(_snapshot(turns: [7], truncated: true, entries: [city]));
    expect(
      find.text('Only the most recent activity is retained.'),
      findsOneWidget,
    );
    expect(find.text('Recorded events · 4'), findsOneWidget);
    expect(find.text('Building completed · Nova Cracovia'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-turn-history')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

ActivityEntryView _entry(int sequence, TurnActivityKindView kind) =>
    ActivityEntryView(
      sequence: sequence,
      revision: 90,
      turn: 7,
      category: switch (kind) {
        TurnActivityKindView.cityBuiltBuilding => ActivityCategoryView.city,
        TurnActivityKindView.diplomaticProposalSent =>
          ActivityCategoryView.diplomacy,
        _ => ActivityCategoryView.other,
      },
      kind: kind,
      subjects: const [],
    );

ActivityState _snapshot({
  List<ActivityEntryView> entries = const [],
  List<int> turns = const [],
  int turn = 8,
  int? timelineTurn,
  String timelineActor = 'player-1',
  SessionStampView? timelineStamp,
  int started = 0,
  bool truncated = false,
  int? cursor,
}) {
  final stamp = testSessionStamp(revision: 100);
  return ActivityState(
    history: ActivityHistoryView(
      stamp: stamp,
      recipientPlayerId: 'player-1',
      currentTurn: turn,
      startedAtRevision: started,
      truncated: truncated,
      category: null,
      nextBeforeSequence: cursor,
      entries: entries,
    ),
    timeline: ActivityTimelineView(
      stamp: timelineStamp ?? stamp,
      recipientPlayerId: timelineActor,
      currentTurn: timelineTurn ?? turn,
      startedAtRevision: started,
      truncated: truncated,
      points: [
        for (final point in populatedActivity().timeline!.points)
          if (turns.contains(point.turn)) point,
      ],
    ),
  );
}
