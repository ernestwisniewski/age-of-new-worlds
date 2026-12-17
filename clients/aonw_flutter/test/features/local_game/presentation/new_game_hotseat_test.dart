import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/local_game/presentation/local_game_launch_mode.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'local_game_visual_support.dart';

void main() {
  test('hotseat offers every map with Dravonia first and Starter last', () {
    final maps = LocalGameCatalog.hotseatEntries;
    expect(maps, unorderedEquals(LocalGameCatalog.entries));
    expect(maps.first.id, LocalGameScenarioView.dravonia);
    expect(maps.last.id, LocalGameScenarioView.starterDuel);
  });

  for (final (label, entry) in [
    ('Starter', LocalGameScenarioView.starterDuel),
    ('Dravonia', LocalGameScenarioView.dravonia),
    ('Myranth', LocalGameScenarioView.myranth),
    ('Terenos', LocalGameScenarioView.terenos),
    ('Verdantia', LocalGameScenarioView.verdantia),
  ]) {
    testWidgets('starts a two-human hotseat game on $label', (tester) async {
      final session = await _openHotseat(tester);
      final map = LocalGameCatalog.entries.singleWhere(
        (item) => item.id == entry,
      );
      if (entry != LocalGameScenarioView.dravonia) {
        await _choose(
          tester,
          const ValueKey(('scenario', LocalGameScenarioView.dravonia)),
          label,
        );
      }
      if (map.maximumPlayers > 2) {
        await _choose(
          tester,
          ValueKey(('opponent-count', map.opponentCount)),
          '2 / ${map.maximumPlayers} players',
        );
      } else {
        expect(find.byKey(const ValueKey(('opponent-count', 1))), findsNothing);
      }
      expect(find.text('Opponent 1'), findsOneWidget);
      expect(find.text('Opponent 2'), findsNothing);
      expect(find.textContaining('2 civilizations'), findsOneWidget);
      await _start(tester);
      final setup = session.lastLocalMatchSetup!;
      expect(setup.assets, map.assets);
      expect(setup.participants.map((p) => p.id), map.participantIds.take(2));
      expect(setup.controlPlan.humanParticipants, hasLength(2));
      expect(setup.controlPlan.requiresPrivateHandoff, isTrue);
    });
  }

  testWidgets('restores a configured AI when a seat is reactivated', (
    tester,
  ) async {
    final session = await _openHotseat(tester);
    await _choose(
      tester,
      const ValueKey(('difficulty', 1, LocalAiDifficultyView.normal)),
      'Hard',
    );
    await _choose(
      tester,
      const ValueKey(('opponent-count', 3)),
      '2 / 4 players',
    );
    await _choose(
      tester,
      const ValueKey(('opponent-count', 1)),
      '3 / 4 players',
    );
    expect(find.text('Opponent 3'), findsNothing);
    await _start(tester);
    final participants = session.lastLocalMatchSetup!.participants;
    expect(participants, hasLength(3));
    expect(participants.last.ai!.difficulty, LocalAiDifficultyView.hard);
    expect(participants.map((p) => p.country).toSet(), hasLength(3));
  });
}

Future<FakeGameSession> _openHotseat(WidgetTester tester) async {
  final session = FakeGameSession.success(testMapScene());
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    LocalizedTestApp(
      home: newGameTestRoute(controller, LocalGameLaunchModeView.hotseat),
    ),
  );
  await tester.pumpAndSettle();
  return session;
}

Future<void> _choose(WidgetTester tester, Key key, String value) async {
  await _tap(tester, key);
  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

Future<void> _start(WidgetTester tester) async {
  await _tap(tester, const ValueKey('continue-to-summary'));
  await _tap(tester, const ValueKey('start-game'));
  expect(find.byKey(const ValueKey('new-game-review')), findsNothing);
  expect(tester.takeException(), isNull);
}

Future<void> _tap(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
