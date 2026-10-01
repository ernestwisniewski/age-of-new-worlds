import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'map_merchant_selection_fixture.dart';

void main() {
  test(
    'opening and local cancellation keep the merchant without orders',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      expect(
        h.controller.canStartMerchantSelection(
          MerchantSelectionMode.tradeRoute,
        ),
        isTrue,
      );
      expect(
        h.controller.canStartMerchantSelection(
          MerchantSelectionMode.travelToCity,
        ),
        isTrue,
      );
      h.open();
      expect(h.intent.mode, MerchantSelectionMode.tradeRoute);
      expect(h.ready.interaction.moveTargeting, isFalse);
      expect(h.controller.canToggleMoveTargeting, isFalse);
      h.controller.cancelInteraction();
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.ready.interaction.selected, merchantOrigin);
      expect(h.logistics.commands, isEmpty);
      expect(h.session.unitActionCalls, 0);
    },
  );

  test(
    'map destination at a friendly stack issues the exact native route once',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      for (final coordinate in [
        null,
        merchantOrigin,
        (col: 0, row: 1),
        (col: 8, row: 8),
        merchantTravelTarget,
      ]) {
        h.controller.select(coordinate);
        await pumpEventQueue();
        expect(h.ready.interaction.selectedUnitId, merchantUnitId);
        expect(h.ready.interaction.unitLogistics!.merchantSelection, isNotNull);
        expect(h.logistics.commands, isEmpty);
      }
      h.controller.select(merchantRouteTarget);
      h.controller.select(merchantRouteTarget);
      await pumpEventQueue();
      expect(h.logistics.commands, hasLength(1));
      final command = h.logistics.commands.single;
      expect(command.revision, 0);
      expect(command.action, isA<AssignMerchantRouteActionView>());
      expect(
        (command.action as AssignMerchantRouteActionView).destinationCityId,
        'route-city',
      );
      expect(command.action.unitId, merchantUnitId);
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.movement.routeCalls, 0);
      expect(h.movement.moveCalls, 0);
      expect(h.session.combatPreviewCalls, 0);
    },
  );

  test(
    'named destination and map travel use only travel query candidates',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open(MerchantSelectionMode.travelToCity);
      final intent = h.intent;
      h.controller.selectMerchantDestination('route-city', intent: intent);
      expect(h.logistics.commands, isEmpty);
      h.controller.selectMerchantDestination('travel-city', intent: intent);
      expect(h.logistics.commands, hasLength(1));
      final action =
          h.logistics.commands.single.action as MoveMerchantToCityActionView;
      expect(action.unitId, merchantUnitId);
      expect(action.destinationCityId, 'travel-city');
      expect(h.movement.routeCalls, 0);
    },
  );

  test(
    'pending blocks duplicate destinations and cancel then shows typed rejection',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final intent = h.intent;
      h.controller.selectMerchantDestination('route-city', intent: intent);
      h.controller.selectMerchantDestination('route-city', intent: intent);
      h.controller.cancelInteraction();
      h.controller.cancelMerchantSelection(expectedIntent: intent);
      expect(h.intent, same(intent));
      expect(h.controller.canCancelMerchantSelection, isFalse);
      expect(h.logistics.commands, hasLength(1));
      h.logistics.commands.single.result.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.merchantRouteNotFound,
        ),
      );
      await pumpEventQueue();
      expect(h.intent, same(intent));
      expect(
        h.ready.interaction.unitLogistics!.failure!.rejectionCode,
        UnitLogisticsRejectionCodeView.merchantRouteNotFound,
      );
      h.controller.selectMerchantDestination('route-city', intent: intent);
      expect(h.logistics.commands, hasLength(1));
      h.controller.cancelInteraction();
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
    },
  );

  test(
    'accepted native order closes local selection and invalidates its callback',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final intent = h.intent;
      h.controller.selectMerchantDestination('route-city', intent: intent);
      final player = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
        turn: 1,
        pendingAction: null,
        units: h.scene.player.units,
        cities: h.scene.player.cities,
      );
      h.logistics.commands.single.result.complete(
        UnitLogisticsCommandResultView.accepted(
          player: player,
          execution: const MerchantRouteExecutionView(
            destinationCityId: 'route-city',
          ),
        ),
      );
      await pumpEventQueue();
      expect(h.ready.recipient.stamp.revision, 1);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.ready.interaction.unitLogistics!.loading, isTrue);
      expect(h.logistics.queries, hasLength(2));
      expect(h.logistics.queries.last.revision, 1);
      h.controller.selectMerchantDestination('route-city', intent: intent);
      expect(h.logistics.commands, hasLength(1));
    },
  );

  test(
    'cursor and primary action preserve the merchant local decision',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final intent = h.intent;
      h.controller.moveMapCursor(merchantTravelTarget);
      final focused = <PendingTurnActionView>[];
      await h.controller.navigateTurnActions(
        step: 1,
        endWhenEmpty: true,
        inputAvailable: () => true,
        onFocused: focused.add,
      );
      expect(h.intent, same(intent));
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.controller.hovered, merchantTravelTarget);
      expect(focused.single, isA<PendingUnitTurnActionView>());
      expect(h.session.endTurnCalls, 0);
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'read-only inspection still queries destinations and cannot open or dispatch',
    () async {
      final h = MerchantSelectionFixture(readOnly: true);
      addTearDown(h.controller.dispose);
      await h.load();
      expect(h.logistics.queries, hasLength(1));
      expect(h.options.merchantRouteDestinations, hasLength(1));
      h.open();
      h.controller.executeUnitLogistics(
        const AssignMerchantRouteActionView(
          unitId: merchantUnitId,
          destinationCityId: 'route-city',
        ),
      );
      expect(
        h.controller.canStartMerchantSelection(
          MerchantSelectionMode.tradeRoute,
        ),
        isFalse,
      );
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.logistics.commands, isEmpty);
    },
  );
}
