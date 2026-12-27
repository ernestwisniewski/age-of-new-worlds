part of 'diplomacy_notice_test.dart';

void diplomacyNoticeDecisionTests() {
  const accept = ValueKey(('accept-proposal', 'proposal-1'));
  const close = ValueKey('dismiss-diplomacy-notice');
  const minimize = ValueKey('minimize-diplomacy-notice');
  const restore = ValueKey('restore-diplomacy-notice');

  testWidgets(
    'a restored proposal shows the new deadline, status and payment direction',
    (tester) async {
      final session = Object();
      final actions = <DiplomacyActionView>[];
      Widget app(int turn) =>
          _app(session: session, turn: turn, onAction: actions.add);
      await tester.pumpWidget(app(5));
      await tester.pumpAndSettle();
      expect(find.text('Expires on turn 8 (3 turns)'), findsOneWidget);
      expect(find.text('Hostile · Relations: 12'), findsOneWidget);
      expect(find.text('You receive 7 gold if you accept.'), findsOneWidget);
      expect(find.textContaining('You pay'), findsNothing);
      expect(find.textContaining('temporary truce'), findsOneWidget);
      expect(find.textContaining('No gold changes hands'), findsOneWidget);

      await tester.tap(find.byKey(minimize));
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(7));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(restore));
      await tester.pumpAndSettle();
      expect(find.text('Expires on turn 8 (1 turn)'), findsOneWidget);
      expect(find.textContaining('3 turns'), findsNothing);
      final old = tester.widget<FilledButton>(find.byKey(accept)).onPressed!;
      await tester.tap(find.byKey(minimize));
      await tester.pumpAndSettle();
      final reopen = tester
          .widget<FilledButton>(find.byKey(restore))
          .onPressed!;
      await tester.pumpWidget(app(8));
      reopen();
      old();
      await tester.pumpAndSettle();
      expect(find.byKey(restore), findsNothing);
      expect(find.byKey(accept), findsNothing);
      expect(actions, isEmpty);
    },
  );

  testWidgets(
    'changed terms invalidate an old callback and a local dismissal even with the same ID',
    (tester) async {
      final session = Object();
      final actions = <DiplomacyActionView>[];
      Widget app(DiplomacyView view) =>
          _app(session: session, diplomacy: view, onAction: actions.add);
      final original = testDiplomacyView();
      await tester.pumpWidget(app(original));
      await tester.pumpAndSettle();
      final old = tester.widget<FilledButton>(find.byKey(accept)).onPressed!;
      await tester.tap(find.byKey(close));
      await tester.pumpAndSettle();

      await tester.pumpWidget(app(_friendship()));
      await tester.pumpAndSettle();
      expect(find.text('Friendship proposal'), findsOneWidget);
      expect(find.text('No gold payment'), findsOneWidget);
      expect(find.textContaining('Relations become friendly'), findsOneWidget);
      expect(find.textContaining('7 gold'), findsNothing);
      final replaced = tester
          .widget<FilledButton>(find.byKey(accept))
          .onPressed!;
      await tester.pumpWidget(app(original));
      await tester.pumpAndSettle();
      old();
      replaced();
      expect(actions, isEmpty);
      await tester.tap(find.byKey(accept));
      expect(
        (actions.single as RespondDiplomaticProposalActionView).accepted,
        isTrue,
      );
    },
  );

  testWidgets(
    'a previously rendered decision cannot answer after a handoff or a blocked overlay',
    (tester) async {
      final session = Object();
      final actions = <DiplomacyActionView>[];
      for (final next in [
        _app(session: session, actor: 'player-2'),
        _app(session: session, blocked: true),
        _app(session: Object(), onAction: actions.add),
      ]) {
        await tester.pumpWidget(_app(session: session, onAction: actions.add));
        await tester.pumpAndSettle();
        final previous = tester
            .widget<FilledButton>(find.byKey(accept))
            .onPressed!;
        await tester.pumpWidget(next);
        previous();
        await tester.pumpAndSettle();
        expect(actions, isEmpty);
      }
    },
  );

  testWidgets(
    'each tone explains its effect before the reply without claiming an actual delta',
    (tester) async {
      for (final topic in DiplomaticMessageTopicView.values) {
        await tester.pumpWidget(
          _app(session: Object(), diplomacy: _dispatch(topic)),
        );
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byKey(close)).aonwL10n;
        expect(find.textContaining('Relation change:'), findsNothing);
        expect(find.text('Expires on turn 8 (1 turn)'), findsOneWidget);
        for (final response in DiplomaticMessageResponseView.values) {
          final answer = find.byKey(
            ValueKey(('respond-message', 'dispatch', response.name)),
          );
          expect(
            find.descendant(
              of: answer,
              matching: find.text(l10n.diplomacyReplyEffect(response.name)),
            ),
            findsOneWidget,
          );
        }
        final promised = const {
          DiplomaticMessageTopicView.troopsNearCities,
          DiplomaticMessageTopicView.blockedRoutes,
          DiplomaticMessageTopicView.withdrawScouts,
        }.contains(topic);
        expect(
          find.textContaining('more than 2 tiles'),
          promised ? findsOneWidget : findsNothing,
        );
      }
    },
  );

  testWidgets(
    'a withdrawal commitment stays readable with large type on a narrow phone',
    (tester) async {
      _size(tester, const Size(320, 640));
      for (final locale in AonwLocalizations.supportedLocales) {
        await tester.pumpWidget(
          _app(
            locale: locale.languageCode,
            session: Object(),
            scale: 2,
            diplomacy: _dispatch(DiplomaticMessageTopicView.withdrawScouts),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byKey(close)).aonwL10n;
        await tester.ensureVisible(
          find.text(l10n.diplomacyReplyEffect('withdrawal')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(close));
        await tester.pumpAndSettle();
        expect(find.byKey(close).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('withdrawal warning golden', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      _app(
        locale: 'pl',
        session: Object(),
        diplomacy: _dispatch(DiplomaticMessageTopicView.withdrawScouts),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Neutralna'), findsOneWidget);
    expect(find.textContaining('Neutralne ·'), findsOneWidget);
    await expectLater(
      find.byKey(const ValueKey('notice-golden')),
      matchesGoldenFile('goldens/diplomacy_notice_withdrawal.png'),
    );
  });
}

DiplomacyView _friendship() => DiplomacyView(
  relations: testDiplomacyView(
    status: DiplomaticRelationStatusView.neutral,
  ).relations,
  proposals: const [
    DiplomaticProposalView(
      id: 'proposal-1',
      fromPlayerId: 'player-2',
      toPlayerId: 'player-1',
      kind: DiplomaticProposalKindView.friendship,
      createdTurn: 6,
      expiresOnTurn: 10,
      goldPayment: 0,
    ),
  ],
  messages: [],
  resourceTradeAgreements: [],
);

DiplomacyView _dispatch(DiplomaticMessageTopicView topic) => DiplomacyView(
  relations: testDiplomacyView(
    status: DiplomaticRelationStatusView.neutral,
  ).relations,
  proposals: [],
  resourceTradeAgreements: [],
  messages: [
    DiplomaticMessageView(
      id: 'dispatch',
      fromPlayerId: 'player-2',
      toPlayerId: 'player-1',
      topic: topic,
      category: DiplomaticMessageCategoryView.request,
      createdTurn: 4,
      expiresOnTurn: 8,
      response: null,
      awaitingResponse: true,
      respondedTurn: null,
      relationScoreDelta: 0,
      relationScoreAfter: null,
      promiseDueTurn: null,
      promiseBroken: false,
    ),
  ],
);
