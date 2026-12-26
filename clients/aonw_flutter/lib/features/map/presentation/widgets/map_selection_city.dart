part of 'map_selection_overlay.dart';

extension _CityOrders on _MapSelectionPanel {
  CityView? _ownedCity(BuildContext context) {
    final selected = city;
    if (selected == null ||
        unit != null ||
        !AonwHudFrame.reservesMenu(context) ||
        interaction.city?.cityId != selected.id ||
        interaction.city?.managementMode != null ||
        selected.ownerPlayerId != player.actorPlayerId ||
        selected.ownedDetails == null) {
      return null;
    }
    return selected;
  }

  Widget? _cityOverview(BuildContext context) {
    final selected = _ownedCity(context);
    if (selected == null || MapBottomDockLayout.of(context)?.card != true) {
      return null;
    }
    final queue = selected.ownedDetails!.productionQueue;
    final economy = interaction.city?.inspection?.economy;
    final current =
        economy != null &&
            economy.cityId == selected.id &&
            economy.stamp.matches(player.stamp)
        ? economy
        : null;
    if (current == null && queue == null) return null;
    return CityTurnOverview(
      queue: queue,
      current: queue == null ? null : _forecast(selected.id, queue),
      economy: current,
    );
  }

  String? _compactCityOrder(BuildContext context) {
    if (MapBottomDockLayout.of(context)?.card == true) return null;
    final selected = _ownedCity(context);
    final queue = selected?.ownedDetails?.productionQueue;
    if (queue == null || selected == null) return null;
    final name = queue.localizedName(context.aonwL10n);
    final current = _forecast(selected.id, queue);
    if (current == null) return name;
    return '$name · ${ProductionCopy.of(context).orderStatus(current)}';
  }

  ProductionOptionView? _forecast(
    String cityId,
    CityProductionQueueView queue,
  ) {
    final state = interaction.production;
    final options = state?.options;
    if (state == null ||
        state.loading ||
        state.cityId != cityId ||
        options == null ||
        options.cityId != cityId ||
        !options.stamp.matches(player.stamp)) {
      return null;
    }
    final order = options.currentOption;
    return order != null && _matchesQueue(queue, order) ? order : null;
  }

  bool _matchesQueue(
    CityProductionQueueView queue,
    ProductionOptionView order,
  ) {
    if (order.forecast.investedProduction != queue.investedProduction) {
      return false;
    }
    final target = switch (order.target) {
      BuildingProductionTargetView(:final building) => ('building', building),
      UnitProductionTargetView(:final unit) => ('unit', unit.name),
      ProjectProductionTargetView(:final project) => ('project', project),
      WonderProductionTargetView(:final wonder) => ('wonder', wonder),
    };
    return target == (queue.targetKind, queue.target);
  }
}
