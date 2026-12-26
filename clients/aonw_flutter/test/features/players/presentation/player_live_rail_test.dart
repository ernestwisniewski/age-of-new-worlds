import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/players/presentation/player_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'player_test_fixture.dart';

void main() {
  testWidgets('Dravonia portraits use the full gap for distinct taps', (
    tester,
  ) async {
    final taps = <String>[];
    await _open(tester, taps);
    Rect? previous;
    for (final (id, y) in const [
      ('one', 148.0),
      ('two', 211.0),
      ('three', 253.0),
      ('player-4', 295.0),
    ]) {
      final hit = tester.getRect(_target(id));
      expect(hit.center, Offset(354, y));
      expect(hit.size, Size(48, id == 'one' ? 48 : 42));
      expect(tester.getCenter(_circle(id)), hit.center);
      if (previous != null) expect(previous.overlaps(hit), isFalse);
      await tester.tapAt(hit.topCenter + const Offset(0, 1));
      await tester.tapAt(hit.bottomCenter - const Offset(0, 1));
      previous = hit;
    }
    expect(taps, [
      'one',
      'one',
      'two',
      'two',
      'three',
      'three',
      'player-4',
      'player-4',
    ]);
  });

  testWidgets('handoff keeps eight pixels around the larger active circle', (
    tester,
  ) async {
    await _open(tester, [], actor: 'three');
    final active = tester.getRect(_circle('three'));
    expect(active.size, const Size.square(44));
    expect(tester.getSize(_target('three')), const Size(48, 52));
    expect(active.top - tester.getBottomLeft(_circle('two')).dy, 8);
    expect(tester.getTopLeft(_circle('player-4')).dy - active.bottom, 8);
  });

  for (final (count, scale, accessible) in const [
    (2, 1.0, false),
    (4, 1.3, false),
    (4, 1.0, true),
  ]) {
    testWidgets(
      'full targets at $count players, $scale text, accessible $accessible',
      (tester) async {
        await _open(
          tester,
          [],
          count: count,
          scale: scale,
          accessible: accessible,
        );
        for (final id in ['one', 'two', if (count > 2) 'three']) {
          expect(tester.getSize(_target(id)), const Size.square(48));
        }
      },
    );
  }

  testWidgets('a gamepad can open the phone roster and select a rival', (
    tester,
  ) async {
    final taps = <String>[];
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
    addTearDown(navigation.dispose);
    await _open(tester, taps, navigation: navigation);
    expect(_target('two'), findsNothing);
    navigation.handleFrame(const MapGamepadFrame(hudFocusNextPressed: true));
    await tester.pumpAndSettle();
    for (final command in [
      MapInputCommand.activate,
      MapInputCommand.cursorDown,
      MapInputCommand.cursorDown,
      MapInputCommand.activate,
    ]) {
      expect(navigation.handleCommand(command), isTrue);
      await tester.pumpAndSettle();
    }
    expect(taps, ['two']);
  });

  testWidgets('gamepad reaches the final rival in a scrolling local roster', (
    tester,
  ) async {
    final taps = <String>[];
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
    addTearDown(navigation.dispose);
    await _open(
      tester,
      taps,
      count: 8,
      size: const Size(844, 390),
      navigation: navigation,
    );
    expect(_target('player-8').hitTestable(), findsNothing);
    expect(
      navigation.handleFrame(const MapGamepadFrame(hudFocusNextPressed: true)),
      isTrue,
    );
    await tester.pumpAndSettle();
    for (var i = 1; i < 8; i++) {
      expect(navigation.handleCommand(MapInputCommand.cursorDown), isTrue);
      await tester.pumpAndSettle();
    }
    expect(_target('player-8').hitTestable(), findsOneWidget);
    expect(navigation.handleCommand(MapInputCommand.activate), isTrue);
    await tester.pumpAndSettle();
    expect(taps, ['player-8']);
  });
}

Finder _circle(String id) => find.byKey(ValueKey('player-circle-$id'));
Finder _target(String id) => find.byKey(ValueKey('player-avatar-$id'));

Future<void> _open(
  WidgetTester tester,
  List<String> taps, {
  Size size = const Size(390, 844),
  String actor = 'one',
  int count = 4,
  double scale = 1,
  bool accessible = false,
  MapGamepadNavigation? navigation,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final overlay = PlayerOverlay(
    player: playersFixture(actor: actor, count: count),
    selectedId: null,
    onSelect: taps.add,
    onClose: () {},
  );
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          accessibleNavigation: accessible,
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: AonwHudFrame(
            hasMenu: true,
            hasGuide: true,
            child: navigation == null
                ? overlay
                : MapGamepadNavigationScope(
                    navigation: navigation,
                    child: overlay,
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (size.width < 620 && navigation == null) {
    final toggle = find.byKey(const ValueKey('open-players'));
    expect(toggle.hitTestable(), findsOneWidget);
    expect(_target(actor), findsNothing);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
  }
}
