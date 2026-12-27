import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'turn_action_button_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
  });

  final primary = find.byKey(const ValueKey('end-turn'));
  final menu = find.byKey(const ValueKey('turn-action-menu'));
  final dock = find.byKey(const ValueKey('map-bottom-dock'));
  for (final sample in const [
    (size: Size(1440, 900), scale: 1.0, locale: 'en'),
    (size: Size(390, 844), scale: 2.0, locale: 'fr'),
    (size: Size(320, 568), scale: 2.0, locale: 'pl'),
  ]) {
    for (final selected in [false, true]) {
      testWidgets(
        'turn command at ${sample.size} with selection=$selected keeps both targets visible',
        (tester) async {
          await tester.binding.setSurfaceSize(sample.size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          var calls = 0;
          final actions = <PendingTurnActionView>[];
          await tester.pumpWidget(
            turnActionButtonTestApp(
              size: sample.size,
              locale: Locale(sample.locale),
              scale: sample.scale,
              commandWrapper: _gameHud,
              selection: selected ? const SizedBox(height: 60) : null,
              currentActionIndex: 0,
              onPrimary: () => calls++,
              onSelect: actions.add,
            ),
          );
          await tester.pumpAndSettle();
          final mainRect = tester.getRect(primary);
          final menuRect = tester.getRect(menu);
          expect(primary.hitTestable(), findsOneWidget);
          expect(menu.hitTestable(), findsOneWidget);
          expect(mainRect.right, closeTo(menuRect.left, 0.01));
          expect(mainRect.height, greaterThanOrEqualTo(48));
          expect(menuRect.height, mainRect.height);
          expect(menuRect.width, greaterThanOrEqualTo(48));
          expect(tester.getRect(dock).contains(menuRect.center), isTrue);
          if (sample.scale == 1) {
            expect(mainRect.height, 48);
            if (!selected) {
              expect(tester.getSize(dock).width, lessThanOrEqualTo(220));
            }
          }
          final label = find.descendant(
            of: primary,
            matching: find.byType(Text),
          );
          final paragraph = tester.renderObject<RenderParagraph>(label);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(
            find.byKey(const ValueKey('turn-action-progress')),
            findsOneWidget,
          );

          await tester.tap(menu);
          await tester.pumpAndSettle();
          final item = find.byKey(const ValueKey(('turn-action-menu-item', 2)));
          await tester.ensureVisible(item);
          await tester.tap(item);
          await tester.pumpAndSettle();
          expect(actions, [turnActionTestTargets[2]]);
          expect(calls, 0);
          await tester.tap(primary);
          await tester.pumpAndSettle();
          expect(calls, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

Widget _gameHud(Widget command) =>
    AonwHudFrame(hasMenu: true, hasGuide: false, child: command);
