import 'package:aonw_engine_client/aonw_engine_client.dart';

void validateStrategicShortages(List<AonwResourceType> resources) {
  var previous = -1;
  for (final resource in resources) {
    if (resource.index <= previous) {
      throw const FormatException('Strategic resource shortages are invalid.');
    }
    previous = resource.index;
  }
}
