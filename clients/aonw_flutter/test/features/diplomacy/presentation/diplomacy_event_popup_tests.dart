part of 'diplomacy_notice_test.dart';

void diplomacyEventPopupTests() {
  testWidgets('contact stays in Help and decisions take precedence', (
    tester,
  ) async {
    final session = Object();
    final actions = <DiplomacyActionView>[];
    final dismiss = find.byKey(const ValueKey('dismiss-diplomacy-notice'));
    final background = find.text('Background action');
    Widget app({bool decision = false}) => AonwHudFrame(
      hasMenu: true,
      hasGuide: true,
      hasHintMenu: true,
      child: _app(
        session: session,
        events: [_facts.first],
        diplomacy: decision ? testDiplomacyView() : const DiplomacyView.empty(),
        onAction: actions.add,
      ),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(dismiss, findsNothing);
    expect(background.hitTestable(), findsOneWidget);
    final hints = AonwHudHints.of(tester.element(background));
    expect(hints.single.id, 'diplomacy');
    hints.single.restore();
    await tester.pumpAndSettle();
    expect(dismiss.hitTestable(), findsOneWidget);
    expect(AonwHudHints.hasOpenModal(tester.element(background)), isTrue);
    await tester.tap(find.byKey(const ValueKey('minimize-diplomacy-notice')));
    await tester.pumpAndSettle();
    expect(AonwHudHints.hasOpenModal(tester.element(background)), isFalse);
    await tester.pumpWidget(app(decision: true));
    await tester.pumpAndSettle();
    expect(dismiss.hitTestable(), findsOneWidget);
    expect(AonwHudHints.of(tester.element(background)), isEmpty);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(dismiss, findsNothing);
    expect(AonwHudHints.of(tester.element(background)).single.id, 'diplomacy');
    expect(actions, isEmpty);
  });

  testWidgets(
    'passive facts acknowledge locally and survive repeated observations',
    (tester) async {
      final session = Object();
      final actions = <DiplomacyActionView>[];
      Widget app() => _app(
        session: session,
        events: _facts,
        diplomacy: const DiplomacyView.empty(),
        onAction: actions.add,
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      for (final _ in _facts) {
        expect(find.textContaining('Aleksandra'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('dismiss-diplomacy-notice')),
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
      }
      expect(
        find.byKey(const ValueKey('dismiss-diplomacy-notice')),
        findsNothing,
      );
      expect(actions, isEmpty);
    },
  );
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('passive diplomacy $language phone at 200%', (tester) async {
      _size(tester, const Size(390, 844));
      for (final fact in _facts) {
        await tester.pumpWidget(
          _app(
            session: Object(),
            events: [fact],
            diplomacy: const DiplomacyView.empty(),
            locale: language,
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final close = find.byKey(const ValueKey('dismiss-diplomacy-notice'));
        await tester.ensureVisible(close);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(close, findsNothing);
      }
    });
  }
  for (final sample in [
    ('contact', const Size(390, 844), 'pl', _facts.first),
    ('response', const Size(1024, 768), 'de', _facts[3]),
    ('relation', const Size(1440, 900), 'en', _facts.last),
  ]) {
    testWidgets('passive diplomacy golden ${sample.$1}', (tester) async {
      _size(tester, sample.$2);
      await tester.pumpWidget(
        _app(
          session: Object(),
          events: [sample.$4],
          diplomacy: const DiplomacyView.empty(),
          locale: sample.$3,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('notice-golden')),
        matchesGoldenFile('goldens/diplomacy_event_${sample.$1}.png'),
      );
    });
  }
}

const _facts = <DiplomacyEventView>[
  DiplomaticContactMetView((
    key: 'contact:1:player-2',
    observedTurn: 7,
    counterpartPlayerId: 'player-2',
  )),
  DiplomaticProposalAnsweredView(
    (key: 'event:2:0', observedTurn: 7, counterpartPlayerId: 'player-2'),
    kind: DiplomaticProposalKindView.friendship,
    accepted: false,
  ),
  DiplomaticProposalExpiredView((
    key: 'event:3:0',
    observedTurn: 8,
    counterpartPlayerId: 'player-2',
  ), kind: DiplomaticProposalKindView.truce),
  DiplomaticMessageAnsweredView(
    (key: 'event:4:0', observedTurn: 8, counterpartPlayerId: 'player-2'),
    topic: DiplomaticMessageTopicView.troopsNearCities,
    response: DiplomaticMessageResponseView.conciliatory,
    delta: 17,
    scoreAfter: 92,
    promiseDueTurn: 11,
  ),
  DiplomaticPromiseBrokenView(
    (key: 'event:5:0', observedTurn: 11, counterpartPlayerId: 'player-2'),
    delta: -5,
    scoreAfter: 87,
  ),
  DiplomaticRelationChangedView(
    (key: 'event:6:0', observedTurn: 11, counterpartPlayerId: 'player-2'),
    oldStatus: DiplomaticRelationStatusView.neutral,
    newStatus: DiplomaticRelationStatusView.war,
    reason: DiplomaticRelationChangeReasonView.declarationOfWar,
    expiresOnTurn: null,
  ),
];
