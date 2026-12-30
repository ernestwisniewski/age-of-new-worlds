import 'dart:async';

import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/features/turns/application/turn_session_port.dart';
import 'package:aonw_flutter/features/turns/read_model/end_turn_risks.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_command_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/stored_route_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';
import 'map_withdrawal_fixture.dart';

part 'map_turn_route_change_checks.dart';
part 'map_turn_route_overlay_checks.dart';
part 'map_turn_route_pair_checks.dart';
part 'map_turn_route_priority_checks.dart';
part 'map_turn_route_risk_checks.dart';
part 'map_turn_route_timeline_checks.dart';
part 'map_turn_supply_checks.dart';
part 'map_withdrawal_preview_checks.dart';
part 'map_withdrawal_route_checks.dart';

const _stack = (col: 1, row: 1);
const _commander = 'preview-commander';
final _end = find.byKey(const ValueKey('end-turn'));
final _review = find.byKey(const ValueKey('end-turn-withdrawal'));
final _cancel = find.byKey(const ValueKey('end-turn-cancel'));
final _confirm = find.byKey(const ValueKey('end-turn-anyway'));

Finder _unit(String id) => find.byKey(ValueKey(('end-turn-unit', id)));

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

  _turnRouteChangeChecks();
  _turnRouteOverlayChecks();
  _turnRoutePairChecks();
  _turnRoutePriorityChecks();
  _turnRouteRiskChecks();
  _turnRouteTimelineChecks();
  _turnSupplyChecks();
  _withdrawalPreviewChecks();
  _withdrawalRouteChecks();

  testWidgets('only an explicit confirmation submits the current turn', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await tester.tap(_end);
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(_review, findsOneWidget);
    expect(_unit(_commander), findsOneWidget);
    expect(_unit('merchant'), findsOneWidget);
    expect(_unit('foreign'), findsNothing);
    expect(_unit('distant'), findsNothing);
    expect(
      find.descendant(of: _review, matching: find.textContaining('Berlin')),
      findsWidgets,
    );
    expect(h.session.endTurnCalls, 0);
    await tester.tap(_cancel);
    await tester.pumpAndSettle();
    expect(_review, findsNothing);
    expect(h.ready.interaction.selectedUnitId, isNull);
    expect(h.session.endTurnCalls, 0);
    await h.open(tester);
    final submit = tester.widget<AonwButton>(_confirm).onPressed!;
    await tester.tap(_confirm);
    submit();
    await tester.pumpAndSettle();
    expect(_review, findsNothing);
    expect(h.session.endTurnCalls, 1);
    expect(
      h.session.lastEndTurnExpectedRevision,
      h.ready.recipient.stamp.revision,
    );
  });

  testWidgets('the primary action still focuses pending work first', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, pending: true);
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selectedUnitId, _commander);
    expect(h.session.endTurnCalls, 0);
    expect(_review, findsNothing);
  });

  testWidgets('review highlights only reachable exits for the chosen unit', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, pending: true);
    // The commander skipped its order and still has movement left.
    final player = h.ready.recipient;
    h.session.pendingTurnActionsResult = PendingTurnActionsView(
      stamp: player.stamp,
      actorPlayerId: player.actorPlayerId,
      canActivate: true,
      actions: const [],
    );
    await h.open(tester);
    await tester.tap(_unit(_commander));
    await tester.pumpAndSettle();
    final layer = h.game.world.selectionLayer;
    expect(h.ready.interaction.selectedUnitId, _commander);
    expect(
      layer.debugMoveTargets,
      containsAll([(col: 0, row: 1), (col: 1, row: 0)]),
    );
    expect(layer.debugWithdrawalTargets, {(col: 0, row: 1)});

    final hint = find.byKey(const ValueKey('withdrawal-tile-hint'));
    expect(hint, findsOneWidget);
    expect(find.text('Withdrawal tiles · 1'), findsOneWidget);
    final move = find.byKey(const ValueKey('unit-move-targeting'));
    await tester.tap(move);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selectedUnitId, _commander);
    expect(layer.debugWithdrawalTargets, isEmpty);
    expect(hint, findsNothing);
    // Revisit the same unit without issuing a new order.
    await h.open(tester);
    await tester.tap(_unit(_commander));
    await tester.pumpAndSettle();
    expect(layer.debugWithdrawalTargets, {(col: 0, row: 1)});
    expect(hint, findsOneWidget);
    await tester.tap(move);
    await tester.pumpAndSettle();
    expect(layer.debugWithdrawalTargets, isEmpty);
    await tester.tap(move);
    await tester.pumpAndSettle();
    expect(layer.debugWithdrawalTargets, {(col: 0, row: 1)});
    h.controller.select(null);
    await tester.pumpAndSettle();
    expect(layer.debugWithdrawalTargets, isEmpty);
    expect(h.session.unitActionCalls, 0);
    expect(h.session.diplomacyCommandCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('a small viewport keeps the withdrawal legend in unit details', (
    tester,
  ) async {
    final h = await _Harness.mount(
      tester,
      pending: true,
      display: const MediaQueryData(
        size: Size(320, 600),
        textScaler: TextScaler.linear(2),
        disableAnimations: true,
      ),
    );
    h.session.reachableResult = testReachableView(
      tiles: [withdrawalTiles.last],
    );
    h.controller.selectUnit(_commander);
    await tester.pumpAndSettle();
    expect(h.game.world.selectionLayer.debugWithdrawalTargets, isEmpty);
    final legend = find.text('No withdrawal tile this turn');
    expect(legend, findsNothing);
    await tester.tap(find.byKey(const ValueKey('map-selection-summary')));
    await tester.pumpAndSettle();
    expect(legend, findsOneWidget);
    expect(h.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final hidden in [false, true]) {
    testWidgets(
      'no interruption for a ${hidden ? "hidden city" : "later deadline"}',
      (tester) async {
        final h = await _Harness.mount(
          tester,
          due: hidden ? 9 : 11,
          hidden: hidden,
        );
        await tester.tap(_end);
        await tester.pumpAndSettle();
        expect(_review, findsNothing);
        expect(h.session.endTurnCalls, 1);
      },
    );
  }

  for (final gamepad in [false, true]) {
    testWidgets('Space works again after Escape with gamepad=$gamepad', (
      tester,
    ) async {
      final h = await _Harness.mount(tester, due: 7, gamepad: gamepad);
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(_review, findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_review, findsNothing);
        expect(h.session.endTurnCalls, 0);
      }
    });
  }

  testWidgets('gamepad primary and cancel use the same review', (tester) async {
    final h = await _Harness.mount(tester);
    h.input.addContinuous(const MapGamepadInput(primaryAction: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    h.input.addContinuous(MapGamepadInput.idle);
    await tester.pumpAndSettle();
    expect(_review, findsOneWidget);
    h.input.add(MapInputCommand.cancel);
    await tester.pumpAndSettle();
    expect(_review, findsNothing);
    expect(h.session.endTurnCalls, 0);
  });

  for (final (steps, id) in [(1, _commander), (2, 'merchant')]) {
    testWidgets('gamepad Up from Cancel reaches $id in the stack', (
      tester,
    ) async {
      final h = await _Harness.mount(tester);
      await h.open(tester);
      // The gamepad starts at the first unit. Move past both rows to Cancel.
      for (var i = 0; i < 2; i++) {
        h.input.add(MapInputCommand.cursorDown);
        await tester.pumpAndSettle();
      }
      final focus = FocusManager.instance.primaryFocus!.context!;
      expect(
        focus.findAncestorWidgetOfExactType<AonwButton>()?.key,
        const ValueKey('end-turn-cancel'),
      );
      for (var i = 0; i < steps; i++) {
        h.input.add(MapInputCommand.cursorUp);
        await tester.pumpAndSettle();
      }
      h.input.add(MapInputCommand.activate);
      await tester.pumpAndSettle();
      expect(_review, findsNothing);
      expect(h.ready.interaction.selectedUnitId, id);
      expect(h.session.unitActionCalls, 0);
      expect(h.session.endTurnCalls, 0);
    });
  }

  testWidgets('revisiting the selected unit recenters its own marker', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    for (var visit = 0; visit < 2; visit++) {
      h.game.mapCamera.centerOnHex((col: 7, row: 3));
      await h.open(tester);
      await tester.tap(_unit('merchant'));
      await tester.pumpAndSettle();
      expect(_review, findsNothing);
      expect(h.ready.interaction.selectedUnitId, 'merchant');
      final center = h.game.world.unitLayer
          .componentForUnit('merchant')!
          .visualCenter;
      expect(h.game.mapCamera.debugTransform!.worldCenter, (
        x: center.dx,
        y: center.dy,
      ));
      expect(h.session.unitActionCalls, 0);
      expect(h.session.endTurnCalls, 0);
    }
  });

  for (final focus in [false, true]) {
    testWidgets(
      'automatic ending pauses after ${focus ? "visiting a stacked unit" : "cancel"}',
      (tester) async {
        final h = await _Harness.mount(tester, automatic: true);
        expect(_review, findsOneWidget);
        expect(h.session.endTurnCalls, 0);
        h.game.mapCamera.centerOnHex((col: 7, row: 3));
        await tester.tap(focus ? _unit(_commander) : _cancel);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(_review, findsNothing);
        if (focus) {
          expect(h.ready.interaction.selectedUnitId, _commander);
          expect(h.ready.interaction.selected, _stack);
          expect(h.game.world.selectionLayer.debugWithdrawalTargets, isEmpty);
          final marker = h.game.world.unitLayer
              .componentForUnit(_commander)!
              .visualCenter;
          expect(h.game.mapCamera.debugTransform!.worldCenter, (
            x: marker.dx,
            y: marker.dy,
          ));
        }
        expect(h.session.endTurnCalls, 0);
        expect(h.session.unitActionCalls, 0);
        expect(h.session.diplomacyCommandCalls, 0);
        await h.open(tester);
      },
    );
  }

  testWidgets('switching sessions invalidates a review on the same revision', (
    tester,
  ) async {
    final previous = await _Harness.mount(tester);
    await previous.open(tester);
    final stale = tester.widget<AonwButton>(_confirm).onPressed!;
    final current = await _Harness.mount(tester);
    expect(_review, findsNothing);
    expect(previous.session.endTurnCalls, 0);
    expect(current.session.endTurnCalls, 0);
    await current.open(tester);
    stale();
    await tester.pumpAndSettle();
    expect(_review, findsOneWidget);
    expect(current.session.endTurnCalls, 0);
    expect(previous.session.endTurnCalls, 0);
  });
}

final class _Harness {
  _Harness(this.session, this.movement, this.readOnly);

  final FakeGameSession session;
  final MovementSessionPort? movement;
  final bool readOnly;
  final input = TestMapInputSource();
  final game = AonwFlameGame();
  late final capabilities = testGameSessionCapabilities(
    session,
    movement: movement,
  );
  late final controller = MapPresentationController(
    capabilities: readOnly
        ? capabilities.forViewer(map: session)
        : capabilities,
  );
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> open(WidgetTester tester) async {
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(_review, findsOneWidget);
    expect(session.endTurnCalls, 0);
  }

  static Future<_Harness> mount(
    WidgetTester tester, {
    bool automatic = false,
    bool gamepad = true,
    bool pending = false,
    bool hidden = false,
    int due = 9,
    MediaQueryData? display,
    MovementSessionPort? movement,
    FakeGameSession? session,
    bool readOnly = false,
  }) async {
    final h = _Harness(
      session ?? _session(pending, hidden, due),
      movement,
      readOnly,
    );
    addTearDown(h.controller.dispose);
    addTearDown(h.input.close);
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    await settings.update(
      ClientSettings.defaults.copyWith(
        gamepad: ClientGamepadSettings(enabled: gamepad),
        automation: ClientAutomationSettings(
          advanceActions: false,
          endTurn: automatic,
        ),
      ),
    );
    await settings.load();
    final routes = RouteObserver<ModalRoute<void>>();
    final media =
        display ??
        const MediaQueryData(size: Size(1000, 800), disableAnimations: true);
    await tester.binding.setSurfaceSize(media.size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          navigatorObservers: [routes],
          home: MediaQuery(
            data: media,
            child: Scaffold(
              body: MapScreen(
                onReturnToMenu: display == null ? null : () {},
                routeObserver: routes,
                controller: h.controller,
                inputSource: h.input,
                flameGameFactory: () => h.game,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return h;
  }
}

FakeGameSession _session(bool pending, bool hidden, int due) {
  final movement = pending ? 12 : 0;
  final base = testMapScene(
    cols: 10,
    rows: 6,
    units: [
      testVisibleUnit(
        id: 'merchant',
        name: 'Merchant',
        kind: VisibleUnitKind.merchant,
        coordinate: _stack,
        movementUnits: 0,
      ),
      testVisibleUnit(coordinate: _stack, movementUnits: movement),
      testVisibleUnit(
        id: 'foreign',
        ownerPlayerId: 'other',
        coordinate: (col: 2, row: 1),
      ),
      testVisibleUnit(
        id: 'distant',
        coordinate: (col: 7, row: 3),
        movementUnits: 0,
      ),
    ],
  );
  final player = targetFeedbackPlayer(
    promisedWithdrawal(base.player, due: due),
    fog: hidden
        ? MapFogView(
            enabled: true,
            discoveredHexes: const [_stack, (col: 3, row: 1)],
            visibleHexes: const [_stack],
          )
        : null,
  );
  final session = FakeGameSession.success(
    base.withPlayer(player),
    reachableResult: testReachableView(
      availableMovementUnits: movement,
      tiles: movement > 0 ? withdrawalTiles : const [],
    ),
    turnFailure: const TurnSessionException(
      code: 'offline',
      message: 'Unavailable',
    ),
  );
  session.pendingTurnActionsResult = PendingTurnActionsView(
    stamp: player.stamp,
    actorPlayerId: player.actorPlayerId,
    canActivate: true,
    actions: [
      if (pending)
        const PendingUnitTurnActionView(unitId: _commander, coordinate: _stack),
    ],
  );
  return session;
}
