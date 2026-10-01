part of 'map_coordinator_turn_test.dart';

void observedTurnTests() {
  test(
    'unit queries suspend for historical AI frames and resume at final state',
    () async {
      final session = _observedSession(withUnit: true);
      final options = _RetainedSelectedUnitSession();
      final controller = _controller(
        session,
        unitActions: options,
        logistics: options,
      );
      addTearDown(controller.dispose);
      final gates = <Completer<void>>[];
      controller.waitForCommandEffects = () {
        // The gateway has retained the engine's final player before frame playback.
        options.retainedRevision = 4;
        final gate = Completer<void>();
        gates.add(gate);
        return gate.future;
      };
      await controller.startLocalMatch(_localEntry, _localSetup());
      controller.select((col: 0, row: 0));
      await pumpEventQueue();
      expect(options.queryRevisions, [0]);
      expect(options.logisticsQueryRevisions, [0]);
      expect(
        (controller.state as GameSessionReady).interaction.actionDeck?.options,
        isNotNull,
      );

      controller.endTurn();
      await pumpEventQueue();
      for (var revision = 2; revision <= 4; revision++) {
        final ready = controller.state as GameSessionReady;
        expect(ready.recipient.stamp.revision, revision);
        expect(ready.localAiTurn.inFlight, isTrue);
        expect(ready.interaction.actionDeck?.options, isNull);
        expect(ready.interaction.actionDeck?.loading, isFalse);
        expect(ready.interaction.actionDeck?.queryFailure, isNull);
        expect(ready.interaction.unitLogistics?.options, isNull);
        expect(ready.interaction.unitLogistics?.failure, isNull);
        expect(options.queryRevisions, [0]);
        expect(options.logisticsQueryRevisions, [0]);
        gates.last.complete();
        await pumpEventQueue();
      }
      final completed = controller.state as GameSessionReady;
      expect(completed.localAiTurn.phase, LocalAiTurnPhase.idle);
      expect(completed.commandFrame, isNull);
      expect(options.queryRevisions, [0, 4]);
      expect(options.logisticsQueryRevisions, [0, 4]);
      expect(completed.interaction.actionDeck?.queryFailure, isNull);
      expect(completed.interaction.actionDeck?.options?.stamp.revision, 4);
      expect(completed.interaction.unitLogistics?.failure, isNull);
      expect(completed.interaction.unitLogistics?.options?.stamp.revision, 4);
      expect(gates, hasLength(3));
    },
  );

  test(
    'presents each AI frame before advancing and queries only the final revision',
    () async {
      final session = _observedSession();
      final controller = _controller(session);
      addTearDown(controller.dispose);
      final gates = <Completer<void>>[];
      controller.waitForCommandEffects = () {
        final gate = Completer<void>();
        gates.add(gate);
        return gate.future;
      };
      await controller.startLocalMatch(_localEntry, _localSetup());
      await Future<void>.delayed(Duration.zero);
      final initialQueries = session.researchOptionCalls;
      controller.endTurn();
      await Future<void>.delayed(Duration.zero);
      for (var revision = 2; revision <= 4; revision++) {
        final ready = controller.state as GameSessionReady;
        expect(ready.recipient.stamp.revision, revision);
        expect(ready.commandFrame!.player, same(ready.recipient));
        expect(ready.localAiTurn.inFlight, isTrue);
        expect(session.researchOptionCalls, initialQueries);
        controller.endTurn();
        expect(session.endTurnCalls, 1);
        gates.last.complete();
        await Future<void>.delayed(Duration.zero);
      }
      final completed = controller.state as GameSessionReady;
      expect(completed.localAiTurn.phase, LocalAiTurnPhase.idle);
      expect(completed.recipient.stamp.revision, 4);
      expect(completed.commandFrame, isNull);
      expect(gates, hasLength(3));
      expect(session.researchOptionCalls, initialQueries + 1);
    },
  );

  test(
    'reloading during AI presentation discards the remaining old frames',
    () async {
      final session = _observedSession();
      final controller = _controller(session);
      addTearDown(controller.dispose);
      final gate = Completer<void>();
      var calls = 0;
      controller.waitForCommandEffects = () {
        calls++;
        return gate.future;
      };
      await controller.startLocalMatch(_localEntry, _localSetup());
      controller.endTurn();
      await Future<void>.delayed(Duration.zero);
      expect(
        (controller.state as GameSessionReady).recipient.stamp.revision,
        2,
      );
      await controller.load();
      gate.complete();
      await Future<void>.delayed(Duration.zero);
      final ready = controller.state as GameSessionReady;
      expect(ready.recipient.actorPlayerId, 'preview-player');
      expect(ready.recipient.stamp.revision, 0);
      expect(ready.commandFrame, isNull);
      expect(calls, 1);
    },
  );
}

FakeGameSession _observedSession({bool withUnit = false}) =>
    FakeGameSession.success(
      withUnit
          ? testMapScene().withPlayer(_observedPlayer(0, withUnit: true))
          : testMapScene(),
      reachableResult: withUnit
          ? testReachableView(stateDigest: _observedPlayer(0).stamp.stateDigest)
          : null,
      turnResult: TurnCommandResultView.accepted(
        player: _observedPlayer(1, withUnit: withUnit),
        activities: const [],
        evidence: _turnEvidence,
      ),
      aiTurnResults: [
        LocalAiTurnExecutionView(
          aiPlayerId: 'player-2',
          executedCommands: 3,
          completedTurn: true,
          player: _observedPlayer(4, withUnit: withUnit),
          frames: [
            for (var revision = 2; revision <= 4; revision++)
              MapCommandFrameView(
                player: _observedPlayer(revision, withUnit: withUnit),
              ),
          ],
        ),
      ],
    );

PlayerMapView _observedPlayer(int revision, {bool withUnit = false}) =>
    PlayerMapView.preview(
      actorPlayerId: 'player-1',
      stamp: testSessionStamp(
        revision: revision,
        stateDigest: '$revision'.padLeft(64, 'a'),
      ),
      turn: revision == 4 ? 2 : 1,
      pendingAction: null,
      units: withUnit ? [testVisibleUnit(ownerPlayerId: 'player-1')] : const [],
    );

final class _RetainedSelectedUnitSession
    implements UnitActionSessionPort, UnitLogisticsSessionPort {
  var retainedRevision = 0;
  final queryRevisions = <int>[];
  final logisticsQueryRevisions = <int>[];

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    queryRevisions.add(expectedRevision);
    if (expectedRevision != retainedRevision) {
      throw const UnitActionSessionException(
        code: 'invalid_session_protocol',
        message: 'Historical frame cannot query the retained engine state.',
      );
    }
    return testUnitActionOptions(
      unitId: unitId,
      stamp: _observedPlayer(expectedRevision).stamp,
    );
  }

  @override
  Future<UnitLogisticsOptionsView> unitLogisticsOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    logisticsQueryRevisions.add(expectedRevision);
    if (expectedRevision != retainedRevision) {
      throw const UnitLogisticsSessionException(
        code: 'invalid_session_protocol',
        message: 'Historical frame cannot query the retained engine state.',
      );
    }
    return UnitLogisticsOptionsView(
      movementUnitsPerPoint: 2,
      merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
      merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
      stamp: _observedPlayer(expectedRevision).stamp,
      unitId: unitId,
      autoExplore: null,
      merchantRouteDestinations: const [],
      merchantTravelDestinations: const [],
      detachments: const [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
