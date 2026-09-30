import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'unit_logistics_workflow_fixture.dart';

void main() {
  for (final field in ['actor', 'revision', 'mapHash', 'rulesetHash']) {
    test(
      'incompatible accepted recipient $field cannot replace logistics state',
      () async {
        final fixture = LogisticsWorkflowFixture()..readyOptions();
        final original = fixture.state.recipient;
        fixture.execute();
        fixture.session.commands.single.result.complete(
          UnitLogisticsCommandResultView.accepted(
            player: _player(field),
            execution: const AutoExploreExecutionView(target: (col: 1, row: 0)),
          ),
        );
        await pumpEventQueue();
        expect(fixture.state.recipient, same(original));
        expect(fixture.logistics.commandPending, isFalse);
        expect(fixture.logistics.failure, isNotNull);
        expect(fixture.session.queries, isEmpty);
        expect(fixture.diagnostics, ['unexpected_unit_logistics_failure']);
      },
    );
  }
  for (final field in ['actor', 'mapHash', 'rulesetHash']) {
    test('incompatible resynchronized recipient $field is silent', () async {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      fixture.execute();
      final original = fixture.state;
      fixture.session.commands.single.result.completeError(
        UnitLogisticsSessionException(
          code: 'recipient_resynchronized',
          message: 'different recipient',
          diagnosticCause: StateError('bad recipient'),
          resyncedPlayer: _player(field),
        ),
      );
      await pumpEventQueue();
      expect(fixture.state, same(original));
      expect(fixture.published, hasLength(1));
      expect(fixture.diagnostics, isEmpty);
    });
  }

  for (final disposed in [false, true]) {
    test(
      'accepted publication changing scope or disposal prevents reload ($disposed)',
      () async {
        final fixture = LogisticsWorkflowFixture()..readyOptions();
        fixture.execute();
        fixture.afterPublication = (_) {
          if (disposed) {
            fixture.disposed = true;
          } else {
            fixture.scope = Object();
          }
        };
        fixture.session.commands.single.result.complete(
          UnitLogisticsCommandResultView.accepted(
            player: _player(''),
            execution: const AutoExploreExecutionView(target: (col: 1, row: 0)),
          ),
        );
        await pumpEventQueue();
        expect(fixture.state.recipient.stamp.revision, 1);
        expect(fixture.logistics.commandPending, isFalse);
        expect(fixture.session.queries, isEmpty);
        expect(fixture.diagnostics, isEmpty);
      },
    );
  }
}

PlayerMapView _player(String field) => PlayerMapView.preview(
  actorPlayerId: field == 'actor' ? 'another-player' : 'preview-player',
  stamp: SessionStampView(
    revision: field == 'revision' ? 2 : 1,
    stateDigest: 'd' * 64,
    mapHash: field == 'mapHash' ? 'e' * 64 : 'a' * 64,
    rulesetHash: field == 'rulesetHash' ? 'e' * 64 : 'c' * 64,
  ),
  turn: 1,
  pendingAction: null,
  units: [testVisibleUnit(id: 'unit-a')],
);
