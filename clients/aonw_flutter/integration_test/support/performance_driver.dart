import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final name = switch (data) {
      {'fullHudPerformance': _} => 'full_hud_performance',
      {'flameGameplay': _} => 'flame_gameplay_performance',
      _ => throw StateError('Missing performance report'),
    };
    await writeResponseData(data, testOutputFilename: name);
  },
);
