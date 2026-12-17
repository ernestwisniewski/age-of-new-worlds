import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'map_active_order_cancellation_fixture.dart';

void main() {
  test('read-only viewer does not query gameplay capabilities', () async {
    final actions = _DeferredUnitActions();
    final session = FakeGameSession.success(
      testMapScene(units: [testVisibleUnit()]),
      reachableResult: testReachableView(),
    );
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(
        session,
        unitActions: actions,
      ).forViewer(map: session),
    );
    addTearDown(coordinator.dispose);
    await coordinator.load();
    coordinator.select((col: 0, row: 0));
    await pumpEventQueue();
    expect(actions.queries, isEmpty);
    expect(_deck(coordinator).loading, isFalse);
    expect(_deck(coordinator).options, isNull);
    expect(_deck(coordinator).queryFailure, isNull);
  });

  test(
    'selection loads only that owned unit and blocks commands before response',
    () async {
      final session = _DeferredUnitActions();
      final coordinator = _coordinator(session);
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.select((col: 0, row: 0));
      expect(_deck(coordinator).loading, isTrue);
      expect(_deck(coordinator).options, isNull);
      await pumpEventQueue();
      expect(session.queries.single.unitId, 'preview-commander');
      expect(session.queries.single.revision, 0);

      coordinator.executeUnitAction(UnitActionKindView.skip);
      expect(session.commandCalls, 0);
      session.queries.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();
      expect(_deck(coordinator).loading, isFalse);
      expect(_deck(coordinator).options?.canSkip, isTrue);
    },
  );

  test(
    'changing selection discards old options even at the same revision',
    () async {
      final session = _DeferredUnitActions();
      final coordinator = _coordinator(session);
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.select((col: 0, row: 0));
      await pumpEventQueue();
      coordinator.select((col: 1, row: 0));
      await pumpEventQueue();
      expect(session.queries.map((request) => request.unitId), [
        'preview-commander',
        'second-unit',
      ]);
      session.queries.first.result.complete(testUnitActionOptions());
      await pumpEventQueue();
      expect(_deck(coordinator).unitId, 'second-unit');
      expect(_deck(coordinator).options, isNull);
      session.queries.last.result.complete(
        testUnitActionOptions(unitId: 'second-unit', enabled: false),
      );
      await pumpEventQueue();
      expect(_deck(coordinator).options?.canSkip, isFalse);
    },
  );

  for (final viaSecondUnit in [false, true]) {
    final path = viaSecondUnit ? 'A-B-A' : 'A-A';
    test('$path ignores obsolete active orders at the same revision', () async {
      final session = _DeferredUnitActions();
      final coordinator = _coordinator(session);
      addTearDown(coordinator.dispose);
      await coordinator.load();
      final units = [
        'preview-commander',
        if (viaSecondUnit) 'second-unit',
        'preview-commander',
      ];
      for (final unit in units) {
        coordinator.selectUnit(unit);
        await pumpEventQueue();
      }
      expect(session.queries.map((q) => q.unitId), units);
      final latestQuery = _deck(coordinator).queryCorrelationId;
      final old = testUnitActionOptions(
        hasCancelableOrder: true,
        activeOrder: cancellationOrder(
          ActiveUnitOrderCancelCommandView.workerJobCancel,
        ),
      );
      final latest = testUnitActionOptions(
        hasCancelableOrder: true,
        activeOrder: cancellationOrder(
          ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
        ),
      );
      if (viaSecondUnit) {
        session.queries.first.result.complete(old);
        await pumpEventQueue();
        expect(_deck(coordinator).loading, isTrue);
        expect(_deck(coordinator).options, isNull);
      }
      session.queries.last.result.complete(latest);
      await pumpEventQueue();
      if (viaSecondUnit) {
        session.queries[1].result.completeError(
          const UnitActionSessionException(
            code: 'session_not_open',
            message: 'Obsolete B',
          ),
        );
      } else {
        session.queries.first.result.complete(old);
      }
      await pumpEventQueue();
      final deck = _deck(coordinator);
      expect(deck.queryFailure, isNull);
      expect(deck.queryCorrelationId, latestQuery);
      expect(deck.options, same(latest));
      expect(
        coordinator.captureActiveOrderCancellation(
          expectedOptions: old,
          expectedOrder: old.activeOrder!,
        ),
        isNull,
      );
      final current = coordinator.captureActiveOrderCancellation(
        expectedOptions: latest,
        expectedOrder: latest.activeOrder!,
      );
      expect(current?.queryCorrelationId, latestQuery);
      expect(session.commandCalls, 0);
    });
  }

  test(
    'every recipient update clears permissions before publication and reloads',
    () async {
      final player = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
      );
      final session = _DeferredUnitActions(
        commandResult: UnitActionResultView.accepted(
          action: UnitActionKindView.skip,
          unitId: 'preview-commander',
          player: player,
        ),
      );
      final coordinator = _coordinator(session);
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.select((col: 0, row: 0));
      await pumpEventQueue();
      session.queries.single.result.complete(testUnitActionOptions());
      await pumpEventQueue();
      final published = <GameSessionReady>[];
      final subscription = coordinator.changes.listen((state) {
        if (state is GameSessionReady && state.recipient.stamp.revision == 1) {
          published.add(state);
        }
      });
      addTearDown(subscription.cancel);

      coordinator.executeUnitAction(UnitActionKindView.skip);
      await pumpEventQueue();
      expect(session.commandCalls, 1);
      expect(session.queries, hasLength(2));
      expect(session.queries.last.revision, 1);
      expect(published, isNotEmpty);
      expect(
        published.every(
          (state) => state.interaction.actionDeck?.options == null,
        ),
        isTrue,
      );
      expect(_deck(coordinator).loading, isTrue);
      session.queries.last.result.complete(
        testUnitActionOptions(stamp: player.stamp, enabled: false),
      );
      await pumpEventQueue();
      expect(_deck(coordinator).options?.stamp.revision, 1);
      expect(_deck(coordinator).options?.canSkip, isFalse);
    },
  );

  test('opening another session discards the first session query', () async {
    final session = _DeferredUnitActions();
    final coordinator = _coordinator(session);
    addTearDown(coordinator.dispose);
    await coordinator.load();
    coordinator.select((col: 0, row: 0));
    await pumpEventQueue();
    await coordinator.load();
    coordinator.select((col: 0, row: 0));
    await pumpEventQueue();
    session.queries.first.result.complete(testUnitActionOptions());
    await pumpEventQueue();
    expect(_deck(coordinator).options, isNull);
    session.queries.last.result.complete(testUnitActionOptions(enabled: false));
    await pumpEventQueue();
    expect(_deck(coordinator).options?.canSkip, isFalse);
  });
}

MapCoordinator _coordinator(_DeferredUnitActions actions) {
  final session = FakeGameSession.success(
    testMapScene(
      units: [
        testVisibleUnit(),
        testVisibleUnit(id: 'second-unit', coordinate: (col: 1, row: 0)),
      ],
    ),
    reachableResult: testReachableView(),
  );
  return MapCoordinator(
    capabilities: testGameSessionCapabilities(session, unitActions: actions),
  );
}

ActionDeckViewState _deck(MapCoordinator coordinator) =>
    (coordinator.state as GameSessionReady).interaction.actionDeck!;

final class _DeferredUnitActions implements UnitActionSessionPort {
  _DeferredUnitActions({this.commandResult});
  final UnitActionResultView? commandResult;
  final queries =
      <
        ({int revision, String unitId, Completer<UnitActionOptionsView> result})
      >[];
  int commandCalls = 0;

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    final result = Completer<UnitActionOptionsView>();
    queries.add((revision: expectedRevision, unitId: unitId, result: result));
    return result.future;
  }

  @override
  Future<UnitActionResultView> executeUnitAction({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
  }) async {
    commandCalls += 1;
    return commandResult ?? (throw StateError('No command fixture.'));
  }
}
