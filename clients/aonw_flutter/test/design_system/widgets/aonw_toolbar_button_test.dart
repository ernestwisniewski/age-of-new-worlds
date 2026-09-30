import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keyboard activation stops when a focused action is disabled', (
    tester,
  ) async {
    final enabled = ValueNotifier(true);
    addTearDown(enabled.dispose);
    var activated = 0;
    await _pumpButton(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: enabled,
        builder: (context, available, child) => AonwToolbarButton(
          key: _actionKey,
          tooltip: 'Move selected unit',
          icon: AonwToolbarIconData.move,
          autofocus: true,
          onPressed: available ? () => activated++ : null,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(activated, 2);

    enabled.value = false;
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.tap(find.byKey(_actionKey));
    await tester.pumpAndSettle();
    expect(activated, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled information keeps its full tooltip and badge', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      const title = 'Terrain details and unavailable improvements';
      await _pumpButton(
        tester,
        const AonwToolbarButton(
          key: _actionKey,
          tooltip: title,
          icon: AonwToolbarIconData.terrain,
          information: true,
          badgeLabel: '+3',
          onPressed: null,
        ),
        textScale: 2,
      );

      final actionSemantics = find.bySemanticsLabel(title);
      expect(actionSemantics, findsOneWidget);
      final node = tester.getSemantics(actionSemantics);
      expect(node.label, title);
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      expect(find.text('+3'), findsOneWidget);

      await tester.longPress(find.byKey(_actionKey));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('labeled actions retain their name at enlarged text scale', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      const title = 'Cancel the current worker assignment';
      var activated = 0;
      await _pumpButton(
        tester,
        AonwToolbarButton(
          key: _actionKey,
          tooltip: title,
          icon: AonwToolbarIconData.close,
          selected: true,
          danger: true,
          showLabel: true,
          onPressed: () => activated++,
        ),
        textScale: 2,
      );

      final actionSemantics = find.bySemanticsLabel(title);
      expect(actionSemantics, findsOneWidget);
      final node = tester.getSemantics(actionSemantics);
      expect(node.label, title);
      expect(node.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(find.byTooltip(title), findsOneWidget);
      await tester.tap(find.byKey(_actionKey));
      await tester.pumpAndSettle();
      expect(activated, 1);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}

const _actionKey = ValueKey('toolbar-action');

Future<void> _pumpButton(
  WidgetTester tester,
  Widget button, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Center(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: button,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
