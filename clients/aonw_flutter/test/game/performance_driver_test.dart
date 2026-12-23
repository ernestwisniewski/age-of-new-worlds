import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/performance_driver.dart'
    show performanceReportName;

void main() {
  for (final (key, name) in [
    ('flameGameplayFrameTimes', 'flame_gameplay_performance'),
    ('fullHudPerformance', 'full_hud_performance'),
  ]) {
    test('incomplete $name runs preserve the previous complete report', () {
      final data = <String, dynamic>{key: <String, dynamic>{}};
      expect(performanceReportName(data), '${name}_partial');
      data['spriteAtlasesReleasedOnUnmount'] = false;
      expect(performanceReportName(data), '${name}_partial');
      data['spriteAtlasesReleasedOnUnmount'] = true;
      expect(performanceReportName(data), name);
    });
  }
}
