import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/presentation/local_game_launch_mode.dart';
import 'package:aonw_flutter/features/local_game/presentation/new_game_widgets.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'local_game_visual_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadLocalGameFonts);
  for (final mode in LocalGameLaunchModeView.values) {
    testWidgets(
      'keeps the expedition bar pinned and the selected map in ${mode.name}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final session = FakeGameSession.success(testMapScene());
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(session),
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          LocalizedTestApp(
            theme: AonwTheme.dark,
            home: newGameTestRoute(controller, mode),
          ),
        );
        await tester.pumpAndSettle();
        final next = find.byKey(const ValueKey('continue-to-summary'));
        expect(next.hitTestable(), findsOneWidget);
        final initialPosition = tester.getRect(next);
        final scroll = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.getRect(next), initialPosition);
        expect(next.hitTestable(), findsOneWidget);

        final current = mode == LocalGameLaunchModeView.singlePlayer
            ? LocalGameScenarioView.starterDuel
            : LocalGameScenarioView.dravonia;
        final picker = find.byKey(ValueKey(('scenario', current)));
        await tester.ensureVisible(picker);
        await tester.pumpAndSettle();
        await tester.tap(picker);
        await tester.pumpAndSettle();
        final map = find
            .byWidgetPredicate(
              (widget) =>
                  widget is NewGameMapCard &&
                  widget.name == 'Myranth' &&
                  widget.dimensions == '25 × 19',
            )
            .last;
        await tester.ensureVisible(map);
        await tester.pumpAndSettle();
        await tester.tap(map);
        await tester.pumpAndSettle();
        expect(find.textContaining('Myranth · 25 × 19'), findsOneWidget);

        await _step(tester, review: true);
        expect(
          find.byKey(const ValueKey('start-game')).hitTestable(),
          findsOneWidget,
        );
        expect(find.textContaining('Myranth · 25 × 19'), findsOneWidget);
        await _step(tester, review: false);
        expect(
          find.byKey(
            const ValueKey(('scenario', LocalGameScenarioView.myranth)),
          ),
          findsOneWidget,
        );
        expect(session.lastLocalMatchSetup, isNull);
      },
    );
  }
}

Future<void> _step(WidgetTester tester, {required bool review}) async {
  final step = find.byKey(ValueKey(('expedition-step', review)));
  await tester.ensureVisible(step);
  await tester.pumpAndSettle();
  await tester.tap(step);
  await tester.pumpAndSettle();
}
