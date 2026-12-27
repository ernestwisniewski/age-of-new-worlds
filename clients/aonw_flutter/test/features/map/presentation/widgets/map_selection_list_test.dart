import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_army_toolbar_fixture.dart';
import 'map_merchant_toolbar_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, file) in const [
      ('Cinzel', 'Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'Lato-Regular.ttf'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
  });
  const landscape = Size(667, 375);
  testWidgets('enlarged army keeps troops, close and turn reachable', (
    tester,
  ) async {
    final fixture = ArmyToolbarFixture();
    final navigation = _navigation(tester);
    await fixture.pump(
      tester,
      size: landscape,
      scale: 2,
      hasMenu: true,
      navigation: navigation,
    );
    final entry = await _open(tester, const ValueKey('open-army'));
    await _checkPinnedHeader(
      tester,
      header: 'army-compact-header',
      scroll: 'army-detail-scroll',
      close: 'close-army-detail',
      first: find.byKey(const ValueKey(('army-troop', 'warrior'))),
    );
    expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
    await tester.pumpAndSettle();
    expect(entry.hasFocus, isTrue);
    expect(find.byKey(const ValueKey('army-detail')), findsNothing);
    expect(fixture.logistics.commands, isEmpty);
  });

  for (final (size, scale) in const [
    (landscape, 1.0),
    (landscape, 2.0),
    (Size(320, 568), 2.0),
    (Size(390, 844), 2.0),
  ]) {
    for (final mode in MerchantSelectionMode.values) {
      testWidgets(
        'live merchant $mode at $size and ${scale}x keeps cancel pinned',
        (tester) async {
          final fixture = MerchantToolbarFixture();
          final navigation = _navigation(tester);
          await fixture.pump(
            tester,
            size: size,
            scale: scale,
            hasMenu: true,
            navigation: navigation,
          );
          final entry = await _open(
            tester,
            ValueKey(('merchant-mode', mode.name)),
          );
          await _checkPinnedHeader(
            tester,
            header: 'merchant-selection-header',
            scroll: 'merchant-detail-scroll',
            close: 'cancel-merchant-selection',
            first: find.byKey(merchantDestinationKey(mode, 'city-0')),
          );
          await tester.tap(
            find.byKey(const ValueKey('cancel-merchant-selection')),
          );
          await tester.pumpAndSettle();
          expect(entry.hasFocus, isTrue);
          expect(
            find.byKey(const ValueKey('merchant-destination-picker')),
            findsNothing,
          );
          expect(fixture.logistics.commands, isEmpty);
        },
      );
    }
  }
}

MapGamepadNavigation _navigation(WidgetTester tester) {
  tester.view.padding = const FakeViewPadding(bottom: 24);
  addTearDown(tester.view.resetPadding);
  final navigation = MapGamepadNavigation(
    onOwnerChanged: () {},
    returnToMap: () {},
  );
  addTearDown(navigation.dispose);
  return navigation;
}

Future<FocusNode> _open(WidgetTester tester, Key key) async {
  final entry = tester.widget<AonwToolbarButton>(find.byKey(key)).focusNode!;
  entry.requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
  return entry;
}

Future<void> _checkPinnedHeader(
  WidgetTester tester, {
  required String header,
  required String scroll,
  required String close,
  required Finder first,
}) async {
  final surface = tester.widget<DecoratedBox>(
    find.byKey(const ValueKey('map-selection-panel')),
  );
  expect(
    (surface.decoration as BoxDecoration).color,
    AonwMapStyle.surface.withAlpha(232),
  );
  final button = find.byKey(ValueKey(close));
  final heading = find.byKey(ValueKey(header));
  final pinned = tester.getRect(heading);
  expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
  expect(button.hitTestable(), findsOneWidget);
  expect(find.byKey(const ValueKey('end-turn')).hitTestable(), findsOneWidget);
  final rows = find.byKey(ValueKey(scroll));
  expect(
    first.hitTestable(),
    findsOneWidget,
    reason:
        'First row ${tester.getRect(first)}, viewport ${tester.getRect(rows)}',
  );
  expect(
    tester.getRect(first).bottom,
    lessThanOrEqualTo(tester.getRect(rows).bottom),
  );
  await tester.drag(rows, const Offset(0, -1800));
  await tester.pumpAndSettle();
  expect(tester.getRect(heading), pinned);
  expect(button.hitTestable(), findsOneWidget);
  expect(tester.takeException(), isNull);
}
