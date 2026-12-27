import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/end_turn_withdrawal_dialog.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      for (final kind in [VisibleUnitKind.warrior, VisibleUnitKind.worker])
        MapSpriteCatalog.idleUnitSequence(kind).frame(0),
    ]);
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('the review scrolls to the last unit at 200% in $locale', (
      tester,
    ) async {
      final visits = <String>[];
      await _open(tester, locale, const Size(320, 600), 2, visits.add);
      final scroll = find.byKey(const ValueKey('end-turn-risks'));
      final list = find
          .descendant(of: scroll, matching: find.byType(Scrollable))
          .first;
      final last = find.byKey(const ValueKey(('end-turn-unit', 'unit-11')));
      for (final size in [const Size(320, 600), const Size(568, 320)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('end-turn-cancel')).hitTestable(),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('end-turn-anyway')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.getSize(scroll).height, greaterThanOrEqualTo(80));
        await tester.scrollUntilVisible(last, 200, scrollable: list);
        await tester.pumpAndSettle();
        await tester.tapAt(
          tester.getRect(last).intersect(tester.getRect(scroll)).center,
        );
        expect(tester.takeException(), isNull);
      }
      expect(visits, ['unit-11', 'unit-11']);
    });
  }
}

Future<void> _open(
  WidgetTester tester,
  Locale locale,
  Size size,
  double scale,
  ValueChanged<String> visit,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: EndTurnWithdrawalDialog(
              turn: 8,
              risks: [
                for (var i = 0; i < 12; i++)
                  (
                    unit: testVisibleUnit(
                      id: 'unit-$i',
                      name: i.isEven ? 'Legio I' : 'Worker',
                      kind: i.isEven
                          ? VisibleUnitKind.warrior
                          : VisibleUnitKind.worker,
                    ),
                    cities: i.isEven ? ['Berlin', 'Hamburg'] : ['Gdańsk'],
                    due: i.isEven ? 8 : 9,
                    planned: i.isOdd,
                  ),
              ],
              onUnit: visit,
              onCancel: () => fail('Unexpected cancellation'),
              onConfirm: () => fail('Unexpected submission'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
