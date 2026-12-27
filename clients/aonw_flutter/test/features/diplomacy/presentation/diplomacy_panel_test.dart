import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

void main() {
  for (final sample in [
    ('Gold gift', 'gift:player-2:7'),
    ('Friendship proposal', 'proposal:player-2:friendship:0'),
    ('Truce proposal', 'proposal:player-2:truce:7'),
    ('Message', 'message:player-2:avoidEscalation'),
    ('Resource trade', 'trade:player-2:iron:7:9'),
    ('Resource exchange', 'exchange:player-2:iron:marble:9'),
  ]) {
    testWidgets('composes ${sample.$1} without changing supplied terms', (
      tester,
    ) async {
      final actions = <DiplomacyActionView>[];
      await tester.binding.setSurfaceSize(const Size(900, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: DiplomacyPanel(
              actorPlayerId: 'player-1',
              view: testDiplomacyView(
                status: DiplomaticRelationStatusView.hostile,
              ),
              state: DiplomacyState(tradeOffers: testResourceTradeOffers()),
              onAction: actions.add,
            ),
          ),
        ),
      );
      final action = find.byKey(const ValueKey('diplomacy-action'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text(sample.$1).last);
      await tester.pumpAndSettle();
      for (final field in [('amount', '7'), ('duration', '9')]) {
        final input = find.byKey(ValueKey('diplomacy-${field.$1}'));
        if (input.evaluate().isNotEmpty) {
          await tester.enterText(input, field.$2);
        }
      }
      final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      expect(_terms(actions.single), sample.$2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('viewer can read proposals without sending or accepting', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: DiplomacyPanel(
            readOnly: true,
            actorPlayerId: 'player-1',
            playerNames: const {'player-1': 'Ernest', 'player-2': 'Aleksandra'},
            view: testDiplomacyView(
              status: DiplomaticRelationStatusView.hostile,
            ),
            state: DiplomacyState(tradeOffers: testResourceTradeOffers()),
            onAction: actions.add,
          ),
        ),
      ),
    );
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    final accept = find.byKey(
      const ValueKey(('accept-proposal', 'proposal-1')),
    );
    await tester.ensureVisible(accept);
    expect(accept.hitTestable(), findsOneWidget);
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);
    expect(actions, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows only projected private records and dispatches exact actions',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final actions = <DiplomacyActionView>[];
      await tester.binding.setSurfaceSize(const Size(900, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
              child: DiplomacyPanel(
                actorPlayerId: 'player-1',
                playerNames: const {
                  'player-1': 'Ernest',
                  'player-2': 'Aleksandra',
                },
                view: testDiplomacyView(
                  status: DiplomaticRelationStatusView.hostile,
                ),
                state: DiplomacyState(tradeOffers: testResourceTradeOffers()),
                onAction: actions.add,
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('Aleksandra'), findsWidgets);
      expect(find.textContaining('Avoid escalation'), findsOneWidget);
      await reviewAndConfirmWar(tester, actions, name: 'Aleksandra');
      expect(actions.single, isA<DeclareWarActionView>());
      expect(
        (actions.single as DeclareWarActionView).targetPlayerId,
        'player-2',
      );
      expect(find.textContaining('player-'), findsNothing);
      expect(find.textContaining('proposal-'), findsNothing);
      expect(find.textContaining('trade-'), findsNothing);

      final accept = find.byKey(
        const ValueKey(('accept-proposal', 'proposal-1')),
      );
      await tester.scrollUntilVisible(accept, 180);
      await tester.tap(accept);
      expect(actions.last, isA<RespondDiplomaticProposalActionView>());
      expect(
        (actions.last as RespondDiplomaticProposalActionView).accepted,
        isTrue,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey(('resource-trade-agreement', 'trade-1'))),
        180,
      );
      expect(find.text('Marble'), findsOneWidget);
      expect(find.textContaining('trade-'), findsNothing);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
}

String _terms(DiplomacyActionView action) => switch (action) {
  SendGoldGiftActionView(:final targetPlayerId, :final amount) =>
    'gift:$targetPlayerId:$amount',
  SendDiplomaticProposalActionView(
    :final targetPlayerId,
    :final kind,
    :final goldPayment,
  ) =>
    'proposal:$targetPlayerId:${kind.name}:$goldPayment',
  SendDiplomaticMessageActionView(:final targetPlayerId, :final topic) =>
    'message:$targetPlayerId:${topic.name}',
  OpenResourceTradeActionView(
    :final targetPlayerId,
    :final resource,
    :final goldPerTurn,
    :final durationTurns,
  ) =>
    'trade:$targetPlayerId:${resource.name}:$goldPerTurn:$durationTurns',
  OpenResourceExchangeActionView(
    :final targetPlayerId,
    :final offeredResource,
    :final requestedResource,
    :final durationTurns,
  ) =>
    'exchange:$targetPlayerId:${offeredResource.name}:${requestedResource.name}:$durationTurns',
  _ => throw StateError('Unexpected command'),
};
