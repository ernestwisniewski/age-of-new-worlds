import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';

import '../../../../support/map_test_fixture.dart';
import '../../../production/presentation/production_banner_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

SelectionToolbarFixture cityOrderFixture({
  bool project = false,
  bool blocked = false,
  String? target,
  int? invested,
  int limit = 2,
}) {
  final options = bannerOptions(project: project, blocked: blocked);
  final city = testCityInspectionView();
  const tiles = [(col: 1, row: 0), (col: 2, row: 1)];
  return SelectionToolbarFixture(
    ToolbarSelectionSample.city,
    cityInspection: CityInspectionView(
      economy: city.economy,
      expansion: city.expansion,
      cityYield: city.cityYield,
      workedHexes: CityWorkedHexOptionsView(
        cityId: options.cityId,
        center: city.workedHexes.center,
        stamp: options.stamp,
        controlledHexes: tiles,
        availableHexes: tiles,
        selectedHexes: tiles.take(limit > 0 ? 1 : 0).toList(),
        effectiveHexes: tiles.take(limit).toList(),
        limit: limit,
      ),
    ),
    cityQueue: CityProductionQueueView(
      targetKind: project
          ? 'project'
          : blocked
          ? 'unit'
          : 'building',
      target:
          target ??
          (project
              ? 'research'
              : blocked
              ? 'warrior'
              : 'workshop'),
      investedProduction: invested ?? options.investedProduction,
      resourceAllocation: const {},
    ),
    productionOverview: (
      options: options,
      resources: StrategicResourceProjectionView(
        stamp: options.stamp,
        playerId: 'preview-player',
        output: const [],
        sources: const [],
      ),
    ),
  );
}
