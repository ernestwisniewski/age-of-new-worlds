import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'unit_logistics_workflow_fixture.dart';

void main() {
  for (final change in [
    'revision',
    'stateDigest',
    'mapHash',
    'rulesetHash',
    'actor',
    'scope',
    'scope-return',
    'selection',
    'lost-control',
    'inflight',
    'cancel',
    'disposed',
  ]) {
    for (final completion in ['accepted', 'rejected', 'error', 'resync']) {
      test('late logistics $completion is silent after $change', () async {
        final fixture = LogisticsWorkflowFixture()..readyOptions();
        fixture.execute();
        _change(fixture, change);
        final preserved = fixture.state;
        _complete(fixture, completion);
        await pumpEventQueue();
        expect(fixture.state, same(preserved));
        expect(fixture.published, hasLength(1));
        expect(fixture.diagnostics, isEmpty);
        expect(fixture.session.queries, isEmpty);
      });
    }
  }

  for (final change in [
    'actor',
    'scope-return',
    'lost-control',
    'inflight',
    'cancel',
    'disposed',
  ]) {
    test(
      'synchronous pending publication cancels logistics dispatch after $change',
      () async {
        final fixture = LogisticsWorkflowFixture()..readyOptions();
        fixture.afterPublication = (_) => _change(fixture, change);
        fixture.execute();
        await pumpEventQueue();
        expect(fixture.session.commands, isEmpty);
        expect(fixture.diagnostics, isEmpty);
      },
    );
    test(
      'synchronous query publication cancels transport after $change',
      () async {
        final fixture = LogisticsWorkflowFixture();
        fixture.afterPublication = (_) => _change(fixture, change);
        fixture.load();
        await pumpEventQueue();
        expect(fixture.session.queries, isEmpty);
        expect(fixture.diagnostics, isEmpty);
      },
    );
  }

  test(
    'accepted native recipient already observed keeps exact pending command',
    () async {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      fixture.execute();
      fixture.recipient(
        stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
      );
      final accepted = fixture.state.recipient;
      fixture.session.commands.single.result.complete(
        UnitLogisticsCommandResultView.accepted(
          player: accepted,
          execution: const AutoExploreExecutionView(target: (col: 1, row: 0)),
        ),
      );
      await pumpEventQueue();
      expect(fixture.state.recipient, same(accepted));
      expect(fixture.logistics.commandPending, isFalse);
      expect(fixture.session.queries.single.revision, 1);
      expect(fixture.diagnostics, isEmpty);
    },
  );

  test('disposed initial query and command send no requests', () {
    final fixture = LogisticsWorkflowFixture()
      ..readyOptions()
      ..disposed = true;
    fixture.load();
    fixture.execute();
    expect(fixture.published, isEmpty);
    expect(fixture.session.queries, isEmpty);
    expect(fixture.session.commands, isEmpty);
  });
}

void _change(LogisticsWorkflowFixture fixture, String change) {
  switch (change) {
    case 'revision':
      fixture.recipient(stamp: testSessionStamp(revision: 2));
    case 'stateDigest' || 'mapHash' || 'rulesetHash':
      fixture.recipient(stamp: changedLogisticsStamp(change));
    case 'actor' || 'scope' || 'scope-return':
      _changeScope(fixture, change);
    default:
      _changeSelection(fixture, change);
  }
}

void _changeScope(LogisticsWorkflowFixture fixture, String change) {
  switch (change) {
    case 'actor':
      fixture.recipient(actor: 'another-player');
    case 'scope':
      fixture.scope = Object();
    case 'scope-return':
      fixture.scope = (2, 'another-player');
      fixture.recipient(actor: 'another-player');
      fixture.scope = (3, 'preview-player');
      fixture.recipient();
    default:
      throw ArgumentError(change);
  }
}

void _changeSelection(LogisticsWorkflowFixture fixture, String change) {
  switch (change) {
    case 'selection':
      fixture.select('unit-b');
    case 'lost-control':
      fixture.state = fixture.state.withRecipient(
        PlayerMapView.preview(
          actorPlayerId: 'preview-player',
          stamp: testSessionStamp(),
          turn: 1,
          pendingAction: null,
          units: [testVisibleUnit(id: 'unit-a', ownerPlayerId: 'enemy')],
        ),
      );
    case 'inflight':
      fixture.state = fixture.state.withInteraction(
        fixture.state.interaction.copyWith(
          unitLogistics: fixture.logistics.copyWith(
            clearInFlightAction: true,
            queryCorrelationId: 0,
          ),
        ),
      );
    case 'cancel':
      fixture.workflow.invalidate();
    case 'disposed':
      fixture.disposed = true;
    default:
      throw ArgumentError(change);
  }
}

void _complete(LogisticsWorkflowFixture fixture, String completion) {
  final reply = fixture.session.commands.single.result;
  final player = PlayerMapView.preview(
    actorPlayerId: 'preview-player',
    stamp: testSessionStamp(revision: 1),
    turn: 1,
    pendingAction: null,
    units: [testVisibleUnit(id: 'unit-a')],
  );
  switch (completion) {
    case 'accepted':
      reply.complete(
        UnitLogisticsCommandResultView.accepted(
          player: player,
          execution: const AutoExploreExecutionView(target: (col: 1, row: 0)),
        ),
      );
    case 'rejected':
      reply.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.unitBusy,
        ),
      );
    case 'error' || 'resync':
      reply.completeError(
        UnitLogisticsSessionException(
          code: 'engine_session_request_failed',
          message: 'old',
          diagnosticCause: StateError('old failure'),
          resyncedPlayer: completion == 'resync' ? player : null,
        ),
      );
    default:
      throw ArgumentError(completion);
  }
}
