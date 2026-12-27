import 'dart:async';

import 'package:aonw_flutter/features/activity/application/activity_session_port.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_host.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';
import 'activity_notification_fixture.dart';
import 'activity_panel_fixture.dart';

void main() {
  final turn = find.byKey(const ValueKey('resource-turn'));
  final popup = find.byKey(const ValueKey('resource-details-turn'));
  final log = find.byKey(const ValueKey('open-turn-history'));
  final close = find.byKey(const ValueKey('close-resource-details'));

  for (final replay in [false, true]) {
    testWidgets(
      'turn counter shares one snapshot with the log, replay=$replay',
      (tester) async {
        final match = await _openMap(tester, replay: replay);
        final data = populatedActivity();
        final selected = match.ready.interaction;
        match.port.onHistory = (_, _, _) async => data.history!;
        match.port.onTimeline = (_) async => data.timeline!;
        expect(match.port.requests, isEmpty);
        await tester.tap(turn);
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
        expect(find.text('TURN 8'), findsOneWidget);
        expect(find.text('Turn 7 recap'), findsOneWidget);
        expect(find.text('Recorded events · 4'), findsOneWidget);
        expect(find.text('Building completed · Nova Cracovia'), findsOneWidget);
        expect(find.textContaining('Royal guard'), findsNothing);
        expect(find.textContaining('Technology discovered'), findsNothing);
        expect(find.text('Turn 5'), findsOneWidget);
        expect(find.text('Combat: 4'), findsOneWidget);
        expect(match.ready.activity?.timeline, isNotNull);
        await tester.tap(log);
        await tester.pumpAndSettle();
        expect(popup, findsNothing);
        expect(
          find.byKey(const ValueKey('completed-turn-summary')),
          findsNothing,
        );
        expect(find.text('Royal guard'), findsOneWidget);
        expect(find.byKey(const ValueKey('close-activity')), findsOneWidget);
        expect(match.port.requests.single.revision, 100);
        expect(match.port.timelineRequests, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(match.ready.activity, isNull);
        expect(match.ready.interaction, same(selected));
        expect(match.session.endTurnCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'large text keeps recap below shortcuts and the log keyboard accessible',
    (tester) async {
      final match = await _openMap(
        tester,
        size: const Size(390, 844),
        scale: 2,
      );
      final data = populatedActivity();
      match.port.onHistory = (_, _, _) async => data.history!;
      match.port.onTimeline = (_) async => data.timeline!;
      await tester.tap(turn);
      await tester.pumpAndSettle();
      final recap = find.byKey(const ValueKey('completed-turn-summary'));
      for (final link in [
        find.byKey(const ValueKey('resource-resources')),
        find.byKey(const ValueKey('resource-victory')),
        log,
      ]) {
        expect(
          tester.getBottomLeft(link).dy,
          lessThan(tester.getTopLeft(recap).dy),
        );
      }
      final title = find.text('Turn 7 recap');
      await tester.ensureVisible(title);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(title), isSemantics(isHeader: true));
      await tester.ensureVisible(log);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('close-activity')), findsOneWidget);
      expect(match.port.requests, hasLength(1));
      expect(match.port.timelineRequests, 1);
      expect(match.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the turn panel pauses the same inbox when the menu moves', (
    tester,
  ) async {
    await _openMap(tester, size: const Size(1024, 768), onReturnToMenu: () {});
    final host = find.byType(ActivityNotificationHost);
    final inbox = tester.state(host);
    expect(tester.widget<ActivityNotificationHost>(host).blocked, isFalse);
    await tester.tap(turn);
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    expect(tester.state(host), same(inbox));
    expect(tester.widget<ActivityNotificationHost>(host).blocked, isTrue);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(tester.state(host), same(inbox));
    expect(tester.widget<ActivityNotificationHost>(host).blocked, isFalse);
  });

  testWidgets(
    'outside taps close history and diplomacy without selecting a hex',
    (tester) async {
      final match = await _openMap(tester, size: const Size(1024, 768));
      match.controller.select((col: 0, row: 0));
      await tester.pumpAndSettle();
      final selected = match.ready.interaction;
      for (final panel in ['activity', 'diplomacy']) {
        await tester.tap(find.byKey(ValueKey('open-$panel')));
        await tester.pumpAndSettle();
        final dismiss = find.byKey(ValueKey('close-$panel'));
        expect(dismiss, findsOneWidget);
        await tester.tapAt(const Offset(160, 360));
        await tester.pumpAndSettle();
        expect(dismiss, findsNothing);
        expect(match.ready.interaction, same(selected));
        expect(match.ready.activity, isNull);
      }
      expect(match.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('changing resource discards a late history response', (
    tester,
  ) async {
    final match = await _openMap(tester);
    final pending = Completer<ActivityHistoryView>();
    match.port.onHistory = (_, _, _) => pending.future;
    await tester.tap(turn);
    await tester.pumpAndSettle();
    expect(match.ready.activity?.loading, isTrue);
    await tester.tap(find.byKey(const ValueKey('resource-science')));
    await tester.pumpAndSettle();
    pending.complete(populatedActivity().history!);
    await tester.pumpAndSettle();
    expect(match.port.timelineRequests, 0);
    expect(match.ready.activity, isNull);
    expect(popup, findsNothing);
    expect(
      find.byKey(const ValueKey('resource-details-science')),
      findsOneWidget,
    );
  });

  testWidgets(
    'short screens keep the heading above the HUD and the close button in reach',
    (tester) async {
      final match = await _openMap(
        tester,
        size: const Size(640, 320),
        scale: 2,
      );
      match.port.onHistory = (_, _, _) async =>
          throw const ActivitySessionException(
            code: 'read_failed',
            message: 'Simulated failure',
          );
      await tester.ensureVisible(turn);
      await tester.pumpAndSettle();
      await tester.tap(turn);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('open-activity')).hitTestable(),
        findsNothing,
      );
      final initial = tester.getRect(close);
      final retry = find.text('Retry');
      await tester.ensureVisible(retry);
      await tester.pumpAndSettle();
      expect(tester.getRect(close), initial);
      match.port.onHistory = null;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(match.port.requests, hasLength(2));
      expect(match.ready.activity?.history?.entries, isEmpty);
      await tester.ensureVisible(log);
      await tester.pumpAndSettle();
      expect(log.hitTestable(), findsOneWidget);
      expect(tester.getRect(close), initial);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(match.ready.activity, isNull);
      expect(popup, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

typedef _Match = ({
  FakeActivitySession port,
  MapPresentationController controller,
  FakeGameSession session,
});

extension on _Match {
  GameSessionReady get ready => controller.state as GameSessionReady;
}

Future<_Match> _openMap(
  WidgetTester tester, {
  bool replay = false,
  VoidCallback? onReturnToMenu,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  final scene = testMapScene().withPlayer(notificationPlayer(100));
  final session = FakeGameSession.success(scene);
  final port = FakeActivitySession(player: scene.player);
  final capabilities = testGameSessionCapabilities(session, activity: port);
  final controller = MapPresentationController(
    capabilities: replay ? capabilities.forViewer(map: session) : capabilities,
  );
  addTearDown(controller.dispose);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MapScreen(
          controller: controller,
          onReturnToMenu: onReturnToMenu,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (port: port, controller: controller, session: session);
}
