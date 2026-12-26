import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/city_management_overlay_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';
import 'city_context_overlay_fixture.dart';

void main() {
  const manual = (col: 1, row: 0);
  const auto = (col: 2, row: 0);
  const idle = (col: 2, row: 1);
  final city = testCityView();
  final scene = testMapScene(cols: 4, rows: 3, cities: [city]);
  final cache = MapStaticRenderCache.build(scene.map);
  final managing = CityState(
    cityId: city.id,
    managementMode: CityManagementMode.workedHexes,
    inspection: workedInspection(),
  );
  final selection = MapInteractionState(selected: city.center, city: managing);
  MapTargetFeedbackStatus? hover(
    MapInteractionState interaction,
    MapHexCoordinate cursor, {
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: interaction,
    cursor: cursor,
  )?.status;

  test('the manual limit locks other fields but keeps pins removable', () {
    final layer = MapCityManagementOverlayLayerComponent();
    addTearDown(layer.clearLayer);
    layer.applyManagement(cache, selection, scene.player);
    expect(layer.debugCoordinates, [manual, auto, idle]);
    expect(layer.debugKinds, [
      MapCityManagementHexKind.workedManual,
      MapCityManagementHexKind.workedAuto,
      MapCityManagementHexKind.workedIdle,
    ]);
    expect(hover(selection, manual), MapTargetFeedbackStatus.selected);
    expect(hover(selection, auto), MapTargetFeedbackStatus.available);
    expect(hover(selection, idle), MapTargetFeedbackStatus.available);

    final full = selection.copyWith(
      city: managing.copyWith(inspection: workedInspection(atLimit: true)),
    );
    layer.applyManagement(cache, full, scene.player);
    expect(layer.debugKinds, [
      MapCityManagementHexKind.workedManual,
      MapCityManagementHexKind.workedLocked,
      MapCityManagementHexKind.workedLocked,
    ]);
    expect(hover(full, manual), MapTargetFeedbackStatus.selected);
    expect(hover(full, idle), MapTargetFeedbackStatus.blocked);
    expect(hover(full, city.center), MapTargetFeedbackStatus.informational);
    expect(layer.debugDisposedPictureCount, 3);
    layer.applyManagement(cache, selection, scene.player);
    expect(layer.debugKinds.last, MapCityManagementHexKind.workedIdle);
  });

  test(
    'current contributions are combined per visible field and expire with their stamp',
    () {
      final layer = MapCityManagementOverlayLayerComponent();
      addTearDown(layer.clearLayer);
      layer.applyManagement(cache, selection, scene.player);
      final yields = layer.debugTileYields;
      expect(yields.map((value) => value?.food), [3, 1, 0]);
      expect(yields.map((value) => value?.production), [2, 2, 0]);
      expect(yields.map((value) => value?.gold), [0, 1, 1]);
      expect(yields.map((value) => value?.defense), [0, 1, 0]);
      final expired = selection.copyWith(
        city: managing.copyWith(inspection: workedInspection(stale: true)),
      );
      layer.applyManagement(cache, expired, scene.player);
      expect(layer.debugTileYields, [null, null, null]);
      expect(layer.debugGeometryBuildCount, 2);
      expect(layer.debugKinds.first, MapCityManagementHexKind.workedManual);
    },
  );

  test('commands dim the overlay and only the requested field is pending', () {
    final layer = MapCityManagementOverlayLayerComponent();
    addTearDown(layer.clearLayer);
    final pending = selection.copyWith(
      city: managing.copyWith(
        inFlightAction: ToggleWorkedHexActionView(
          cityId: city.id,
          target: auto,
        ),
      ),
    );
    layer.applyManagement(cache, pending, scene.player);
    expect(layer.debugDimmed, isTrue);
    expect(hover(pending, auto), MapTargetFeedbackStatus.pending);
    expect(hover(pending, manual), MapTargetFeedbackStatus.informational);
    expect(hover(pending, idle), MapTargetFeedbackStatus.informational);
    layer.applyManagement(cache, selection, scene.player);
    expect(layer.debugDimmed, isFalse);
    expect(layer.debugGeometryBuildCount, 2);
  });

  test('previously explored and hidden fields never reveal assignments', () {
    final layer = MapCityManagementOverlayLayerComponent();
    addTearDown(layer.clearLayer);
    final partial = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        visibleHexes: [city.center, idle],
        discoveredHexes: const [manual],
      ),
    );
    layer.applyManagement(cache, selection, partial);
    expect(layer.debugCoordinates, [idle]);
    expect(layer.debugTileYields.single?.gold, 1);
    expect(
      hover(selection, manual, player: partial),
      MapTargetFeedbackStatus.informational,
    );
    expect(hover(selection, auto, player: partial), isNull);
  });

  test('markers and hover availability expire with the inspected city', () {
    final layer = MapCityManagementOverlayLayerComponent();
    addTearDown(layer.clearLayer);
    for (final player in [
      targetFeedbackPlayer(scene.player, actorPlayerId: 'other'),
      targetFeedbackPlayer(scene.player, stamp: testSessionStamp(revision: 1)),
      targetFeedbackPlayer(
        scene.player,
        stamp: testSessionStamp(stateDigest: 'changed'),
      ),
      testMapScene(cities: [testCityView(owned: false)]).player,
      testMapScene(
        cities: [testCityView(center: const (col: 0, row: 0))],
      ).player,
      testMapScene(
        cities: [city],
        pendingAction: const PendingCityWorkedHexSelectionView(
          cityId: 'another',
        ),
      ).player,
    ]) {
      layer.applyManagement(cache, selection, scene.player);
      expect(layer.isVisible, isTrue);
      layer.applyManagement(cache, selection, player);
      expect(layer.isVisible, isFalse);
      expect(
        hover(selection, idle, player: player),
        MapTargetFeedbackStatus.informational,
      );
    }
  });

  test('the city owns garrison taps and yields to conflicting modes', () {
    final layer = MapCityManagementOverlayLayerComponent();
    addTearDown(layer.clearLayer);
    final garrison = selection.copyWith(
      selectedUnitId: 'garrison',
      moveTargeting: true,
    );
    layer.applyManagement(cache, garrison, scene.player);
    expect(layer.isVisible, isTrue);
    expect(hover(garrison, manual), MapTargetFeedbackStatus.selected);
    for (final other in [
      selection.copyWith(city: managing.copyWith(clearManagementMode: true)),
      selection.copyWith(city: managing.copyWith(loading: true)),
      selection.copyWith(
        city: managing.copyWith(
          inspection: testCityInspectionView(cityId: 'old'),
        ),
      ),
      selection.copyWith(selected: idle),
      selection.copyWith(researchFocused: true),
      selection.copyWith(production: ProductionState.loading(city.id)),
      selection.copyWith(
        production: ProductionState(cityId: city.id, catalogOpen: true),
      ),
      selection.copyWith(
        attackTargeting: AttackSelectionIntent(
          unitId: 'garrison',
          stamp: scene.player.stamp,
        ),
      ),
    ]) {
      layer.applyManagement(cache, other, scene.player);
      expect(layer.isVisible, isFalse);
      expect(hover(other, idle), MapTargetFeedbackStatus.informational);
    }
  });

  testWithGame<AonwFlameGame>(
    'renders recipient-safe worked and expansion hex overlays',
    AonwFlameGame.new,
    (game) async {
      final inspection = testCityInspectionView();
      final workedState = CityState(
        cityId: city.id,
        inspection: inspection,
        managementMode: CityManagementMode.workedHexes,
      );

      game.replaceScene(_snapshot(scene, workedState));
      await game.ready();
      final layer = game.world.cityManagementOverlayLayer;

      expect(layer.priority, 55);
      expect(layer.isVisible, isTrue);
      expect(layer.debugCoordinates, const [(col: 1, row: 0)]);
      expect(layer.debugKinds, const [MapCityManagementHexKind.workedAuto]);
      expect(layer.debugTileYields, const [null]);
      expect(layer.debugGeometryBuildCount, 1);

      game.replaceScene(_snapshot(scene, workedState));
      expect(layer.debugGeometryBuildCount, 1);

      final expansionState = workedState.copyWith(
        managementMode: CityManagementMode.expansion,
      );
      game.replaceScene(_snapshot(scene, expansionState));
      expect(layer.debugCoordinates, const [(col: 2, row: 1)]);
      expect(layer.debugKinds, const [
        MapCityManagementHexKind.growthRecommended,
      ]);
      expect(layer.debugTileYields.single?.food, 2);
      expect(layer.debugTileYields.single?.production, 1);
      expect(layer.debugGeometryBuildCount, 2);
      expect(layer.debugDisposedPictureCount, 1);

      final pendingState = expansionState.copyWith(
        inFlightAction: const SelectCityExpansionActionView(
          cityId: 'preview-city',
          target: (col: 2, row: 1),
        ),
      );
      game.replaceScene(_snapshot(scene, pendingState));
      expect(layer.debugDimmed, isTrue);
      expect(layer.debugDisposedPictureCount, 2);

      final hiddenPlayer = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [],
        ),
      );
      game.replaceScene(_snapshot(scene, expansionState, player: hiddenPlayer));
      expect(layer.isVisible, isFalse);
      expect(layer.debugHexCount, 0);
      expect(layer.debugDisposedPictureCount, 3);
    },
  );
}

MapRenderSnapshot _snapshot(
  MapScene scene,
  CityState city, {
  PlayerMapView? player,
}) => MapRenderSnapshot(
  map: scene.map,
  interaction: MapInteractionState(
    selected: const (col: 1, row: 1),
    city: city,
  ),
  reference: scene.reference,
  player: player ?? scene.player,
);
