import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/objectives/presentation/match_outcome_overlay.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

part 'match_outcome_golden_tests.dart';

void main() {
  outcomeGoldenTests();
  testWidgets('ongoing play has no result or input barrier', (tester) async {
    await tester.pumpWidget(
      _app(_overlay(condition: GameOutcomeConditionView.ongoing, winner: null)),
    );
    expect(find.byKey(const ValueKey('terminal-outcome')), findsNothing);
    expect(find.byKey(const ValueKey('outcome-return-menu')), findsNothing);
  });

  testWidgets('conquest shows the winner and elimination, without score bars', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_overlay(condition: GameOutcomeConditionView.conquest)),
    );
    expect(find.text('CONQUEST'), findsOneWidget);
    expect(find.text('Tomasz is the last empire on the map.'), findsOneWidget);
    expect(find.text('Winner'), findsOneWidget);
    expect(find.text('Tomasz'), findsOneWidget);
    expect(find.text('Condition'), findsOneWidget);
    expect(find.text('Elimination'), findsOneWidget);
    expect(find.text('420'), findsNothing);
  });

  testWidgets('the resignation reason stays localized for an observer', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _overlay(condition: GameOutcomeConditionView.resignation, actor: ''),
        language: 'pl',
      ),
    );
    expect(find.text('KONIEC GRY'), findsOneWidget);
    expect(find.text('REZYGNACJA'), findsOneWidget);
    expect(
      find.text('Tomasz wygrywa po rezygnacji pozostałych imperiów.'),
      findsOneWidget,
    );
    expect(find.text('Rezygnacja'), findsOneWidget);
    expect(find.text('WRÓĆ DO MENU'), findsOneWidget);
  });

  testWidgets(
    'ties retain all players, stable order and no zero-denominator bars',
    (tester) async {
      await tester.pumpWidget(
        _app(
          _overlay(
            winner: null,
            condition: GameOutcomeConditionView.draw,
            scores: const {
              'player-3': 0,
              'player-2': 0,
              'player-1': 0,
              'player-5': 0,
              'player-4': 0,
            },
          ),
        ),
      );
      expect(find.text('SCORE DRAW'), findsOneWidget);
      expect(
        find.text('Turn limit reached. The highest score is tied.'),
        findsOneWidget,
      );
      expect(find.text('0'), findsNWidgets(5));
      expect(find.byType(FractionallySizedBox), findsNothing);
      final rows = [
        for (var index = 1; index <= 5; index++)
          tester
              .getTopLeft(
                find.byKey(ValueKey(('outcome-score', 'player-$index'))),
              )
              .dy,
      ];
      expect(rows, orderedEquals([...rows]..sort()));
    },
  );

  testWidgets('a draw shows shared places, local identity and the final turn', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _overlay(
          winner: null,
          condition: GameOutcomeConditionView.draw,
          scores: const {'player-2': 200, 'player-3': 90, 'player-1': 200},
        ),
        language: 'pl',
      ),
    );
    expect(find.text('TURA 100'), findsOneWidget);
    expect(find.text('1.'), findsNWidgets(2));
    expect(find.text('2.'), findsNothing);
    expect(find.text('3.'), findsOneWidget);
    expect(find.text('Nieznany uczestnik'), findsOneWidget);
    expect(find.textContaining('player-'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey(('outcome-score', 'player-1'))),
        matching: find.text('Ty'),
      ),
      findsOneWidget,
    );
    expect(find.text('Ty'), findsOneWidget);
  });

  testWidgets('return stays visible while scrolling a long ranking', (
    tester,
  ) async {
    const size = Size(667, 320);
    _size(tester, size);
    var exits = 0;
    await tester.pumpWidget(
      _app(
        _overlay(
          winner: 'player-1',
          onExit: () => exits++,
          scores: {
            for (var index = 1; index <= 8; index++)
              'player-$index': 1000 - index,
          },
        ),
        language: 'pl',
        size: size,
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final action = find.byKey(const ValueKey('outcome-return-menu'));
    final last = find.byKey(const ValueKey(('outcome-score', 'player-8')));
    final before = tester.getRect(action);
    expect(tester.getTopLeft(last).dy, greaterThan(size.height));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(before.top));
    expect(tester.getRect(action), before);
    await tester.tap(action);
    expect(exits, 1);
  });

  for (final language in ['pl', 'en', 'fr', 'de', 'es', 'nl']) {
    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      testWidgets('$language outcome fits $size at 200%', (tester) async {
        _size(tester, size);
        var exits = 0;
        await tester.pumpWidget(
          _app(
            _overlay(onExit: () => exits++),
            language: language,
            size: size,
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final action = find.byKey(const ValueKey('outcome-return-menu'));
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        expect(exits, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final (winner, actor, title) in [
    ('player-1', 'player-1', 'Victory'),
    ('player-2', 'player-1', 'Defeat'),
    (null, 'player-1', 'Draw'),
    ('player-2', null, 'Game over'),
  ]) {
    testWidgets('presents $title from authoritative winner', (tester) async {
      var exits = 0;
      await tester.pumpWidget(
        _app(_overlay(winner: winner, actor: actor, onExit: () => exits++)),
      );
      await tester.pumpAndSettle();
      expect(find.text(title.toUpperCase()), findsOneWidget);
      expect(find.textContaining('player-'), findsNothing);
      expect(find.text('Aleksandra'), findsOneWidget);
      expect(find.text('Tomasz'), findsOneWidget);
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey(('outcome-score', 'player-2'))),
            )
            .dy,
        lessThan(
          tester
              .getTopLeft(
                find.byKey(const ValueKey(('outcome-score', 'player-1'))),
              )
              .dy,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(exits, 1);
    });
  }

  testWidgets('never presents own cultural counts as a rival victory', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_overlay(condition: GameOutcomeConditionView.cultural)),
    );
    expect(find.text('Great Heritage Exhibition'), findsOneWidget);
    expect(
      find.text('Tomasz completed the Great Heritage Exhibition.'),
      findsOneWidget,
    );
    expect(find.text('5/6'), findsNothing);
    expect(find.text('4/5 turns'), findsNothing);
    await tester.pumpWidget(
      _app(
        _overlay(
          condition: GameOutcomeConditionView.cultural,
          winner: 'player-1',
        ),
      ),
    );
    expect(find.text('5/6'), findsOneWidget);
    expect(find.text('4/5 turns'), findsOneWidget);
  });

  testWidgets('shows public domination counts without evaluating victory', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_overlay(condition: GameOutcomeConditionView.domination)),
    );
    expect(find.text('DEFEAT'), findsOneWidget);
    expect(find.text('57/100 · 57%'), findsOneWidget);
    expect(find.text('3/5 turns'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(
      tester
          .widgetList<FractionallySizedBox>(
            find.descendant(
              of: find.byKey(const ValueKey('terminal-outcome')),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .map((bar) => bar.widthFactor),
      orderedEquals([0.57, 0.6, 0.6]),
    );
  });
}

void _size(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(
  Widget child, {
  String language = 'en',
  Size size = const Size(800, 600),
  double scale = 1,
}) => LocalizedTestApp(
  locale: Locale(language),
  theme: AonwTheme.dark,
  home: MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
    child: Scaffold(body: child),
  ),
);

Widget _overlay({
  String? winner = 'player-2',
  String? actor = 'player-1',
  GameOutcomeConditionView condition = GameOutcomeConditionView.score,
  VoidCallback? onExit,
  Map<String, int> scores = const {'player-1': 120, 'player-2': 420},
}) => MatchOutcomeOverlay(
  outcome: GameOutcomeView(
    condition: condition,
    winnerPlayerId: winner,
    scoreByPlayerId: scores,
  ),
  actorPlayerId: actor,
  turnNumber: 100,
  playerColors: const {'player-1': 0xff3d5a80, 'player-2': 0xffee6c4d},
  playerNames: const {'player-1': 'Aleksandra', 'player-2': 'Tomasz'},
  progress: _progress,
  onReturnToMenu: onExit ?? () {},
);

final _progress = PlayerVictoryView(
  guidance: VictoryGuidanceView.empty,
  status: VictoryStatusView.empty,
  conquestEnabled: true,
  dominationEnabled: true,
  dominationRequiredControlPercent: 60,
  dominationRequiredHoldTurns: 5,
  culturalEnabled: true,
  culturalRequiredArtifacts: 6,
  culturalRequiredHoldTurns: 5,
  scoreFallbackEnabled: true,
  turnLimit: 100,
  remainingTurns: 0,
  scoreByPlayerId: const {},
  domination: const [
    DominationVictoryProgressView(
      playerId: 'player-2',
      controlledPassableHexes: 57,
      totalPassableHexes: 100,
      missingControlHexes: 3,
      targetProgressPercent: 95,
      holdTurns: 3,
    ),
  ],
  ownCultural: const CulturalVictoryProgressView(
    uniqueStoredArtifacts: 5,
    holdTurns: 4,
  ),
  mapObjectives: const [],
);
