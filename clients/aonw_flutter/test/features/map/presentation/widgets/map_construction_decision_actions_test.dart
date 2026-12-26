import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_host.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import 'map_construction_decision_fixture.dart';

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(1440, 900),
  ]) {
    testWidgets(
      'the settler prioritizes founding and reveals orders at $size',
      (tester) async {
        final fixture = ConstructionDecisionFixture(founding: true);
        addTearDown(fixture.controller.dispose);
        await _pumpScreen(tester, fixture.controller, size, fullHud: true);
        fixture.controller.selectUnit('preview-commander');
        await tester.pumpAndSettle();
        final primary = _key('open-city-founding');
        final more = _key('more-unit-actions');
        final move = _key('unit-move-targeting');
        expect(primary.hitTestable(), findsOneWidget);
        expect(_key('map-order-card'), findsOneWidget);
        if (size.height >= 600) {
          expect(move, findsNothing);
          await tester.tap(more);
          await tester.pumpAndSettle();
          expect(move.hitTestable(), findsOneWidget);
          expect(primary.hitTestable(), findsOneWidget);
          await tester.tap(more);
          await tester.pumpAndSettle();
          expect(move, findsNothing);
        }
        expect(fixture.session.unitActionCalls, 0);
        await tester.tap(primary);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(_key('open-objectives').hitTestable(), findsNothing);
        expect(_key('player-avatar-preview-player'), findsNothing);
        expect(_key('end-turn'), findsNothing);
        expect(_key(fixture.cancelKey).hitTestable(), findsOneWidget);
        expect(_key(fixture.confirmKey), findsOneWidget);
        await _toggleTileList(tester);
        expect(find.byType(CheckboxListTile), findsNWidgets(2));
        expect(_key(fixture.cancelKey).hitTestable(), findsOneWidget);
        expect(fixture.session.cityCommandCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  _expandedOrdersTests();

  testWidgets('founding defers activity cards without resetting the inbox', (
    tester,
  ) async {
    final fixture = ConstructionDecisionFixture(founding: true);
    addTearDown(fixture.controller.dispose);
    await _pumpScreen(
      tester,
      fixture.controller,
      const Size(320, 568),
      fullHud: true,
    );
    fixture.controller.completeTurnPresentation();
    await tester.pump();
    final host = find.byType(ActivityNotificationHost);
    final inbox = tester.state(host);
    expect(tester.widget<ActivityNotificationHost>(host).deferDisplay, isFalse);

    await fixture.open(tester);
    await _toggleTileList(tester);
    expect(tester.widget<ActivityNotificationHost>(host).blocked, isFalse);
    expect(tester.widget<ActivityNotificationHost>(host).deferDisplay, isTrue);
    await tester.tap(_key(fixture.cancelKey));
    await tester.pumpAndSettle();
    expect(tester.state(host), same(inbox));
    expect(tester.widget<ActivityNotificationHost>(host).deferDisplay, isFalse);
    expect(fixture.session.cityCommandCalls, 0);
  });

  testWidgets(
    'a reopened founding preview ignores old toggle, flag and cancel callbacks',
    (tester) async {
      final fixture = ConstructionDecisionFixture(founding: true);
      addTearDown(fixture.controller.dispose);
      await _pumpScreen(tester, fixture.controller, const Size(390, 844));
      await fixture.open(tester);
      expect(_key('open-objectives').hitTestable(), findsNothing);
      expect(_key('open-research').hitTestable(), findsNothing);
      expect(_key('player-avatar-preview-player'), findsNothing);
      final submit = tester
          .widget<ButtonStyleButton>(_key(fixture.confirmKey))
          .onPressed!;
      final cancel = tester
          .widget<ButtonStyleButton>(_key(fixture.cancelKey))
          .onPressed!;
      await _toggleTileList(tester);
      final tile = find.byKey(
        const ValueKey(('founding-tile', (col: 1, row: 0))),
      );
      final toggle = tester.widget<CheckboxListTile>(tile).onChanged!;
      cancel();
      await tester.pumpAndSettle();
      expect(_key('open-objectives').hitTestable(), findsOneWidget);
      expect(_key('open-research').hitTestable(), findsOneWidget);
      await fixture.open(tester);
      final reopened =
          (fixture.controller.state as GameSessionReady).interaction.city!;
      final queries = fixture.session.cityFoundingOptionCalls;
      toggle(false);
      submit();
      cancel();
      await tester.pump();
      expect(fixture.session.cityFoundingOptionCalls, queries);
      expect(
        (fixture.controller.state as GameSessionReady).interaction.city,
        same(reopened),
      );
      expect(fixture.session.cityCommandCalls, 0);
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(667, 375),
  ]) {
    for (final founding in [false, true]) {
      testWidgets(
        '$size ${founding ? 'founding' : 'worker'} fixed decision at 200%',
        (tester) async {
          final fixture = ConstructionDecisionFixture(founding: founding);
          addTearDown(fixture.controller.dispose);
          await _pumpScreen(tester, fixture.controller, size);
          await fixture.open(tester);
          final confirm = _key(fixture.confirmKey);
          final cancel = _key(fixture.cancelKey);
          await _verifyFixedControls(
            tester,
            confirm,
            cancel,
            founding: founding,
          );
          final before = fixture.controller.state as GameSessionReady;
          await tester.tap(cancel);
          await tester.pumpAndSettle();
          final cancelled = fixture.controller.state as GameSessionReady;
          expect(cancelled.recipient, same(before.recipient));
          expect(cancelled.interaction.selectedUnitId, 'preview-commander');
          expect(cancelled.interaction.city?.founderUnitId, isNull);
          expect(cancelled.interaction.worker?.actionsOpen ?? false, isFalse);
          expect(confirm, findsNothing);
          expect(fixture.session.workerCommandCalls, 0);
          expect(fixture.session.cityCommandCalls, 0);

          await fixture.open(tester);
          if (!founding) await _collapse(tester);
          expect(confirm.hitTestable(), findsOneWidget);
          final submit = tester.widget<ButtonStyleButton>(confirm).onPressed!;
          // Two activations in one event turn must share the coordinator's guard.
          submit();
          submit();
          await tester.pump();
          _expectExactCommand(fixture);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

void _expandedOrdersTests() {
  for (final (scale, inset) in [
    (1.0, 24.0),
    (1.2, 24.0),
    (1.5, 24.0),
    (2.0, 24.0),
    (2.0, 58.0),
  ]) {
    testWidgets(
      'a small phone keeps expanded orders above a ${inset}px inset at ${scale}x',
      (tester) async {
        const size = Size(320, 600);
        final unit = testVisibleUnit(
          canOfferCityFounding: true,
          hitPoints: 10,
          maximumHitPoints: 10,
        );
        final scene = testMapScene(units: [unit]);
        final session =
            FakeGameSession.success(scene, reachableResult: testReachableView())
              ..pendingTurnActionsResult = PendingTurnActionsView(
                stamp: scene.player.stamp,
                actorPlayerId: scene.player.actorPlayerId,
                canActivate: true,
                actions: [
                  PendingUnitTurnActionView(
                    unitId: unit.id,
                    coordinate: unit.coordinate,
                  ),
                ],
              );
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(session),
          guideStore: _GuideStore(),
        );
        addTearDown(controller.dispose);
        await _pumpScreen(
          tester,
          controller,
          size,
          fullHud: true,
          textScale: scale,
          bottomInset: inset,
          locale: const Locale('es'),
        );
        controller.selectUnit(unit.id);
        await tester.pumpAndSettle();
        final label = find.descendant(
          of: _key('open-city-founding'),
          matching: find.byType(RichText),
        );
        expect(
          tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
          isFalse,
        );
        if (scale <= 1.2) {
          expect(_key('first-turn-movement-tip'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
        await tester.tap(_key('more-unit-actions'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final move = _key('unit-move-targeting');
        final turn = _key('end-turn');
        expect(move.hitTestable(), findsOneWidget);
        expect(_key('open-city-founding').hitTestable(), findsOneWidget);
        expect(turn.hitTestable(), findsOneWidget);
        expect(_key('turn-action-menu').hitTestable(), findsOneWidget);
        expect(
          tester.getBottomLeft(move).dy,
          lessThanOrEqualTo(tester.getTopLeft(turn).dy),
        );
        expect(
          tester.getBottomLeft(turn).dy,
          lessThanOrEqualTo(size.height - inset),
        );
      },
    );
  }
}

Finder _key(String value) => find.byKey(ValueKey(value));

Future<void> _verifyFixedControls(
  WidgetTester tester,
  Finder confirm,
  Finder cancel, {
  required bool founding,
}) async {
  final scroll = _key('map-selection-scroll');
  expect(confirm, findsOneWidget);
  expect(cancel, findsOneWidget);
  expect(find.descendant(of: scroll, matching: confirm), findsNothing);
  expect(find.descendant(of: scroll, matching: cancel), findsNothing);
  expect(
    find.descendant(of: _key('map-selection-actions'), matching: confirm),
    findsOneWidget,
  );
  expect(confirm.hitTestable(), findsOneWidget);
  expect(cancel.hitTestable(), findsOneWidget);
  final before = tester.getRect(confirm);
  if (founding) {
    expect(_key('toggle-selection-details'), findsNothing);
    expect(find.byType(CheckboxListTile), findsNothing);
    await _toggleTileList(tester);
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
  }
  await tester.drag(scroll, const Offset(0, -240));
  await _finishDetailScroll(tester, scroll);
  expect(tester.getRect(confirm), before);
  if (founding) {
    await _toggleTileList(tester);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(scroll, findsOneWidget);
  } else {
    await _collapse(tester);
    expect(scroll, findsNothing);
  }
  expect(confirm.hitTestable(), findsOneWidget);
  expect(cancel.hitTestable(), findsOneWidget);
}

Future<void> _toggleTileList(WidgetTester tester) async {
  final list = _key('toggle-founding-tiles');
  await tester.ensureVisible(list);
  await tester.pump();
  await tester.tap(list);
  await tester.pump();
}

Future<void> _collapse(WidgetTester tester) async {
  if (_key('map-selection-scroll').evaluate().isNotEmpty) {
    await tester.tap(_key('toggle-selection-details'));
    await tester.pump();
  }
}

Future<void> _finishDetailScroll(WidgetTester tester, Finder scroll) async {
  final position = tester
      .state<ScrollableState>(
        find.descendant(of: scroll, matching: find.byType(Scrollable)).first,
      )
      .position;
  // Founding animates the map indefinitely; only this scroll must become idle.
  await tester.pump();
  for (
    var frame = 0;
    frame < 120 && position.isScrollingNotifier.value;
    frame++
  ) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(position.isScrollingNotifier.value, isFalse);
}

void _expectExactCommand(ConstructionDecisionFixture fixture) {
  final interaction =
      (fixture.controller.state as GameSessionReady).interaction;
  if (fixture.founding) {
    expect(interaction.city!.commandPending, isFalse);
    expect(
      interaction.city!.failure?.rejectionCode,
      CityRejectionCodeView.cityFounderBusy,
    );
    expect(fixture.session.cityCommandCalls, 1);
    expect(fixture.cityCommandRevision, 0);
    final action = fixture.session.lastCityAction as FoundCityActionView;
    expect(action.founderUnitId, 'preview-commander');
    expect(action.controlledHexes, [(col: 1, row: 0)]);
    expect(fixture.session.workerCommandCalls, 0);
  } else {
    expect(interaction.worker!.commandPending, isFalse);
    expect(
      interaction.worker!.failure?.rejectionCode,
      WorkerRejectionCodeView.workerUnavailable,
    );
    expect(fixture.session.workerCommandCalls, 1);
    expect(fixture.session.lastWorkerExpectedRevision, 0);
    final action =
        fixture.session.lastWorkerAction as ConfirmWorkerImprovementActionView;
    expect(action.unitId, 'preview-commander');
    expect(action.improvement, FieldImprovementKind.farm);
    expect(fixture.session.cityCommandCalls, 0);
  }
}

Future<void> _pumpScreen(
  WidgetTester tester,
  MapPresentationController controller,
  Size size, {
  bool fullHud = false,
  double textScale = 2,
  double bottomInset = 0,
  Locale locale = const Locale('en'),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: EdgeInsets.only(bottom: bottomInset),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: MapScreen(
              controller: controller,
              onReturnToMenu: fullHud ? () {} : null,
              onOpenSettings: fullHud ? () {} : null,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _GuideStore implements FirstTurnGuideStore {
  @override
  Future<Map<String, FirstTurnGuideProgress>> load(String sessionKey) async =>
      {};
  @override
  Future<void> save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  ) async {}
}
