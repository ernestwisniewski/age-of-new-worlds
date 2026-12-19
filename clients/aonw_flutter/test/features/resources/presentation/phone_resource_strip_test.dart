import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_overlay.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'resource_test_fixture.dart';

void main() {
  testWidgets('scrolled gold paints under the menu without taking its taps', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    tester.view.padding = const FakeViewPadding(left: 12, top: 25, right: 8);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    final opened = <ResourcePopup>[];
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        home: Material(
          child: AonwHudFrame(
            hasMenu: true,
            hasGuide: false,
            child: ResourceOverlay(
              player: resourcePlayerFixture(treasury: 29, netPerTurn: 3),
              open: null,
              onOpen: opened.add,
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    final strip = find.byType(ResourceStrip);
    final scroll = find.descendant(
      of: strip,
      matching: find.byType(Scrollable),
    );
    final viewport = tester.getRect(scroll);
    expect(viewport.topLeft, const Offset(96, 30));
    expect(viewport.right, 301);
    expect(tester.getTopLeft(strip), const Offset(76, 30));
    final position = tester.state<ScrollableState>(scroll).position;
    position.jumpTo(position.maxScrollExtent - 16);
    await tester.pump();
    final gold = find.byKey(const ValueKey('resource-gold'));
    final covered = viewport.centerLeft - const Offset(5, 0);
    expect(tester.getRect(gold).contains(covered), isTrue);
    await tester.tapAt(covered);
    expect(opened, isEmpty);
    await tester.tap(gold);
    expect(opened, [ResourcePopup.gold]);
  });
}
