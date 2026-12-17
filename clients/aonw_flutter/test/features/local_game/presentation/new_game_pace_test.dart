import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/local_game/presentation/local_game_launch_mode.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'local_game_visual_support.dart';

void main() {
  for (final mode in LocalGameLaunchModeView.values) {
    testWidgets('keeps the selected pace through review in ${mode.name}', (
      tester,
    ) async {
      final session = FakeGameSession.success(testMapScene());
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: const Locale('pl'),
          home: newGameTestRoute(controller, mode),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, 'game-pace');
      await tester.tap(find.text('≈ 120 min').last);
      await tester.pumpAndSettle();
      await _tap(tester, 'continue-to-summary');
      expect(find.text('Tempo gry'), findsOneWidget);
      expect(find.text('≈ 120 min'), findsOneWidget);
      await _tap(tester, 'back-to-setup');
      expect(find.text('≈ 120 min'), findsOneWidget);
      await _tap(tester, 'continue-to-summary');
      await _tap(tester, 'start-game');
      expect(find.byKey(const ValueKey('new-game-review')), findsNothing);
      final setup = session.lastLocalMatchSetup!;
      expect(setup.paceProfile, LocalPaceProfileView.long120);
      expect(setup.turnMode, LocalTurnModeView.sequential);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
