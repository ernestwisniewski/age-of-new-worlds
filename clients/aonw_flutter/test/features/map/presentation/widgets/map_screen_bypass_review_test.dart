import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/bypass_review_fixture.dart';
import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  testWidgets(
    'a restored worker previews the original goal on a phone and confirms once',
    (tester) async {
      final session = await _open(
        tester,
        mobile: true,
        stop: testBypassStop,
        offerOther: true,
      );
      final strings = tester.element(_review).aonwL10n;
      expect(
        find.text(strings.workerBypassStopReason('enemyRange')),
        findsOneWidget,
      );
      expect(find.text(strings.workerBypassStoppedAt(1, 0)), findsOneWidget);
      expect(find.text(strings.turnBypassResume), findsOneWidget);
      expect(
        find.byKey(const ValueKey(('turn-bypass-cancel', 'crew'))),
        findsNothing,
      );
      expect(session.workerCommandCalls, 0);
      await _tap(tester, ('turn-bypass-preview', 'crew'));
      expect(session.workerOptionCalls, 2);
      expect(session.workerCommandCalls, 0);
      await _tap(tester, 'worker-road-confirm');
      expect(session.workerCommandCalls, 1);
      expect(
        (session.lastWorkerAction as BuildRoadActionView).plan!.bypass,
        bypassTarget,
      );
    },
  );

  testWidgets(
    'an unavailable target gives the best alternate bypass and allows backing out',
    (tester) async {
      final session = await _open(
        tester,
        stop: testBypassStop,
        reason: BypassReviewReasonView.onTrack,
        offerOther: true,
      );
      final strings = tester.element(_review).aonwL10n;
      expect(find.text(strings.turnBypassPreview), findsOneWidget);
      expect(
        find.textContaining(strings.workerBypassTarget('Roma', 0, 1)),
        findsOneWidget,
      );
      await _tap(tester, ('turn-bypass-preview', 'crew'));
      expect(find.byKey(const ValueKey('worker-road-confirm')), findsOneWidget);
      await _tap(tester, 'cancel-map-decision');
      expect(session.workerCommandCalls, 0);
      expect(_review, findsNothing);
    },
  );

  testWidgets('a changed path cannot be confirmed after reconnect', (
    tester,
  ) async {
    final session = await _open(tester, stop: testBypassStop, revised: true);
    await _tap(tester, ('turn-bypass-preview', 'crew'));
    expect(find.byKey(const ValueKey('worker-road-confirm')), findsNothing);
    expect(session.workerCommandCalls, 0);
  });

  for (final movement in [0, 9]) {
    testWidgets(
      'no proposal keeps a stopped worker inspectable with $movement movement',
      (tester) async {
        final session = await _open(
          tester,
          stop: testBypassStop,
          movement: movement,
          reason: BypassReviewReasonView.onTrack,
        );
        final strings = tester.element(_review).aonwL10n;
        expect(
          find.text(
            movement == 0
                ? strings.turnBypassNoMoves
                : strings.turnBypassUnavailable,
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey(('turn-bypass-preview', 'crew'))),
          findsNothing,
        );
        expect(session.workerOptionCalls, movement == 0 ? 0 : 1);
        await _tap(tester, ('turn-bypass-worker', 'crew'));
        final screen = tester.widget<MapScreen>(find.byType(MapScreen));
        screen.controller.inspectSelectedUnit('crew');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('unit-bypass-stop')), findsOneWidget);
        expect(
          find.text(strings.workerBypassStopReason('enemyRange')),
          findsOneWidget,
        );
        expect(session.workerCommandCalls, 0);
      },
    );
  }

  testWidgets('a spent crew can preview a better route before confirming', (
    tester,
  ) async {
    final session = await _open(tester);
    final l10n = tester.element(_review).aonwL10n;
    expect(find.text(l10n.workerBypassReason('betterRoute')), findsOneWidget);
    expect(find.textContaining(l10n.workerBypassCurrent), findsOneWidget);
    expect(find.textContaining(l10n.workerBypassAlternative), findsOneWidget);
    expect(session.workerOptionCalls, 1);
    expect(session.workerCommandCalls, 0);
    await _tap(tester, ('turn-bypass-preview', 'crew'));
    expect(session.workerOptionCalls, 2);
    expect(_review, findsNothing);
    expect(session.workerCommandCalls, 0);
    await _tap(tester, 'worker-road-confirm');
    expect(session.workerCommandCalls, 1);
    expect(session.lastWorkerAction, isA<BuildRoadActionView>());
    expect(session.lastWorkerExpectedRevision, 0);
  });

  testWidgets('mobile stop needs confirmation and allows backing out', (
    tester,
  ) async {
    final session = await _open(
      tester,
      reason: BypassReviewReasonView.unneeded,
      mobile: true,
    );
    expect(
      find.byKey(const ValueKey(('turn-bypass-preview', 'crew'))),
      findsNothing,
    );
    await _tap(tester, ('turn-bypass-cancel', 'crew'));
    expect(session.workerCommandCalls, 0);
    await _tap(tester, 'turn-bypass-back');
    expect(_review, findsOneWidget);
    await _tap(tester, ('turn-bypass-cancel', 'crew'));
    expect(session.workerCommandCalls, 0);
    await _tap(tester, 'turn-bypass-confirm-stop');
    expect(_review, findsNothing);
    expect(session.workerCommandCalls, 1);
    expect(session.lastWorkerAction, isA<CancelWorkerJobActionView>());
  });

  testWidgets('keeping an unsafe order does not submit or reopen the review', (
    tester,
  ) async {
    final session = await _open(tester, reason: BypassReviewReasonView.unsafe);
    final l10n = tester.element(_review).aonwL10n;
    expect(find.text(l10n.turnBypassKeep), findsOneWidget);
    await _tap(tester, 'turn-route-close');
    expect(_review, findsNothing);
    expect(session.workerCommandCalls, 0);
    expect(session.workerOptionCalls, 1);
  });

  testWidgets('a revised forecast invalidates the displayed offer', (
    tester,
  ) async {
    final session = await _open(tester, revised: true);
    await _tap(tester, ('turn-bypass-preview', 'crew'));
    expect(_review, findsNothing);
    expect(find.byKey(const ValueKey('worker-road-confirm')), findsNothing);
    expect(session.workerCommandCalls, 0);
    expect(session.workerOptionCalls, 2);
  });

  testWidgets('after a confirmed stop the other worker is reviewed again', (
    tester,
  ) async {
    final session = await _open(tester, twoCrews: true);
    expect(
      find.byKey(const ValueKey(('turn-bypass-worker', 'reserve'))),
      findsOneWidget,
    );
    await _tap(tester, ('turn-bypass-cancel', 'crew'));
    await _tap(tester, 'turn-bypass-confirm-stop');
    expect(session.workerCommandCalls, 1);
    expect(_review, findsOneWidget);
    expect(
      find.byKey(const ValueKey(('turn-bypass-worker', 'crew'))),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey(('turn-bypass-worker', 'reserve'))),
      findsOneWidget,
    );
    expect(
      find.text(
        tester.element(_review).aonwL10n.workerBypassReason('unneeded'),
      ),
      findsOneWidget,
    );
  });
}

