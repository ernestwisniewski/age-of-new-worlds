import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../integration_test/support/packaged_opening.dart';

void main() {
  for (final entry in LocalGameCatalog.entries) {
    testWidgets('menu to first founding order on ${entry.mapId}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await startFoundingFromMenu(tester, entry);
    });
  }
}
