import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/city_founding_preview_layer.dart';
import 'package:aonw_flutter/game/map/city_management_overlay_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';

import '../support/map_test_fixture.dart';

MapCityManagementOverlayLayerComponent managementOverlay({
  bool expansion = false,
  bool pending = false,
  bool largeYield = false,
  bool atLimit = false,
}) {
  final city = testCityView();
  final scene = testMapScene(cols: 4, rows: 3, cities: [city]);
  return MapCityManagementOverlayLayerComponent()..applyManagement(
    MapStaticRenderCache.build(scene.map),
    MapInteractionState(
      selected: city.center,
      city: CityState(
        cityId: city.id,
        inspection: expansion
            ? _inspection(largeYield)
            : workedInspection(atLimit: atLimit),
        managementMode: expansion
            ? CityManagementMode.expansion
            : CityManagementMode.workedHexes,
        inFlightAction: pending
            ? SelectCityExpansionActionView(
                cityId: city.id,
                target: const (col: 2, row: 1),
              )
            : null,
      ),
    ),
    scene.player,
  );
}

CityInspectionView workedInspection({
  bool atLimit = false,
  bool stale = false,
}) {
  final source = testCityInspectionView();
  const manual = (col: 1, row: 0);
  const auto = (col: 2, row: 0);
  const idle = (col: 2, row: 1);
  const controlled = [manual, auto, idle];
  return CityInspectionView(
    workedHexes: CityWorkedHexOptionsView(
      stamp: source.workedHexes.stamp,
      cityId: source.workedHexes.cityId,
      center: source.workedHexes.center,
      controlledHexes: controlled,
      availableHexes: atLimit ? const [manual] : controlled,
      selectedHexes: const [manual],
      effectiveHexes: atLimit ? const [manual] : const [manual, auto],
      limit: atLimit ? 1 : 2,
    ),
    cityYield: CityYieldView(
      cityId: source.cityYield.cityId,
      stamp: stale
          ? testSessionStamp(stateDigest: 'another state')
          : source.cityYield.stamp,
      contributions: [
        const CityYieldContributionView(
          kind: CityYieldContributionKindView.population,
          coordinate: manual,
          value: YieldValueView(food: 2, production: 1, gold: 0, defense: 0),
        ),
        const CityYieldContributionView(
          kind: CityYieldContributionKindView.worker,
          coordinate: manual,
          value: YieldValueView(food: 1, production: 1, gold: 0, defense: 0),
        ),
        if (!atLimit)
          const CityYieldContributionView(
            kind: CityYieldContributionKindView.population,
            coordinate: auto,
            value: YieldValueView(food: 1, production: 2, gold: 1, defense: 1),
          ),
        const CityYieldContributionView(
          kind: CityYieldContributionKindView.passiveImprovement,
          coordinate: idle,
          value: YieldValueView(food: 0, production: 0, gold: 1, defense: 0),
        ),
      ],
      total: YieldValueView(
        food: atLimit ? 3 : 4,
        production: atLimit ? 2 : 4,
        gold: atLimit ? 1 : 2,
        defense: atLimit ? 0 : 1,
      ),
    ),
    economy: source.economy,
    expansion: source.expansion,
  );
}

CityInspectionView _inspection(bool largeYield) {
  final source = testCityInspectionView();
  if (!largeYield) return source;
  final expansion = source.expansion;
  return CityInspectionView(
    workedHexes: source.workedHexes,
    cityYield: source.cityYield,
    economy: source.economy,
    expansion: CityExpansionOptionsView(
      stamp: expansion.stamp,
      cityId: expansion.cityId,
      controlledHexes: expansion.controlledHexes,
      preferredHex: expansion.preferredHex,
      candidates: const [
        CityExpansionCandidateView(
          coordinate: (col: 2, row: 1),
          score: 1,
          distance: 1,
          tileYield: YieldValueView(
            food: 123,
            production: 4567,
            gold: 1234567890123456789,
            defense: 987654321098765432,
          ),
        ),
      ],
    ),
  );
}

MapCityFoundingPreviewLayerComponent foundingOverlay() {
  final founder = testVisibleUnit(kind: VisibleUnitKind.settler);
  final scene = testMapScene(cols: 4, rows: 3, units: [founder]);
  const available = [(col: 1, row: 1), (col: 0, row: 1), (col: 1, row: 0)];
  return MapCityFoundingPreviewLayerComponent()..applyFounding(
    MapStaticRenderCache.build(scene.map),
    CityState(
      founderUnitId: founder.id,
      foundingOptions: CityFoundingOptionsView(
        stamp: scene.player.stamp,
        founderUnitId: founder.id,
        center: founder.coordinate,
        selectedControlledHexes: const [(col: 1, row: 0)],
        canConfirm: false,
        availableControlledHexes: available,
        rankedAvailableControlledHexes: available,
        requiredControlledHexes: 2,
        maximumRadius: 2,
      ),
    ),
    scene.player,
  );
}
