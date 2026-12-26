import 'package:flutter/foundation.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/production_view.dart';
import 'production_building_sort.dart';

/// Presentation choices for one mounted city's catalog. No options, prices or
/// command availability are retained across query refreshes.
final class ProductionCatalogPreferences {
  ProductionCatalogPreferences(this.cityId);

  final String cityId;
  String query = '';
  double scrollOffset = 0;
  ProductionBuildingSort buildingSort = ProductionBuildingSort.recommended;
  bool buildableOnly = false;
  bool futureOpen = false;
  bool completedOpen = false;
  final resourceSelections = <VisibleUnitKind, Map<MapResource, int>>{};

  void reconcile(ProductionOptionsView options) {
    resourceSelections.removeWhere((kind, selected) {
      final unit = options.units
          .where(
            (value) =>
                (value.option.target as UnitProductionTargetView).unit == kind,
          )
          .firstOrNull;
      return unit == null ||
          !unit.resourceOptions.any((value) => mapEquals(value, selected));
    });
  }
}
