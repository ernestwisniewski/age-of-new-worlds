import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import 'map_unit_action_intent_fixture.dart';

void main() {
  for (final action in UnitActionKindView.values) {
    test(
      'valid captured ${action.name} dispatches once despite duplicate callback',
      () async {
        final h = UnitActionIntentFixture();
        if (action.affectsRoad) h.actions.roadAction = action;
        addTearDown(h.controller.dispose);
        await h.load();
        final intent = h.capture(action);
        h.controller.executeUnitActionIntent(intent: intent);
        h.controller.executeUnitActionIntent(intent: intent);
        expect(h.actions.commands, hasLength(1));
        expect(h.actions.commands.single.action, action);
        expect(h.actions.commands.single.unitId, intentUnitA);
        expect(
          h.actions.commands.single.revision,
          h.ready.recipient.stamp.revision,
        );
        expect(h.ready.interaction.actionDeck!.commandPending, isTrue);
        expect(
          h.controller.captureUnitAction(action, expectedOptions: h.options),
          isNull,
        );
      },
    );

    test(
      'retained ${action.name} for A cannot act on freshly queried B',
      () async {
        final h = UnitActionIntentFixture();
        if (action.affectsRoad) h.actions.roadAction = action;
        addTearDown(h.controller.dispose);
        await h.load();
        final old = h.capture(action);
        await h.select(intentUnitB);
        final current = h.capture(action);
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands, isEmpty);
        h.controller.executeUnitActionIntent(intent: current);
        expect(h.actions.commands.single.unitId, intentUnitB);
        expect(h.actions.commands.single.action, action);
      },
    );

    test(
      'A-B-A rejects old ${action.name} even with identical cached options',
      () async {
        final h = UnitActionIntentFixture();
        if (action.affectsRoad) h.actions.roadAction = action;
        addTearDown(h.controller.dispose);
        await h.load();
        final old = h.capture(action);
        h.actions.repeatedOptions[intentUnitA] = old.options;
        await h.select(intentUnitB);
        await h.select();
        expect(h.options, same(old.options));
        final current = h.capture(action);
        expect(current.queryCorrelationId, isNot(old.queryCorrelationId));
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands, isEmpty);
        h.controller.executeUnitActionIntent(intent: current);
        expect(h.actions.commands.single.unitId, intentUnitA);
        expect(h.actions.commands.single.action, action);
      },
    );

    test(
      'same-stamp reload rejects old ${action.name} with reused options',
      () async {
        final h = UnitActionIntentFixture();
        if (action.affectsRoad) h.actions.roadAction = action;
        addTearDown(h.controller.dispose);
        await h.load();
        final old = h.capture(action);
        h.actions.repeatedOptions[intentUnitA] = old.options;
        await h.load();
        expect(h.options, same(old.options));
        final current = h.capture(action);
        expect(current.scope, isNot(old.scope));
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands, isEmpty);
        h.controller.executeUnitActionIntent(intent: current);
        expect(h.actions.commands.single.unitId, intentUnitA);
      },
    );
  }

  test('retained cancel cannot cancel a later accepted native order', () async {
    final h = UnitActionIntentFixture();
    addTearDown(h.controller.dispose);
    await h.load();
    final oldCancel = h.capture(UnitActionKindView.cancel);
    h.controller.executeUnitActionIntent(
      intent: h.capture(UnitActionKindView.fortify),
    );
    final stamp = testSessionStamp(revision: 1, stateDigest: 'd' * 64);
    final player = h.acceptedPlayer(stamp: stamp);
    h.actions.stamp = stamp;
    h.actions.commands.single.result.complete(
      UnitActionResultView.accepted(
        action: UnitActionKindView.fortify,
        unitId: intentUnitA,
        player: player,
      ),
    );
    await pumpEventQueue();
    expect(h.ready.recipient, same(player));
    final current = h.capture(UnitActionKindView.cancel);
    h.controller.executeUnitActionIntent(intent: oldCancel);
    expect(h.actions.commands, hasLength(1));
    expect(
      h.ready.recipient.controlledUnitById(intentUnitA)!.posture,
      VisibleUnitPosture.fortified,
    );
    h.controller.executeUnitActionIntent(intent: current);
    expect(h.actions.commands, hasLength(2));
    expect(h.actions.commands.last.revision, 1);
    expect(h.actions.commands.last.action, UnitActionKindView.cancel);
  });

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test(
      'recipient $field reload rejects retained actions and permits a fresh entry',
      () async {
        final h = UnitActionIntentFixture();
        addTearDown(h.controller.dispose);
        await h.load();
        final old = h.capture(UnitActionKindView.skip);
        h.setScene(
          h.map.scene.withPlayer(
            targetFeedbackPlayer(
              h.ready.recipient,
              stamp: _changedStamp(h.ready.recipient.stamp, field),
            ),
          ),
        );
        await h.load();
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands, isEmpty);
        h.controller.executeUnitActionIntent(
          intent: h.capture(UnitActionKindView.skip),
        );
        expect(
          h.actions.commands.single.revision,
          h.ready.recipient.stamp.revision,
        );
      },
    );
  }

  test(
    'repeated source id and stamp under a new actor reject the old entry',
    () async {
      final h = UnitActionIntentFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final old = h.capture(UnitActionKindView.cancel);
      final scene = testMapScene(
        units: [
          testVisibleUnit(
            ownerPlayerId: 'new-actor',
            posture: VisibleUnitPosture.fortified,
          ),
          testVisibleUnit(
            id: intentUnitB,
            ownerPlayerId: 'new-actor',
            coordinate: (col: 1, row: 0),
          ),
        ],
      );
      h.setScene(
        scene.withPlayer(
          targetFeedbackPlayer(scene.player, actorPlayerId: 'new-actor'),
        ),
      );
      await h.load();
      h.controller.executeUnitActionIntent(intent: old);
      expect(h.actions.commands, isEmpty);
      final current = h.capture(UnitActionKindView.cancel);
      expect(current.actorPlayerId, 'new-actor');
      h.controller.executeUnitActionIntent(intent: current);
      expect(h.actions.commands.single.unitId, intentUnitA);
    },
  );

  test(
    'real turn submission blocks capture and retained dispatch while pending',
    () async {
      final h = UnitActionIntentFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final old = h.capture(UnitActionKindView.skip);
      h.controller.endTurn();
      expect(h.ready.turnAction.inFlight, isTrue);
      expect(
        h.controller.captureUnitAction(
          UnitActionKindView.skip,
          expectedOptions: old.options,
        ),
        isNull,
      );
      h.controller.executeUnitActionIntent(intent: old);
      expect(h.actions.commands, isEmpty);
      await pumpEventQueue();
    },
  );

  test('native disabled query cannot create a toolbar action intent', () async {
    final h = UnitActionIntentFixture();
    addTearDown(h.controller.dispose);
    h.actions.enabled = false;
    await h.load();
    for (final action in UnitActionKindView.values) {
      expect(
        h.controller.captureUnitAction(action, expectedOptions: h.options),
        isNull,
      );
    }
    expect(h.actions.commands, isEmpty);
  });

  test(
    'query refresh and failure invalidate the old action before transport',
    () async {
      final h = UnitActionIntentFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final old = h.capture(UnitActionKindView.skip);
      h.actions.repeatedOptions[intentUnitA] = testUnitActionOptions(
        stamp: _changedStamp(h.ready.recipient.stamp, 'stateDigest'),
      );
      h.controller.selectUnit(intentUnitA);
      h.controller.executeUnitActionIntent(intent: old);
      expect(h.actions.commands, isEmpty);
      await pumpEventQueue();
      expect(h.ready.interaction.actionDeck!.queryFailure, isNotNull);
      h.controller.executeUnitActionIntent(intent: old);
      expect(h.actions.commands, isEmpty);
    },
  );

  test(
    'disposal during captured pending publication prevents native dispatch',
    () async {
      final h = UnitActionIntentFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final intent = h.capture(UnitActionKindView.skip);
      final subscription = h.controller.changes.listen((state) {
        if (state is GameSessionReady &&
            state.interaction.actionDeck?.commandPending == true) {
          h.controller.dispose();
        }
      });
      addTearDown(subscription.cancel);
      h.controller.executeUnitActionIntent(intent: intent);
      expect(h.actions.commands, isEmpty);
    },
  );

  test('readonly recipient cannot capture routine commands', () async {
    final h = UnitActionIntentFixture(readOnly: true);
    addTearDown(h.controller.dispose);
    await h.load();
    for (final action in UnitActionKindView.values) {
      expect(
        h.controller.captureUnitAction(
          action,
          expectedOptions: testUnitActionOptions(),
        ),
        isNull,
      );
    }
    expect(h.actions.commands, isEmpty);
  });
}

SessionStampView _changedStamp(SessionStampView current, String field) =>
    SessionStampView(
      revision: current.revision + (field == 'revision' ? 1 : 0),
      stateDigest: field == 'stateDigest' ? 'd' * 64 : current.stateDigest,
      mapHash: field == 'mapHash' ? 'e' * 64 : current.mapHash,
      rulesetHash: field == 'rulesetHash' ? 'f' * 64 : current.rulesetHash,
    );
