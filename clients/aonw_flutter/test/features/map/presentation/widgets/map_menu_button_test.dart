import 'dart:ui' show SemanticsAction;

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/m2_board_fixture.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await BoardFixture.fonts();
    await BoardFixture.hudSymbols();
  });
  for (final (scale, padding) in const [
    (1.0, EdgeInsets.zero),
    (2.0, EdgeInsets.fromLTRB(18, 30, 0, 0)),
  ]) {
    testWidgets('menu keeps its touch area and clears counters at ${scale}x', (
      tester,
    ) async {
      final session = FakeGameSession.success(testMapScene(cols: 7, rows: 7));
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session),
      );
      addTearDown(controller.dispose);
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var exits = 0;
      await tester.pumpWidget(
        LocalizedTestApp(
          theme: AonwTheme.dark,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: padding,
              textScaler: TextScaler.linear(scale),
            ),
            child: MapScreen(
              controller: controller,
              onReturnToMenu: () => exits++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('map-menu'));
      final hit = tester.getRect(button);
      final cross = tester.getRect(find.text('✕'));
      final title = tester.getRect(find.text('MENU'));
      final target = tester.getSemantics(find.bySemanticsLabel('MENU'));
      expect(target.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(find.bySemanticsLabel('✕'), findsNothing);
      if (scale == 1) {
        expect(cross.left, closeTo(21, 0.01));
        expect(title.left - cross.right, closeTo(6, 0.01));
      }
      expect(hit.left, padding.left + 10);
      expect(hit.top, padding.top + 5);
      expect(hit.height, greaterThanOrEqualTo(44));
      expect(hit.right, lessThanOrEqualTo(padding.left + 84));
      expect(hit.contains(cross.center), isTrue);
      expect(hit.contains(title.center), isTrue);
      expect(cross.right, lessThan(title.left));
      await tester.tapAt(hit.topCenter + const Offset(0, 1));
      await tester.pumpAndSettle();
      final turn = find.byKey(const ValueKey('map-exit-turn'));
      expect(tester.widget<Text>(turn).data, 'TURN 1');
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      final cancel = find.byKey(const ValueKey('map-exit-cancel'));
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(turn, findsNothing);
      expect(exits, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}
