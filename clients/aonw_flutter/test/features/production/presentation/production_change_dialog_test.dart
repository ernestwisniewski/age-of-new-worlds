import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/production/presentation/production_change_dialog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

void main() {
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      testWidgets('production change at 200% in $language on $size', (
        tester,
      ) async {
        final actions = <String>[];
        await _show(tester, size, language, actions);
        final l10n = tester
            .element(find.byType(ProductionChangeDialog))
            .aonwL10n;
        for (final message in [
          l10n.cityProductionChangeTitle,
          l10n.cityProductionChangeWarning,
          l10n.cityProductionChangeRelease(_release),
          l10n.cityProductionChangeAllocate(_allocate),
          l10n.cityProductionChangeFreeAfter(_free),
        ]) {
          final text = find.text(message);
          expect(text, findsOneWidget);
          await tester.ensureVisible(text);
          await tester.pumpAndSettle();
        }
        expect(actions, isEmpty);
        for (final action in ['confirm', 'cancel']) {
          final button = find.byKey(ValueKey('production-change-$action'));
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(button.hitTestable(), findsOneWidget);
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
        expect(actions, ['confirm', 'cancel']);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('empty resource sections leave only the warning and actions', (
    tester,
  ) async {
    final actions = <String>[];
    await _show(tester, const Size(390, 844), 'en', actions, empty: true);
    final l10n = tester.element(find.byType(ProductionChangeDialog)).aonwL10n;
    expect(find.text(l10n.cityProductionChangeWarning), findsOneWidget);
    expect(find.text(l10n.cityProductionChangeRelease('')), findsNothing);
    expect(find.text(l10n.cityProductionChangeAllocate('')), findsNothing);
    expect(find.text(l10n.cityProductionChangeFreeAfter('')), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    expect(actions, ['cancel']);
  });
}

const _release = '3 Iron · 5 Coal';
const _allocate = '2 Coal · 2 Horses';
const _free = '5 Iron · 7 Coal · 2 Oil · 10 Aluminium · 6 Uranium · 2 Horses';

Future<void> _show(
  WidgetTester tester,
  Size size,
  String language,
  List<String> actions, {
  bool empty = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      theme: AonwTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: const TextScaler.linear(2),
        ),
        child: Center(
          child: ProductionChangeDialog(
            released: empty ? '' : _release,
            allocated: empty ? '' : _allocate,
            freeAfter: empty ? '' : _free,
            onConfirm: () => actions.add('confirm'),
            onCancel: () => actions.add('cancel'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(
    find.byKey(const ValueKey('production-change-dialog')),
    findsOneWidget,
  );
}
