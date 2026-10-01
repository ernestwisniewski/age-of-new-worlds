import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../logistics/application/unit_logistics_workflow_fixture.dart';
import 'map_merchant_selection_fixture.dart';

void main() {
  test(
    'entering real turn submission clears an open picker before publication',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final oldIntent = h.intent;
      final submitting = <GameSessionReady>[];
      final subscription = h.controller.changes.listen((state) {
        if (state is GameSessionReady && state.turnAction.inFlight) {
          submitting.add(state);
        }
      });
      addTearDown(subscription.cancel);
      h.controller.endTurn();
      expect(h.ready.turnAction.inFlight, isTrue);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(submitting, isNotEmpty);
      expect(
        submitting.every(
          (state) => state.interaction.unitLogistics?.merchantSelection == null,
        ),
        isTrue,
      );
      h.controller.selectMerchantDestination('route-city', intent: oldIntent);
      expect(h.logistics.commands, isEmpty);
      await pumpEventQueue();
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
    },
  );

  test(
    'disclosed destination under hidden fog never routes a map click',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      h.mapSession.scene = h.scene.withPlayer(
        targetFeedbackPlayer(
          h.scene.player,
          fog: MapFogView(
            enabled: true,
            discoveredHexes: const [],
            visibleHexes: const [merchantOrigin],
          ),
        ),
      );
      await h.load();
      h.open();
      final intent = h.intent;
      h.controller.select(merchantRouteTarget);
      expect(h.intent, same(intent));
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'recipient resync digest clears local selection before any changed frame is published',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final oldIntent = h.intent;
      final changed = <GameSessionReady>[];
      final subscription = h.controller.changes.listen((state) {
        if (state is GameSessionReady &&
            state.recipient.stamp.stateDigest == 'd' * 64) {
          changed.add(state);
        }
      });
      addTearDown(subscription.cancel);
      h.controller.selectMerchantDestination('route-city', intent: oldIntent);
      h.logistics.commands.single.result.completeError(
        UnitLogisticsSessionException(
          code: 'resync_required',
          message: 'Recipient changed.',
          resyncedPlayer: targetFeedbackPlayer(
            h.ready.recipient,
            stamp: testSessionStamp(stateDigest: 'd' * 64),
          ),
        ),
      );
      await pumpEventQueue();
      expect(changed, isNotEmpty);
      expect(
        changed.every(
          (state) => state.interaction.unitLogistics?.merchantSelection == null,
        ),
        isTrue,
      );
      expect(h.ready.recipient.stamp.stateDigest, 'd' * 64);
      h.controller.selectMerchantDestination('route-city', intent: oldIntent);
      expect(h.logistics.commands, hasLength(1));
    },
  );

  test(
    'old row and cancel callbacks cannot act after closing and reopening',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final old = h.intent;
      h.controller.cancelMerchantSelection(expectedIntent: old);
      h.open();
      final reopened = h.intent;
      expect(identical(old, reopened), isFalse);
      h.controller.selectMerchantDestination('route-city', intent: old);
      h.controller.cancelMerchantSelection(expectedIntent: old);
      expect(h.intent, same(reopened));
      expect(h.logistics.commands, isEmpty);
      h.controller.selectMerchantDestination('route-city', intent: reopened);
      expect(h.logistics.commands, hasLength(1));
    },
  );

  test(
    'unit A-B-A navigation invalidates old entry and destination callbacks',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final oldOptions = h.options;
      h.open();
      final oldIntent = h.intent;
      await h.select('merchant-b');
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      await h.select();
      h.controller.startMerchantSelection(
        MerchantSelectionMode.tradeRoute,
        expectedOptions: oldOptions,
      );
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      h.open();
      final reopened = h.intent;
      h.controller.selectMerchantDestination('route-city', intent: oldIntent);
      h.controller.cancelMerchantSelection(expectedIntent: oldIntent);
      expect(h.intent, same(reopened));
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'same recipient reload creates a new scope and rejects old callbacks',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final oldOptions = h.options;
      h.open();
      final old = h.intent;
      await h.load();
      h.controller.startMerchantSelection(
        MerchantSelectionMode.tradeRoute,
        expectedOptions: oldOptions,
      );
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      h.open();
      expect(h.intent.scope, isNot(old.scope));
      h.controller.selectMerchantDestination('route-city', intent: old);
      expect(h.logistics.commands, isEmpty);
    },
  );

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test(
      'stale $field options never enable either merchant selection',
      () async {
        final h = MerchantSelectionFixture(
          optionsStamp: changedLogisticsStamp(field),
        );
        addTearDown(h.controller.dispose);
        await h.load();
        for (final mode in MerchantSelectionMode.values) {
          h.controller.startMerchantSelection(mode);
          expect(h.controller.canStartMerchantSelection(mode), isFalse);
        }
        expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
        expect(h.logistics.commands, isEmpty);
      },
    );
  }

  for (final availability in MerchantActionAvailabilityView.values.where(
    (value) => !value.canStart,
  )) {
    test(
      'native $availability blocks selection and generic dispatcher despite disclosed candidates',
      () async {
        final h = MerchantSelectionFixture(availability: availability);
        addTearDown(h.controller.dispose);
        await h.load();
        h.open();
        h.controller.executeUnitLogistics(
          const AssignMerchantRouteActionView(
            unitId: merchantUnitId,
            destinationCityId: 'route-city',
          ),
        );
        h.controller.executeUnitLogistics(
          const MoveMerchantToCityActionView(
            unitId: merchantUnitId,
            destinationCityId: 'travel-city',
          ),
        );
        expect(
          h.controller.canStartMerchantSelection(
            MerchantSelectionMode.tradeRoute,
          ),
          isFalse,
        );
        expect(
          h.controller.canStartMerchantSelection(
            MerchantSelectionMode.travelToCity,
          ),
          isFalse,
        );
        expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
        expect(h.logistics.commands, isEmpty);
      },
    );
  }

  test(
    'disposal during synchronous pending publication prevents transport dispatch',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final subscription = h.controller.changes.listen((state) {
        if (state is GameSessionReady &&
            state.interaction.unitLogistics?.commandPending == true) {
          h.controller.dispose();
        }
      });
      addTearDown(subscription.cancel);
      h.controller.selectMerchantDestination('route-city', intent: h.intent);
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'late rejection from a prior scope cannot alter a reopened picker',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      h.controller.selectMerchantDestination('route-city', intent: h.intent);
      final old = h.logistics.commands.single;
      await h.load();
      h.open();
      final reopened = h.intent;
      old.result.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.staleRevision,
        ),
      );
      await pumpEventQueue();
      expect(h.intent, same(reopened));
      expect(h.ready.interaction.unitLogistics!.failure, isNull);
      expect(h.logistics.commands, hasLength(1));
    },
  );

  test(
    'actor reload invalidates old actor intent even with repeated unit and stamp',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      final old = h.intent;
      final actorScene = testMapScene(
        units: [
          testVisibleUnit(
            kind: VisibleUnitKind.merchant,
            ownerPlayerId: 'new-actor',
          ),
        ],
        cities: [
          testCityView(
            id: 'origin',
            center: merchantOrigin,
            ownerPlayerId: 'new-actor',
          ),
          testCityView(
            id: 'route-city',
            center: merchantRouteTarget,
            ownerPlayerId: 'new-actor',
          ),
          testCityView(
            id: 'travel-city',
            center: merchantTravelTarget,
            ownerPlayerId: 'new-actor',
          ),
        ],
      );
      h.mapSession.scene = MapScene(
        map: actorScene.map,
        reference: actorScene.reference,
        player: PlayerMapView.preview(
          actorPlayerId: 'new-actor',
          stamp: actorScene.player.stamp,
          turn: 1,
          pendingAction: null,
          units: actorScene.player.units,
          cities: actorScene.player.cities,
        ),
      );
      await h.load();
      h.open();
      expect(h.intent.actorPlayerId, 'new-actor');
      h.controller.selectMerchantDestination('route-city', intent: old);
      expect(h.logistics.commands, isEmpty);
    },
  );
}
