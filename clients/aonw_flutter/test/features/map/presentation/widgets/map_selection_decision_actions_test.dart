import 'dart:async';

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(667, 375)]) {
    for (final combat in [false, true]) {
      testWidgets(
        '$size fixed ${combat ? 'attack' : 'move'} decision at 200%',
        (tester) async {
          final fixture = _fixture(combat: combat);
          await _pumpScreen(tester, fixture, size: size);
          await _selectTarget(tester, fixture.controller);
          final confirm = _key(combat ? 'confirm-combat' : 'confirm-move');
          await _scrollAndCollapse(tester, confirm);
          final before = fixture.controller.state as GameSessionReady;
          await tester.tap(_key('cancel-map-decision'));
          await tester.pumpAndSettle();
          final cancelled = fixture.controller.state as GameSessionReady;
          expect(cancelled.recipient, same(before.recipient));
          expect(cancelled.interaction.selectedUnitId, 'preview-commander');
          expect(cancelled.interaction.route, isNull);
          expect(cancelled.interaction.combat, isNull);
          expect(_key('map-selection-actions'), findsNothing);
          expect(fixture.movement.commands, isEmpty);
          expect(fixture.session.combatAttackCalls, 0);

          await _selectTarget(tester, fixture.controller);
          await _collapse(tester);
          expect(confirm.hitTestable(), findsOneWidget);
          await tester.tap(confirm);
          await tester.pumpAndSettle();
          if (combat) {
            expect(fixture.session.combatAttackCalls, 1);
            final attack = fixture.session.lastCombatAttack!;
            expect(attack.preview.attackerUnitId, 'preview-commander');
            expect(attack.preview.defenderCoordinate, (col: 1, row: 0));
            expect(attack.preview.stamp.revision, 0);
            expect(attack.cityConquestAction, CityConquestActionView.capture);
            expect(fixture.movement.commands, isEmpty);
          } else {
            expect(fixture.movement.commands, [
              (
                revision: 0,
                unit: 'preview-commander',
                target: (col: 1, row: 0),
              ),
            ]);
            expect(fixture.session.combatAttackCalls, 0);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'pending decision disables confirm and cancel without duplicates',
    (tester) async {
      final fixture = _fixture();
      final pending = Completer<MoveUnitResultView>();
      fixture.movement.pending = pending;
      await _pumpScreen(tester, fixture);
      await _selectTarget(tester, fixture.controller);
      await _collapse(tester);
      final confirm = _key('confirm-move');
      final previousConfirm = tester.widget<AonwButton>(confirm).onPressed!;
      await tester.tap(confirm);
      await tester.pump();
      expect(tester.widget<AonwButton>(confirm).onPressed, isNull);
      expect(
        tester.widget<AonwToolbarButton>(_key('cancel-map-decision')).onPressed,
        isNull,
      );
      previousConfirm();
      fixture.controller.cancelInteraction();
      await tester.pump();
      expect(fixture.movement.commands, hasLength(1));
      final ready = fixture.controller.state as GameSessionReady;
      expect(ready.interaction.route?.target, (col: 1, row: 0));
      expect(ready.interaction.selectedUnitId, 'preview-commander');
      pending.complete(_moveRejected);
      await tester.pumpAndSettle();
      expect(tester.widget<AonwButton>(confirm).onPressed, isNull);
      final error = _key('movement-error');
      expect(error, findsOneWidget);
      expect(
        tester.widget<Text>(error).data,
        'That unit is no longer available to move.',
      );
      expect(find.textContaining('Route cost'), findsNothing);
      expect(_key('cancel-map-decision').hitTestable(), findsOneWidget);
      previousConfirm();
      await tester.pumpAndSettle();
      expect(fixture.movement.commands, hasLength(1));

      fixture.controller.select((col: 1, row: 0));
      await tester.pumpAndSettle();
      expect(error, findsNothing);
      expect(fixture.movement.commands, hasLength(1));
      expect(tester.widget<AonwButton>(confirm).onPressed, isNotNull);
      expect(find.textContaining('Route cost'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a press begun for the old destination cannot confirm a new one',
    (tester) async {
      final fixture = _fixture();
      await _pumpScreen(tester, fixture);
      await _selectTarget(tester, fixture.controller);
      await _collapse(tester);
      final confirm = _key('confirm-move');
      final gesture = await tester.startGesture(tester.getCenter(confirm));
      fixture.controller.select((col: 0, row: 1));
      await tester.pumpAndSettle();
      expect(
        (fixture.controller.state as GameSessionReady)
            .interaction
            .route
            ?.target,
        (col: 0, row: 1),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(fixture.movement.commands, isEmpty);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(fixture.movement.commands, [
        (revision: 0, unit: 'preview-commander', target: (col: 0, row: 1)),
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final keyboard in [false, true]) {
    testWidgets(
      'collapsed decision cancels through ${keyboard ? 'Escape' : 'pad'}',
      (tester) async {
        final fixture = _fixture();
        final input = TestMapInputSource();
        addTearDown(input.close);
        await _pumpScreen(tester, fixture, input: input);
        await _selectTarget(tester, fixture.controller);
        await _collapse(tester);
        tester
            .widget<FlameMapViewport>(find.byType(FlameMapViewport))
            .focusNode
            .requestFocus();
        await tester.pump();
        if (keyboard) {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        } else {
          input.add(MapInputCommand.cancel);
        }
        await tester.pumpAndSettle();
        final ready = fixture.controller.state as GameSessionReady;
        expect(ready.interaction.selectedUnitId, 'preview-commander');
        expect(ready.interaction.route, isNull);
        expect(_key('map-selection-actions'), findsNothing);
        expect(fixture.movement.commands, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('collapsed move confirms once through Tab and Enter', (
    tester,
  ) async {
    final fixture = _fixture();
    await _pumpScreen(tester, fixture);
    await _selectTarget(tester, fixture.controller);
    await _collapse(tester);
    tester
        .widget<FlameMapViewport>(find.byType(FlameMapViewport))
        .focusNode
        .requestFocus();
    await tester.pump();
    final confirm = _key('confirm-move');
    for (var step = 0; step < 32 && !_hasFocus(tester, confirm); step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(
      _hasFocus(tester, confirm),
      isTrue,
      reason:
          'Tab must leave the map and reach the fixed confirmation.\n'
          '${FocusManager.instance.rootScope.toStringDeep()}',
    );
    expect(_key('map-selection-scroll'), findsNothing);
    expect(confirm.hitTestable(), findsOneWidget);
    expect(fixture.movement.commands, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(fixture.movement.commands, [
      (revision: 0, unit: 'preview-commander', target: (col: 1, row: 0)),
    ]);
    expect(fixture.session.combatAttackCalls, 0);
    expect(fixture.session.endTurnCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsed move confirms once through pad section navigation', (
    tester,
  ) async {
    final fixture = _fixture();
    final input = TestMapInputSource();
    addTearDown(input.close);
    await _pumpScreen(tester, fixture, input: input);
    await _selectTarget(tester, fixture.controller);
    await _collapse(tester);

    input.addContinuous(const MapGamepadInput(hudFocusNext: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    input.addContinuous(MapGamepadInput.idle);
    await tester.pumpAndSettle();
    final confirm = _key('confirm-move');
    expect(_hasFocus(tester, confirm), isTrue);
    final contextControls = [
      _key('toggle-selection-details'),
      _key('cancel-map-decision'),
      // At 200% the inspection shortcuts occupy their own row.
      find.byKey(const ValueKey(('map-selection-context-token', 0))),
      find.byKey(const ValueKey(('map-selection-context-token', 1))),
    ];
    for (final control in contextControls) {
      input.add(MapInputCommand.cursorRight);
      await tester.pumpAndSettle();
      expect(_hasFocus(tester, control), isTrue);
    }
    for (var step = 0; step < contextControls.length; step++) {
      input.add(MapInputCommand.cursorLeft);
      await tester.pumpAndSettle();
    }
    expect(_hasFocus(tester, confirm), isTrue);
    expect(_key('map-selection-scroll'), findsNothing);
    expect(confirm.hitTestable(), findsOneWidget);
    expect(fixture.movement.commands, isEmpty);

    input.add(MapInputCommand.activate);
    await tester.pumpAndSettle();
    expect(fixture.movement.commands, [
      (revision: 0, unit: 'preview-commander', target: (col: 1, row: 0)),
    ]);
    expect(fixture.session.combatAttackCalls, 0);
    expect(fixture.session.endTurnCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('viewer inspection never presents writable decision controls', (
    tester,
  ) async {
    final fixture = _fixture(readOnly: true);
    await _pumpScreen(tester, fixture);
    await _selectTarget(tester, fixture.controller);
    expect(_key('map-selection-actions'), findsNothing);
    expect(_key('confirm-move'), findsNothing);
    expect(_key('confirm-combat'), findsNothing);
    fixture.controller.confirmMove();
    fixture.controller.confirmCombat();
    await tester.pumpAndSettle();
    expect(fixture.movement.commands, isEmpty);
    expect(fixture.session.combatAttackCalls, 0);
    expect(tester.takeException(), isNull);
  });
}

Finder _key(String value) => find.byKey(ValueKey(value));

bool _hasFocus(WidgetTester tester, Finder control) {
  final target = tester.element(control);
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  if (identical(focused, target)) return true;
  var found = false;
  focused.visitAncestorElements((ancestor) {
    if (identical(ancestor, target)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

Future<void> _scrollAndCollapse(WidgetTester tester, Finder confirm) async {
  final scroll = _key('map-selection-scroll');
  expect(scroll, findsOneWidget);
  expect(scroll.hitTestable(), findsOneWidget);
  expect(find.descendant(of: scroll, matching: confirm), findsNothing);
  expect(
    find.descendant(of: _key('map-selection-actions'), matching: confirm),
    findsOneWidget,
  );
  expect(confirm.hitTestable(), findsOneWidget);
  final before = tester.getRect(confirm);
  await tester.drag(scroll, const Offset(0, -200));
  await tester.pumpAndSettle();
  expect(tester.getRect(confirm), before);
  expect(confirm.hitTestable(), findsOneWidget);
  await _collapse(tester);
  expect(scroll, findsNothing);
  expect(confirm.hitTestable(), findsOneWidget);
  expect(_key('cancel-map-decision').hitTestable(), findsOneWidget);
}

Future<void> _collapse(WidgetTester tester) async {
  if (_key('map-selection-scroll').evaluate().isNotEmpty) {
    await tester.tap(_key('toggle-selection-details'));
    await tester.pumpAndSettle();
  }
}

Future<void> _selectTarget(
  WidgetTester tester,
  MapPresentationController controller,
) async {
  controller.selectUnit('preview-commander');
  await tester.pumpAndSettle();
  controller.select((col: 1, row: 0));
  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  _Fixture fixture, {
  Size size = const Size(390, 844),
  TestMapInputSource? input,
}) async {
  addTearDown(fixture.controller.dispose);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: size,
            textScaler: const TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: MapScreen(controller: fixture.controller, inputSource: input),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

typedef _Fixture = ({
  FakeGameSession session,
  _MovementProbe movement,
  MapPresentationController controller,
});

_Fixture _fixture({bool combat = false, bool readOnly = false}) {
  final session = FakeGameSession.success(
    testMapScene(
      units: [
        testVisibleUnit(),
        if (combat)
          testVisibleUnit(
            id: 'defender',
            ownerPlayerId: 'opponent',
            coordinate: (col: 1, row: 0),
          ),
      ],
    ),
    reachableResult: testReachableView(),
    combatPreviewResult: testCombatPreviewView(),
    combatResult: const CombatCommandResultView.rejected(
      rejectionCode: CombatRejectionCodeView.attackerExhausted,
    ),
  );
  final movement = _MovementProbe();
  final capabilities = testGameSessionCapabilities(session, movement: movement);
  return (
    session: session,
    movement: movement,
    controller: MapPresentationController(
      capabilities: readOnly
          ? capabilities.forViewer(map: session)
          : capabilities,
    ),
  );
}

const _moveRejected = MoveUnitResultView.rejected(
  code: CommandRejectionCodeView.unitUnavailable,
);

final class _MovementProbe implements MovementSessionPort {
  final commands = <({int revision, String unit, MapHexCoordinate target})>[];
  Completer<MoveUnitResultView>? pending;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(unitId: unitId);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async => testRoutePlanView(unitId: unitId, target: target);

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    commands.add((revision: expectedRevision, unit: unitId, target: target));
    final completion = pending;
    if (completion != null) return completion.future;
    return _moveRejected;
  }
}