final _review = find.byKey(const ValueKey('turn-route-risks'));

Future<void> _tap<T>(WidgetTester tester, T key) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<FakeGameSession> _open(
  WidgetTester tester, {
  BypassReviewReasonView reason = BypassReviewReasonView.betterRoute,
  bool mobile = false,
  bool revised = false,
  bool twoCrews = false,
  BypassStopView? stop,
  int movement = 9,
  bool offerOther = false,
}) async {
  final worker = testBypassWorker(
    stop: stop,
    movementUnits: stop == null ? 0 : movement,
  );
  final reserve = testBypassWorker(id: 'reserve');
  final cities = [
    testCityView(id: 'west', name: 'Roma', center: (col: 2, row: 0)),
  ];
  final session = FakeGameSession.success(
    testMapScene(units: [worker, if (twoCrews) reserve], cities: cities),
    reachableResult: testReachableView(unitId: worker.id),
    unitActionOptionsResult: testUnitActionOptions(
      unitId: worker.id,
      activeOrder: stop != null
          ? null
          : const ActiveUnitOrderView(
              kind: ActiveUnitOrderKindView.workerJob,
              cancelCommand: ActiveUnitOrderCancelCommandView.workerJobCancel,
              cancellationRejectionCode: null,
            ),
    ),
    workerOptionsResult: testBypassOptions(
      reason: reason,
      stopped: stop != null,
      offerOther: offerOther,
    ),
    workerResult: twoCrews
        ? WorkerCommandResultView.accepted(
            player: PlayerMapView.preview(
              actorPlayerId: worker.ownerPlayerId,
              pendingAction: null,
              stamp: testSessionStamp(revision: 1),
              turn: 1,
              cities: cities,
              units: [testBypassWorker(building: false), reserve],
            ),
            automation: null,
          )
        : const WorkerCommandResultView.rejected(
            rejectionCode: WorkerRejectionCodeView.workerRoadUnavailable,
          ),
  );
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(
      session,
      activity: twoCrews ? testWorkerActivity(session) : null,
      workers: revised || twoCrews ? _ReviewOptions(session, revised) : null,
    ),
  );
  addTearDown(controller.dispose);
  await tester.binding.setSurfaceSize(
    mobile ? const Size(360, 640) : const Size(1280, 800),
  );
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final game = AonwFlameGame();
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(mobile ? 'pl' : 'en'),
      home: Scaffold(
        body: MapScreen(
          controller: controller,
          flameGameFactory: () => game,
          onReturnToMenu: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(_review, findsOneWidget);
  return session;
}

final class _ReviewOptions implements WorkerSessionPort {
  _ReviewOptions(this.session, this.revised);
  final bool revised;
  final FakeGameSession session;

  @override
  Future<WorkerOptionsView> workerOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    final options = await session.workerOptions(
      expectedRevision: expectedRevision,
      unitId: unitId,
    );
    if (unitId == 'reserve') {
      return testBypassOptions(
        id: unitId,
        revision: expectedRevision,
        reason: expectedRevision == 0
            ? BypassReviewReasonView.unsafe
            : BypassReviewReasonView.unneeded,
      );
    }
    if (expectedRevision > 0) {
      return WorkerOptionsView(
        stamp: testSessionStamp(revision: expectedRevision),
        unitId: unitId,
        coordinate: options.coordinate,
        improvements: const [],
        canAssign: false,
        canBuildRoad: false,
        automation: null,
      );
    }
    return !revised || session.workerOptionCalls == 1
        ? options
        : testBypassOptions(
            proposedTurns: 4,
            stopped: options.bypassReview == null,
          );
  }

  @override
  Future<WorkerCommandResultView> executeWorkerAction({
    required int expectedRevision,
    required WorkerActionView action,
  }) async {
    final result = await session.executeWorkerAction(
      expectedRevision: expectedRevision,
      action: action,
    );
    if (result.accepted) {
      session.unitActionOptionsResult = testUnitActionOptions(
        unitId: action.unitId,
        stamp: result.player!.stamp,
      );
    }
    return result;
  }
}
