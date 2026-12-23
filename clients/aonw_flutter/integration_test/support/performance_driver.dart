import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  writeResponseOnFailure: true,
  responseDataCallback: (data) async {
    if (data == null) throw StateError('Missing performance report');
    await writeResponseData(
      data,
      testOutputFilename: performanceReportName(data),
    );
  },
);

String performanceReportName(Map<String, dynamic> data) {
  final name = switch (data) {
    {'fullHudPerformance': _} => 'full_hud_performance',
    {'flameGameplayFrameTimes': _} => 'flame_gameplay_performance',
    _ => throw StateError('Missing performance report'),
  };
  // Both workloads check atlas disposal after all frame and memory budgets.
  return data['spriteAtlasesReleasedOnUnmount'] == true
      ? name
      : '${name}_partial';
}
