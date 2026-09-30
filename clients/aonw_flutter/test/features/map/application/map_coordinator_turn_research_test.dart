import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_session_port.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/turns/application/automatic_turn_policy.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const _unit = PendingUnitTurnActionView(
  unitId: 'preview-commander',
  coordinate: (col: 0, row: 0),
);
const _city = PendingCityProductionTurnActionView(
  cityId: 'preview-city',
  coordinate: (col: 1, row: 1),
);
const _research = PendingResearchTurnActionView();

void main() {
  for (final target in [_unit, _city]) {
    test(
      'required research exits to ${target.runtimeType} after ACK',
      () async {
        final h = _Harness();
        await h.start();
        final navigation = h.navigate(target: target);
        await pumpEventQueue();
        expect(h.session.researchCancellationCalls, 1);
        expect(
          h.ready.recipient.pendingAction,
          isA<PendingResearchSelectionView>(),
        );
        expect(h.ready.interaction.selectedUnitId, isNull);
        expect(h.ready.interaction.production, isNull);
        expect(h.focused, isEmpty);
        h.accept();
        await navigation;
        expect(h.ready.recipient.pendingAction, isNull);
        expect(h.ready.recipient.stamp.revision, 1);
        expect(h.focused.single, same(target));
        expect(h.session.pendingTurnActionsRevisions.last, 1);
        expect(h.session.endTurnCalls, 0);
        if (target == _city) {
          expect(h.ready.interaction.production?.catalogOpen, isTrue);
        } else {
          expect(h.ready.interaction.selectedUnitId, 'preview-commander');
        }
      },
    );
  }

  for (final entry in [(step: 1, target: _unit), (step: -1, target: _city)]) {
    test(
      'required research cursor resolves step ${entry.step} before ACK',
      () async {
        final h = _Harness();
        await h.start();
        final navigation = h.navigate(step: entry.step);
        await pumpEventQueue();
        h.accept();
        await navigation;
        expect(h.focused.single, same(entry.target));
        expect(h.session.researchCancellationCalls, 1);
      },
    );
  }

  test(
    'choosing required research itself preserves the canonical choice',
    () async {
      final h = _Harness();
      await h.start();
      await h.navigate(target: _research);
      expect(h.session.researchCancellationCalls, 0);
      expect(
        h.ready.recipient.pendingAction,
        isA<PendingResearchSelectionView>(),
      );
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.focused.single, same(_research));
    },
  );

  test(
    'rejected cancellation preserves research and permits manual retry',
    () async {
      final h = _Harness();
      await h.start();
      final navigation = h.navigate(target: _unit);
      await pumpEventQueue();
      h.reply.complete(
        const ResearchCommandResultView.rejected(
          rejectionCode: ResearchRejectionCodeView.staleRevision,
        ),
      );
      await navigation;
      expect(
        h.ready.recipient.pendingAction,
        isA<PendingResearchSelectionView>(),
      );
      expect(h.ready.research.failure, isNotNull);
      expect(h.focused, isEmpty);
      h.reply = Completer<ResearchCommandResultView>();
      final retry = h.navigate(target: _unit);
      await pumpEventQueue();
      h.accept();
      await retry;
      expect(h.ready.recipient.pendingAction, isNull);
      expect(h.focused.single, same(_unit));
      expect(h.session.researchCancellationCalls, 2);
    },
  );

  test(
    'target removed after ACK cannot focus different work or end turn',
    () async {
      final h = _Harness();
      await h.start();
      final navigation = h.navigate(target: _unit);
      await pumpEventQueue();
      h.afterActions = [_city, _research];
      h.accept();
      await navigation;
      expect(h.ready.recipient.pendingAction, isNull);
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.ready.interaction.production, isNull);
      expect(h.focused, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'input lost during cancellation stops the continuation after ACK',
    () async {
      final h = _Harness();
      await h.start();
      final navigation = h.navigate(target: _unit);
      await pumpEventQueue();
      h.available = false;
      h.focusAvailable = false;
      h.accept();
      await navigation;
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.focused, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'closing its own research owner does not invalidate the continuation',
    () async {
      final h = _Harness();
      await h.start();
      final subscription = h.controller.changes.listen((state) {
        if (state is GameSessionReady &&
            state.recipient.pendingAction == null) {
          h.available = false;
        }
      });
      addTearDown(subscription.cancel);
      final navigation = h.navigate(target: _unit);
      await pumpEventQueue();
      h.accept();
      await navigation;
      expect(h.available, isFalse);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(h.focused.single, same(_unit));
    },
  );

  test('automatic navigation never sends research cancellation', () async {
    final h = _Harness();
    await h.start();
    await h.controller.navigateTurnActions(
      step: 1,
      automatic: (_, _) => const AutomaticTurnPolicy(advanceActions: false),
      inputAvailable: () => true,
    );
    expect(h.session.researchCancellationCalls, 0);
    expect(
      h.ready.recipient.pendingAction,
      isA<PendingResearchSelectionView>(),
    );
  });
}

final class _Harness {
  _Harness() {
    final scene = testMapScene(
      units: [testVisibleUnit()],
      cities: [testCityView()],
      pendingAction: const PendingResearchSelectionView(),
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(revision: 1),
      cityInspection: testCityInspectionView(),
    );
    session.pendingTurnActionsHandler = (revision) async =>
        PendingTurnActionsView(
          stamp: testSessionStamp(revision: revision),
          actorPlayerId: 'preview-player',
          canActivate: true,
          actions: revision == 0 ? [_unit, _city, _research] : afterActions,
        );
    session.researchCancellationHandler = (_) => reply.future;
    controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
    );
  }
  late final FakeGameSession session;
  late final MapCoordinator controller;
  var reply = Completer<ResearchCommandResultView>();
  var afterActions = <PendingTurnActionView>[_unit, _city, _research];
  var available = true;
  var focusAvailable = true;
  final focused = <PendingTurnActionView>[];
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> start() async {
    addTearDown(controller.dispose);
    await controller.load();
    await pumpEventQueue();
  }

  Future<void> navigate({PendingTurnActionView? target, int step = 1}) =>
      controller.navigateTurnActions(
        step: step,
        target: target,
        endWhenEmpty: true,
        inputAvailable: () => available,
        focusAvailable: () => focusAvailable,
        onFocused: focused.add,
      );

  void accept() => reply.complete(
    ResearchCommandResultView.accepted(
      player: PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
        cities: [testCityView()],
      ),
    ),
  );
}
