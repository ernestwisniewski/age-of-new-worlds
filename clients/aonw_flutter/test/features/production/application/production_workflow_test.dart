import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_session_port.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/application/production_workflow.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../presentation/production_details_effects_fixture.dart';

void main() {
  test(
    'a pending load respects the latest catalog opening and closing',
    () async {
      final city = testCityView();
      final scene = testMapScene(cities: [city]);
      final session = FakeGameSession.success(
        scene,
        productionOverviewResult: _overview(),
      );
      final workflow = ProductionWorkflow(
        session: session,
        diagnosticReporter: (code, error, stackTrace) => fail('$code: $error'),
      );
      final initial = GameSessionReady.initial(scene);
      for (final closeBeforeLoad in [false, true]) {
        final loading = ProductionState.loading(city.id);
        var state = initial.withInteraction(
          initial.interaction.copyWith(
            city: CityState(cityId: city.id),
            production: loading,
          ),
        );
        workflow.load(
          cityId: city.id,
          readState: () => state,
          publish: (ready) => state = ready,
          isDisposed: () => false,
        );
        final open = loading.copyWith(catalogOpen: true, stabilityOnly: true);
        state = state.withInteraction(
          state.interaction.copyWith(
            production: closeBeforeLoad
                ? open.copyWith(catalogOpen: false)
                : open,
          ),
        );
        await pumpEventQueue();
        final result = state.interaction.production!;
        expect(result.options, isNotNull);
        expect(result.catalogOpen, !closeBeforeLoad);
        expect(result.stabilityOnly, !closeBeforeLoad);
        expect(
          result
              .copyWith(catalogOpen: false)
              .copyWith(catalogOpen: true)
              .stabilityOnly,
          isFalse,
        );
      }
      expect(session.productionCommandCalls, 0);
    },
  );

  test('loads exact options and correlates one production command', () async {
    final city = testCityView();
    final session = FakeGameSession.success(
      testMapScene(cities: [city]),
      cityInspection: testCityInspectionView(),
      productionOverviewResults: [_overview(), _overview(revision: 1)],
      productionResult: ProductionCommandResultView.accepted(
        player: _player(revision: 1, city: city),
      ),
    );
    final controller = _controller(session);
    addTearDown(controller.dispose);

    await controller.load();
    controller.select(city.center);
    await pumpEventQueue();
    expect(session.productionOverviewCalls, 1);
    expect(
      (controller.state as GameSessionReady)
          .interaction
          .production
          ?.options
          ?.buildings
          .single
          .cost,
      15,
    );

    const action = StartBuildingActionView(
      cityId: 'preview-city',
      building: 'workshop',
    );
    controller.setProductionCatalogOpen(true);
    controller.executeProductionAction(action);
    controller.setProductionCatalogOpen(false);
    expect(
      (controller.state as GameSessionReady)
          .interaction
          .production
          ?.catalogOpen,
      isTrue,
    );
    controller.executeProductionAction(action);
    await pumpEventQueue();

    expect(session.productionCommandCalls, 1);
    expect(session.lastProductionExpectedRevision, 0);
    expect(session.lastProductionAction, same(action));
    expect(session.productionOverviewCalls, 2);
    final ready = controller.state as GameSessionReady;
    expect(ready.recipient.stamp.revision, 1);
    expect(ready.interaction.production?.options?.stamp.revision, 1);
    expect(ready.interaction.production?.catalogOpen, isTrue);
    controller.cancelInteraction();
    final closed = controller.state as GameSessionReady;
    expect(closed.interaction.production?.catalogOpen, isFalse);
    expect(closed.interaction.city?.cityId, city.id);
  });

  test(
    'details refresh after a command and cancel returns to the catalog',
    () async {
      final city = testCityView();
      final session = FakeGameSession.success(
        testMapScene(cities: [city]),
        cityInspection: testCityInspectionView(),
        productionOverviewResults: [_overview(), _overview(revision: 1)],
        productionResult: ProductionCommandResultView.accepted(
          player: _player(revision: 1, city: city),
        ),
      );
      final revisions = <int>[];
      session.productionDetailsHandler = (revision, cityId, target) async {
        revisions.add(revision);
        return detailFixture(_overview(revision: revision).options, target);
      };
      final controller = _controller(session);
      addTearDown(controller.dispose);
      await controller.load();
      controller.select(city.center);
      await pumpEventQueue();
      controller.setProductionCatalogOpen(true);
      controller.inspectProduction(
        const BuildingProductionTargetView('workshop'),
      );
      await pumpEventQueue();
      expect(revisions, [0]);
      controller.executeProductionAction(
        const StartBuildingActionView(
          cityId: 'preview-city',
          building: 'workshop',
        ),
      );
      await pumpEventQueue();
      final production =
          (controller.state as GameSessionReady).interaction.production!;
      expect(production.inspection!.details!.stamp.revision, 1);
      expect(revisions, [0, 1]);
      controller.cancelInteraction();
      final closed =
          (controller.state as GameSessionReady).interaction.production!;
      expect(closed.inspection, isNull);
      expect(closed.catalogOpen, isTrue);
    },
  );

  test('ignores a catalog from another session at the same revision', () async {
    final city = testCityView();
    final stale = testSessionStamp(stateDigest: 'e' * 64);
    final session = FakeGameSession.success(
      testMapScene(cities: [city]),
      cityInspection: testCityInspectionView(),
      productionOverviewResults: [_overview(optionsStamp: stale)],
    );
    final controller = _controller(session);
    addTearDown(controller.dispose);
    await controller.load();
    controller.select(city.center);
    await pumpEventQueue();

    final ready = controller.state as GameSessionReady;
    expect(ready.recipient.stamp.revision, stale.revision);
    expect(ready.interaction.production?.options?.stamp, same(stale));
    controller.executeProductionAction(
      StartBuildingActionView(cityId: city.id, building: 'workshop'),
    );
    await pumpEventQueue();

    expect(session.productionCommandCalls, 0);
    final state =
        (controller.state as GameSessionReady).interaction.production!;
    expect(state.commandPending, isFalse);
    expect(state.failure, isNull);
  });

  test('keeps a production rejection typed without client fallback', () async {
    final city = testCityView();
    final session = FakeGameSession.success(
      testMapScene(cities: [city]),
      cityInspection: testCityInspectionView(),
      productionOverviewResults: [_overview()],
      productionResult: const ProductionCommandResultView.rejected(
        rejectionCode: ProductionRejectionCodeView.buildingNotAvailable,
      ),
    );
    final controller = _controller(session);
    addTearDown(controller.dispose);

    await controller.load();
    controller.select(city.center);
    await pumpEventQueue();
    controller.executeProductionAction(
      const StartBuildingActionView(
        cityId: 'preview-city',
        building: 'workshop',
      ),
    );
    await pumpEventQueue();

    final production =
        (controller.state as GameSessionReady).interaction.production!;
    expect(production.failure?.code, ProductionFailureCode.rejected);
    expect(
      production.failure?.rejectionCode,
      ProductionRejectionCodeView.buildingNotAvailable,
    );
    expect((controller.state as GameSessionReady).recipient.stamp.revision, 0);
  });
}

