import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_command_frame_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'unit_logistics_workflow_fixture.dart';

void main() {
  test(
    'clears options synchronously while retaining command correlation',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.state = fixture.state.withInteraction(
        fixture.state.interaction.copyWith(
          unitLogistics: UnitLogisticsState(
            unitId: 'unit-a',
            correlationId: 37,
            options: logisticsOptions(cost: 12),
            failure: const UnitLogisticsFailureView(
              UnitLogisticsFailureCode.requestFailed,
            ),
          ),
        ),
      );

      fixture.load();
      expect(fixture.logistics.loading, isTrue);
      expect(fixture.logistics.options, isNull);
      expect(fixture.logistics.correlationId, 37);
      fixture.session.queries.single.result.complete(logisticsOptions());
      await pumpEventQueue();
      expect(fixture.logistics.loading, isFalse);
      expect(fixture.logistics.options?.autoExplore?.totalCostUnits, 4);
      expect(fixture.logistics.correlationId, 37);
    },
  );

  test(
    'A to B to A keeps the latest response and ignores an old error',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.load();
      fixture.select('unit-b');
      fixture.load();
      fixture.select('unit-a');
      fixture.load();
      fixture.session.queries.last.result.complete(logisticsOptions(cost: 8));
      await pumpEventQueue();
      final latest = fixture.logistics.options;

      fixture.session.queries.first.result.complete(logisticsOptions(cost: 2));
      fixture.session.queries[1].result.completeError(
        UnitLogisticsSessionException(
          code: 'invalid_session_protocol',
          message: 'old unit query',
          diagnosticCause: StateError('old failure'),
        ),
      );
      await pumpEventQueue();
      expect(fixture.logistics.options, same(latest));
      expect(latest?.autoExplore?.totalCostUnits, 8);
      expect(fixture.logistics.failure, isNull);
      expect(fixture.published, hasLength(4));
      expect(fixture.diagnostics, isEmpty);
    },
  );

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('recipient $field change discards old success and failure', () async {
      for (final fail in [false, true]) {
        final fixture = LogisticsWorkflowFixture();
        fixture.load();
        fixture.recipient(stamp: changedLogisticsStamp(field));
        if (fail) {
          fixture.session.queries.single.result.completeError(
            StateError('old'),
          );
        } else {
          fixture.session.queries.single.result.complete(logisticsOptions());
        }
        await pumpEventQueue();
        expect(fixture.published, hasLength(1));
        expect(fixture.logistics.options, isNull);
        expect(fixture.logistics.failure, isNull);
        expect(fixture.diagnostics, isEmpty);
      }
    });
  }

  for (final change in ['actor', 'session']) {
    test(
      '$change change at the same stamp discards late query completion',
      () async {
        for (final fail in [false, true]) {
          final fixture = LogisticsWorkflowFixture();
          fixture.load();
          if (change == 'actor') {
            fixture.recipient(actor: 'player-2');
          } else {
            fixture.scope = Object();
          }
          if (fail) {
            fixture.session.queries.single.result.completeError(
              StateError('old'),
            );
          } else {
            fixture.session.queries.single.result.complete(logisticsOptions());
          }
          await pumpEventQueue();
          expect(fixture.published, hasLength(1));
          expect(fixture.logistics.options, isNull);
          expect(fixture.diagnostics, isEmpty);
        }
      },
    );
  }

  test(
    'a mismatched query result fails closed with protocol feedback',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.load();
      fixture.session.queries.single.result.complete(
        logisticsOptions(unitId: 'unit-b'),
      );
      await pumpEventQueue();
      expect(fixture.logistics.loading, isFalse);
      expect(fixture.logistics.options, isNull);
      expect(
        fixture.logistics.failure?.code,
        UnitLogisticsFailureCode.responseIncompatible,
      );
      expect(fixture.diagnostics, ['invalid_unit_logistics_options']);
    },
  );

  test(
    'validates every result stamp field against the requested recipient',
    () async {
      for (final field in [
        'revision',
        'stateDigest',
        'mapHash',
        'rulesetHash',
      ]) {
        final fixture = LogisticsWorkflowFixture();
        fixture.load();
        fixture.session.queries.single.result.complete(
          logisticsOptions(stamp: changedLogisticsStamp(field)),
        );
        await pumpEventQueue();
        expect(fixture.logistics.options, isNull);
        expect(
          fixture.logistics.failure?.code,
          UnitLogisticsFailureCode.responseIncompatible,
        );
      }
    },
  );

  test('does not duplicate a scheduled or completed current query', () async {
    final fixture = LogisticsWorkflowFixture();
    fixture.load();
    fixture.load();
    expect(fixture.session.queries, hasLength(1));
    fixture.session.queries.single.result.complete(logisticsOptions());
    await pumpEventQueue();
    fixture.load();
    expect(fixture.session.queries, hasLength(1));
  });

  test(
    'AI resolution and historical frames suspend logistics results',
    () async {
      for (final historical in [false, true]) {
        final fixture = LogisticsWorkflowFixture();
        fixture.load();
        fixture.state = historical
            ? fixture.state.withRecipient(
                fixture.state.recipient,
                commandFrame: MapCommandFrameView(
                  player: fixture.state.recipient,
                ),
              )
            : fixture.state.withLocalAiTurn(const LocalAiTurnState.resolving());
        fixture.session.queries.single.result.complete(logisticsOptions());
        await pumpEventQueue();
        expect(fixture.logistics.options, isNull);
        fixture.load();
        expect(fixture.session.queries, hasLength(1));
      }
    },
  );

  test('disposed owner ignores an old query error', () async {
    final fixture = LogisticsWorkflowFixture();
    fixture.load();
    fixture.disposed = true;
    fixture.session.queries.single.result.completeError(StateError('old'));
    await pumpEventQueue();
    expect(fixture.published, hasLength(1));
    expect(fixture.diagnostics, isEmpty);
  });
}
