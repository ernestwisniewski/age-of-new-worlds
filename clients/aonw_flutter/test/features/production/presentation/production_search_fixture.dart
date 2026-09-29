import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_panel.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';

import '../../../support/localized_test_app.dart';
import 'production_catalog_fixture.dart';

const searchIron = {MapResource.iron: 2};
const searchCoal = {MapResource.coal: 3};

ProductionOptionsView searchOptions({
  String cityId = 'preview-city',
  List<Map<MapResource, int>> resources = const [searchIron, searchCoal],
  Set<int> affordable = const {0, 1},
}) {
  final source = catalogOptions();
  ProductionOptionView choice(ProductionTargetView target) =>
      ProductionOptionView(
        target: target,
        cost: 18,
        blocker: null,
        forecast: target is ProjectProductionTargetView
            ? const ProductionForecastView(
                investedProduction: 0,
                productionPerTurn: 3,
                estimatedTurns: null,
                projectOutput: 2,
                spawnBlocked: false,
              )
            : source.buildings.first.forecast,
        availability: source.buildings.first.availability,
      );
  return ProductionOptionsView(
    stamp: source.stamp,
    cityId: cityId,
    currentTarget: null,
    investedProduction: 0,
    productionOverflow: 0,
    rushQuote: source.rushQuote,
    buildings: source.buildings,
    buildingRanks: source.buildingRanks,
    units: [
      UnitProductionOptionView(
        option: choice(const UnitProductionTargetView(VisibleUnitKind.warrior)),
        resourceOptions: resources,
        affordableResourceOptionIndices: affordable,
      ),
    ],
    projects: [choice(const ProjectProductionTargetView('research'))],
    wonders: [choice(const WonderProductionTargetView('greatLibrary'))],
    specializations: const [
      CitySpecializationOptionView(
        specialization: 'science',
        requiredBuilding: 'archive',
        blocker: null,
      ),
    ],
  );
}

Widget searchApp({
  ProductionOptionsView? options,
  ProductionState? state,
  ValueChanged<ProductionActionView>? onAction,
  String locale = 'en',
  double scale = 1,
}) {
  final current = options ?? searchOptions();
  return LocalizedTestApp(
    locale: Locale(locale),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ProductionPanel(
              state:
                  state ??
                  ProductionState(cityId: current.cityId, options: current),
              onAction: onAction ?? (_) {},
              onInspect: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
}
