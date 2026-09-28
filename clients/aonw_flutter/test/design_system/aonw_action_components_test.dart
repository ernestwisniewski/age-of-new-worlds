import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_icon_button.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_stat_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('high contrast panels stay opaque and hide decoration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AonwTheme.darkFor(highContrast: true),
        home: const MediaQuery(
          data: MediaQueryData(highContrast: true),
          child: Center(
            child: AonwHudSurface(ornamented: true, child: Text('Research')),
          ),
        ),
      ),
    );
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(AonwHudSurface),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color!.a, 1);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('icon action supports focus, tooltip and a 48px target', (
    tester,
  ) async {
    var activations = 0;
    await tester.pumpWidget(
      _app(
        AonwIconButton(
          tooltip: 'Show active research',
          icon: Icons.science_outlined,
          onPressed: () => activations++,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(activations, 1);
    final bounds = tester.getSize(find.byType(IconButton));
    expect(bounds.height, greaterThanOrEqualTo(48));
    expect(bounds.width, greaterThanOrEqualTo(48));
    await tester.longPress(find.byType(AonwIconButton));
    await tester.pumpAndSettle();
    expect(find.text('Show active research'), findsOneWidget);
  });

  for (final variant in AonwButtonVariant.values) {
    testWidgets('${variant.name} action supports keyboard and large text', (
      tester,
    ) async {
      var activations = 0;
      await tester.pumpWidget(
        _app(
          AonwButton(
            label: 'Research water engineering',
            variant: variant,
            onPressed: () => activations++,
            icon: const Icon(Icons.science_outlined),
          ),
          scale: 2,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(activations, 1);
      final bounds = tester.getRect(find.byType(AonwButton));
      expect(bounds.height, greaterThanOrEqualTo(48));
      expect(bounds.width, lessThanOrEqualTo(260));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('pending action cannot submit again and describes progress', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var activations = 0;
    await tester.pumpWidget(
      _app(
        AonwButton(
          label: 'Produce',
          loading: true,
          loadingLabel: 'Updating city production',
          onPressed: () => activations++,
        ),
      ),
    );
    await tester.tap(find.byType(AonwButton));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(activations, 0);
    expect(find.bySemanticsLabel('Updating city production'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    semantics.dispose();
  });

  testWidgets('blocked action explains why through long press', (tester) async {
    await tester.pumpWidget(
      _app(
        const AonwButton(
          label: 'Produce',
          disabledReason: 'Requires iron',
          onPressed: null,
        ),
      ),
    );
    await tester.longPress(find.byType(AonwButton));
    await tester.pumpAndSettle();
    expect(find.text('Requires iron'), findsOneWidget);
  });

  testWidgets('loading retains intrinsic size and respects reduced motion', (
    tester,
  ) async {
    Widget app(bool loading) => MaterialApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Center(
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: AonwButton(
              label: 'Produce',
              loading: loading,
              loadingLabel: 'Updating city production',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(false));
    final idleSize = tester.getSize(find.byType(AonwButton));
    await tester.pumpWidget(app(true));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AonwButton)), idleSize);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('metrics announce label and unit once and wrap at large text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            AonwStatChip(label: 'Cost', value: '125', icon: Icons.construction),
            AonwStatChip(value: 'About 3 turns', icon: Icons.schedule),
          ],
        ),
        scale: 2,
      ),
    );
    expect(find.bySemanticsLabel('Cost: 125'), findsOneWidget);
    expect(find.bySemanticsLabel('About 3 turns'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: Center(
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(width: 260, child: child),
      ),
    ),
  ),
);
