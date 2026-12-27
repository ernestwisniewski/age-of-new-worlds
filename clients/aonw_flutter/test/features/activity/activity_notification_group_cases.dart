part of 'activity_notification_host_test.dart';

void _groupCases() {
  testWidgets('a group closes as one and keeps the important location', (
    tester,
  ) async {
    final h = _Harness()
      ..entries = [
        notificationEntry(5, kind: TurnActivityKindView.cityDestroyed),
        notificationEntry(4, kind: TurnActivityKindView.workerCompletedJob),
        notificationEntry(3, kind: TurnActivityKindView.workerCompletedJob),
        notificationEntry(2, kind: TurnActivityKindView.cityFounded),
        notificationEntry(1),
      ];
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    expect(find.text('New events · 4'), findsOneWidget);
    expect(
      find.text('Worker job completed ×2 · City founded ×1 · +1'),
      findsOneWidget,
    );
    expect(_action('activity-notification-focus', 4), findsNothing);
    final dismiss = _action('dismiss-activity-notification', 4);
    await tester.ensureVisible(dismiss);
    await tester.tap(dismiss);
    await tester.pump();
    await h.advance(tester, 12);
    expect(find.textContaining('New events'), findsNothing);
    expect(h.historyOpens, 0);
    await tester.tap(_action('activity-notification-focus', 5));
    await tester.pump();
    expect(h.locations, [(col: 1, row: 0)]);
  });

  testWidgets('a new event restarts the group timer but a reread does not', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.pump(const Duration(seconds: 1));
    h.entries = [notificationEntry(2, revision: 12), ...h.entries];
    await h.advance(tester, 12);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('New events · 2'), findsOneWidget);
    await h.advance(tester, 13);
    await tester.pump(const Duration(seconds: 1));
    expect(_notice, findsNothing);
    expect(find.textContaining('New events'), findsNothing);
  });

  testWidgets('group updates retain keyboard focus and pause exposure', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus;
    h.entries = [notificationEntry(2, revision: 12), ...h.entries];
    await h.advance(tester, 12);
    await tester.pump(const Duration(seconds: 3));
    expect(FocusManager.instance.primaryFocus, same(focused));
    expect(find.text('Building completed ×2'), findsOneWidget);
    focused?.unfocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsNothing);
  });

  testWidgets('the group waits for a slot before starting its timer', (
    tester,
  ) async {
    final h = _Harness()
      ..entries = [
        notificationEntry(4, kind: TurnActivityKindView.cityDestroyed),
        notificationEntry(3, kind: TurnActivityKindView.unitKilled),
        notificationEntry(2),
        notificationEntry(1),
      ];
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('New events'), findsNothing);
    await tester.tap(_action('dismiss-activity-notification', 4));
    await tester.pump();
    expect(find.text('New events · 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('New events'), findsNothing);
    expect(find.text('Unit defeated'), findsOneWidget);
  });

  testWidgets('player handoff clears the group and its timer at 200%', (
    tester,
  ) async {
    final h = _Harness()
      ..locale = const Locale('pl')
      ..textScale = 2
      ..entries = [notificationEntry(2), notificationEntry(1)];
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    expect(find.text('Nowe wydarzenia · 2'), findsOneWidget);
    h.player = notificationPlayer(12, actor: 'other');
    await tester.pumpWidget(h.screen());
    expect(find.textContaining('Nowe wydarzenia'), findsNothing);
    h.entries = [
      notificationEntry(
        2,
        revision: 13,
        kind: TurnActivityKindView.cityFounded,
      ),
      notificationEntry(
        1,
        revision: 13,
        kind: TurnActivityKindView.cityFounded,
      ),
    ];
    h.player = notificationPlayer(13, actor: 'other');
    await tester.pumpWidget(h.screen());
    await tester.pumpAndSettle();
    expect(find.text('Założono miasto ×2'), findsOneWidget);
    expect(find.textContaining('Nova Cracovia'), findsNothing);
    final history = _action('activity-notification-history', 2);
    await tester.ensureVisible(history);
    expect(tester.getSize(history).height, greaterThanOrEqualTo(48));
    await tester.tap(history);
    await tester.pump();
    expect(h.historyOpens, 1);
    expect(find.byKey(const ValueKey('activity-notifications')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Finder _action(String name, int sequence) =>
    find.byKey(ValueKey((name, sequence)));
