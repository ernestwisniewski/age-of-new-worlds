import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/infrastructure/recipient_hud_status_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shortages must be unique ordered engine resource kinds', () {
    expect(
      () => validateStrategicShortages([
        AonwResourceType.oil,
        AonwResourceType.aluminium,
      ]),
      returnsNormally,
    );
    expect(
      () => validateStrategicShortages([AonwResourceType.wheat]),
      returnsNormally,
    );
    for (final resources in [
      [AonwResourceType.oil, AonwResourceType.oil],
      [AonwResourceType.aluminium, AonwResourceType.oil],
    ]) {
      expect(
        () => validateStrategicShortages(resources),
        throwsFormatException,
      );
    }
  });
}
