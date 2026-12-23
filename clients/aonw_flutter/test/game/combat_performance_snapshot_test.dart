import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/combat_performance_probe.dart';
import '../../integration_test/support/full_hud_performance_host.dart';

void main() {
  testWidgets('all four HUD combat scenes retain the original fog', (
    tester,
  ) async {
    final host = FullHudPerformanceHost();
    addTearDown(host.dispose);
    final source = host.snapshot;
    for (var index = 0; index < 4; index++) {
      final combat = combatPerformanceSnapshot(source, index);
      final fog = combat.player.fog;
      expect(fog.visibilityAt((col: 0, row: 19)), MapFogVisibilityView.visible);
      expect(
        fog.visibilityAt((col: 0, row: 20)),
        MapFogVisibilityView.discovered,
      );
      expect(fog.visibilityAt((col: 0, row: 25)), MapFogVisibilityView.hidden);
    }
  });
}
