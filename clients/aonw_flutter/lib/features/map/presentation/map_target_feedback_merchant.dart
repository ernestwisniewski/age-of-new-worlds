part of 'map_target_feedback.dart';

extension _MerchantTargetFeedback on _TargetFeedbackContext {
  MapTargetFeedbackView? _trade(String unitId) {
    final logistics = interaction.unitLogistics;
    if (!_currentMerchantFeedback(logistics, unitId)) return null;
    final city = player.cityAt(coordinate);
    if (city == null) return feedback(MapTargetFeedbackKind.inspect);
    final mode = logistics!.merchantSelection!.mode;
    final options = logistics.options!;
    final destinations = switch (mode) {
      MerchantSelectionMode.tradeRoute => options.merchantRouteDestinations,
      MerchantSelectionMode.travelToCity => options.merchantTravelDestinations,
    };
    final destination = destinations
        .where((option) => option.cityId == city.id)
        .firstOrNull;
    if (destination == null) {
      return feedback(
        MapTargetFeedbackKind.trade,
        status: MapTargetFeedbackStatus.blocked,
      );
    }
    final availability = switch (mode) {
      MerchantSelectionMode.tradeRoute => options.merchantRouteAvailability,
      MerchantSelectionMode.travelToCity => options.merchantTravelAvailability,
    };
    return feedback(
      MapTargetFeedbackKind.trade,
      costUnits: destination.totalCostUnits,
      turns: destination.estimatedTurns,
      status: _merchantDestinationStatus(logistics, city.id, availability),
    );
  }

  bool _currentMerchantFeedback(UnitLogisticsState? logistics, String unitId) {
    final options = logistics?.options;
    final intent = logistics?.merchantSelection;
    if (intent == null || logistics?.unitId != unitId || options == null) {
      return false;
    }
    return options.unitId == unitId &&
        current(options.stamp) &&
        _currentMerchantIntent(logistics!, intent, unitId);
  }

  bool _currentMerchantIntent(
    UnitLogisticsState logistics,
    MerchantSelectionIntent intent,
    String unitId,
  ) =>
      intent.unitId == unitId &&
      intent.actorPlayerId == player.actorPlayerId &&
      intent.queryCorrelationId == logistics.queryCorrelationId &&
      current(intent.stamp);
}

MapTargetFeedbackStatus _merchantDestinationStatus(
  UnitLogisticsState logistics,
  String cityId,
  MerchantActionAvailabilityView availability,
) {
  if (_tradePending(logistics.inFlightAction, cityId)) {
    return MapTargetFeedbackStatus.pending;
  }
  if (logistics.commandPending ||
      logistics.loading ||
      logistics.failure != null ||
      !availability.canStart) {
    return MapTargetFeedbackStatus.blocked;
  }
  return MapTargetFeedbackStatus.available;
}

bool _tradePending(UnitLogisticsActionView? action, String cityId) =>
    switch (action) {
      AssignMerchantRouteActionView(:final destinationCityId) ||
      MoveMerchantToCityActionView(
        :final destinationCityId,
      ) => destinationCityId == cityId,
      _ => false,
    };
