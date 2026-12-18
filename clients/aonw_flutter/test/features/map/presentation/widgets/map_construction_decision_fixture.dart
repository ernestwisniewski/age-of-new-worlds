import 'package:aonw_flutter/features/cities/application/city_session_port.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/map_test_fixture.dart';

final class ConstructionDecisionFixture {
  ConstructionDecisionFixture({required this.founding}) {
    final unit = testVisibleUnit(
      kind: founding ? VisibleUnitKind.commander : VisibleUnitKind.worker,
      canOfferCityFounding: founding,
    );
    session = FakeGameSession.success(
      testMapScene(units: [unit]),
      reachableResult: testReachableView(),
      cityFoundingOptionsResult: testCityFoundingOptionsView(),
      cityResult: const CityCommandResultView.rejected(
        rejectionCode: CityRejectionCodeView.cityFounderBusy,
      ),
      workerOptionsResult: WorkerOptionsView(
        stamp: testSessionStamp(),
        unitId: unit.id,
        coordinate: unit.coordinate,
        improvements: const [
          WorkerImprovementOptionView(
            improvement: FieldImprovementKind.farm,
            buildTurns: 3,
          ),
          WorkerImprovementOptionView(
            improvement: FieldImprovementKind.mine,
            buildTurns: 4,
          ),
        ],
        canAssign: false,
        canBuildRoad: false,
        automation: null,
      ),
      workerResult: const WorkerCommandResultView.rejected(
        rejectionCode: WorkerRejectionCodeView.workerUnavailable,
      ),
    );
    _cities = _CityCommandProbe(session);
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session, cities: _cities),
    );
  }

  final bool founding;
  late final FakeGameSession session;
  late final MapPresentationController controller;
  late final _CityCommandProbe _cities;

  int? get cityCommandRevision => _cities.revision;
  String get confirmKey =>
      founding ? 'confirm-city-founding' : 'worker-improvement-confirm';
  String get cancelKey =>
      founding ? 'cancel-city-founding' : 'cancel-map-decision';

  Future<void> open(WidgetTester tester) async {
    controller.selectUnit('preview-commander');
    await tester.pumpAndSettle();
    if (founding) {
      controller.openCityFounding();
      // The founding border keeps Flame's ticker running. Wait for the fake
      // session's response, and verify readiness instead of global frame idle.
      await tester.pump();
      final city = (controller.state as GameSessionReady).interaction.city!;
      expect(city.loading, isFalse);
      expect(city.failure, isNull);
      expect(city.foundingOptions?.founderUnitId, 'preview-commander');
      controller.toggleCityFoundingHex((col: 1, row: 0));
      await tester.pump();
      expect(
        (controller.state as GameSessionReady)
            .interaction
            .city!
            .foundingSelection,
        [(col: 1, row: 0)],
      );
    } else {
      controller.setWorkerActionsOpen(true);
      await tester.pumpAndSettle();
      controller.previewWorkerImprovement(
        'preview-commander',
        FieldImprovementKind.farm,
      );
      await tester.pumpAndSettle();
    }
  }
}

final class _CityCommandProbe implements CitySessionPort {
  _CityCommandProbe(this.delegate);
  final CitySessionPort delegate;
  int? revision;

  @override
  Future<CityFoundingOptionsView> cityFoundingOptions({
    required int expectedRevision,
    required String founderUnitId,
    List<MapHexCoordinate>? selectedControlledHexes,
    MapHexCoordinate? toggle,
  }) => delegate.cityFoundingOptions(
    expectedRevision: expectedRevision,
    founderUnitId: founderUnitId,
    selectedControlledHexes: selectedControlledHexes,
    toggle: toggle,
  );

  @override
  Future<CityInspectionView> inspectCity({
    required int expectedRevision,
    required String cityId,
  }) =>
      delegate.inspectCity(expectedRevision: expectedRevision, cityId: cityId);

  @override
  Future<CityCommandResultView> executeCityAction({
    required int expectedRevision,
    required CityActionView action,
  }) {
    revision = expectedRevision;
    return delegate.executeCityAction(
      expectedRevision: expectedRevision,
      action: action,
    );
  }
}
