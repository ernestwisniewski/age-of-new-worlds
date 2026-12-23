import 'package:flutter/foundation.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/production_view.dart';

/// Describes the selected, engine-priced option. Only the engine can actually
/// reserve stock, carry over progress or decide whether the order is legal.
final class ProductionChangePreview {
  const ProductionChangePreview._(
    this.action,
    this.target,
    this.released,
    this.allocated,
    this.freeAfter,
    this.requiresConfirmation,
  );

  final ProductionActionView action;
  final ProductionTargetView? target;
  final Map<MapResource, int> released;
  final Map<MapResource, int> allocated;
  final Map<MapResource, int> freeAfter;
  final bool requiresConfirmation;

  static ProductionChangePreview? forAction(
    ProductionActionView action,
    ProductionOptionsView options,
    PlayerStrategicResourceInventoryView inventory,
  ) {
    if (action.cityId != options.cityId) return null;
    final target = _target(action);
    if (target == null) {
      return ProductionChangePreview._(
        action,
        null,
        const {},
        const {},
        const {},
        false,
      );
    }
    final released = {
      for (final entry in inventory.allocations)
        if (entry.cityId == options.cityId) entry.resource: entry.amount,
    };
    final allocated = _selectedAllocation(action, options, target);
    if (allocated == null) return null;
    if (options.isCurrent(target) && mapEquals(released, allocated)) {
      return null;
    }
    return ProductionChangePreview._(
      action,
      target,
      released,
      allocated,
      _remainingStock(inventory, released, allocated),
      options.currentTarget != null &&
          (options.investedProduction > 0 || released.isNotEmpty),
    );
  }

  static ProductionTargetView? _target(ProductionActionView action) =>
      switch (action) {
        StartBuildingActionView(:final building) =>
          BuildingProductionTargetView(building),
        StartCityProjectActionView(:final project) =>
          ProjectProductionTargetView(project),
        StartWonderActionView(:final wonder) => WonderProductionTargetView(
          wonder,
        ),
        StartUnitProductionActionView(:final unit) => UnitProductionTargetView(
          unit,
        ),
        RushProductionActionView() || SetCitySpecializationActionView() => null,
      };

  static Map<MapResource, int> _remainingStock(
    PlayerStrategicResourceInventoryView inventory,
    Map<MapResource, int> released,
    Map<MapResource, int> allocated,
  ) {
    if (released.isEmpty && allocated.isEmpty) return const {};
    return {
      for (final row in inventory.balances)
        if (row.stockpiled)
          row.resource:
              row.available +
              (released[row.resource] ?? 0) -
              (allocated[row.resource] ?? 0),
    };
  }

  static Map<MapResource, int>? _selectedAllocation(
    ProductionActionView action,
    ProductionOptionsView options,
    ProductionTargetView target,
  ) {
    if (action is! StartUnitProductionActionView) return const {};
    for (final unit in options.units) {
      if (!sameProductionTarget(target, unit.option.target)) continue;
      final index = action.resourceOptionIndex;
      if (index == null) return unit.resourceOptions.isEmpty ? const {} : null;
      if (!unit.affordableResourceOptionIndices.contains(index)) return null;
      return unit.resourceOptions.elementAtOrNull(index);
    }
    return null;
  }
}
