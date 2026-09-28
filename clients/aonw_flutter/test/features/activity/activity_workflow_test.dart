import 'dart:async';

import 'package:aonw_flutter/features/activity/application/activity_session_port.dart';
import 'package:aonw_flutter/features/activity/application/activity_state.dart';
import 'package:aonw_flutter/features/activity/application/activity_workflow.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_timeline_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_test_fixture.dart';

void main() {
  test(
    'notification read leaves history panel and timeline untouched',
    () async {
      final h = _Harness();
      final initial = h.state;
      final pending = h.workflow.readLatest(
        readState: () => h.state,
        isDisposed: () => h.disposed,
      );
      h.complete(0, sequences: [1]);
      expect((await pending)!.entries.single.sequence, 1);
      expect(h.state, same(initial));
      expect(h.ready.activity, isNull);
      expect(h.session.timelineRequests, 0);
    },
  );

  test(
    'notification reads discard stale revisions, handoff, and disposal',
    () async {
      for (final boundary in ['revision', 'recipient', 'handoff', 'disposed']) {
        final h = _Harness();
        final pending = h.workflow.readLatest(
          readState: () => h.state,
          isDisposed: () => h.disposed,
        );
        switch (boundary) {
          case 'revision':
            h.state = h.ready.withRecipient(_player(revision: 11));
          case 'recipient':
            h.state = h.ready.withRecipient(_player(actor: 'other'));
          case 'handoff':
            h.state = h.ready.withLocalHandoff(
              const LocalHandoffState.awaitingConfirmation(
                playerId: 'other',
                playerName: 'Other',
              ),
            );
          case 'disposed':
            h.disposed = true;
        }
        h.complete(0, sequences: [1]);
        expect(await pending, isNull, reason: boundary);
        expect(h.ready.activity, isNull);
      }
    },
  );

  test(
    'uses engine cursors and categories, retains pages and reuses the stamped timeline',
    () async {
      final h = _Harness();
      final first = h.inspect();
      h.complete(0, cursor: 3, sequences: [4, 3]);
      await first;
      final next = h.inspect(earlier: true);
      expect(h.session.requests.last.cursor, 3);
      h.complete(1, sequences: [2, 1]);
      await next;
      expect(h.ready.activity!.history!.entries.map((e) => e.sequence), [
        4,
        3,
        2,
        1,
      ]);
      expect(h.session.timelineRequests, 1);
      await h.inspect(earlier: true);
      expect(h.session.requests.length, 2);
      final filtered = h.inspect(category: ActivityCategoryView.city);
      expect(h.ready.activity!.history, isNull);
      h.complete(2, category: ActivityCategoryView.city);
      await filtered;
      expect(h.session.requests.last.category, ActivityCategoryView.city);
      expect(h.session.requests.last.cursor, isNull);
      expect(h.session.timelineRequests, 1);
    },
  );

  test(
    'later filters win and closing discards both late pages and timelines',
    () async {
      final h = _Harness();
      final first = h.inspect();
      final second = h.inspect(category: ActivityCategoryView.city);
      h.complete(1, category: ActivityCategoryView.city);
      await second;
      final ready = h.state;
      h.complete(0);
      await first;
      expect(h.state, same(ready));
      final timeline = Completer<ActivityTimelineView>();
      h.close();
      h.session.onTimeline = (_) => timeline.future;
      final next = h.inspect();
      h.complete(2);
      await Future<void>.delayed(Duration.zero);
      h.close();
      timeline.complete(h.timeline());
      await next;
      expect(h.ready.activity, isNull);
      expect(h.diagnostics, isEmpty);
    },
  );

  test(
    'recipient replacement, handoff, AI and disposal clear private reads',
    () async {
      for (final mode in [
        'recipient',
        'revision',
        'handoff',
        'ai',
        'dispose',
      ]) {
        final h = _Harness();
        final pending = h.inspect();
        switch (mode) {
          case 'recipient':
            h.state = h.ready.withRecipient(_player(actor: 'other'));
          case 'revision':
            h.state = h.ready.withRecipient(_player(revision: 11));
          case 'handoff':
            h.state = h.ready.withLocalHandoff(
              const LocalHandoffState.switching(
                playerId: 'other',
                playerName: 'Other',
              ),
            );
          case 'ai':
            h.state = h.ready.withLocalAiTurn(
              const LocalAiTurnState.running('ai'),
            );
          case 'dispose':
            h.disposed = true;
            h.close();
        }
        h.complete(0);
        await pending;
        expect(h.ready.activity, isNull, reason: mode);
        expect(h.session.timelineRequests, 0);
      }
    },
  );

  test(
    'an older page failure preserves already loaded history for explicit retry',
    () async {
      final h = _Harness();
      final first = h.inspect();
      h.complete(0, cursor: 3, sequences: [4, 3]);
      await first;
      final next = h.inspect(earlier: true);
      h.pending[1].completeError(
        const ActivitySessionException(code: 'offline', message: 'offline'),
      );
      await next;
      expect(h.ready.activity!.failure, ActivityFailureCode.requestFailed);
      expect(h.ready.activity!.history!.entries.length, 2);
      final retry = h.inspect(earlier: true);
      h.complete(2, sequences: [2, 1]);
      await retry;
      expect(h.ready.activity!.failure, isNull);
      expect(h.ready.activity!.history!.entries.length, 4);
    },
  );

  test(
    'incompatible responses fail closed and a resync invalidates loaded history',
    () async {
      final h = _Harness();
      final bad = h.inspect();
      h.complete(0, category: ActivityCategoryView.city);
      await bad;
      expect(
        h.ready.activity!.failure,
        ActivityFailureCode.responseIncompatible,
      );
      final retry = h.inspect();
      h.pending[1].completeError(
        ActivitySessionException(
          code: 'stale_revision',
          message: 'resync',
          resyncedPlayer: _player(revision: 11),
        ),
      );
      await retry;
      expect(h.ready.recipient.stamp.revision, 11);
      expect(h.ready.activity, isNull);
    },
  );
}

