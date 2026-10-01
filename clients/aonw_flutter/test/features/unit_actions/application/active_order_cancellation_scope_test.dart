import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/active_order_cancellation_intent.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../map/application/map_active_order_cancellation_fixture.dart';
import 'active_order_cancellation_scope_fixture.dart';

const _changes = [
  'scope',
  'disposed',
  'selection',
  'query',
  'query loading',
  'replacement descriptor',
  'actor',
  'revision',
  'stateDigest',
  'mapHash',
  'rulesetHash',
];

void main() {
  for (final change in _changes) {
    test(
      'pending publication $change invalidation prevents typed transport',
      () {
        final h = ActiveOrderCancellationScopeFixture();
        final intent = h.capture();
        h.base.afterPublication = (_) => h.changeContext(change);
        h.execute(intent);
        expect(h.base.publications, hasLength(1));
        expect(h.commandCount, 0);
        expect(h.workers.queryCount, 0);
      },
    );

    for (final response in ['accepted', 'rejected', 'resynced']) {
      test(
        'late $response cannot publish into changed $change context',
        () async {
          final h = ActiveOrderCancellationScopeFixture();
          h.execute(h.capture());
          expect(h.commandCount, 1);
          h.changeContext(change);
          final current = h.state;
          final call = h.workers.commands.single;
          switch (response) {
            case 'accepted':
              call.result.complete(
                WorkerCommandResultView.accepted(
                  player: h.acceptedPlayer(),
                  automation: null,
                ),
              );
            case 'rejected':
              call.result.complete(
                const WorkerCommandResultView.rejected(
                  rejectionCode: WorkerRejectionCodeView.workerJobNotActive,
                ),
              );
            case 'resynced':
              call.result.completeError(
                WorkerSessionException(
                  code: 'recipient_resynchronized',
                  message: 'test',
                  diagnosticCause: const FormatException('old response'),
                  resyncedPlayer: h.acceptedPlayer(),
                ),
              );
          }
          await pumpEventQueue();
          expect(h.state, same(current));
          expect(h.base.publications, hasLength(1));
          expect(h.base.diagnostics, isEmpty);
          expect(h.base.refreshedUnits, isEmpty);
        },
      );
    }
  }

  for (final decision in [
    'attack',
    'combat',
    'worker',
    'founding',
    'merchant',
    'route',
  ]) {
    test('$decision ownership blocks capture and retained dispatch', () {
      final h = ActiveOrderCancellationScopeFixture();
      final intent = h.capture();
      h.openDecision(decision);
      expect(h.workflow.canCancelActiveOrder(state: h.state), isFalse);
      h.execute(intent);
      expect(h.commandCount, 0);
      expect(h.base.publications, isEmpty);
    });

    test('$decision opened synchronously after pending prevents dispatch', () {
      final h = ActiveOrderCancellationScopeFixture();
      h.base.afterPublication = (_) => h.openDecision(decision);
      h.execute(h.capture());
      expect(h.commandCount, 0);
      expect(h.base.publications, hasLength(1));
    });
  }

  test('recipient lifecycle and existing command pending reject entry', () {
    final h = ActiveOrderCancellationScopeFixture();
    final intent = h.capture();
    h.state = h.state.withTurnAction(const TurnActionState(inFlight: true));
    h.execute(intent);
    expect(h.commandCount, 0);
    expect(h.base.publications, isEmpty);
  });

  test('exact descriptor identity is required even with the same options', () {
    final h = ActiveOrderCancellationScopeFixture();
    final original = h.capture();
    final fake = ActiveOrderCancellationIntent(
      unitId: original.unitId,
      actorPlayerId: original.actorPlayerId,
      stamp: original.stamp,
      scope: original.scope,
      queryCorrelationId: original.queryCorrelationId,
      options: original.options,
      order: cancellationOrder(h.command),
    );
    expect(fake.order, isNot(same(original.order)));
    h.execute(fake);
    expect(h.commandCount, 0);
    expect(h.base.publications, isEmpty);
  });

  for (final command in ActiveUnitOrderCancelCommandView.values) {
    test(
      'current ${command.name} acceptance applies projection and refreshes source',
      () async {
        final h = ActiveOrderCancellationScopeFixture(command: command);
        final intent = h.capture();
        h.execute(intent);
        h.execute(intent);
        expect(h.commandCount, 1);
        final player = h.acceptedPlayer();
        if (command == ActiveUnitOrderCancelCommandView.unitCancel) {
          h.base.session.commands.single.result.complete(
            UnitActionResultView.accepted(
              action: UnitActionKindView.cancel,
              unitId: intent.unitId,
              player: player,
            ),
          );
        } else {
          h.workers.commands.single.result.complete(
            WorkerCommandResultView.accepted(player: player, automation: null),
          );
        }
        await pumpEventQueue();
        expect(h.state.recipient, same(player));
        expect(h.state.interaction.selectedUnitId, intent.unitId);
        expect(h.state.interaction.actionDeck!.commandPending, isFalse);
        expect(h.state.interaction.actionDeck!.failure, isNull);
        expect(h.base.refreshedUnits, [intent.unitId]);
        expect(h.workers.queryCount, 0);
      },
    );
  }
}
