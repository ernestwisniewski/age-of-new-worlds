import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'unit_logistics_workflow_fixture.dart';

void main() {
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('stale options after $field change cannot dispatch an action', () {
      final fixture = LogisticsWorkflowFixture();
      fixture.state = fixture.state.withInteraction(
        fixture.state.interaction.copyWith(
          unitLogistics: UnitLogisticsState(
            unitId: 'unit-a',
            options: logisticsOptions(),
          ),
        ),
      );
      fixture.recipient(stamp: changedLogisticsStamp(field));
      fixture.execute();
      expect(fixture.session.commands, isEmpty);
      expect(fixture.published, isEmpty);
    });
  }

  test('loading with retained options cannot dispatch an action', () {
    final fixture = LogisticsWorkflowFixture();
    fixture.state = fixture.state.withInteraction(
      fixture.state.interaction.copyWith(
        unitLogistics: UnitLogisticsState(
          unitId: 'unit-a',
          loading: true,
          options: logisticsOptions(),
        ),
      ),
    );
    fixture.execute();
    expect(fixture.session.commands, isEmpty);
  });

  test(
    'keeps one command in flight and preserves correlation on rejection',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.load();
      fixture.session.queries.single.result.complete(logisticsOptions());
      await pumpEventQueue();
      final options = fixture.logistics.options;
      final queryId = fixture.logistics.queryCorrelationId;
      fixture.execute();
      fixture.execute();
      expect(fixture.session.commands, hasLength(1));
      expect(fixture.session.commands.single.revision, 0);
      expect(fixture.logistics.commandPending, isTrue);
      expect(fixture.logistics.correlationId, 1);

      fixture.session.commands.single.result.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.unitBusy,
        ),
      );
      await pumpEventQueue();
      expect(fixture.logistics.commandPending, isFalse);
      expect(fixture.logistics.correlationId, 1);
      expect(fixture.logistics.queryCorrelationId, queryId);
      expect(fixture.logistics.options, same(options));
      expect(
        fixture.logistics.failure?.rejectionCode,
        UnitLogisticsRejectionCodeView.unitBusy,
      );
      fixture.execute();
      expect(fixture.session.commands, hasLength(2));
      expect(fixture.logistics.correlationId, 2);
    },
  );

  test(
    'accepted command clears old options and reloads at the new revision',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.load();
      fixture.session.queries.single.result.complete(logisticsOptions());
      await pumpEventQueue();
      fixture.execute();
      fixture.recipient(stamp: testSessionStamp(revision: 1));
      final updatedPlayer = fixture.state.recipient;
      fixture.recipient();
      fixture.session.commands.single.result.complete(
        UnitLogisticsCommandResultView.accepted(
          player: updatedPlayer,
          execution: const AutoExploreExecutionView(target: (col: 1, row: 0)),
        ),
      );
      await pumpEventQueue();
      expect(fixture.state.recipient, same(updatedPlayer));
      expect(fixture.logistics.options, isNull);
      expect(fixture.logistics.loading, isTrue);
      expect(fixture.logistics.commandPending, isFalse);
      expect(fixture.session.queries.last.revision, 1);
      fixture.session.queries.last.result.complete(
        logisticsOptions(stamp: updatedPlayer.stamp),
      );
      await pumpEventQueue();
      expect(fixture.logistics.options?.stamp.revision, 1);
    },
  );

  test(
    'a resync exception retains command error and blocks old options',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.load();
      fixture.session.queries.single.result.complete(logisticsOptions());
      await pumpEventQueue();
      fixture.execute();
      fixture.recipient(
        stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
      );
      final resynced = fixture.state.recipient;
      fixture.recipient();
      fixture.session.commands.single.result.completeError(
        UnitLogisticsSessionException(
          code: 'recipient_resynchronized',
          message: 'resynced',
          resyncedPlayer: resynced,
        ),
      );
      await pumpEventQueue();
      expect(fixture.logistics.correlationId, 1);
      expect(fixture.logistics.commandPending, isFalse);
      expect(
        fixture.logistics.failure?.code,
        UnitLogisticsFailureCode.requestFailed,
      );
      fixture.execute();
      expect(fixture.session.commands, hasLength(1));
    },
  );
}
