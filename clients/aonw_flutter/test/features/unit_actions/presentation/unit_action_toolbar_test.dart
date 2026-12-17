import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/presentation/unit_action_deck.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const _unitId = 'guard-7';
const _cancelOrder = ActiveUnitOrderView(
  kind: ActiveUnitOrderKindView.other,
  cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
  cancellationRejectionCode: null,
);

void main() {
  testWidgets(
    'unknown routine capabilities retain disabled actions without cancel',
    (tester) async {
      await _pumpToolbar(tester);
      expect(_routine(UnitActionKindView.skip), findsOneWidget);
      expect(_routine(UnitActionKindView.fortify), findsOneWidget);
      expect(_routine(UnitActionKindView.cancel), findsNothing);
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).icon,
        AonwToolbarIconData.skipTurn,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).icon,
        AonwToolbarIconData.defense,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).onPressed,
        isNull,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'queried routine capabilities are independent of movement and other actions',
    (tester) async {
      final dispatched = <UnitActionKindView>[];
      await _pumpToolbar(
        tester,
        options: _options(movementUnits: 0, canFortify: true),
        onAction: dispatched.add,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).onPressed,
        isNull,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).onPressed,
        isNotNull,
      );
      await tester.tap(_routine(UnitActionKindView.fortify));
      expect(dispatched, [UnitActionKindView.fortify]);

      await _pumpToolbar(
        tester,
        options: _options(
          canSkip: true,
          fortifyRejectionCode: UnitRoutineActionRejectionCodeView.unitBusy,
        ),
        onAction: dispatched.add,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).onPressed,
        isNotNull,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).onPressed,
        isNull,
      );
      await tester.tap(_routine(UnitActionKindView.skip));
      expect(dispatched, [UnitActionKindView.fortify, UnitActionKindView.skip]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'queried routine blockers explain disabled controls in tooltips',
    (tester) async {
      await _pumpToolbar(
        tester,
        options: _options(
          skipRejectionCode:
              UnitRoutineActionRejectionCodeView.turnPlayerNotActive,
          fortifyRejectionCode: UnitRoutineActionRejectionCodeView.unitBusy,
        ),
      );
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).tooltip,
        'Skip · That unit is no longer available to command.',
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).tooltip,
        'Fortify · That unit is busy and cannot perform this action now.',
      );
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).onPressed,
        isNull,
      );
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a skipped turn keeps its selected icon and independent query actions',
    (tester) async {
      final dispatched = <UnitActionKindView>[];
      await _pumpToolbar(
        tester,
        options: _options(
          canSkip: true,
          canFortify: true,
          canCancel: true,
          hasCancelableOrder: true,
          isTurnSkipped: true,
        ),
        logistics: _logistics(),
        onAction: dispatched.add,
        onLogistics: (_) {},
      );
      expect(find.byType(AonwToolbarButton), findsNWidgets(3));
      expect(_routine(UnitActionKindView.cancel), findsNothing);
      expect(_routine(UnitActionKindView.fortify), findsOneWidget);
      final skip = _routine(UnitActionKindView.skip);
      expect(_button(tester, skip).selected, isTrue);
      expect(_button(tester, skip).icon, AonwToolbarIconData.skipTurn);
      expect(_button(tester, skip).danger, isTrue);
      expect(_button(tester, skip).showLabel, isFalse);
      expect(_button(tester, skip).onPressed, isNotNull);
      await tester.tap(skip);
      expect(dispatched, [UnitActionKindView.cancel]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancel availability and blocker come from the selected query', (
    tester,
  ) async {
    var commands = 0;
    await _pumpToolbar(
      tester,
      options: _options(
        hasCancelableOrder: true,
        activeOrder: const ActiveUnitOrderView(
          kind: ActiveUnitOrderKindView.other,
          cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
          cancellationRejectionCode:
              ActiveUnitOrderCancellationRejectionCodeView.matchFinished,
        ),
        cancelRejectionCode: UnitRoutineActionRejectionCodeView.matchFinished,
      ),
      logistics: _logistics(),
      onAction: (_) => commands++,
    );
    final cancel = _routine(UnitActionKindView.cancel);
    expect(find.byType(AonwToolbarButton), findsOneWidget);
    expect(_button(tester, cancel).onPressed, isNull);
    expect(
      _button(tester, cancel).tooltip,
      'Cancel action · The match has already finished.',
    );
    await tester.tap(cancel);
    expect(commands, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'read-only and either pending command disable all projected controls',
    (tester) async {
      var commands = 0;
      for (final condition in [
        'read-only',
        'routine-pending',
        'logistics-pending',
      ]) {
        for (final hasOrder in [false, true]) {
          await _pumpToolbar(
            tester,
            options: _options(
              canSkip: true,
              canFortify: true,
              canCancel: true,
              hasCancelableOrder: hasOrder,
              activeOrder: hasOrder ? _cancelOrder : null,
            ),
            enabled: condition != 'read-only',
            state: ActionDeckViewState(
              unitId: _unitId,
              inFlightAction: condition == 'routine-pending'
                  ? UnitActionKindView.skip
                  : null,
            ),
            logistics: _logistics().copyWith(
              inFlightAction: condition == 'logistics-pending'
                  ? const AutoExploreActionView(unitId: _unitId)
                  : null,
            ),
            onAction: (_) => commands++,
            onLogistics: (_) => commands++,
          );
          final controls = find.byType(AonwToolbarButton);
          expect(controls, hasOrder ? findsOneWidget : findsNWidgets(3));
          for (final element in controls.evaluate()) {
            final control = element.widget as AonwToolbarButton;
            expect(control.onPressed, isNull, reason: condition);
            await tester.tap(find.byKey(control.key!));
          }
        }
      }
      expect(commands, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ordinary logistics toolbar leaves destinations in the merchant picker',
    (tester) async {
      final routine = <UnitActionKindView>[];
      final logistics = <UnitLogisticsActionView>[];
      await _pumpToolbar(
        tester,
        options: _options(canSkip: true, canFortify: true),
        logistics: _logistics(),
        onAction: routine.add,
        onLogistics: logistics.add,
      );
      expect(find.byTooltip('Assign trade route · Kraków (12)'), findsNothing);
      expect(find.byTooltip('Assign trade route · City (18)'), findsNothing);
      expect(find.byTooltip('Move to city · Kraków (9)'), findsNothing);
      expect(find.byTooltip('Detach troop · Warrior'), findsNothing);
      expect(find.byTooltip('Detach troop · Settler'), findsNothing);
      for (final kind in LogisticsTroopKindView.values) {
        expect(find.byKey(_logisticsKey('detachTroop', kind)), findsNothing);
      }
      for (final key in [
        _logisticsKey('merchantRoute', 'city-1'),
        _logisticsKey('merchantRoute', 'hidden-city'),
        _logisticsKey('merchantTravel', 'city-1'),
      ]) {
        expect(find.byKey(key), findsNothing);
      }
      await tester.tap(find.byKey(_logisticsKey('autoExplore', _unitId)));
      expect(logistics, hasLength(1));
      expect(logistics.single.unitId, _unitId);
      expect(logistics.single, isA<AutoExploreActionView>());
      await tester.tap(_routine(UnitActionKindView.skip));
      await tester.tap(_routine(UnitActionKindView.fortify));
      expect(routine, [UnitActionKindView.skip, UnitActionKindView.fortify]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancel permission alone does not imply an existing cancelable order',
    (tester) async {
      await _pumpToolbar(tester, options: _options(canCancel: true));
      expect(_routine(UnitActionKindView.cancel), findsNothing);
      expect(_routine(UnitActionKindView.skip), findsOneWidget);
      expect(_routine(UnitActionKindView.fortify), findsOneWidget);
      expect(
        _button(tester, _routine(UnitActionKindView.fortify)).selected,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'loading logistics hides previous options while retaining routine capabilities',
    (tester) async {
      await _pumpToolbar(
        tester,
        options: _options(canSkip: true),
        logistics: _logistics().copyWith(loading: true),
      );
      expect(find.byType(AonwToolbarButton), findsNWidgets(2));
      expect(
        _button(tester, _routine(UnitActionKindView.skip)).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refreshing routine options disables previous query permissions',
    (tester) async {
      var commands = 0;
      for (final hasOrder in [false, true]) {
        await _pumpToolbar(
          tester,
          options: _options(
            canSkip: true,
            canFortify: true,
            canCancel: true,
            hasCancelableOrder: hasOrder,
            activeOrder: hasOrder ? _cancelOrder : null,
          ),
          state: const ActionDeckViewState(unitId: _unitId, loading: true),
          logistics: _logistics(),
          onAction: (_) => commands++,
          onLogistics: (_) => commands++,
        );
        final controls = find.byType(AonwToolbarButton);
        expect(controls, hasOrder ? findsOneWidget : findsNWidgets(3));
        for (final element in controls.evaluate()) {
          final control = element.widget as AonwToolbarButton;
          expect(control.onPressed, isNull);
          await tester.tap(find.byKey(control.key!));
        }
      }
      expect(commands, 0);
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _routine(UnitActionKindView action) =>
    find.byKey(ValueKey(('unit-action', action.name)));

ValueKey<(String, String, Object)> _logisticsKey(
  String label,
  Object identity,
) => ValueKey(('unit-logistics', label, identity));

AonwToolbarButton _button(WidgetTester tester, Finder finder) =>
    tester.widget<AonwToolbarButton>(finder);

UnitActionOptionsView _options({
  int movementUnits = 12,
  bool canSkip = false,
  bool canFortify = false,
  bool canCancel = false,
  bool hasCancelableOrder = false,
  bool isTurnSkipped = false,
  ActiveUnitOrderView? activeOrder,
  UnitRoutineActionRejectionCodeView? skipRejectionCode,
  UnitRoutineActionRejectionCodeView? fortifyRejectionCode,
  UnitRoutineActionRejectionCodeView? cancelRejectionCode,
}) => UnitActionOptionsView(
  stamp: testSessionStamp(),
  unitId: _unitId,
  movementUnits: movementUnits,
  maximumMovementUnits: 16,
  movementUnitsPerPoint: 2,
  canSkip: canSkip,
  canFortify: canFortify,
  canCancel: canCancel,
  canHeal: false,
  activeOrders: [?activeOrder],
  hasCancelableOrder: hasCancelableOrder,
  isTurnSkipped: isTurnSkipped,
  skipRejectionCode: skipRejectionCode,
  fortifyRejectionCode: fortifyRejectionCode,
  cancelRejectionCode: cancelRejectionCode,
);

UnitLogisticsState _logistics() => UnitLogisticsState(
  unitId: _unitId,
  options: UnitLogisticsOptionsView(
    movementUnitsPerPoint: 2,
    merchantRouteAvailability: MerchantActionAvailabilityView.available,
    merchantTravelAvailability: MerchantActionAvailabilityView.available,
    stamp: testSessionStamp(),
    unitId: _unitId,
    autoExplore: const AutoExploreOptionView(
      target: (col: 4, row: 1),
      totalCostUnits: 8,
    ),
    merchantRouteDestinations: const [
      MerchantDestinationOptionView(
        estimatedTurns: 3,
        cityId: 'city-1',
        totalCostUnits: 12,
      ),
      MerchantDestinationOptionView(
        estimatedTurns: 3,
        cityId: 'hidden-city',
        totalCostUnits: 18,
      ),
    ],
    merchantTravelDestinations: const [
      MerchantDestinationOptionView(
        estimatedTurns: 3,
        cityId: 'city-1',
        totalCostUnits: 9,
      ),
    ],
    detachments: const [
      DetachmentOptionView(
        troopKind: LogisticsTroopKindView.warrior,
        destination: (col: 0, row: 1),
      ),
      DetachmentOptionView(
        troopKind: LogisticsTroopKindView.settler,
        destination: (col: 1, row: 0),
      ),
    ],
  ),
);

Future<void> _pumpToolbar(
  WidgetTester tester, {
  UnitActionOptionsView? options,
  ActionDeckViewState state = const ActionDeckViewState(unitId: _unitId),
  UnitLogisticsState? logistics,
  bool enabled = true,
  ValueChanged<UnitActionKindView>? onAction,
  ValueChanged<UnitLogisticsActionView>? onLogistics,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Builder(
          builder: (context) => MapSelectionActionStrip(
            identity: state.unitId,
            groups: UnitActionDeck.toolbarGroups(
              context,
              state: state.copyWith(options: options),
              logistics: logistics,
              enabled: enabled,
              onAction: onAction ?? (_) {},
              onCancelActiveOrder: () =>
                  onAction?.call(UnitActionKindView.cancel),
              onLogisticsAction: onLogistics ?? (_) {},
              cityNames: const {'city-1': 'Kraków'},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
