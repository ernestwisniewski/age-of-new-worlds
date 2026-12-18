import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:aonw_flutter/features/players/presentation/player_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'player_test_fixture.dart';

void main() {
  for (final (size, padding, center) in [
    (const Size(390, 844), EdgeInsets.zero, const Offset(358, 108)),
    (const Size(844, 390), EdgeInsets.zero, const Offset(812, 92)),
    (const Size(1024, 768), EdgeInsets.zero, const Offset(990, 92)),
    (const Size(1440, 900), EdgeInsets.zero, const Offset(1406, 92)),
    (
      const Size(644, 844),
      const EdgeInsets.fromLTRB(12, 30, 16, 20),
      const Offset(596, 138),
    ),
  ]) {
    testWidgets('archived local avatar positions at $size with $padding', (
      tester,
    ) async {
      final taps = <String>[];
      await _open(tester, size, padding, taps);
      final own = _circle(tester, 'one');
      final rival = _circle(tester, 'two');
      expect(own.center, center);
      expect(own.size, const Size.square(44));
      expect(rival.center, center + const Offset(0, 63));
      expect(rival.size, const Size.square(34));
      final divider = find.byWidgetPredicate(
        (widget) =>
            widget is Container && widget.color == const Color(0xFF2A2A40),
      );
      expect(
        tester.getRect(divider),
        Rect.fromCenter(
          center: center + const Offset(0, 34),
          width: 1,
          height: 8,
        ),
      );
      Rect? previous;
      for (final id in ['one', 'two', 'three']) {
        final hit = tester.getRect(find.byKey(ValueKey('player-avatar-$id')));
        expect(hit.size, const Size.square(48));
        expect(hit.center, _circle(tester, id).center);
        if (previous != null) expect(previous.overlaps(hit), isFalse);
        await tester.tapAt(hit.center);
        previous = hit;
      }
      expect(taps, ['one', 'two', 'three']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('handoff keeps roster order and moves the completion mark', (
    tester,
  ) async {
    await _open(
      tester,
      const Size(390, 844),
      EdgeInsets.zero,
      [],
      actor: 'two',
      submitted: true,
    );
    expect(_circle(tester, 'one'), const Rect.fromLTWH(341, 86, 34, 34));
    expect(_circle(tester, 'two'), const Rect.fromLTWH(336, 144, 44, 44));
    final check = find.byWidgetPredicate(
      (widget) =>
          widget is AonwToolbarIcon &&
          widget.icon == AonwToolbarIconData.checkCircle,
    );
    expect(check, findsOneWidget);
    expect(tester.getCenter(check), _circle(tester, 'two').center);
  });
}

Rect _circle(WidgetTester tester, String id) =>
    tester.getRect(find.byKey(ValueKey('player-circle-$id')));

Future<void> _open(
  WidgetTester tester,
  Size size,
  EdgeInsets padding,
  List<String> taps, {
  String actor = 'one',
  bool submitted = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MediaQuery(
        data: MediaQueryData(size: size, padding: padding),
        child: Scaffold(
          body: PlayerOverlay(
            player: playersFixture(actor: actor, submitted: submitted),
            selectedId: null,
            onSelect: taps.add,
            onClose: () {},
          ),
        ),
      ),
    ),
  );
}
