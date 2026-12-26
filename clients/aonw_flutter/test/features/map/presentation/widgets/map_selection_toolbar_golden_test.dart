import 'package:aonw_flutter/design_system/assets/sprite_animation_adjustments.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_city_order_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Capture the same portrait crop both in isolation and after other cards.
    await SpriteAnimationAdjustments.load();
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('map order card at ${scale}x', (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        canHeal: false,
        unitName: 'Warrior',
      );
      await fixture.pump(
        tester,
        hasMenu: true,
        locale: const Locale('pl'),
        textScale: scale,
      );
      expect(find.byKey(const ValueKey('map-order-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('end-turn')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile(
          'goldens/order_card_phone_pl_${(scale * 100).round()}.png',
        ),
      );
    });
  }

  testWidgets('map order card replaces a rejected route with its reason', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      unitName: 'Warrior',
      moveResult: const MoveUnitResultView.rejected(
        code: CommandRejectionCodeView.movePathNotFound,
      ),
    );
    await fixture.pump(
      tester,
      hasMenu: true,
      locale: const Locale('pl'),
      textScale: 1,
    );
    final dock = find.byKey(const ValueKey('selection-toolbar-golden'));
    fixture.controller.select((col: 1, row: 0));
    await tester.pumpAndSettle();
    expect(fixture.controller.canConfirmMove, isTrue);
    expect(find.text('1 tura'), findsOneWidget);
    await expectLater(
      dock,
      matchesGoldenFile('goldens/order_card_route_phone_pl.png'),
    );
    await tester.tap(find.byKey(const ValueKey('confirm-move')));
    await tester.pumpAndSettle();
    expect(fixture.controller.canConfirmMove, isFalse);
    expect(find.text('1 tura'), findsNothing);
    expect(find.textContaining('Koszt trasy'), findsNothing);
    expect(find.byKey(const ValueKey('movement-error')), findsOneWidget);
    await expectLater(
      dock,
      matchesGoldenFile('goldens/order_card_rejected_phone_pl.png'),
    );
    await tester.tap(find.byKey(const ValueKey('cancel-map-decision')));
    await tester.pumpAndSettle();
    expect(fixture.ready.interaction.movementError, isNull);
    expect(fixture.ready.interaction.route, isNull);
    expect(
      find.byKey(const ValueKey('unit-move-targeting')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final active in [false, true]) {
    final state = active ? 'healing' : 'injured';
    testWidgets('map order card for $state warrior', (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        unitName: 'Warrior',
        selectedHealth: (6, 10),
        activeOrder: active
            ? const ActiveUnitOrderView(
                kind: ActiveUnitOrderKindView.healing,
                cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
                cancellationRejectionCode: null,
              )
            : null,
      );
      await fixture.pump(
        tester,
        hasMenu: true,
        locale: const Locale('pl'),
        textScale: 1,
      );
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile('goldens/order_card_${state}_phone_pl.png'),
      );
    });
  }

  testWidgets('map order card for city production and tile assignments', (
    tester,
  ) async {
    final fixture = cityOrderFixture();
    await fixture.pump(
      tester,
      hasMenu: true,
      locale: const Locale('pl'),
      textScale: 1,
    );
    final card = find.byKey(const ValueKey('selection-toolbar-golden'));
    await expectLater(
      card,
      matchesGoldenFile('goldens/order_card_city_production_phone_pl.png'),
    );
    await tester.tap(find.byKey(const ValueKey('start-worked-hex-management')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('city-worked-tiles')), findsOneWidget);
    await expectLater(
      card,
      matchesGoldenFile('goldens/order_card_city_tiles_phone_pl.png'),
    );
  });

  testWidgets('city order at 200 percent on a narrow phone', (tester) async {
    final fixture = cityOrderFixture();
    await fixture.pump(
      tester,
      size: const Size(320, 568),
      hasMenu: true,
      locale: const Locale('pl'),
      textScale: 2,
    );
    await expectLater(
      find.byKey(const ValueKey('selection-toolbar-golden')),
      matchesGoldenFile('goldens/order_card_city_narrow_pl_200.png'),
    );
  });

  for (final sample in const [
    ToolbarSelectionSample.worker,
    ToolbarSelectionSample.city,
    ToolbarSelectionSample.hex,
  ]) {
    testWidgets('map order card for ${sample.name}', (tester) async {
      final fixture = SelectionToolbarFixture(sample);
      await fixture.pump(
        tester,
        hasMenu: true,
        locale: const Locale('pl'),
        textScale: 1,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile('goldens/order_card_${sample.name}_phone_pl.png'),
      );
    });
  }

  for (final sample in [
    (
      name: 'soldier_phone_pl_200',
      selection: ToolbarSelectionSample.soldier,
      size: const Size(390, 844),
      textScale: 2.0,
    ),
    (
      name: 'worker_landscape_pl_200',
      selection: ToolbarSelectionSample.worker,
      size: const Size(667, 375),
      textScale: 2.0,
    ),
    (
      name: 'city_desktop_pl_200',
      selection: ToolbarSelectionSample.city,
      size: const Size(1440, 900),
      textScale: 2.0,
    ),
    (
      name: 'hex_phone_pl_200',
      selection: ToolbarSelectionSample.hex,
      size: const Size(390, 844),
      textScale: 2.0,
    ),
    (
      name: 'soldier_phone_pl_100',
      selection: ToolbarSelectionSample.soldier,
      size: const Size(390, 844),
      textScale: 1.0,
    ),
    (
      name: 'worker_landscape_pl_100',
      selection: ToolbarSelectionSample.worker,
      size: const Size(667, 375),
      textScale: 1.0,
    ),
    (
      name: 'city_desktop_pl_100',
      selection: ToolbarSelectionSample.city,
      size: const Size(1440, 900),
      textScale: 1.0,
    ),
    (
      name: 'hex_phone_pl_100',
      selection: ToolbarSelectionSample.hex,
      size: const Size(390, 844),
      textScale: 1.0,
    ),
  ]) {
    testWidgets('compact selection dock ${sample.name}', (tester) async {
      final fixture = SelectionToolbarFixture(sample.selection);
      await fixture.pump(
        tester,
        size: sample.size,
        locale: const Locale('pl'),
        textScale: sample.textScale,
      );
      expect(find.byKey(const ValueKey('map-selection-scroll')), findsNothing);
      expect(
        find.byKey(const ValueKey('inspect-selection')).hitTestable(),
        findsOneWidget,
      );
      if (sample.textScale == 1) {
        _expectStandardGeometry(tester, sample.size);
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile('goldens/selection_toolbar_${sample.name}.png'),
      );
    });
  }

  testWidgets('large landscape text keeps movement and health visible', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      selectedHealth: (10, 10),
      unitName: 'Warrior',
    );
    await fixture.pump(
      tester,
      size: const Size(667, 375),
      hasMenu: true,
      locale: const Locale('pl'),
      textScale: 2,
    );
    final summary = find.byKey(const ValueKey('map-selection-subtitle'));
    expect(tester.widget<Text>(summary).data, contains('10/10'));
    expect(
      tester.renderObject<RenderParagraph>(summary).didExceedMaxLines,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}

