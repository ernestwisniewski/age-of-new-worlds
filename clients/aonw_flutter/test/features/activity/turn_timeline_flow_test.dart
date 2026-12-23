import 'dart:async';

import 'package:aonw_flutter/features/activity/application/activity_session_port.dart';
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
        expect(find.text('Turn 5'), findsOneWidget);
        expect(find.text('Combat: 4'), findsOneWidget);
        expect(match.ready.activity?.timeline, isNotNull);
        await tester.tap(log);
        await tester.pumpAndSettle();
        expect(popup, findsNothing);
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
        child: MapScreen(controller: controller),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (port: port, controller: controller, session: session);
}
