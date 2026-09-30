import 'dart:async';

import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_options_workflow.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'clears previous options before querying and retains command feedback',
    () async {
      final fixture = _Fixture();
      fixture.state = fixture.state.withInteraction(
        fixture.state.interaction.copyWith(
          actionDeck: ActionDeckViewState(
            unitId: 'preview-commander',
            options: testUnitActionOptions(),
            failure: const UnitActionFailure(
              UnitActionFailureViewCode.requestFailed,
            ),
          ),
        ),
      );

      fixture.load();
      expect(fixture.deck.loading, isTrue);
      expect(fixture.deck.options, isNull);
      expect(fixture.deck.failure, isNotNull);
      expect(fixture.session.requests.single.revision, 0);
      fixture.session.requests.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();

      expect(fixture.deck.loading, isFalse);
      expect(fixture.deck.options?.canSkip, isTrue);
      expect(fixture.deck.queryFailure, isNull);
    },
  );

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('discards a result after recipient $field changes', () async {
      final fixture = _Fixture();
      fixture.load();
      final stamp = SessionStampView(
        revision: field == 'revision' ? 1 : 0,
        stateDigest: field == 'stateDigest' ? 'd' * 64 : 'b' * 64,
        mapHash: field == 'mapHash' ? 'd' * 64 : 'a' * 64,
        rulesetHash: field == 'rulesetHash' ? 'd' * 64 : 'c' * 64,
      );
      fixture.state = fixture.state.withRecipient(
        PlayerMapView.preview(
          actorPlayerId: 'preview-player',
          stamp: stamp,
          turn: 1,
          pendingAction: null,
          units: [testVisibleUnit()],
        ),
      );
      fixture.session.requests.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();

      expect(fixture.deck.options, isNull);
      expect(fixture.published, hasLength(1));
    });
  }

  test(
    'discards a response when the recipient changes at the same stamp',
    () async {
      final fixture = _Fixture();
      fixture.load();
      fixture.state = fixture.state.withRecipient(
        PlayerMapView.preview(
          actorPlayerId: 'player-2',
          stamp: testSessionStamp(),
          turn: 1,
          pendingAction: null,
          units: [testVisibleUnit(ownerPlayerId: 'player-2')],
        ),
      );
      fixture.session.requests.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();
      expect(fixture.published, hasLength(1));
      expect(fixture.deck.options, isNull);
    },
  );

  test(
    'discards a response after session replacement with identical game facts',
    () async {
      final fixture = _Fixture();
      fixture.load();
      fixture.scope = Object();
      fixture.session.requests.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();
      expect(fixture.published, hasLength(1));
    },
  );

  test('only the latest query may update a reselected unit', () async {
    final fixture = _Fixture();
    fixture.load();
    fixture.load();
    fixture.session.requests.last.result.complete(
      testUnitActionOptions(enabled: false),
    );
    await pumpEventQueue();
    final latest = fixture.deck.options;
    fixture.session.requests.first.result.complete(testUnitActionOptions());
    await pumpEventQueue();
    expect(fixture.deck.options, same(latest));
    expect(fixture.deck.options?.canSkip, isFalse);
  });

  test('selection changes discard old successes and errors', () async {
    final fixture = _Fixture();
    fixture.load();
    fixture.state = fixture.state.withInteraction(const MapInteractionState());
    fixture.session.requests.single.result.completeError(
      const UnitActionSessionException(
        code: 'invalid_session_protocol',
        message: 'old',
      ),
    );
    await pumpEventQueue();
    expect(fixture.published, hasLength(1));
    expect(fixture.diagnostics, isEmpty);
  });

  test('mismatched result fails closed with separate query feedback', () async {
    final fixture = _Fixture();
    fixture.load();
    fixture.session.requests.single.result.complete(
      testUnitActionOptions(unitId: 'another-unit'),
    );
    await pumpEventQueue();
    expect(fixture.deck.loading, isFalse);
    expect(fixture.deck.options, isNull);
    expect(fixture.deck.failure, isNull);
    expect(
      fixture.deck.queryFailure?.code,
      UnitActionFailureViewCode.responseIncompatible,
    );
  });

  test(
    'session failure leaves commands unavailable and reports diagnostics',
    () async {
      final fixture = _Fixture();
      fixture.load();
      fixture.session.requests.single.result.completeError(
        UnitActionSessionException(
          code: 'session_not_open',
          message: 'closed',
          diagnosticCause: StateError('session disappeared'),
        ),
      );
      await pumpEventQueue();
      expect(fixture.deck.loading, isFalse);
      expect(fixture.deck.options, isNull);
      expect(
        fixture.deck.queryFailure?.code,
        UnitActionFailureViewCode.sessionUnavailable,
      );
      expect(fixture.diagnostics, ['session_not_open']);
    },
  );

  test('disposed workflow owner discards response', () async {
    final fixture = _Fixture();
    fixture.load();
    fixture.disposed = true;
    fixture.session.requests.single.result.complete(testUnitActionOptions());
    await pumpEventQueue();
    expect(fixture.published, hasLength(1));
  });

  test('AI presentation discards a previously pending query failure', () async {
    final fixture = _Fixture();
    fixture.load();
    fixture.state = fixture.state.withLocalAiTurn(
      const LocalAiTurnState.running('player-2'),
    );
    fixture.session.requests.single.result.completeError(
      const UnitActionSessionException(
        code: 'invalid_session_protocol',
        message: 'Engine has already retained its final player.',
      ),
    );
    await pumpEventQueue();
    expect(fixture.published, hasLength(1));
    expect(fixture.deck.queryFailure, isNull);
    expect(fixture.diagnostics, isEmpty);
  });
}

final class _Fixture {
  _Fixture() {
    workflow = UnitActionOptionsWorkflow(
      session: session,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }

  final session = _DeferredSession();
  late final UnitActionOptionsWorkflow workflow;
  GameSessionReady state =
      GameSessionReady.initial(
        testMapScene(units: [testVisibleUnit()]),
      ).withInteraction(
        const MapInteractionState(
          selected: (col: 0, row: 0),
          selectedUnitId: 'preview-commander',
          actionDeck: ActionDeckViewState(unitId: 'preview-commander'),
        ),
      );
  final published = <GameSessionReady>[];
  final diagnostics = <String>[];
  Object scope = Object();
  bool disposed = false;
  ActionDeckViewState get deck => state.interaction.actionDeck!;

  void load() => workflow.load(
    unitId: 'preview-commander',
    readState: () => state,
    publish: (value) {
      state = value;
      published.add(value);
    },
    readScope: () => scope,
    isDisposed: () => disposed,
  );
}

final class _DeferredSession implements UnitActionSessionPort {
  final requests =
      <
        ({int revision, String unitId, Completer<UnitActionOptionsView> result})
      >[];

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    final result = Completer<UnitActionOptionsView>();
    requests.add((revision: expectedRevision, unitId: unitId, result: result));
    return result.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
