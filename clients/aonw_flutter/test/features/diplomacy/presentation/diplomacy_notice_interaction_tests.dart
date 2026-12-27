part of 'diplomacy_notice_test.dart';

void diplomacyNoticeInteractionTests() {
  test(
    'each localized country, proposal and dispatch has archival copy',
    () async {
      for (final locale in AonwLocalizations.supportedLocales) {
        final text = await AonwLocalizations.delegate.load(locale);
        for (final country in MatchParticipantCountryView.values) {
          expect(text.diplomacyEncounterLeader(country.name), isNotEmpty);
        }
        for (final kind in DiplomaticProposalKindView.values) {
          expect(text.diplomacyProposalOffer(kind.name), isNotEmpty);
          expect(text.diplomacyReplyEffect(kind.name), isNotEmpty);
        }
        for (final key in [
          'decline',
          'withdrawal',
          'later',
          for (final reply in DiplomaticMessageResponseView.values) reply.name,
        ]) {
          expect(text.diplomacyReplyEffect(key), isNotEmpty);
        }
        for (final topic in DiplomaticMessageTopicView.values) {
          expect(text.diplomacyDispatchBody(topic.name), isNotEmpty);
        }
      }
    },
  );

  const close = ValueKey('dismiss-diplomacy-notice');
  const hide = ValueKey('hide-diplomatic-encounters');

  testWidgets('contact preference is local to this recipient in this game', (
    tester,
  ) async {
    final session = Object();
    final actions = <DiplomacyActionView>[];
    Widget contact(Object game, String actor) => _app(
      session: game,
      actor: actor,
      events: [
        DiplomaticContactMetView((
          key: 'met:$actor',
          observedTurn: 7,
          counterpartPlayerId: actor == 'player-1' ? 'player-2' : 'player-1',
        )),
      ],
      diplomacy: const DiplomacyView.empty(),
      onAction: actions.add,
    );
    await tester.pumpWidget(contact(session, 'player-1'));
    await tester.pumpAndSettle();
    expect(find.text('Germany'), findsOneWidget);
    expect(find.text('Otto von Bismarck - Aleksandra'), findsOneWidget);
    await tester.tap(find.byKey(hide));
    await tester.pump();
    await tester.tap(find.byKey(close));
    await tester.pumpAndSettle();

    // Ordinary news and requests remain available.
    await tester.pumpWidget(_app(session: session, events: _facts));
    await tester.pumpAndSettle();
    expect(find.text('Proposal rejected'), findsOneWidget);
    expect(find.byKey(hide), findsNothing);
    await tester.pumpWidget(_app(session: session));
    await tester.pumpAndSettle();
    expect(find.text('New proposal'), findsOneWidget);

    await tester.pumpWidget(contact(session, 'player-2'));
    await tester.pumpAndSettle();
    expect(find.text('Poland'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byKey(hide)).value, isFalse);
    await tester.pumpWidget(contact(session, 'player-1'));
    await tester.pumpAndSettle();
    expect(find.byKey(hide), findsNothing);
    await tester.pumpWidget(contact(Object(), 'player-1'));
    await tester.pumpAndSettle();
    expect(find.byKey(hide), findsOneWidget);
    expect(actions, isEmpty);
  });

  testWidgets('handoff interrupts a fade without dismissing another request', (
    tester,
  ) async {
    final session = Object();
    await tester.pumpWidget(_app(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(find.text('New proposal'), findsOneWidget);
    await tester.pumpWidget(_app(session: session, blocked: true));
    expect(find.text('New proposal'), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpWidget(_app(session: session, reducedMotion: true));
    expect(find.text('New proposal'), findsOneWidget);
    await tester.tap(find.byKey(close));
    await tester.pump();
    expect(find.text('New dispatch'), findsOneWidget);
  });

  testWidgets('only passive news can be dismissed outside the frame', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(
      _app(session: Object(), events: [_facts.first], onAction: actions.add),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(9, 9));
    await tester.pumpAndSettle();
    expect(find.text('New proposal'), findsOneWidget);
    await tester.tapAt(const Offset(9, 9));
    await tester.pumpAndSettle();
    expect(find.text('New proposal'), findsOneWidget);
    expect(actions, isEmpty);
    await tester.tap(
      find.byKey(const ValueKey(('reject-proposal', 'proposal-1'))),
    );
    final answer = actions.single as RespondDiplomaticProposalActionView;
    expect(answer.proposalId, 'proposal-1');
    expect(answer.accepted, isFalse);
  });

  testWidgets('dispatch golden and all four responses keep the message ID', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(session: Object(), onAction: actions.add));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(close));
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('notice-golden')),
      matchesGoldenFile('goldens/diplomacy_notice_message.png'),
    );
    for (final response in DiplomaticMessageResponseView.values) {
      final button = find.byKey(
        ValueKey(('respond-message', 'message-1', response.name)),
      );
      await tester.tap(button);
      final reply = actions.single as RespondDiplomaticMessageActionView;
      expect(reply.messageId, 'message-1');
      expect(reply.response, response);
      actions.clear();
    }
  });

  testWidgets('long dispatch replies remain reachable in landscape at 200%', (
    tester,
  ) async {
    _size(tester, const Size(640, 320));
    final actions = <DiplomacyActionView>[];
    for (final locale in ['de', 'pl', 'en', 'fr', 'nl', 'es']) {
      await tester.pumpWidget(
        _app(
          session: Object(),
          onAction: actions.add,
          locale: locale,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      final button = find.byKey(
        const ValueKey(('respond-message', 'message-1', 'aggressive')),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      final reply = actions.single as RespondDiplomaticMessageActionView;
      expect(reply.response, DiplomaticMessageResponseView.aggressive);
      expect(tester.takeException(), isNull);
      actions.clear();
    }
  });
}
