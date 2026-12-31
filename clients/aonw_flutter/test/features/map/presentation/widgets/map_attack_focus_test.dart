import 'dart:async';

import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/attack_test_fixture.dart';
import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';
import 'map_attack_toolbar_fixture.dart';

void main() {
  for (final interruption in [
    'none',
    'focus',
    'keyboard',
    'cursor',
    'stamp',
    'lifecycle',
    'route',
  ]) {
    testWidgets(
      'gamepad Cancel preserves delayed Attack focus: $interruption',
      (tester) async {
        late _DelayedSelection session;
        SessionStampView? presentedStamp;
        final fixture = AttackToolbarFixture(
          buildCapabilities: (gameplay) {
            session = _DelayedSelection(gameplay);
            return testGameSessionCapabilities(
              gameplay,
              movement: session,
              unitActions: session,
            );
          },
        );
        final navigation = MapGamepadNavigation(
          onOwnerChanged: () {},
          returnToMap: () {},
        )..setAvailable(true);
        addTearDown(navigation.dispose);
        await fixture.pump(
          tester,
          navigation: navigation,
          projectScene: (scene) => presentedStamp == null
              ? scene
              : scene.withPlayer(
                  targetFeedbackPlayer(scene.player, stamp: presentedStamp),
                ),
        );
        await fixture.preview(tester);
        expect(navigation.hasModal, isTrue);
        expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
        await tester.pumpAndSettle();
        expect(fixture.ready.interaction.attackTargeting, isNull);
        expect(fixture.ready.interaction.movementPending, isTrue);
        final attack = find.byKey(const ValueKey('unit-attack-targeting'));
        final attackFocus = tester.widget<AonwToolbarButton>(attack).focusNode!;
        expect(attackFocus.hasFocus, isFalse);
        session.reachableReply.complete(testReachableView());
        await tester.pumpAndSettle();
        expect(session.optionsCalls, 2);
        expect(fixture.controller.canStartAttackTargeting, isFalse);
        expect(attackFocus.hasFocus, isFalse);
        if (interruption == 'focus') {
          final inspection = find.descendant(
            of: find.byKey(const ValueKey('inspect-selection')),
            matching: find.byType(AonwToolbarIcon),
          );
          Focus.of(tester.element(inspection)).requestFocus();
          await tester.pumpAndSettle();
        } else if (interruption == 'keyboard') {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        } else if (interruption == 'cursor') {
          fixture.controller.hover((col: 2, row: 0));
          await tester.pumpAndSettle();
        } else if (interruption == 'stamp') {
          presentedStamp = testSessionStamp(revision: 1);
        } else if (interruption == 'lifecycle' || interruption == 'route') {
          final previousFocus = FocusManager.instance.primaryFocus!;
          expect(previousFocus.hasFocus, isTrue);
          await _suspendWithoutChangingFocus(tester, interruption, attack);
          expect(FocusManager.instance.primaryFocus, previousFocus);
          expect(previousFocus.hasFocus, isTrue);
        }
        final focusBeforeCompletion = FocusManager.instance.primaryFocus;
        session.optionsReply.complete(attackTestOptions());
        await tester.pumpAndSettle();
        expect(fixture.controller.canStartAttackTargeting, isTrue);
        expect(attackFocus.hasFocus, interruption == 'none');
        if (interruption != 'none') {
          expect(FocusManager.instance.primaryFocus, focusBeforeCompletion);
        }
        expect(fixture.session.combatAttackCalls, 0);
        expect(fixture.session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}

Future<void> _suspendWithoutChangingFocus(
  WidgetTester tester,
  String interruption,
  Finder attack,
) async {
  if (interruption == 'lifecycle') {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    return;
  }
  final navigator = Navigator.of(tester.element(attack));
  unawaited(
    navigator.push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        requestFocus: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const SizedBox.expand(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  navigator.pop();
  await tester.pumpAndSettle();
}

final class _DelayedSelection
    implements MovementSessionPort, UnitActionSessionPort {
  _DelayedSelection(this.gameplay);

  final FakeGameSession gameplay;
  final reachableReply = Completer<ReachableView>();
  final optionsReply = Completer<UnitActionOptionsView>();
  var reachableCalls = 0;
  var optionsCalls = 0;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) {
    reachableCalls += 1;
    return reachableCalls == 1
        ? gameplay.reachable(expectedRevision: expectedRevision, unitId: unitId)
        : reachableReply.future;
  }

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    optionsCalls += 1;
    return optionsCalls == 1
        ? gameplay.unitActionOptions(
            expectedRevision: expectedRevision,
            unitId: unitId,
          )
        : optionsReply.future;
  }

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) => gameplay.routePlan(
    expectedRevision: expectedRevision,
    unitId: unitId,
    target: target,
  );

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) => gameplay.moveUnit(
    expectedRevision: expectedRevision,
    unitId: unitId,
    target: target,
    returnToSupply: returnToSupply,
  );

  @override
  Future<UnitActionResultView> executeUnitAction({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
  }) => gameplay.executeUnitAction(
    expectedRevision: expectedRevision,
    unitId: unitId,
    action: action,
  );
}
