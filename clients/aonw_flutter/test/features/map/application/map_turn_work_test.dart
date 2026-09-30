import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/application/turn_session_port.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test('loads engine work once and retains it across UI selections', () async {
    final h = _Harness();
    addTearDown(h.coordinator.dispose);
    await h.coordinator.load();
    expect(h.work.loading, isTrue);
    expect(h.work.view, isNull);
    await pumpEventQueue();
    h.coordinator.select((col: 0, row: 0));
    await pumpEventQueue();
    expect(h.requests, hasLength(1));
    final result = h.result();
    h.requests.single.complete(result);
    await pumpEventQueue();
    expect(h.work.view, same(result));
    expect(h.work.loading, isFalse);
    h.coordinator.select((col: 2, row: 1));
    await pumpEventQueue();
    expect(h.work.view, same(result));
    expect(h.requests, hasLength(1));
    expect(h.session.endTurnCalls, 0);
  });

  for (final mismatch in ['actor', 'revision', 'digest', 'map', 'ruleset']) {
    test('rejects mismatched engine work $mismatch', () async {
      final h = _Harness();
      addTearDown(h.coordinator.dispose);
      await h.coordinator.load();
      await pumpEventQueue();
      final original = h.ready.recipient.stamp;
      h.requests.single.complete(
        h.result(
          actor: mismatch == 'actor' ? 'foreign-player' : null,
          stamp: SessionStampView(
            revision: mismatch == 'revision' ? 1 : original.revision,
            stateDigest: mismatch == 'digest' ? 'd' * 64 : original.stateDigest,
            mapHash: mismatch == 'map' ? 'e' * 64 : original.mapHash,
            rulesetHash: mismatch == 'ruleset'
                ? 'f' * 64
                : original.rulesetHash,
          ),
        ),
      );
      await pumpEventQueue();
      expect(h.work.view, isNull);
      expect(h.work.loading, isFalse);
      expect(h.work.failure?.code, TurnFailureViewCode.responseIncompatible);
      expect(h.session.endTurnCalls, 0);
    });
  }

  test(
    'reload discards late results even with the same actor and stamp',
    () async {
      final h = _Harness();
      addTearDown(h.coordinator.dispose);
      await h.coordinator.load();
      await pumpEventQueue();
      await h.coordinator.load();
      await pumpEventQueue();
      expect(h.requests, hasLength(2));
      h.requests.first.complete(h.result());
      await pumpEventQueue();
      expect(h.work.view, isNull);
      expect(h.work.loading, isTrue);
      final current = h.result(actions: const []);
      h.requests.last.complete(current);
      await pumpEventQueue();
      expect(h.work.view, same(current));
    },
  );

  test(
    'recipient updates invalidate work before publication and reload',
    () async {
      final nextPlayer = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
      );
      final h = _Harness(afterSkip: nextPlayer);
      addTearDown(h.coordinator.dispose);
      await h.coordinator.load();
      h.coordinator.select((col: 0, row: 0));
      await pumpEventQueue();
      h.requests.single.complete(h.result());
      await pumpEventQueue();
      final published = <GameSessionReady>[];
      final subscription = h.coordinator.changes.listen((state) {
        if (state is GameSessionReady && state.recipient.stamp.revision == 1) {
          published.add(state);
        }
      });
      addTearDown(subscription.cancel);
      h.coordinator.executeUnitAction(UnitActionKindView.skip);
      await pumpEventQueue();
      expect(h.ready.recipient.stamp.revision, 1);
      expect(h.session.pendingTurnActionsRevisions, [0, 1]);
      expect(published, isNotEmpty);
      expect(
        published.every((state) => state.turnAction.pendingWork.view == null),
        isTrue,
      );
      expect(h.work.loading, isTrue);
      h.requests.last.complete(
        h.result(stamp: nextPlayer.stamp, actions: const []),
      );
      await pumpEventQueue();
      expect(h.work.view?.stamp.revision, 1);
      expect(h.work.view?.actions, isEmpty);
    },
  );

  test('manual retry replaces a failed cache with fresh engine work', () async {
    final h = _Harness();
    addTearDown(h.coordinator.dispose);
    await h.coordinator.load();
    await pumpEventQueue();
    h.requests.single.completeError(
      const TurnSessionException(code: 'offline', message: 'Unavailable'),
    );
    await pumpEventQueue();
    expect(h.work.failure?.code, TurnFailureViewCode.requestFailed);
    final navigation = h.coordinator.navigateTurnActions(
      step: 1,
      inputAvailable: () => true,
    );
    await pumpEventQueue();
    h.requests.last.complete(
      h.result(actions: const [PendingResearchTurnActionView()]),
    );
    await navigation;
    expect(h.work.failure, isNull);
    expect(h.work.view?.actions, hasLength(1));
    expect(h.ready.interaction.researchFocused, isTrue);
  });

  test('read-only viewer never reads gameplay turn work', () async {
    final session = FakeGameSession.success(testMapScene());
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(
        session,
      ).forViewer(map: session),
    );
    addTearDown(coordinator.dispose);
    await coordinator.load();
    await pumpEventQueue();
    expect(session.pendingTurnActionsRevisions, isEmpty);
    expect(
      (coordinator.state as GameSessionReady).turnAction.pendingWork.view,
      isNull,
    );
  });

  test(
    'disposal discards late errors without publishing diagnostics',
    () async {
      final h = _Harness();
      await h.coordinator.load();
      await pumpEventQueue();
      h.coordinator.dispose();
      h.requests.single.completeError(StateError('late failure'));
      await pumpEventQueue();
      expect(h.diagnostics, isEmpty);
    },
  );
}

final class _Harness {
  _Harness({PlayerMapView? afterSkip}) {
    session = FakeGameSession.success(
      testMapScene(units: [testVisibleUnit()]),
      reachableResult: testReachableView(),
      unitActionOptionsResult: testUnitActionOptions(),
      unitActionResult: afterSkip == null
          ? null
          : UnitActionResultView.accepted(
              action: UnitActionKindView.skip,
              unitId: 'preview-commander',
              player: afterSkip,
            ),
    );
    session.pendingTurnActionsHandler = (_) {
      final request = Completer<PendingTurnActionsView>();
      requests.add(request);
      return request.future;
    };
    coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
      diagnosticReporter: (code, error, stack) => diagnostics.add(code),
    );
  }

  late final FakeGameSession session;
  late final MapCoordinator coordinator;
  final requests = <Completer<PendingTurnActionsView>>[];
  final diagnostics = <String>[];
  GameSessionReady get ready => coordinator.state as GameSessionReady;
  TurnWorkState get work => ready.turnAction.pendingWork;

  PendingTurnActionsView result({
    String? actor,
    SessionStampView? stamp,
    List<PendingTurnActionView> actions = const [
      PendingUnitTurnActionView(
        unitId: 'preview-commander',
        coordinate: (col: 0, row: 0),
      ),
    ],
  }) => PendingTurnActionsView(
    stamp: stamp ?? ready.recipient.stamp,
    actorPlayerId: actor ?? ready.recipient.actorPlayerId,
    canActivate: true,
    actions: actions,
  );
}
