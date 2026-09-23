import 'dart:async';

import 'package:aonw_flutter/features/diplomacy/application/diplomacy_history_workflow.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_session_port.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_history_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'loads only on demand and joins pages without sorting same-turn changes',
    () async {
      final h = _Harness();
      expect(h.session.historyRequests, isEmpty);
      final research = h.ready.research;
      final interaction = h.ready.interaction;
      final request = h.inspect();
      h.pending[0].complete(h.page(deltas: [4, 5], cursor: 4));
      await request;
      expect(h.ready.research, same(research));
      expect(h.ready.interaction, same(interaction));
      final earlier = h.inspect(earlier: true);
      await h.inspect(earlier: true);
      expect(h.session.historyRequests, [
        (0, 'player-2', null),
        (0, 'player-2', 4),
      ]);
      h.pending[1].complete(h.page(deltas: [0, 1, 2, 3]));
      await earlier;
      expect(h.ready.diplomacy.history!.view!.points.map((p) => p.delta), [
        0,
        1,
        2,
        3,
        4,
        5,
      ]);
      expect(h.ready.diplomacy.history!.view!.currentScore, 19);
      await h.inspect(earlier: true);
      expect(h.session.historyRequests, hasLength(2));
      h.close();
      expect(h.ready.diplomacy.history, isNull);
    },
  );

  test(
    'changed target, close, dispose, revision and handoff discard late results',
    () async {
      for (final invalidate in <void Function(_Harness)>[
        (h) => h.close(),
        (h) => h.disposed = true,
        (h) => h.state = h.ready.withRecipient(
          PlayerMapView.preview(
            actorPlayerId: 'other',
            stamp: testSessionStamp(),
            turn: 1,
            units: [],
            pendingAction: null,
          ),
        ),
        (h) => h.state = h.ready.withRecipient(
          PlayerMapView.preview(
            actorPlayerId: 'preview-player',
            stamp: testSessionStamp(revision: 1),
            turn: 1,
            units: [],
            pendingAction: null,
          ),
        ),
        (h) => h.state = h.ready.withLocalHandoff(
          const LocalHandoffState.switching(
            playerId: 'other',
            playerName: 'Other',
          ),
        ),
      ]) {
        for (final fail in [false, true]) {
          final h = _Harness();
          final request = h.inspect();
          invalidate(h);
          final state = h.state;
          if (fail) {
            h.pending[0].completeError(StateError('late'));
          } else {
            h.pending[0].complete(h.page());
          }
          await request;
          expect(h.state, same(state));
          expect(h.diagnostics, isEmpty);
        }
      }
      final h = _Harness();
      final first = h.inspect();
      final second = h.inspect(target: 'player-3');
      h.pending[1].complete(h.page(target: 'player-3'));
      await second;
      final current = h.state;
      h.pending[0].complete(h.page());
      await first;
      expect(h.state, same(current));
    },
  );

  test(
    'rejects mismatched state or contact and retains existing pages on retryable failure',
    () async {
      final h = _Harness();
      final first = h.inspect();
      h.pending[0].complete(h.page(target: 'player-3'));
      await first;
      expect(
        h.ready.diplomacy.history!.failure!.code,
        DiplomacyFailureCode.responseIncompatible,
      );
      final retry = h.inspect();
      h.pending[1].complete(h.page(deltas: [4, 5], cursor: 4));
      await retry;
      final before = h.ready.diplomacy.history!.view;
      final earlier = h.inspect(earlier: true);
      h.pending[2].complete(h.page(deltas: [0, 1]));
      await earlier;
      expect(h.ready.diplomacy.history!.view, same(before));
      expect(
        h.ready.diplomacy.history!.failure!.code,
        DiplomacyFailureCode.responseIncompatible,
      );
      final next = h.inspect(earlier: true);
      h.pending[3].completeError(
        const DiplomacySessionException(code: 'network', message: 'retry'),
      );
      await next;
      expect(h.ready.diplomacy.history!.view, same(before));
      expect(
        h.ready.diplomacy.history!.failure!.code,
        DiplomacyFailureCode.requestFailed,
      );
    },
  );

  test('unknown contacts do not reach the port', () async {
    final h = _Harness();
    await h.inspect(target: 'hidden');
    expect(h.session.historyRequests, isEmpty);
  });
}

final class _Harness {
  _Harness() {
    session = FakeGameSession.success(
      testMapScene(
        diplomacy: DiplomacyView(
          relations: [
            for (final target in ['player-2', 'player-3'])
              DiplomaticRelationView(
                counterpartPlayerId: target,
                status: DiplomaticRelationStatusView.neutral,
                relationScore: 19,
                statusExpiresOnTurn: null,
                lastChangedTurn: null,
                lastChangeReason: null,
              ),
          ],
          proposals: [],
          messages: [],
          resourceTradeAgreements: [],
        ),
      ),
    );
    state = GameSessionReady.initial(session.scene!);
    session.historyHandler = (_, _, _) {
      final response = Completer<DiplomacyHistoryView>();
      pending.add(response);
      return response.future;
    };
    workflow = DiplomacyHistoryWorkflow(
      session: session,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }
  late final FakeGameSession session;
  late final DiplomacyHistoryWorkflow workflow;
  late GameSessionState state;
  final pending = <Completer<DiplomacyHistoryView>>[];
  final diagnostics = <String>[];
  var disposed = false;
  GameSessionReady get ready => state as GameSessionReady;
  Future<void> inspect({String target = 'player-2', bool earlier = false}) =>
      workflow.inspect(
        counterpartPlayerId: target,
        earlier: earlier,
        readState: () => state,
        publish: (value) => state = value,
        isDisposed: () => disposed,
      );
  void close() =>
      workflow.close(readState: () => state, publish: (value) => state = value);
  DiplomacyHistoryView page({
    String target = 'player-2',
    List<int> deltas = const [1],
    int? cursor,
  }) => DiplomacyHistoryView(
    stamp: session.scene!.player.stamp,
    counterpartPlayerId: target,
    currentTurn: 1,
    currentScore: 19,
    earlierCursor: cursor,
    points: [
      for (final delta in deltas)
        DiplomacyHistoryPointView(
          turn: 1,
          delta: delta,
          scoreAfter: 5,
          reason: DiplomaticScoreChangeReasonView.manual,
        ),
    ],
  );
}
