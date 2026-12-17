import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'map_active_order_cancellation_fixture.dart';
import 'map_unit_action_intent_fixture.dart';

void main() {
  for (final command in ActiveUnitOrderCancelCommandView.values) {
    test(
      '${command.name} uses its exact port once without WorkerOptions',
      () async {
        final h = ActiveOrderCancellationFixture(
          command: command,
          genericCancel: command == ActiveUnitOrderCancelCommandView.unitCancel,
        );
        addTearDown(h.harness.controller.dispose);
        await h.harness.load();
        final intent = h.capture();
        h.dispatch(intent);
        h.dispatch(intent);
        expect(h.commandCount, 1);
        expect(h.workers.queryCount, 0);
        expect(h.ready.interaction.actionDeck!.commandPending, isTrue);
        if (command == ActiveUnitOrderCancelCommandView.unitCancel) {
          final call = h.harness.actions.commands.single;
          expect(call.action, UnitActionKindView.cancel);
          expect(call.unitId, intentUnitA);
          expect(call.revision, intent.stamp.revision);
          expect(h.workers.commands, isEmpty);
        } else {
          expect(h.options.canCancel, isFalse);
          final call = h.workers.commands.single;
          expect(call.action.unitId, intentUnitA);
          expect(call.revision, intent.stamp.revision);
          expect(
            call.action,
            command == ActiveUnitOrderCancelCommandView.workerJobCancel
                ? isA<CancelWorkerJobActionView>()
                : isA<CancelWorkerAssignmentActionView>(),
          );
          expect(h.harness.actions.commands, isEmpty);
        }
        h.completeRejected();
        await pumpEventQueue();
        final failure = h.ready.interaction.actionDeck!.failure!;
        if (command != ActiveUnitOrderCancelCommandView.unitCancel) {
          expect(
            failure.workerRejectionCode,
            WorkerRejectionCodeView.workerJobNotActive,
          );
          expect(failure.rejectionCode, isNull);
        }
      },
    );

    for (final journey in ['A-B', 'A-B-A', 'same-stamp reload']) {
      test('${command.name} rejects retained token after $journey', () async {
        final h = ActiveOrderCancellationFixture(command: command);
        addTearDown(h.harness.controller.dispose);
        await h.harness.load();
        final old = h.capture();
        if (journey == 'same-stamp reload') {
          await h.harness.load();
        } else {
          await h.harness.select(intentUnitB);
          if (journey == 'A-B-A') await h.harness.select();
        }
        if (journey != 'A-B') expect(h.options, same(old.options));
        final current = h.capture();
        h.dispatch(old);
        expect(h.commandCount, 0);
        h.dispatch(current);
        expect(h.commandCount, 1);
        expect(h.workers.queryCount, 0);
        h.completeRejected();
        await pumpEventQueue();
      });
    }
  }

  for (final command in [
    ActiveUnitOrderCancelCommandView.workerJobCancel,
    ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
  ]) {
    test(
      'blocked ${command.name} cannot fall back to generic cancel',
      () async {
        final h = ActiveOrderCancellationFixture(command: command);
        final controller = h.harness.controller;
        addTearDown(controller.dispose);
        final blocked = cancellationOrder(
          command,
          blocker: ActiveUnitOrderCancellationRejectionCodeView
              .stateRevisionOverflow,
        );
        h.harness.actions.repeatedOptions[intentUnitA] = cancellationOptions(
          unitId: intentUnitA,
          stamp: h.harness.map.scene.player.stamp,
          order: blocked,
          genericCancel: true,
        );
        await h.harness.load();
        expect(h.options.canCancel, isTrue);
        expect(
          controller.captureActiveOrderCancellation(
            expectedOptions: h.options,
            expectedOrder: blocked,
          ),
          isNull,
        );
        expect(
          controller.captureUnitAction(
            UnitActionKindView.cancel,
            expectedOptions: h.options,
          ),
          isNull,
        );
        controller.executeUnitAction(UnitActionKindView.cancel);
        await pumpEventQueue();
        expect(h.commandCount, 0);
        expect(h.workers.queryCount, 0);
        expect(h.ready.interaction.actionDeck!.commandPending, isFalse);
      },
    );
  }

  test(
    'old job cancellation cannot cancel a later accepted assignment order',
    () async {
      final h = ActiveOrderCancellationFixture(
        command: ActiveUnitOrderCancelCommandView.workerJobCancel,
      );
      addTearDown(h.harness.controller.dispose);
      await h.harness.load();
      final old = h.capture();
      h.dispatch(old);
      final stamp = testSessionStamp(revision: 1, stateDigest: 'd' * 64);
      final player = h.acceptedPlayer(stamp: stamp);
      h.harness.actions.stamp = stamp;
      h.harness.actions.repeatedOptions[intentUnitA] = cancellationOptions(
        unitId: intentUnitA,
        stamp: stamp,
        order: cancellationOrder(
          ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
        ),
      );
      h.workers.commands.single.result.complete(
        WorkerCommandResultView.accepted(player: player, automation: null),
      );
      await pumpEventQueue();
      expect(h.ready.recipient, same(player));
      final current = h.capture();
      expect(
        current.order.cancelCommand,
        ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
      );
      h.dispatch(old);
      expect(h.commandCount, 1);
      h.dispatch(current);
      expect(h.commandCount, 2);
      expect(
        h.workers.commands.last.action,
        isA<CancelWorkerAssignmentActionView>(),
      );
      expect(h.workers.commands.last.revision, 1);
      h.completeRejected();
      await pumpEventQueue();
    },
  );

  test(
    'disposal during pending publication prevents typed transport',
    () async {
      final h = ActiveOrderCancellationFixture(
        command: ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
      );
      addTearDown(h.harness.controller.dispose);
      await h.harness.load();
      final intent = h.capture();
      final subscription = h.harness.controller.changes.listen((state) {
        if (state is GameSessionReady &&
            state.interaction.actionDeck?.commandPending == true) {
          h.harness.controller.dispose();
        }
      });
      addTearDown(subscription.cancel);
      h.dispatch(intent);
      expect(h.commandCount, 0);
      expect(h.workers.queryCount, 0);
    },
  );
}
