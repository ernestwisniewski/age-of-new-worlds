import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../application/map_merchant_selection_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [testVisibleUnit(kind: VisibleUnitKind.merchant)],
    cities: [
      testCityView(id: 'route-city', center: merchantRouteTarget),
      testCityView(id: 'travel-city', center: merchantTravelTarget),
    ],
  );
  UnitLogisticsState selection(
    MerchantSelectionMode mode, {
    int queryCorrelationId = 7,
    String actor = 'preview-player',
  }) => UnitLogisticsState(
    unitId: merchantUnitId,
    queryCorrelationId: 7,
    options: merchantSelectionOptions(),
    merchantSelection: MerchantSelectionIntent(
      mode: mode,
      unitId: merchantUnitId,
      stamp: testSessionStamp(),
      actorPlayerId: actor,
      scope: Object(),
      queryCorrelationId: queryCorrelationId,
    ),
  );
  MapTargetFeedbackView? feedback(
    UnitLogisticsState logistics,
    MapHexCoordinate coordinate, {
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: MapInteractionState(
      selectedUnitId: merchantUnitId,
      unitLogistics: logistics,
    ),
    cursor: coordinate,
  );

  test('mode selects its authoritative candidate list and native ETA', () {
    final route = selection(MerchantSelectionMode.tradeRoute);
    final routeTarget = feedback(route, merchantRouteTarget)!;
    expect(routeTarget.status, MapTargetFeedbackStatus.available);
    expect(routeTarget.costUnits, 13);
    expect(routeTarget.turns, 4);
    final wrongRoute = feedback(route, merchantTravelTarget)!;
    expect(wrongRoute.status, MapTargetFeedbackStatus.blocked);
    expect(wrongRoute.costUnits, isNull);
    final travel = selection(MerchantSelectionMode.travelToCity);
    final travelTarget = feedback(travel, merchantTravelTarget)!;
    expect(travelTarget.status, MapTargetFeedbackStatus.available);
    expect(travelTarget.costUnits, 17);
    expect(travelTarget.turns, 7);
    expect(
      feedback(travel, merchantRouteTarget)!.status,
      MapTargetFeedbackStatus.blocked,
    );
  });

  test(
    'travel uses its own cost and ETA when a city is offered in both lists',
    () {
      final routeOptions = merchantSelectionOptions();
      final shared = UnitLogisticsOptionsView(
        stamp: routeOptions.stamp,
        unitId: routeOptions.unitId,
        autoExplore: null,
        movementUnitsPerPoint: routeOptions.movementUnitsPerPoint,
        merchantRouteAvailability: MerchantActionAvailabilityView.available,
        merchantTravelAvailability: MerchantActionAvailabilityView.available,
        merchantRouteDestinations: routeOptions.merchantRouteDestinations,
        merchantTravelDestinations: const [
          MerchantDestinationOptionView(
            cityId: 'route-city',
            totalCostUnits: 19,
            estimatedTurns: 9,
          ),
        ],
        detachments: const [],
      );
      final travel = selection(
        MerchantSelectionMode.travelToCity,
      ).copyWith(options: shared);
      final target = feedback(travel, merchantRouteTarget)!;
      expect(target.status, MapTargetFeedbackStatus.available);
      expect(target.costUnits, 19);
      expect(target.turns, 9);
    },
  );

  test(
    'pending highlights only its city and failure blocks new dispatch feedback',
    () {
      final route = selection(MerchantSelectionMode.tradeRoute);
      final pending = route.copyWith(
        inFlightAction: const AssignMerchantRouteActionView(
          unitId: merchantUnitId,
          destinationCityId: 'route-city',
        ),
      );
      expect(
        feedback(pending, merchantRouteTarget)!.status,
        MapTargetFeedbackStatus.pending,
      );
      expect(
        feedback(pending, merchantTravelTarget)!.status,
        MapTargetFeedbackStatus.blocked,
      );
      final rejected = route.copyWith(
        failure: const UnitLogisticsFailureView.rejected(
          UnitLogisticsRejectionCodeView.merchantRouteNotFound,
        ),
      );
      expect(
        feedback(rejected, merchantRouteTarget)!.status,
        MapTargetFeedbackStatus.blocked,
      );
    },
  );

  test(
    'query correlation and actor mismatches suppress candidate cost and ETA',
    () {
      for (final logistics in [
        selection(MerchantSelectionMode.tradeRoute, queryCorrelationId: 6),
        selection(MerchantSelectionMode.tradeRoute, actor: 'other'),
      ]) {
        final target = feedback(logistics, merchantRouteTarget)!;
        expect(target.kind, MapTargetFeedbackKind.inspect);
        expect(target.costUnits, isNull);
        expect(target.turns, isNull);
      }
    },
  );

  test(
    'hidden and merely discovered map cities do not reveal trade overlays',
    () {
      final route = selection(MerchantSelectionMode.tradeRoute);
      final hidden = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [merchantOrigin],
        ),
      );
      expect(feedback(route, merchantRouteTarget, player: hidden), isNull);
      final discovered = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [merchantRouteTarget],
          visibleHexes: const [merchantOrigin],
        ),
      );
      final target = feedback(route, merchantRouteTarget, player: discovered)!;
      expect(target.kind, MapTargetFeedbackKind.inspect);
      expect(target.costUnits, isNull);
      expect(target.turns, isNull);
    },
  );
}
