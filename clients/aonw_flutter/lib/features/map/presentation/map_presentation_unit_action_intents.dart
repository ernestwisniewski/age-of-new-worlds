part of 'map_presentation_controller.dart';

extension MapPresentationUnitActionIntents on MapPresentationController {
  UnitActionIntent? captureUnitAction(
    UnitActionKindView action, {
    required UnitActionOptionsView expectedOptions,
  }) =>
      _coordinator.captureUnitAction(action, expectedOptions: expectedOptions);

  void executeUnitActionIntent({required UnitActionIntent intent}) =>
      _coordinator.executeUnitActionIntent(intent: intent);
}
