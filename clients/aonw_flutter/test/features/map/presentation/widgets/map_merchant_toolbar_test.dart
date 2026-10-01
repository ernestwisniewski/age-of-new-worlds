import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/presentation/merchant_destination_row.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';

const _route = ValueKey(('merchant-mode', 'tradeRoute'));
const _travel = ValueKey(('merchant-mode', 'travelToCity'));
const _cancel = ValueKey('cancel-merchant-selection');
const _picker = ValueKey('merchant-destination-picker');

void main() {
  testWidgets('idle merchant has two gold entries and no destination icons', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture();
    await fixture.pump(tester);
    for (final key in [_route, _travel]) {
      final entry = tester.widget<AonwToolbarButton>(find.byKey(key));
      expect(entry.onPressed, isNotNull);
      expect(entry.prominent, isTrue);
      expect(entry.selected, isFalse);
      expect(tester.getSize(find.byKey(key)), const Size(48, 48));
    }
    expect(find.byKey(const ValueKey('unit-move-targeting')), findsNothing);
    expect(find.byType(MerchantDestinationRow), findsNothing);
    expect(find.byKey(const ValueKey('cancel-map-decision')), findsNothing);
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(find.byKey(const ValueKey(('unit-action', 'skip'))), findsOneWidget);
    expect(fixture.logistics.commands, isEmpty);
  });

  for (final mode in MerchantSelectionMode.values) {
    testWidgets('primary label follows the local ${mode.name} decision', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture(cityCount: 1);
      await fixture.pump(tester);
      expect(fixture.ready.recipient.turnView.canEndTurn, isTrue);
      expect(fixture.ready.turnAction.pendingWork.view!.actions, isEmpty);
      expect(fixture.controller.hasPrimaryManualDecision, isFalse);
      expect(find.text('KONIEC TURY'), findsOneWidget);

      await fixture.open(tester, mode);
      final intent = fixture.ready.interaction.unitLogistics!.merchantSelection;
      final queries = fixture.session.pendingTurnActionsRevisions.length;
      expect(fixture.controller.hasPrimaryManualDecision, isTrue);
      expect(find.text('AKCJA'), findsOneWidget);
      expect(find.text('KONIEC TURY'), findsNothing);
      expect(find.byKey(const ValueKey('turn-action-menu')), findsNothing);
      final primary = find.byKey(const ValueKey('end-turn'));
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(of: primary, matching: find.byType(Tooltip)).first,
      );
      expect(tooltip.message, startsWith('Wybierz miasto docelowe'));
      await tester.tap(primary);
      await tester.pumpAndSettle();
      expect(
        fixture.ready.interaction.unitLogistics!.merchantSelection,
        same(intent),
      );
      expect(fixture.focused, [fixture.unit.coordinate]);
      expect(fixture.session.endTurnCalls, 0);
      expect(fixture.logistics.commands, isEmpty);
      expect(fixture.session.pendingTurnActionsRevisions.length, queries);

      await tester.tap(find.byKey(_cancel));
      await tester.pumpAndSettle();
      expect(fixture.controller.hasPrimaryManualDecision, isFalse);
      expect(find.text('KONIEC TURY'), findsOneWidget);
      expect(find.text('AKCJA'), findsNothing);
      expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
      expect(tester.takeException(), isNull);
    });
  }

  for (final availability in [
    MerchantActionAvailabilityView.working,
    MerchantActionAvailabilityView.fortified,
    MerchantActionAvailabilityView.merchantNotInCity,
    MerchantActionAvailabilityView.noDestination,
    MerchantActionAvailabilityView.noPath,
    MerchantActionAvailabilityView.matchFinished,
    MerchantActionAvailabilityView.turnPlayerNotActive,
  ]) {
    testWidgets('entry explains native ${availability.name}', (tester) async {
      final fixture = MerchantToolbarFixture(availability: availability);
      await fixture.pump(tester);
      final route = tester.widget<AonwToolbarButton>(find.byKey(_route));
      expect(route.onPressed, isNull);
      expect(route.tooltip, contains(' · '));
      expect(route.tooltip, isNot(contains(availability.name)));
      expect(find.byKey(_picker), findsNothing);
      expect(fixture.logistics.commands, isEmpty);
    });
  }

  testWidgets(
    'no destination query keeps two disabled entries without a picker',
    (tester) async {
      final fixture = MerchantToolbarFixture(
        cityCount: 0,
        availability: MerchantActionAvailabilityView.noDestination,
      );
      await fixture.pump(tester);
      for (final key in [_route, _travel]) {
        expect(
          tester.widget<AonwToolbarButton>(find.byKey(key)).onPressed,
          isNull,
        );
      }
      expect(find.byType(MerchantDestinationRow), findsNothing);
      expect(fixture.logistics.commands, isEmpty);
    },
  );

  testWidgets('read-only inspection shows disabled merchant entries', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture(readOnly: true);
    await fixture.pump(tester);
    for (final key in [_route, _travel]) {
      expect(
        tester.widget<AonwToolbarButton>(find.byKey(key)).onPressed,
        isNull,
      );
    }
    fixture.controller.startMerchantSelection(MerchantSelectionMode.tradeRoute);
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsNothing);
    expect(fixture.logistics.commands, isEmpty);
  });

  for (final mode in MerchantSelectionMode.values) {
    testWidgets('named ${mode.name} dispatches once and keeps cancel pinned', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture(cityCount: 1);
      final semantics = tester.ensureSemantics();
      try {
        fixture.logistics.commandReply =
            Completer<UnitLogisticsCommandResultView>();
        await fixture.pump(tester);
        await fixture.open(tester, mode);
        expect(find.byKey(_picker), findsOneWidget);
        expect(find.byKey(_route), findsNothing);
        expect(find.byKey(_travel), findsNothing);
        final rowFinder = find.byKey(merchantDestinationKey(mode, 'city-0'));
        final row = tester.widget<MerchantDestinationRow>(rowFinder);
        final rowSemantics = find.bySemanticsLabel(
          '${row.name} · ${row.cost} · ${row.eta}',
        );
        expect(rowSemantics, findsOneWidget);
        expect(
          tester
              .getSemantics(rowSemantics)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(row.name, contains('Aleksandria'));
        expect(
          row.cost,
          mode == MerchantSelectionMode.tradeRoute
              ? '3 pkt ruchu'
              : '5 pkt ruchu',
        );
        expect(
          row.eta,
          mode == MerchantSelectionMode.tradeRoute ? '7 tur' : '4 tury',
        );
        final oldClick = row.onPressed!;
        oldClick();
        oldClick();
        await tester.pumpAndSettle();
        expect(fixture.logistics.commands, hasLength(1));
        expect(
          tester
              .getSemantics(rowSemantics)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isFalse,
        );
        final command = fixture.logistics.commands.single;
        expect(command.revision, 0);
        expect(command.action.unitId, fixture.unit.id);
        expect(
          command.action,
          mode == MerchantSelectionMode.tradeRoute
              ? isA<AssignMerchantRouteActionView>()
              : isA<MoveMerchantToCityActionView>(),
        );
        expect(
          tester.widget<MerchantDestinationRow>(rowFinder).onPressed,
          isNull,
        );
        expect(
          tester.widget<AonwToolbarButton>(find.byKey(_cancel)).onPressed,
          isNull,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byKey(_picker), findsOneWidget);
        expect(
          find.byKey(const ValueKey('merchant-logistics-pending')),
          findsOneWidget,
        );
        fixture.logistics.commandReply!.complete(
          const UnitLogisticsCommandResultView.rejected(
            rejectionCode: UnitLogisticsRejectionCodeView.merchantRouteNotFound,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('merchant-logistics-error')),
          findsOneWidget,
        );
        expect(
          tester.widget<MerchantDestinationRow>(rowFinder).onPressed,
          isNull,
        );
        oldClick();
        expect(fixture.logistics.commands, hasLength(1));
        await tester.tap(find.byKey(_cancel));
        await tester.pumpAndSettle();
        expect(find.byKey(_picker), findsNothing);
        expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
        expect(fixture.session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }

  testWidgets('destinations sort by name and disambiguate duplicate names', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture(
      cityCount: 4,
      names: ['Zamość', 'Roma', 'Roma', 'Aleksandria'],
    );
    await fixture.pump(tester);
    await fixture.open(tester);
    final rows = tester
        .widgetList<MerchantDestinationRow>(find.byType(MerchantDestinationRow))
        .toList();
    expect(rows.first.name, 'Aleksandria');
    expect(rows.last.name, 'Zamość');
    expect(rows[1].name, startsWith('Roma · '));
    expect(rows[2].name, startsWith('Roma · '));
    expect(rows[1].name, isNot(rows[2].name));
    expect(find.textContaining('city-'), findsNothing);
    expect(fixture.logistics.commands, isEmpty);
  });

  testWidgets('old entry and row callbacks cannot survive close and reopen', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture(cityCount: 1);
    await fixture.pump(tester);
    await fixture.open(tester);
    final oldRow = tester
        .widget<MerchantDestinationRow>(find.byType(MerchantDestinationRow))
        .onPressed!;
    final oldCancel = tester
        .widget<AonwToolbarButton>(find.byKey(_cancel))
        .onPressed!;
    oldCancel();
    await tester.pumpAndSettle();
    await fixture.open(tester);
    oldRow();
    oldCancel();
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsOneWidget);
    expect(fixture.logistics.commands, isEmpty);
  });

  testWidgets('captured entry cannot reopen selection after session reload', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture(cityCount: 1);
    await fixture.pump(tester);
    final oldStart = tester
        .widget<AonwToolbarButton>(find.byKey(_route))
        .onPressed!;
    await fixture.controller.load();
    fixture.controller.selectUnit(fixture.unit.id);
    await tester.pumpAndSettle();
    oldStart();
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsNothing);
    expect(fixture.logistics.commands, isEmpty);
  });

  testWidgets(
    'captured saved-order cancellation cannot survive session reload',
    (tester) async {
      final fixture = MerchantToolbarFixture(order: MerchantFixtureOrder.route);
      await fixture.pump(tester);
      final oldCancel = tester
          .widget<AonwToolbarButton>(find.byKey(_route))
          .onPressed!;
      await fixture.controller.load();
      fixture.controller.selectUnit(fixture.unit.id);
      await tester.pumpAndSettle();
      oldCancel();
      await tester.pumpAndSettle();
      expect(fixture.session.unitActionCalls, 0);
      expect(fixture.logistics.commands, isEmpty);
    },
  );

  for (final order in [
    MerchantFixtureOrder.route,
    MerchantFixtureOrder.travel,
  ]) {
    testWidgets('saved ${order.name} entry cancels the engine order', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture(order: order);
      await fixture.pump(tester);
      final key = order == MerchantFixtureOrder.route ? _route : _travel;
      final entry = tester.widget<AonwToolbarButton>(find.byKey(key));
      expect(entry.selected, isTrue);
      expect(entry.tooltip, startsWith('Anuluj'));
      expect(
        find.byKey(const ValueKey(('unit-action', 'cancel'))),
        findsNothing,
      );
      if (order == MerchantFixtureOrder.route) {
        expect(find.byKey(_travel), findsNothing);
      }
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(fixture.session.unitActionCalls, 1);
      expect(fixture.session.lastUnitAction, UnitActionKindView.cancel);
      expect(fixture.logistics.commands, isEmpty);
      expect(find.byKey(_picker), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Enter opens and Escape/gamepad Back returns to the entry', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture();
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    )..setAvailable(true);
    addTearDown(navigation.dispose);
    await fixture.pump(tester, navigation: navigation);
    final entryFocus = tester
        .widget<AonwToolbarButton>(find.byKey(_route))
        .focusNode!;
    entryFocus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsNothing);
    expect(entryFocus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(_picker), findsNothing);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(fixture.logistics.commands, isEmpty);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });
}
