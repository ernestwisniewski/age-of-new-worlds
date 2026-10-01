import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'unit_logistics_workflow_fixture.dart';

void main() {
  for (final action in _actions) {
    test(
      '${action.runtimeType} dispatches only once and retries native rejection',
      () async {
        final fixture = LogisticsWorkflowFixture();
        _readyAllOptions(fixture);
        fixture.execute(action);
        fixture.execute(action);
        fixture.load();
        expect(fixture.session.commands, hasLength(1));
        expect(fixture.session.commands.single.action, same(action));
        expect(fixture.session.queries, isEmpty);
        fixture.session.commands.single.result.complete(
          const UnitLogisticsCommandResultView.rejected(
            rejectionCode: UnitLogisticsRejectionCodeView.unitBusy,
          ),
        );
        await pumpEventQueue();
        fixture.execute(action);
        expect(fixture.session.commands, hasLength(2));
        expect(fixture.session.commands.last.action, same(action));
        expect(fixture.diagnostics, isEmpty);
      },
    );
  }

  test('detachment absent from native options cannot dispatch', () {
    final fixture = LogisticsWorkflowFixture()..readyOptions();
    fixture.execute(_actions.last);
    expect(fixture.session.commands, isEmpty);
    expect(fixture.published, isEmpty);
  });

  test(
    'accepted detachment consumes original options and reloads recipient',
    () async {
      final fixture = LogisticsWorkflowFixture();
      _readyAllOptions(fixture);
      fixture.execute(_actions.last);
      final player = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [
          testVisibleUnit(id: 'unit-a'),
          testVisibleUnit(id: 'detached-warrior', coordinate: (col: 0, row: 1)),
        ],
      );
      fixture.session.commands.single.result.complete(
        UnitLogisticsCommandResultView.accepted(
          player: player,
          execution: const TroopDetachmentExecutionView(
            detachedUnitId: 'detached-warrior',
            destination: (col: 0, row: 1),
          ),
        ),
      );
      await pumpEventQueue();
      expect(fixture.state.recipient, same(player));
      expect(fixture.logistics.options, isNull);
      expect(fixture.logistics.loading, isTrue);
      expect(fixture.logistics.commandPending, isFalse);
      fixture.execute(_actions.last);
      expect(fixture.session.commands, hasLength(1));
      expect(fixture.session.queries.single.revision, 1);
      expect(fixture.diagnostics, isEmpty);
    },
  );

  test(
    'scope A to B to A generation discards an old query error silently',
    () async {
      final fixture = LogisticsWorkflowFixture();
      fixture.scope = (1, 'preview-player');
      fixture.load();
      fixture.scope = (2, 'another-player');
      fixture.recipient(actor: 'another-player');
      fixture.scope = (3, 'preview-player');
      fixture.recipient();
      fixture.session.queries.single.result.completeError(
        UnitLogisticsSessionException(
          code: 'invalid_session_protocol',
          message: 'old query',
          diagnosticCause: StateError('old query'),
        ),
      );
      await pumpEventQueue();
      expect(fixture.published, hasLength(1));
      expect(fixture.logistics.failure, isNull);
      expect(fixture.diagnostics, isEmpty);
    },
  );

  test(
    'query cancelled during publication can restart after movement settles',
    () {
      final fixture = LogisticsWorkflowFixture();
      fixture.afterPublication = (_) =>
          fixture.state = fixture.state.withInteraction(
            fixture.state.interaction.copyWith(movementPending: true),
          );
      fixture.load();
      expect(fixture.session.queries, isEmpty);
      fixture.afterPublication = null;
      fixture.state = fixture.state.withInteraction(
        fixture.state.interaction.copyWith(movementPending: false),
      );
      fixture.load();
      expect(fixture.session.queries, hasLength(1));
    },
  );
}

const _actions = <UnitLogisticsActionView>[
  AutoExploreActionView(unitId: 'unit-a'),
  AssignMerchantRouteActionView(unitId: 'unit-a', destinationCityId: 'city-2'),
  MoveMerchantToCityActionView(unitId: 'unit-a', destinationCityId: 'city-2'),
  DetachTroopActionView(
    unitId: 'unit-a',
    troopKind: LogisticsTroopKindView.warrior,
  ),
];

void _readyAllOptions(LogisticsWorkflowFixture fixture) {
  fixture.state = fixture.state.withInteraction(
    fixture.state.interaction.copyWith(
      unitLogistics: UnitLogisticsState(
        unitId: 'unit-a',
        options: UnitLogisticsOptionsView(
          movementUnitsPerPoint: 2,
          merchantRouteAvailability: MerchantActionAvailabilityView.available,
          merchantTravelAvailability: MerchantActionAvailabilityView.available,
          stamp: testSessionStamp(),
          unitId: 'unit-a',
          autoExplore: const AutoExploreOptionView(
            target: (col: 1, row: 0),
            totalCostUnits: 4,
          ),
          merchantRouteDestinations: const [
            MerchantDestinationOptionView(
              estimatedTurns: 3,
              cityId: 'city-2',
              totalCostUnits: 4,
            ),
          ],
          merchantTravelDestinations: const [
            MerchantDestinationOptionView(
              estimatedTurns: 3,
              cityId: 'city-2',
              totalCostUnits: 4,
            ),
          ],
          detachments: const [
            DetachmentOptionView(
              troopKind: LogisticsTroopKindView.warrior,
              destination: (col: 0, row: 1),
            ),
          ],
        ),
      ),
    ),
  );
}
