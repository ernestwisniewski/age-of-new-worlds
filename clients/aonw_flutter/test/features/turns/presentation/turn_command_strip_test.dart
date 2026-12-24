import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets('pending work takes precedence over permission to end the turn', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(_screen(onPrimary: () => calls++, work: _work()));
    await tester.pumpAndSettle();
    expect(find.text('Select unit'), findsOneWidget);
    expect(find.text('END TURN'), findsNothing);
    expect(find.byKey(const ValueKey('previous-turn-action')), findsNothing);
    expect(find.byKey(const ValueKey('next-turn-action')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('end-turn')));
    expect(calls, 1);
  });

  for (final mode in MatchTurnModeView.values) {
    testWidgets('ready $mode uses one gold command with progress in tooltip', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(_screen(mode: mode, onPrimary: () => calls++));
      await tester.pumpAndSettle();
      final label = mode == MatchTurnModeView.simultaneous
          ? 'SUBMIT TURN'
          : 'END TURN';
      expect(find.text(label), findsOneWidget);
      expect(find.byKey(const ValueKey('turn-progress')), findsNothing);
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(
          of: find.byKey(const ValueKey('end-turn')),
          matching: find.byType(Tooltip),
        ),
      );
      expect(tooltip.message, contains('Ready: 2 of 3'));
      expect(
        tooltip.message,
        contains(mode == MatchTurnModeView.simultaneous ? 'Submit' : 'End'),
      );
      await tester.tap(find.byKey(const ValueKey('end-turn')));
      expect(calls, 1);
      expect(tester.takeException(), isNull);
    });
  }

  for (final block in ['submission', 'ai', 'workLoading']) {
    testWidgets('$block shows waiting and blocks every command', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        _screen(
          onPrimary: () => calls++,
          work: _work(),
          pending: const PendingResearchSelectionView(),
          inFlight: block == 'submission',
          workLoading: block == 'workLoading',
          aiTurn: block == 'ai'
              ? const LocalAiTurnState.running('two')
              : const LocalAiTurnState.idle(),
          onSelect: (_) => calls++,
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('WAITING'), findsOneWidget);
      expect(find.byKey(const ValueKey('turn-action-menu')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('end-turn')));
      expect(calls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('failed work lookup keeps an action instead of ending the turn', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        onPrimary: () {},
        recipient: PlayerMapView.preview(
          actorPlayerId: 'preview-player',
          stamp: testSessionStamp(),
          turn: 8,
          pendingAction: null,
          units: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ACTION'), findsOneWidget);
    expect(find.text('END TURN'), findsNothing);
  });

  testWidgets('completed work pulses remaining actions until activated', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(onPrimary: () {}, work: _work(), reduceMotion: false),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(
      _screen(onPrimary: () {}, workLoading: true, reduceMotion: false),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(
      _screen(
        onPrimary: () {},
        work: _work(actions: const [PendingResearchTurnActionView()]),
        reduceMotion: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.tap(find.byKey(const ValueKey('end-turn')));
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}

PendingTurnActionsView _work({List<PendingTurnActionView>? actions}) =>
    PendingTurnActionsView(
      stamp: testSessionStamp(),
      actorPlayerId: 'preview-player',
      canActivate: true,
      actions:
          actions ??
          const [
            PendingUnitTurnActionView(
              unitId: 'preview-commander',
              coordinate: (col: 0, row: 0),
            ),
            PendingResearchTurnActionView(),
          ],
    );

Widget _screen({
  MatchTurnModeView mode = MatchTurnModeView.simultaneous,
  required VoidCallback onPrimary,
  PendingActionView? pending,
  PendingTurnActionsView? work,
  PlayerMapView? recipient,
  bool inFlight = false,
  bool workLoading = false,
  bool reduceMotion = true,
  ValueChanged<PendingTurnActionView>? onSelect,
  LocalAiTurnState aiTurn = const LocalAiTurnState.idle(),
}) => LocalizedTestApp(
  locale: const Locale('en'),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: Scaffold(
        body: TurnPresentationOverlays(
          turn: RecipientTurnView(
            canEndTurn: true,
            number: 8,
            ownState: RecipientTurnStateView.active,
            ownSubmitted: false,
            requiredSubmissionCount: 3,
            submittedCount: 2,
            pendingAction: pending,
            outcome: GameOutcomeView(
              condition: GameOutcomeConditionView.ongoing,
              winnerPlayerId: null,
              scoreByPlayerId: const {},
            ),
          ),
          turnMode: mode,
          action: TurnActionState(inFlight: inFlight),
          onPrimaryAction: () async => onPrimary(),
          localAiTurn: aiTurn,
          pendingWork: work,
          recipient: recipient,
          workLoading: workLoading,
          onSelectTurnAction: onSelect,
        ),
      ),
    ),
  ),
);
