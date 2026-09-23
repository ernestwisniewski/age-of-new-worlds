import 'dart:async';

import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/application/resource_trade_offers_workflow.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/resource_trade_offers_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'fetches only on demand and keeps unrelated presentation state',
    () async {
      final h = _Harness();
      expect(h.session.tradeOffersRequests, isEmpty);
      final research = h.ready.research;
      final request = h.inspect();
      expect(h.ready.diplomacy.tradeOffers!.loading, isTrue);
      h.pending[0].complete(h.page());
      await request;
      expect(h.ready.diplomacy.tradeOffers!.view!.maximumGoldPerTurn, 19);
      expect(h.ready.research, same(research));
      expect(h.session.tradeOffersRequests, [(0, 'player-2')]);
      h.close();
      expect(h.ready.diplomacy.tradeOffers, isNull);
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
        (h) => h.state = h.ready.withLocalAiTurn(
          const LocalAiTurnState.running('player-2'),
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

  test('rejects wrong contacts, reports failures and allows retry', () async {
    final h = _Harness();
    final first = h.inspect();
    h.pending[0].complete(h.page(target: 'player-3'));
    await first;
    expect(
      h.ready.diplomacy.tradeOffers!.failure!.code,
      DiplomacyFailureCode.responseIncompatible,
    );
    final failed = h.inspect();
    h.pending[1].completeError(StateError('transport'));
    await failed;
    expect(
      h.ready.diplomacy.tradeOffers!.failure!.code,
      DiplomacyFailureCode.requestFailed,
    );
    expect(h.diagnostics, ['unexpected_resource_trade_offers_failure']);
    final retry = h.inspect();
    h.pending[2].complete(h.page());
    await retry;
    expect(h.ready.diplomacy.tradeOffers!.failure, isNull);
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
    session.tradeOffersHandler = (_, _) {
      final response = Completer<ResourceTradeOffersView>();
      pending.add(response);
      return response.future;
    };
    workflow = ResourceTradeOffersWorkflow(
      session: session,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }
  late final FakeGameSession session;
  late final ResourceTradeOffersWorkflow workflow;
  late GameSessionState state;
  final pending = <Completer<ResourceTradeOffersView>>[];
  final diagnostics = <String>[];
  var disposed = false;
  GameSessionReady get ready => state as GameSessionReady;
  Future<void> inspect({String target = 'player-2'}) => workflow.inspect(
    counterpartPlayerId: target,
    readState: () => state,
    publish: (value) => state = value,
    isDisposed: () => disposed,
  );
  void close() =>
      workflow.close(readState: () => state, publish: (value) => state = value);
  ResourceTradeOffersView page({String target = 'player-2'}) =>
      ResourceTradeOffersView(
        stamp: session.scene!.player.stamp,
        counterpartPlayerId: target,
        blockedByWar: false,
        maximumGoldPerTurn: 19,
        purchases: const [],
        exchanges: const [],
      );
}
