import 'package:aonw_flutter/design_system/widgets/aonw_panel_ornaments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resolve real decoration assets outside the fake clock before golden capture.
Future<void> preloadPanelOrnaments(WidgetTester tester) async {
  final context = tester.element(find.byType(MaterialApp).first);
  await tester.runAsync(() async {
    await precacheImage(AonwPanelOrnaments.corner, context);
    await precacheImage(AonwPanelOrnaments.divider, context);
  });
  await tester.pump();
}
