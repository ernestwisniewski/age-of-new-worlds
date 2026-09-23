import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/objectives/presentation/objective_overlay.dart';
import 'package:aonw_flutter/features/objectives/presentation/victory_guidance_card.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_overlay.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../resources/presentation/resource_test_fixture.dart';

part 'victory_guidance_golden_tests.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('Cinzel')..addFont(
          rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ))
        .load();
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('victory guidance $language fits phone at 200%', (
      tester,
    ) async {
      _size(tester, const Size(390, 844));
      for (final goal in VictoryGoalView.values) {
        await tester.pumpWidget(
          _app(
            language: language,
            scale: 2,
            child: SingleChildScrollView(
              child: VictoryGuidanceCard(
                guidance: VictoryGuidanceView(
                  goal: goal,
                  remaining: 17,
                  threat: _guidance.threat,
                ),
                playerNames: const {'player-2': 'Alexandra von Brandenburg'},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byType(VictoryGuidanceCard)).aonwL10n;
        if (goal != VictoryGoalView.none) {
          expect(
            find.text(l10n.victoryGuidanceGoal(goal.name, 17)),
            findsOneWidget,
          );
        }
        expect(
          find.textContaining('Alexandra von Brandenburg'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
      for (final level in DominationThreatLevelView.values) {
        await tester.pumpWidget(
          _app(
            language: language,
            scale: 2,
            child: SingleChildScrollView(
              child: VictoryGuidanceCard(
                guidance: VictoryGuidanceView(
                  goal: VictoryGoalView.none,
                  remaining: 0,
                  threat: DominationThreatView(
                    playerId: 'private-id',
                    level: level,
                    missingControlHexes: 19,
                    remainingHoldTurns: 2,
                  ),
                ),
                playerNames: const {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byType(VictoryGuidanceCard)).aonwL10n;
        expect(
          find.text(
            l10n.victoryGuidanceThreat(
              level.name,
              l10n.undisclosedParticipant,
              19,
              2,
            ),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('private-id'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  }
  testWidgets('same engine guidance appears in objectives and victory popup', (
    tester,
  ) async {
    _size(tester, const Size(800, 700));
    for (final objectives in [true, false]) {
      var closed = false;
      await tester.pumpWidget(
        _app(
          child: _overlay(objectives: objectives, onClose: () => closed = true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(VictoryGuidanceCard), findsOneWidget);
      expect(
        find.text('Additional distinct artifact types to store: 4.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Break their control within 2 turns.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      if (objectives) {
        await tester.tap(find.byKey(const ValueKey('close-objectives')));
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      expect(closed, isTrue);
    }
  });
  testWidgets('empty guidance creates no visible card', (tester) async {
    await tester.pumpWidget(
      _app(
        child: const VictoryGuidanceCard(
          guidance: VictoryGuidanceView.empty,
          playerNames: {},
        ),
      ),
    );
    expect(find.byKey(const ValueKey('victory-guidance')), findsNothing);
  });
  victoryGuidanceGoldenTests();
}

const _guidance = VictoryGuidanceView(
  goal: VictoryGoalView.collectArtifacts,
  remaining: 4,
  threat: DominationThreatView(
    playerId: 'player-2',
    level: DominationThreatLevelView.holding,
    missingControlHexes: 0,
    remainingHoldTurns: 2,
  ),
);

Widget _overlay({required bool objectives, required VoidCallback onClose}) {
  if (objectives) {
    return ObjectiveOverlay(
      guidance: _guidance,
      objectives: const [],
      progress: const [],
      playerNames: const {'player-2': 'Alexandra'},
      outcome: GameOutcomeView(
        condition: GameOutcomeConditionView.ongoing,
        winnerPlayerId: null,
        scoreByPlayerId: const {},
      ),
      open: true,
      onOpenChanged: (_) => onClose(),
    );
  }
  return ResourceOverlay(
    player: resourcePlayerFixture(
      participants: const [
        MatchParticipantView(
          id: 'player-1',
          name: 'Kazimierz',
          colorValue: 0xffabcdef,
          country: MatchParticipantCountryView.poland,
          kind: MatchParticipantKindView.human,
        ),
        MatchParticipantView(
          id: 'player-2',
          name: 'Alexandra',
          colorValue: 0xfffedcba,
          country: MatchParticipantCountryView.germany,
          kind: MatchParticipantKindView.ai,
        ),
      ],
      victory: resourceVictoryFixture(
        const VictoryStatusView(
          kind: VictoryStatusKindView.culture,
          critical: true,
          leaderPlayerId: 'player-1',
        ),
        guidance: _guidance,
      ),
    ),
    open: ResourcePopup.victory,
    onOpen: (_) {},
    onClose: onClose,
  );
}

Widget _app({
  required Widget child,
  String language = 'en',
  double scale = 1,
}) => LocalizedTestApp(
  locale: Locale(language),
  theme: AonwTheme.dark,
  home: RepaintBoundary(
    key: const ValueKey('guidance-golden'),
    child: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child,
        ),
      ),
    ),
  ),
);

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
