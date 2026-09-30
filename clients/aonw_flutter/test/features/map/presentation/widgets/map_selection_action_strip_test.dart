import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';

void main() {
  for (final textScale in [1.0, 2.0]) {
    testWidgets('narrow action groups stay on one row at $textScale text', (
      tester,
    ) async {
      final actions = [for (var index = 0; index < 5; index++) _action(index)];
      await _pumpStrip(
        tester,
        groups: [actions.take(2).toList(), actions.skip(2).toList()],
        textScale: textScale,
      );

      final viewport = tester.getRect(_scroll);
      final bounds = [
        for (var index = 0; index < actions.length; index++)
          tester.getRect(_key('action-$index')),
      ];
      expect(bounds.map((rect) => rect.top).toSet(), hasLength(1));
      expect(bounds.map((rect) => rect.bottom).toSet(), hasLength(1));
      expect(bounds.last.left, greaterThan(viewport.right));
      expect(_controller(tester).position.maxScrollExtent, greaterThan(0));
      expect(
        tester.getSize(find.byType(MapSelectionActionStrip)).height,
        AonwSizes.minimumInteractive,
      );
      expect(tester.takeException(), isNull);

      await tester.drag(_scroll, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(_key('action-4').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('disabled actions remain in their group and cannot activate', (
    tester,
  ) async {
    final activated = <int>[];
    await _pumpStrip(
      tester,
      groups: [
        [
          _action(0, enabled: false, onPressed: () => activated.add(0)),
          _action(1, onPressed: () => activated.add(1)),
        ],
      ],
    );

    final disabled = find.descendant(
      of: _key('action-0'),
      matching: find.byType(AonwButton),
    );
    expect(disabled, findsOneWidget);
    expect(tester.widget<AonwButton>(disabled).onPressed, isNull);
    expect(_key('action-0').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(_key('action-1')).left,
      tester.getRect(_key('action-0')).right + AonwSpacing.sm,
    );
    await tester.tap(_key('action-0'));
    await tester.pumpAndSettle();
    expect(activated, isEmpty);
    await tester.tap(_key('action-1'));
    await tester.pumpAndSettle();
    expect(activated, [1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty groups add no leading, trailing or duplicate separators', (
    tester,
  ) async {
    await _pumpStrip(
      tester,
      width: 500,
      groups: [
        [],
        [_action(0), _action(1)],
        [],
        [],
        [_action(2)],
        [],
      ],
    );

    final separator = _key('map-selection-action-separator');
    expect(separator, findsOneWidget);
    expect(
      tester.getRect(_scroll).center.dx,
      tester.getRect(find.byType(MapSelectionActionStrip)).center.dx,
    );
    expect(tester.getRect(_key('action-0')).left, tester.getRect(_scroll).left);
    expect(
      tester.getRect(_key('action-1')).left,
      tester.getRect(_key('action-0')).right + AonwSpacing.sm,
    );
    expect(
      tester.getRect(separator).left,
      tester.getRect(_key('action-1')).right,
    );
    expect(
      tester.getRect(_key('action-2')).left,
      tester.getRect(separator).right,
    );
    expect(
      find.ancestor(of: separator, matching: find.byType(ExcludeSemantics)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('all empty groups reserve no toolbar space', (tester) async {
    await _pumpStrip(tester, groups: [[], [], []]);
    expect(_scroll, findsNothing);
    expect(_key('map-selection-action-separator'), findsNothing);
    expect(tester.getSize(find.byType(MapSelectionActionStrip)).height, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Tab reveals offscreen actions and Enter activates focused action',
    (tester) async {
      final nodes = [for (var index = 0; index < 5; index++) FocusNode()];
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      final activated = <int>[];
      await _pumpStrip(
        tester,
        groups: [
          [
            for (var index = 0; index < nodes.length; index++)
              _action(
                index,
                focusNode: nodes[index],
                onPressed: () => activated.add(index),
              ),
          ],
        ],
      );
      expect(
        tester.getRect(_key('action-4')).left,
        greaterThan(tester.getRect(_scroll).right),
      );
      nodes.first.requestFocus();
      await tester.pumpAndSettle();
      for (var index = 1; index < nodes.length; index++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(nodes[index].hasFocus, isTrue);
        final action = tester.getRect(_key('action-$index'));
        final viewport = tester.getRect(_scroll);
        expect(action.left, greaterThanOrEqualTo(viewport.left - 0.01));
        expect(action.right, lessThanOrEqualTo(viewport.right + 0.01));
        expect(_key('action-$index').hitTestable(), findsOneWidget);
      }
      expect(_controller(tester).offset, greaterThan(0));
      expect(activated, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(activated, [4]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'selection identity resets scroll while ordinary rebuild retains it',
    (tester) async {
      final groups = [
        [for (var index = 0; index < 5; index++) _action(index)],
      ];
      await _pumpStrip(tester, identity: 'unit-a', groups: groups);
      await tester.drag(_scroll, const Offset(-400, 0));
      await tester.pumpAndSettle();
      final previousOffset = _controller(tester).offset;
      expect(previousOffset, greaterThan(0));

      await _pumpStrip(tester, identity: 'unit-a', groups: groups);
      expect(_controller(tester).offset, previousOffset);
      await _pumpStrip(tester, identity: 'unit-b', groups: groups);
      expect(_controller(tester).offset, 0);
      expect(_key('action-0').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _key(String value) => find.byKey(ValueKey(value));

final _scroll = _key('map-selection-action-scroll');

ScrollController _controller(WidgetTester tester) =>
    tester.widget<SingleChildScrollView>(_scroll).controller!;

Widget _action(
  int index, {
  bool enabled = true,
  FocusNode? focusNode,
  VoidCallback? onPressed,
}) => SizedBox(
  key: ValueKey('action-$index'),
  width: 96,
  child: AonwButton(
    label: 'Action $index',
    onPressed: enabled ? onPressed ?? () {} : null,
    focusNode: focusNode,
    variant: AonwButtonVariant.quiet,
  ),
);

Future<void> _pumpStrip(
  WidgetTester tester, {
  required List<List<Widget>> groups,
  Object identity = 'selection',
  double width = 220,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
              child: MapSelectionActionStrip(
                identity: identity,
                groups: groups,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
