import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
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
    test('required research yields locally to ${target.runtimeType}', () async {
      final h = _Harness();
      await h.start();
      final recipient = h.ready.recipient;
      await h.navigate(target: target);
      expect(h.session.researchCancellationCalls, 0);
      expect(h.session.researchCommandCalls, 0);
      expect(h.ready.recipient, same(recipient));
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.focused.single, same(target));
      expect(h.session.pendingTurnActionsRevisions, everyElement(0));
      expect(h.session.endTurnCalls, 0);
      if (target == _city) {
        expect(h.ready.interaction.production?.catalogOpen, isTrue);
      } else {
        expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      }
    });
  }

  for (final entry in [(step: 1, target: _unit), (step: -1, target: _city)]) {
    test(
      'cycles from research in direction ${entry.step} without cancellation',
      () async {
        final h = _Harness();
        await h.start();
        await h.navigate(step: entry.step);
        expect(h.focused.single, same(entry.target));
        await h.navigate(step: -entry.step);
        expect(h.focused.last, same(_research));
        expect(h.ready.interaction.researchFocused, isTrue);
        expect(h.session.researchCancellationCalls, 0);
        expect(h.session.researchCommandCalls, 0);
        expect(h.session.endTurnCalls, 0);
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
    'same-turn updates keep dismissal local to this decision and player',
    () async {
      final h = _Harness();
      await h.start();
      h.controller.closeTurnResearch();
      expect(h.ready.interaction.researchFocused, isFalse);
      GameSessionReady update(int turn, {String actor = 'preview-player'}) =>
          h.ready.withRecipient(
            PlayerMapView.preview(
              actorPlayerId: actor,
              units: const [],
              stamp: testSessionStamp(revision: 1),
              turn: turn,
              pendingAction: const PendingResearchSelectionView(),
            ),
          );
      expect(update(1).interaction.researchFocused, isFalse);
      expect(update(2).interaction.researchFocused, isTrue);
      expect(update(1, actor: 'other').interaction.researchFocused, isTrue);
      expect(h.session.researchCancellationCalls, 0);
    },
  );

  test(
    'missing target never substitutes another action or ends the turn',
    () async {
      final h = _Harness();
      await h.start();
      h.actions = [_city, _research];
      await h.navigate(target: _unit);
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.ready.interaction.production, isNull);
      expect(h.focused, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  test('a pending decision protects against an empty work response', () async {
    final h = _Harness();
    await h.start();
    h.controller.closeTurnResearch();
    h.actions = [];
    await h.navigate();
    expect(h.focused, isEmpty);
    expect(h.session.endTurnCalls, 0);
    expect(h.session.researchCancellationCalls, 0);
  });

  test('delayed work cannot override a newer local dismissal', () async {
    final h = _Harness();
    await h.start();
    final work = h.ready.turnAction.pendingWork.view!;
    final reply = Completer<PendingTurnActionsView>();
    h.session.pendingTurnActionsHandler = (_) => reply.future;
    final navigation = h.navigate(target: _unit);
    await pumpEventQueue();
    h.controller.closeTurnResearch();
    reply.complete(work);
    await navigation;
    expect(h.ready.interaction.selectedUnitId, isNull);
    expect(h.ready.interaction.researchFocused, isFalse);
    expect(h.focused, isEmpty);
    expect(h.session.researchCancellationCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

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
      reachableResult: testReachableView(),
      cityInspection: testCityInspectionView(),
    );
    session.pendingTurnActionsHandler = (revision) async =>
        PendingTurnActionsView(
          stamp: testSessionStamp(revision: revision),
          actorPlayerId: 'preview-player',
          canActivate: true,
          actions: actions,
        );
    controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
    );
  }
  late final FakeGameSession session;
  late final MapCoordinator controller;
  var actions = <PendingTurnActionView>[_unit, _city, _research];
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
        inputAvailable: () => true,
        onFocused: focused.add,
      );
}