MapCoordinator _controller(FakeGameSession session) =>
    MapCoordinator(capabilities: testGameSessionCapabilities(session));

ProductionOverviewFixture _overview({
  int revision = 0,
  SessionStampView? optionsStamp,
}) => (
  options: ProductionOptionsView(
    stamp: optionsStamp ?? testSessionStamp(revision: revision),
    cityId: 'preview-city',
    currentTarget: revision == 0
        ? null
        : const BuildingProductionTargetView('workshop'),
    investedProduction: 0,
    productionOverflow: 1,
    rushQuote: const ProductionRushQuoteView(
      production: 0,
      goldCost: 0,
      blocker: ProductionRejectionCodeView.productionQueueEmpty,
    ),
    buildings: const [
      ProductionOptionView(
        availability: ProductionAvailabilityView(
          requiredTechnology: null,
          technologyUnlocked: true,
          completedInCity: false,
        ),
        forecast: ProductionForecastView(
          investedProduction: 0,
          productionPerTurn: 3,
          estimatedTurns: 5,
          projectOutput: null,
          spawnBlocked: false,
        ),
        target: BuildingProductionTargetView('workshop'),
        cost: 15,
        blocker: null,
      ),
    ],
    units: const [],
    projects: const [],
    wonders: const [],
    specializations: const [],
  ),
  resources: StrategicResourceProjectionView(
    stamp: testSessionStamp(revision: revision),
    playerId: 'preview-player',
    output: const [],
    sources: const [],
  ),
);

PlayerMapView _player({required int revision, required CityView city}) =>
    PlayerMapView.preview(
      actorPlayerId: 'preview-player',
      stamp: testSessionStamp(revision: revision, stateDigest: 'd' * 64),
      turn: 1,
      pendingAction: null,
      units: const [],
      cities: [city],
    );
