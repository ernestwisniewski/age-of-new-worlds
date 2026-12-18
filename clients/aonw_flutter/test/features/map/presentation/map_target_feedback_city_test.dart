import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [testVisibleUnit()],
    cities: [testCityView()],
  );
  MapTargetFeedbackView? project(
    CityState city,
    MapHexCoordinate coordinate, {
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: MapInteractionState(
      selectedUnitId: 'preview-commander',
      moveTargeting: true,
      reachable: testReachableView(),
      city: city,
    ),
    cursor: coordinate,
  );

  test(
    'founding uses current options and selection before movement feedback',
    () {
      final city = CityState(
        founderUnitId: 'preview-commander',
        foundingOptions: testCityFoundingOptionsView(
          selectedControlledHexes: const [(col: 0, row: 1)],
        ),
      );
      final available = project(city, (col: 1, row: 0))!;
      expect(available.kind, MapTargetFeedbackKind.founding);
      expect(available.status, MapTargetFeedbackStatus.available);
      expect(
        project(city, (col: 0, row: 1))!.status,
        MapTargetFeedbackStatus.selected,
      );
      expect(
        project(city, (col: 0, row: 0))!.status,
        MapTargetFeedbackStatus.selected,
      );
      expect(
        project(city, (col: 2, row: 1))!.status,
        MapTargetFeedbackStatus.informational,
      );
    },
  );

  test('worked and expansion modes use their own query sets', () {
    final city = CityState(
      cityId: 'preview-city',
      inspection: testCityInspectionView(),
      managementMode: CityManagementMode.workedHexes,
    );
    final worked = project(city, (col: 1, row: 0))!;
    expect(worked.kind, MapTargetFeedbackKind.workedHex);
    expect(worked.status, MapTargetFeedbackStatus.available);
    expect(
      project(city, (col: 2, row: 1))!.status,
      MapTargetFeedbackStatus.informational,
    );
    final expansion = city.copyWith(
      managementMode: CityManagementMode.expansion,
    );
    expect(
      project(expansion, (col: 2, row: 1))!.kind,
      MapTargetFeedbackKind.expansion,
    );
    expect(
      project(expansion, (col: 2, row: 1))!.status,
      MapTargetFeedbackStatus.available,
    );
    expect(
      project(expansion, (col: 1, row: 0))!.status,
      MapTargetFeedbackStatus.informational,
    );
  });

  test(
    'city feedback never reuses availability for another actor or revision',
    () {
      final city = CityState(
        cityId: 'preview-city',
        inspection: testCityInspectionView(),
        managementMode: CityManagementMode.expansion,
      );
      for (final player in [
        targetFeedbackPlayer(
          scene.player,
          stamp: testSessionStamp(revision: 1),
        ),
        targetFeedbackPlayer(scene.player, actorPlayerId: 'other-player'),
      ]) {
        expect(
          project(city, (col: 2, row: 1), player: player)!.status,
          MapTargetFeedbackStatus.informational,
        );
      }
    },
  );

  test('hidden founding selection and expansion candidates remain hidden', () {
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [],
        visibleHexes: const [(col: 0, row: 0)],
      ),
    );
    final founding = CityState(
      founderUnitId: 'preview-commander',
      foundingOptions: testCityFoundingOptionsView(
        selectedControlledHexes: const [(col: 0, row: 1)],
      ),
    );
    expect(project(founding, (col: 0, row: 1), player: player), isNull);
    final expansion = CityState(
      cityId: 'preview-city',
      inspection: testCityInspectionView(),
      managementMode: CityManagementMode.expansion,
    );
    expect(project(expansion, (col: 2, row: 1), player: player), isNull);
  });
}