void _expectStandardGeometry(WidgetTester tester, Size viewport) {
  final landscape = viewport.height < 520 && viewport.width > viewport.height;
  final sideInset = viewport.width >= 900 ? 16.0 : 10.0;
  final leftInset = landscape ? 64.0 : sideInset;
  final rightInset = landscape ? 8.0 : sideInset;
  final usableCenter = (leftInset + viewport.width - rightInset) / 2;
  final dock = tester.getRect(find.byKey(const ValueKey('map-bottom-dock')));
  final context = tester.getRect(
    find.byKey(const ValueKey('map-selection-context')),
  );
  final command = tester.getRect(find.byKey(const ValueKey('end-turn')));
  final strip = find.byType(MapSelectionActionStrip);
  final actions = tester.getRect(strip);
  expect(dock.center.dx, closeTo(usableCenter, 0.01));
  expect(dock.left, greaterThanOrEqualTo(leftInset));
  expect(dock.right, lessThanOrEqualTo(viewport.width - rightInset));
  expect(actions.bottom, lessThanOrEqualTo(context.top));
  if (landscape) {
    final title = tester.getRect(
      find.byKey(const ValueKey('toggle-selection-details')),
    );
    expect(title.right, lessThanOrEqualTo(command.left));
    expect(context.center.dy, closeTo(command.center.dy, 0.01));
  } else {
    expect(context.center.dx, closeTo(usableCenter, 0.01));
    expect(command.center.dx, closeTo(usableCenter, 0.01));
    expect(context.bottom, lessThanOrEqualTo(command.top));
  }
  _expectToolbarActions(tester, strip);
}

void _expectToolbarActions(WidgetTester tester, Finder strip) {
  final buttons = find.descendant(
    of: strip,
    matching: find.byType(AonwToolbarButton),
  );
  expect(buttons, findsWidgets);
  for (var index = 0; index < buttons.evaluate().length; index++) {
    final button = buttons.at(index);
    final widget = tester.widget<AonwToolbarButton>(button);
    expect(widget.showLabel, isFalse);
    expect(tester.getSize(button), const Size(48, 48));
    final icon = find.descendant(
      of: button,
      matching: find.byType(AonwToolbarIcon),
    );
    expect(icon, findsOneWidget);
    final iconSize = widget.information ? 20.0 : 28.0;
    expect(tester.getSize(icon), Size.square(iconSize));
  }
  expect(
    tester
        .widget<AonwToolbarButton>(
          find.byKey(const ValueKey('inspect-selection')),
        )
        .information,
    isTrue,
  );
}