PlayerMapView _player({String actor = 'preview-player', int revision = 10}) =>
    PlayerMapView.preview(
      turn: 1,
      units: const [],
      pendingAction: null,
      actorPlayerId: actor,
      stamp: testSessionStamp(revision: revision),
    );

final class _Harness {
  _Harness() {
    session.onHistory = (_, _, _) {
      final result = Completer<ActivityHistoryView>();
      pending.add(result);
      return result.future;
    };
    session.onTimeline = (_) async => timeline();
    workflow = ActivityWorkflow(
      session: session,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }
  final session = FakeActivitySession(player: _player());
  final pending = <Completer<ActivityHistoryView>>[];
  final diagnostics = <String>[];
  late final ActivityWorkflow workflow;
  GameSessionState state = GameSessionReady.initial(
    testMapScene().withPlayer(_player()),
  );
  bool disposed = false;
  GameSessionReady get ready => state as GameSessionReady;
  Future<void> inspect({
    ActivityCategoryView? category,
    bool earlier = false,
  }) => workflow.inspect(
    category: category,
    earlier: earlier,
    readState: () => state,
    publish: (value) => state = value,
    isDisposed: () => disposed,
  );
  void close() =>
      workflow.close(readState: () => state, publish: (value) => state = value);
  void complete(
    int index, {
    ActivityCategoryView? category,
    int? cursor,
    List<int> sequences = const [],
  }) => pending[index].complete(
    ActivityHistoryView(
      stamp: session.player.stamp,
      recipientPlayerId: session.player.actorPlayerId,
      currentTurn: session.player.turn,
      startedAtRevision: 0,
      truncated: false,
      category: category,
      nextBeforeSequence: cursor,
      entries: [
        for (final sequence in sequences)
          ActivityEntryView(
            sequence: sequence,
            revision: 5,
            turn: 1,
            category: category ?? ActivityCategoryView.other,
            kind: TurnActivityKindView.playerResigned,
            subjects: [],
          ),
      ],
    ),
  );
  ActivityTimelineView timeline() => ActivityTimelineView(
    stamp: session.player.stamp,
    recipientPlayerId: session.player.actorPlayerId,
    currentTurn: session.player.turn,
    startedAtRevision: 0,
    truncated: false,
    points: [],
  );
}
