import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_host.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import 'activity_notification_fixture.dart';

part 'activity_notification_group_cases.dart';

void main() {
  _groupCases();

  testWidgets(
    'shows concrete history facts, expires, and deduplicates reconnect',
    (tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.screen());
      expect(h.reads, 0);
      await h.advance(tester, 11);
      expect(find.text('Building completed'), findsOneWidget);
      expect(find.text('Nova Cracovia · Granary'), findsOneWidget);
      expect(find.textContaining('city-private-id'), findsNothing);
      expect(h.reads, 1);
      await tester.pump(const Duration(seconds: 3));
      expect(_notice, findsNothing);
      await h.advance(tester, 12);
      expect(h.reads, 2);
      expect(_notice, findsNothing);
      await tester.pumpWidget(h.screen());
      await tester.pump();
      expect(h.reads, 2);
    },
  );

  testWidgets('hover restarts exposure after interaction ends', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.pump(const Duration(seconds: 1));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_notice));
    await tester.pump(const Duration(seconds: 5));
    expect(_notice, findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 1));
    expect(_notice, findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(_notice, findsNothing);
    await mouse.removePointer();
  });

  testWidgets('keyboard focus pauses expiry without stealing initial focus', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump(const Duration(seconds: 4));
    expect(_notice, findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsNothing);
  });

  testWidgets('hidden hovered notices resume expiry after the pointer leaves', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_notice));
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsOneWidget);

    h.blocked = true;
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    await mouse.moveTo(Offset.zero);
    h.blocked = false;
    await tester.pumpWidget(h.screen());
    await tester.pump();
    expect(_notice, findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsNothing);
    expect(h.reads, 1);
    await mouse.removePointer();
  });

  testWidgets(
    'priority insertion retains hovered card and releases its expiry',
    (tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.screen());
      await h.advance(tester, 11);
      final card = tester.state(_notice);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getTopLeft(_notice) + const Offset(20, 20));
      await tester.pump(const Duration(seconds: 3));
      expect(_notice, findsOneWidget);

      h.entries = [
        notificationEntry(
          2,
          revision: 12,
          kind: TurnActivityKindView.cityDestroyed,
        ),
        notificationEntry(1),
      ];
      await h.advance(tester, 12);
      expect(tester.state(_notice), same(card));
      final important = find.byKey(
        const ValueKey(('activity-notification', 2)),
      );
      expect(
        tester.getTopLeft(important).dy,
        lessThan(tester.getTopLeft(_notice).dy),
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 3));
      expect(_notice, findsNothing);
      expect(important, findsOneWidget);
      await mouse.removePointer();
    },
  );

  testWidgets('mounting in background defers revision reads until resumed', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.pump(const Duration(seconds: 3));
    expect(h.reads, 0);
    expect(_notice, findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(h.reads, 1);
    expect(_notice, findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsNothing);
  });

  testWidgets('important events require dismissal and history opens once', (
    tester,
  ) async {
    final h = _Harness()
      ..entries = [
        notificationEntry(1, kind: TurnActivityKindView.cityDestroyed),
      ];
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    await tester.pump(const Duration(minutes: 1));
    expect(_notice, findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey(('dismiss-activity-notification', 1))),
    );
    await tester.pump();
    expect(_notice, findsNothing);
    h.entries = [notificationEntry(2, revision: 12)];
    await h.advance(tester, 12);
    final history = find.byKey(
      const ValueKey(('activity-notification-history', 2)),
    );
    await tester.ensureVisible(history);
    await tester.tap(history);
    await tester.pump();
    expect(h.historyOpens, 1);
    expect(find.byKey(const ValueKey('activity-notifications')), findsNothing);
  });

  testWidgets('location actions only expose currently revealed coordinates', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    final focus = find.byKey(
      const ValueKey(('activity-notification-focus', 1)),
    );
    await tester.ensureVisible(focus);
    await tester.tap(focus);
    await tester.pump();
    expect(h.locations, [(col: 1, row: 0)]);
    expect(_notice, findsNothing);
    h.entries = [notificationEntry(2, revision: 12)];
    h.player = notificationPlayer(12, revealed: false);
    await tester.pumpWidget(h.screen());
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey(('activity-notification', 2))),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey(('activity-notification-focus', 2))),
      findsNothing,
    );
  });

  testWidgets(
    'blocked UI defers reads and pauses exposure; replay stays silent',
    (tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.screen());
      h.blocked = true;
      await h.advance(tester, 11);
      expect(h.reads, 0);
      h.blocked = false;
      await tester.pumpWidget(h.screen());
      await tester.pumpAndSettle();
      expect(h.reads, 1);
      expect(_notice, findsOneWidget);
      h.blocked = true;
      await tester.pumpWidget(h.screen());
      await tester.pump(const Duration(seconds: 20));
      expect(_notice, findsNothing);
      h.blocked = false;
      await tester.pumpWidget(h.screen());
      expect(_notice, findsOneWidget);
      expect(h.reads, 1);
      h.enabled = false;
      await h.advance(tester, 12);
      expect(_notice, findsNothing);
      expect(h.reads, 1);
    },
  );

  testWidgets('turn banner defers display and expiry without delaying reads', (
    tester,
  ) async {
    final h = _Harness()..deferDisplay = true;
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    expect(h.reads, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(_notice, findsNothing);
    h.deferDisplay = false;
    await tester.pumpWidget(h.screen());
    expect(_notice, findsOneWidget);
    expect(h.reads, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(_notice, findsNothing);
  });

  testWidgets('late responses cannot cross recipient/session boundaries', (
    tester,
  ) async {
    final response = Completer<ActivityHistoryView?>();
    final h = _Harness()..reader = () => response.future;
    await tester.pumpWidget(h.screen());
    await h.advance(tester, 11);
    final previous = h.player;
    h.session = Object();
    h.player = notificationPlayer(12, actor: 'other');
    await tester.pumpWidget(h.screen());
    response.complete(notificationHistory(previous, [notificationEntry(1)]));
    await tester.pumpAndSettle();
    expect(_notice, findsNothing);
    h.reader = () async =>
        notificationHistory(previous, [notificationEntry(1)]);
    h.player = notificationPlayer(13, actor: 'other');
    await tester.pumpWidget(h.screen());
    await tester.pumpAndSettle();
    expect(_notice, findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['pl', 'de']) {
    testWidgets('notification actions stay reachable at 200% $locale text', (
      tester,
    ) async {
      final h = _Harness()
        ..locale = Locale(locale)
        ..textScale = 2;
      await tester.pumpWidget(h.screen());
      await h.advance(tester, 11);
      final history = find.byKey(
        const ValueKey(('activity-notification-history', 1)),
      );
      await tester.ensureVisible(history);
      expect(tester.getSize(history).height, greaterThanOrEqualTo(48));
      await tester.tap(history);
      await tester.pump();
      expect(h.historyOpens, 1);
      expect(tester.takeException(), isNull);
    });
  }
}

final _notice = find.byKey(const ValueKey(('activity-notification', 1)));

final class _Harness {
  Object session = Object();
  PlayerMapView player = notificationPlayer(10);
  List<ActivityEntryView> entries = [notificationEntry(1)];
  Future<ActivityHistoryView?> Function()? reader;
  var reads = 0;
  var historyOpens = 0;
  final locations = <MapHexCoordinate>[];
  var blocked = false;
  var deferDisplay = false;
  var enabled = true;
  var textScale = 1.0;
  Locale locale = const Locale('en');

  Future<void> advance(WidgetTester tester, int revision) async {
    player = notificationPlayer(revision);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
  }

  Widget screen() => LocalizedTestApp(
    locale: locale,
    theme: AonwTheme.dark,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 280,
          height: 240,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: ActivityNotificationHost(
              session: session,
              player: player,
              blocked: blocked,
              deferDisplay: deferDisplay,
              enabled: enabled,
              duration: const Duration(seconds: 2),
              readLatest: () {
                reads++;
                return reader?.call() ??
                    Future.value(notificationHistory(player, entries));
              },
              onHistory: () => historyOpens++,
              onFocus: locations.add,
            ),
          ),
        ),
      ),
    ),
  );
}
