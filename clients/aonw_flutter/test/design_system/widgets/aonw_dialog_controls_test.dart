import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_dialog_header.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_dialog_tab.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _close = ValueKey('close');
const _tab = ValueKey('tab');

void main() {
  testWidgets('a scaled title keeps its heading, tooltip and keyboard action', (
    tester,
  ) async {
    const title = 'Gospodarka strategiczna';
    var dismissed = false;
    await tester.pumpWidget(
      _app(
        AonwDialogHeader(
          title: title,
          leading: const Icon(Icons.inventory_2_outlined),
          subtitle: const Text('2 problemy wymagają uwagi'),
          framed: true,
          closeKey: _close,
          closeTooltip: 'Zamknij',
          onClose: () => dismissed = true,
        ),
        scale: 2,
      ),
    );
    final close = find.byKey(_close);
    expect(find.byTooltip('Zamknij'), findsOneWidget);
    expect(tester.getSemantics(find.text(title)), isSemantics(isHeader: true));
    expect(tester.getSize(close), const Size.square(48));
    expect(
      tester.getRect(find.text(title)).right,
      lessThanOrEqualTo(tester.getRect(close).left),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(dismissed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a pending decision leaves the close button in place and disabled',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const AonwDialogHeader(
            title: 'Badania',
            closeKey: _close,
            closeTooltip: 'Zamknij',
            onClose: null,
          ),
        ),
      );
      expect(tester.widget<IconButton>(find.byKey(_close)).onPressed, isNull);
      expect(tester.getSize(find.byKey(_close)), const Size.square(48));
    },
  );

  testWidgets('filter selection and keyboard focus are independent', (
    tester,
  ) async {
    var changes = 0;
    await tester.pumpWidget(
      _app(
        AonwDialogTab(
          selected: true,
          expanded: true,
          buttonKey: _tab,
          onPressed: () => changes++,
          child: const Text('Kontakty'),
        ),
      ),
    );
    final tab = find.byKey(_tab);
    expect(tester.getSize(tab).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(tab),
      isSemantics(isSelected: true, isExpanded: true),
    );
    final border = tester.widget<OutlinedButton>(tab).style!.side!;
    expect(border.resolve({}), isNot(border.resolve({WidgetState.focused})));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(changes, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changes, 1);
  });

  testWidgets('secondary labels stay legible on a modal HUD surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AonwHudSurface(
          elevation: AonwHudElevation.modal,
          child: Text('Zasoby', style: AonwTextStyles.bodySmall),
        ),
      ),
    );
    final surface = find.descendant(
      of: find.byType(AonwHudSurface),
      matching: find.byType(DecoratedBox),
    );
    final box =
        tester.widget<DecoratedBox>(surface.first).decoration as BoxDecoration;
    final background = Color.alphaBlend(box.color!, Colors.white);
    final text = AonwTextStyles.bodySmall.color!;
    final contrast =
        (text.computeLuminance() + 0.05) /
        (background.computeLuminance() + 0.05);
    expect(contrast, greaterThanOrEqualTo(4.5));
  });
}

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
  theme: AonwTheme.dark.copyWith(visualDensity: VisualDensity.compact),
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Center(child: SizedBox(width: 290, child: child)),
    ),
  ),
);
