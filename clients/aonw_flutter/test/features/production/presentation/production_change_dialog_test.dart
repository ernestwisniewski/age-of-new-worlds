import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/production/presentation/production_change_dialog.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'production_banner_fixture.dart';

void main() {
  testWidgets(
    'bounds the comparison while retaining the archived heading and actions',
    (tester) async {
      // Measured from the stockpile confirmation on c6473641. The updated
      // warning can wrap differently, so compare offsets from each edge.
      await tester.runAsync(() async {
        await (FontLoader('Cinzel')..addFont(
              rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
            ))
            .load();
        await (FontLoader(
          'Lato',
        )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
      });
      for (final (size, language, titleInset) in [
        (const Size(390, 844), 'pl', 16.0),
        (const Size(1024, 768), 'de', 30.0),
        (const Size(1440, 900), 'en', 30.0),
      ]) {
        await _show(tester, size, language, [], scale: 1);
        final panel = find.byKey(const ValueKey('production-change-dialog'));
        final frame = tester.getRect(panel);
        final l10n = tester.element(panel).aonwL10n;
        final title = tester.getRect(find.text(l10n.cityProductionChangeTitle));
        expect(frame.center.dx, size.width / 2);
        expect(frame.width, size.width < 592 ? size.width - 32 : 560);
        expect(title.left - frame.left, titleInset);
        expect(title.center.dy - frame.top, 28);
        final current = tester.getRect(
          find.text(l10n.cityContentName('workshop')),
        );
        final selected = tester.getRect(
          find.text(l10n.cityContentName('granary')),
        );
        if (size.width < 592) {
          expect(selected.top, greaterThan(current.bottom));
        } else {
          expect(selected.left, greaterThan(current.right));
        }
        final cancel = tester.getRect(
          find.byKey(const ValueKey('production-change-cancel')),
        );
        final confirm = tester.getRect(
          find.byKey(const ValueKey('production-change-confirm')),
        );
        expect(
          (cancel.left + confirm.right) / 2,
          closeTo(frame.center.dx, .01),
        );
        expect(confirm.left - cancel.right, closeTo(8, .01));
        expect(frame.bottom - confirm.bottom, 16);
        expect(tester.takeException(), isNull);
      }
    },
  );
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
          'Kraków',
          l10n.cityContentName('workshop'),
          l10n.productionTurns(11),
          l10n.cityContentName('granary'),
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

  testWidgets('empty resource sections leave the comparison and warning', (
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
  double scale = 2,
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
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: Center(
          child: ProductionChangeDialog(
            cityName: 'Kraków',
            options: bannerOptions(),
            target: const BuildingProductionTargetView('granary'),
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
