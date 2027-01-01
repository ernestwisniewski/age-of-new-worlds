part of 'map_presentation_controller.dart';

extension MapPresentationUnitActionIntents on MapPresentationController {
  ActiveOrderCancellationIntent? captureActiveOrderCancellation({
    required UnitActionOptionsView expectedOptions,
    required ActiveUnitOrderView expectedOrder,
  }) => _coordinator.captureActiveOrderCancellation(
    expectedOptions: expectedOptions,
    expectedOrder: expectedOrder,
  );

  void cancelActiveOrder({required ActiveOrderCancellationIntent intent}) =>
      _coordinator.cancelActiveOrder(intent: intent);

  UnitActionIntent? captureUnitAction(
    UnitActionKindView action, {
    required UnitActionOptionsView expectedOptions,
  }) =>
      _coordinator.captureUnitAction(action, expectedOptions: expectedOptions);

  bool canExecuteUnitActionIntent(UnitActionIntent intent) =>
      _coordinator.canExecuteUnitActionIntent(intent);

  void executeUnitActionIntent({required UnitActionIntent intent}) =>
      _coordinator.executeUnitActionIntent(intent: intent);
}
