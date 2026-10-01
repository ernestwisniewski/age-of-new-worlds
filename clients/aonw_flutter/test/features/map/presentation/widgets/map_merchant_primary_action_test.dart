import 'dart:async';

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/test_map_input_source.dart';
import 'map_merchant_toolbar_fixture.dart';

void main() {
  for (final inputMode in ['pointer', 'keyboard', 'gamepad']) {
    testWidgets('map command retains the merchant using $inputMode', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture(cityCount: 1);
      final game = AonwFlameGame();
      final input = TestMapInputSource();
      addTearDown(input.close);
      await fixture.pump(tester);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: const Locale('pl'),
          theme: AonwTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MapScreen(
              controller: fixture.controller,
              autoLoad: false,
              inputSource: input,
              flameGameFactory: () => game,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(fixture.ready.recipient.turnView.canEndTurn, isTrue);
      expect(fixture.ready.turnAction.pendingWork.view!.actions, isEmpty);
      expect(find.text('KONIEC TURY'), findsOneWidget);

      fixture.controller.startMerchantSelection(
        MerchantSelectionMode.tradeRoute,
      );
      await tester.pumpAndSettle();
      final intent = fixture.ready.interaction.unitLogistics!.merchantSelection;
      expect(find.text('AKCJA'), findsOneWidget);
      expect(find.text('KONIEC TURY'), findsNothing);
      final command = find.byKey(const ValueKey('end-turn'));
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(of: command, matching: find.byType(Tooltip)).first,
      );
      expect(tooltip.message, startsWith('Wybierz miasto docelowe'));
      final queries = fixture.session.pendingTurnActionsRevisions.length;
      game.mapCamera.centerOnHex(fixture.unit.coordinate);
      final merchantCenter = game.mapCamera.debugTransform!.worldCenter;
      game.mapCamera.centerOnHex((col: 6, row: 3));
      expect(game.mapCamera.debugTransform!.worldCenter, isNot(merchantCenter));
      if (inputMode == 'gamepad') {
        await _gamepad(tester, input, const MapGamepadInput(focusNext: true));
        expect(
          game.mapCamera.debugTransform!.worldCenter,
          isNot(merchantCenter),
        );
        expect(fixture.session.pendingTurnActionsRevisions.length, queries);
        expect(
          fixture.ready.interaction.unitLogistics!.merchantSelection,
          same(intent),
        );
      }
      await _primary(tester, input, inputMode, command);
      await tester.pumpAndSettle();
      expect(
        fixture.ready.interaction.unitLogistics!.merchantSelection,
        same(intent),
      );
      expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
      expect(fixture.session.endTurnCalls, 0);
      expect(fixture.logistics.commands, isEmpty);
      expect(fixture.session.pendingTurnActionsRevisions.length, queries);
      expect(game.mapCamera.debugTransform!.worldCenter, merchantCenter);

      fixture.logistics.commandReply =
          Completer<UnitLogisticsCommandResultView>();
      fixture.controller.selectMerchantDestination('city-0', intent: intent!);
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction.unitLogistics!.commandPending, isTrue);
      expect(find.text('AKCJA'), findsOneWidget);
      game.mapCamera.centerOnHex((col: 6, row: 3));
      final farCenter = game.mapCamera.debugTransform!.worldCenter;
      await _primary(tester, input, inputMode, command);
      await tester.pumpAndSettle();
      expect(game.mapCamera.debugTransform!.worldCenter, farCenter);
      expect(fixture.session.endTurnCalls, 0);
      expect(fixture.logistics.commands, hasLength(1));
      expect(fixture.session.pendingTurnActionsRevisions.length, queries);
      fixture.logistics.commandReply!.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.merchantRouteNotFound,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('cancel-merchant-selection')));
      await tester.pumpAndSettle();
      expect(find.text('KONIEC TURY'), findsOneWidget);
      expect(find.text('AKCJA'), findsNothing);
      expect(fixture.controller.hasPrimaryManualDecision, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _primary(
  WidgetTester tester,
  TestMapInputSource input,
  String mode,
  Finder command,
) async {
  switch (mode) {
    case 'keyboard':
      Focus.of(tester.element(command)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    case 'gamepad':
      await _gamepad(tester, input, const MapGamepadInput(primaryAction: true));
    default:
      await tester.tap(command);
  }
}

Future<void> _gamepad(
  WidgetTester tester,
  TestMapInputSource input,
  MapGamepadInput value,
) async {
  input.addContinuous(value);
  await tester.pump(const Duration(milliseconds: 100));
  input.addContinuous(MapGamepadInput.idle);
  await tester.pumpAndSettle();
}
