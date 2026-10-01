part of 'map_presentation_controller.dart';

extension MapPresentationMerchantSelection on MapPresentationController {
  MerchantOrderCancellationIntent? captureMerchantOrderCancellation(
    MerchantSelectionMode mode, {
    required UnitLogisticsOptionsView expectedOptions,
  }) => _coordinator.captureMerchantOrderCancellation(
    mode,
    expectedOptions: expectedOptions,
  );

  void cancelMerchantOrder({required MerchantOrderCancellationIntent intent}) =>
      _coordinator.cancelMerchantOrder(intent: intent);

  bool canStartMerchantSelection(MerchantSelectionMode mode) =>
      _coordinator.canStartMerchantSelection(mode);

  bool get canCancelMerchantSelection =>
      _coordinator.canCancelMerchantSelection;

  MerchantSelectionStartIntent? captureMerchantSelectionStart(
    MerchantSelectionMode mode, {
    required UnitLogisticsOptionsView expectedOptions,
  }) => _coordinator.captureMerchantSelectionStart(
    mode,
    expectedOptions: expectedOptions,
  );

  void startMerchantSelectionFromIntent({
    required MerchantSelectionStartIntent intent,
  }) => _coordinator.startMerchantSelectionFromIntent(intent: intent);

  void startMerchantSelection(
    MerchantSelectionMode mode, {
    UnitLogisticsOptionsView? expectedOptions,
  }) => _coordinator.startMerchantSelection(
    mode,
    expectedOptions: expectedOptions,
  );

  void cancelMerchantSelection({MerchantSelectionIntent? expectedIntent}) =>
      _coordinator.cancelMerchantSelection(expectedIntent: expectedIntent);

  void selectMerchantDestination(
    String cityId, {
    required MerchantSelectionIntent intent,
  }) => _coordinator.selectMerchantDestination(cityId, intent: intent);
}
