part of 'map_automatic_turn_test.dart';

void researchCancellationTests() {
  testWidgets('reading resources preserves the required research decision', (
    tester,
  ) async {
    final h = _Harness(actions: [_research], requiredResearch: true);
    _currentResearchWork(h);
    await h.mount(tester, settle: false);
    await tester.ensureVisible(find.byKey(const ValueKey('resource-gold')));
    await tester.tap(find.byKey(const ValueKey('resource-gold')));
    await tester.pump();
    expect(find.byKey(const ValueKey('resource-details-gold')), findsOneWidget);
    expect(h.session.researchCancellationCalls, 0);
    expect(h.session.researchCommandCalls, 0);
    expect(
      h.ready.recipient.pendingAction,
      isA<PendingResearchSelectionView>(),
    );
    await tester.tap(find.byKey(const ValueKey('close-resource-details')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-research')), findsOneWidget);
    expect(h.session.researchCancellationCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('reading players preserves required research', (tester) async {
    final h = _Harness(actions: [_research], requiredResearch: true);
    _currentResearchWork(h);
    await h.mount(tester, settle: false);
    final actor = h.ready.recipient.actorPlayerId;
    await tester.tap(find.byKey(ValueKey('player-avatar-$actor')));
    await tester.pump();
    expect(find.byKey(ValueKey('player-details-$actor')), findsOneWidget);
    expect(h.session.researchCancellationCalls, 0);
    expect(h.session.researchCommandCalls, 0);
    await tester.tap(find.byKey(const ValueKey('close-player-details')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-research')), findsOneWidget);
    expect(h.session.researchCancellationCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  for (final escape in [false, true]) {
    testWidgets(
      'deferring with ${escape ? 'escape' : 'close'} preserves required research',
      (tester) async {
        final h = _Harness(actions: [_research], requiredResearch: true);
        _currentResearchWork(h);
        await h.mount(tester, settle: false);
        final recipient = h.ready.recipient;
        if (escape) {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        } else {
          await tester.tap(find.byKey(const ValueKey('close-research')));
        }
        await _pumpResearchUi(tester);
        expect(find.byKey(const ValueKey('close-research')), findsNothing);
        expect(
          find.byKey(const ValueKey('map-bottom-dock-layer')),
          findsOneWidget,
        );
        expect(h.ready.interaction.researchFocused, isFalse);
        expect(h.ready.recipient, same(recipient));
        expect(
          h.ready.recipient.pendingAction,
          isA<PendingResearchSelectionView>(),
        );
        await tester.pump(const Duration(seconds: 10));
        expect(find.byKey(const ValueKey('close-research')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('open-research')));
        await _pumpResearchUi(tester);
        expect(
          find.byKey(const ValueKey('research-selection-required')),
          findsOneWidget,
        );
        expect(h.ready.recipient, same(recipient));
        expect(h.session.researchCancellationCalls, 0);
        expect(h.session.researchCommandCalls, 0);
        expect(h.session.endTurnCalls, 0);
      },
    );
  }

  testWidgets(
    'switching to another HUD panel defers required research locally',
    (tester) async {
      final h = _Harness(actions: [_research], requiredResearch: true);
      _currentResearchWork(h);
      await h.mount(tester, settle: false);
      final hudState = tester.state(find.byType(MapHudPanels));
      final recipient = h.ready.recipient;
      await tester.tap(find.byKey(const ValueKey('open-objectives')));
      await _pumpResearchUi(tester);
      expect(tester.state(find.byType(MapHudPanels)), same(hudState));
      expect(find.byKey(const ValueKey('close-objectives')), findsOneWidget);
      expect(find.byKey(const ValueKey('close-research')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('close-objectives')));
      await _pumpResearchUi(tester);
      expect(find.byKey(const ValueKey('close-research')), findsNothing);
      expect(h.ready.recipient, same(recipient));
      expect(h.session.researchCancellationCalls, 0);
      expect(h.session.researchCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );
}

void _currentResearchWork(_Harness h) {
  h.session.pendingTurnActionsResult = null;
  h.session.pendingTurnActionsHandler = (revision) async =>
      PendingTurnActionsView(
        stamp: testSessionStamp(revision: revision),
        actorPlayerId: 'preview-player',
        canActivate: true,
        actions: [_research],
      );
}

Future<void> _pumpResearchUi(WidgetTester tester) async {
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
