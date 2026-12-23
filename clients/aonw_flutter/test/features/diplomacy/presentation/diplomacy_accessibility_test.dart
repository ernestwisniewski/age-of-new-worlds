import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

void main() {
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  testWidgets('disclosed names can change without retargeting commands', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(onAction: actions.add));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(names: const {}, onAction: actions.add));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aleksandra'), findsNothing);
    expect(find.textContaining('player-'), findsNothing);
    expect(find.textContaining('Undisclosed participant'), findsWidgets);
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(submit.hitTestable(), findsOneWidget);
    await tester.tap(submit);
    expect((actions.single as DeclareWarActionView).targetPlayerId, 'player-2');
  });

  testWidgets('wide sections stack on resize without losing the gift draft', (
    tester,
  ) async {
    _size(tester, const Size(1024, 768));
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(onAction: actions.add));
    await tester.pumpAndSettle();
    expect(find.text('Aleksandra · Truce'), findsOneWidget);
    final relation = find.byKey(
      const ValueKey(('diplomatic-relation', 'player-2')),
    );
    final action = find.byKey(const ValueKey('diplomacy-action'));
    expect(
      tester.getRect(action).left,
      greaterThan(tester.getRect(relation).right),
    );
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gold gift').last);
    await tester.pumpAndSettle();
    final amount = find.byKey(const ValueKey('diplomacy-amount'));
    await tester.enterText(amount, '7');
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(action).top,
      greaterThan(tester.getRect(relation).bottom),
    );
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    final gift = actions.single as SendGoldGiftActionView;
    expect((gift.targetPlayerId, gift.amount), ('player-2', 7));
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(667, 375),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets('diplomacy $language ${size.width} at 200%', (tester) async {
        _size(tester, size);
        await tester.pumpWidget(_app(locale: language, scale: 2));
        await tester.pumpAndSettle();
        final target = find.byKey(const ValueKey('diplomacy-target'));
        await tester.tap(target);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final action = find.byKey(const ValueKey('diplomacy-action'));
        await tester.scrollUntilVisible(action, 160);
        await tester.pumpAndSettle();
        expect(action.hitTestable(), findsOneWidget);
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        final last = find.byKey(
          const ValueKey(('resource-trade-agreement', 'trade-1')),
        );
        await tester.scrollUntilVisible(last, 160);
        await tester.pumpAndSettle();
        expect(last.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final sample in [
    (name: 'phone', size: const Size(390, 844), locale: 'pl'),
    (name: 'tablet', size: const Size(1024, 768), locale: 'de'),
    (name: 'desktop', size: const Size(1440, 900), locale: 'en'),
  ]) {
    testWidgets('diplomacy golden ${sample.name}', (tester) async {
      _size(tester, sample.size);
      await tester.pumpWidget(_app(locale: sample.locale));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('diplomacy-golden')),
        matchesGoldenFile('goldens/diplomacy_${sample.name}.png'),
      );
    });
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app({
  String locale = 'en',
  double scale = 1,
  Map<String, String> names = const {
    'player-1': 'Ernest',
    'player-2': 'Aleksandra',
  },
  ValueChanged<DiplomacyActionView>? onAction,
}) => LocalizedTestApp(
  locale: Locale(locale),
  theme: AonwTheme.dark,
  home: RepaintBoundary(
    key: const ValueKey('diplomacy-golden'),
    child: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: DiplomacyOverlay(
            open: true,
            showTrigger: false,
            onOpenChanged: (_) {},
            actorPlayerId: 'player-1',
            currentTurn: 7,
            playerNames: names,
            view: testDiplomacyView(),
            state: DiplomacyState(history: testDiplomacyHistory()),
            onInspectHistory: (_, {bool earlier = false}) {},
            onAction: onAction ?? (_) {},
          ),
        ),
      ),
    ),
  ),
);
