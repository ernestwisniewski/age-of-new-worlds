import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_change_dialog.dart';
import 'package:aonw_flutter/features/production/presentation/production_change_preview.dart';
import 'package:aonw_flutter/features/production/presentation/production_overlay.dart';
import 'package:aonw_flutter/features/production/presentation/production_panel.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'production_search_fixture.dart';

const _city = 'preview-city';
const _unit = VisibleUnitKind.warrior;
const _granary = StartBuildingActionView(cityId: _city, building: 'granary');
const _oil = MapResource.oil;
const _aluminium = MapResource.aluminium;

StartUnitProductionActionView _train(int? index) =>
    StartUnitProductionActionView(
      cityId: _city,
      unit: _unit,
      resourceOptionIndex: index,
    );

void main() {
  test(
    'a reservation alone protects production and only credits this city',
    () {
      final preview = ProductionChangePreview.forAction(
        _granary,
        _options(),
        _inventory(),
      )!;
      expect(preview.requiresConfirmation, isTrue);
      expect(preview.released, {_oil: 2});
      expect(preview.allocated, isEmpty);
      expect(preview.freeAfter, {_oil: 2, _aluminium: 3});
    },
  );

  test(
    'switching variants uses the original option index and includes zero balances',
    () {
      final inventory = _inventory();
      final options = _options();
      final action = _train(1);
      final preview = ProductionChangePreview.forAction(
        action,
        options,
        inventory,
      )!;
      expect(preview.action, same(action));
      expect(preview.requiresConfirmation, isTrue);
      expect(preview.allocated, {_aluminium: 3});
      expect(preview.freeAfter, {_oil: 2, _aluminium: 0});
      for (final index in [0, null, 2, -1]) {
        expect(
          ProductionChangePreview.forAction(_train(index), options, inventory),
          isNull,
        );
      }
    },
  );

  test(
    'new work, an untouched queue, rush and specialization need no dialog',
    () {
      final empty = PlayerStrategicResourceInventoryView.empty();
      for (final options in [searchOptions(), _options()]) {
        expect(
          ProductionChangePreview.forAction(
            _granary,
            options,
            empty,
          )!.requiresConfirmation,
          isFalse,
        );
      }
      for (final action in [
        const RushProductionActionView(cityId: _city),
        const SetCitySpecializationActionView(
          cityId: _city,
          specialization: 'science',
        ),
      ]) {
        expect(
          ProductionChangePreview.forAction(
            action,
            _options(),
            _inventory(),
          )!.requiresConfirmation,
          isFalse,
        );
      }
    },
  );

  testWidgets(
    'a refreshed quote invalidates a pending click and confirmation dispatches once',
    (tester) async {
      final inventory = _inventory();
      final sent = <ProductionActionView>[];
      Future<void> refresh(int revision) async {
        await tester.pumpWidget(
          LocalizedTestApp(
            theme: AonwTheme.dark,
            home: Scaffold(
              body: ProductionOverlay(
                inventory: inventory,
                state: ProductionState(
                  cityId: _city,
                  catalogOpen: true,
                  options: _options(revision),
                ),
                cityName: 'Kraków',
                treasury: 100,
                enabled: true,
                onAction: sent.add,
                onInspect: (_) {},
                onClose: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<ProductionChangeDialog> open() async {
        final panel = tester.widget<ProductionPanel>(
          find.byType(ProductionPanel),
        );
        panel.onAction(_train(1));
        await tester.pumpAndSettle();
        return tester.widget<ProductionChangeDialog>(
          find.byType(ProductionChangeDialog),
        );
      }

      await refresh(1);
      final old = await open();
      final dialog = find.byType(ProductionChangeDialog);
      final l10n = tester.element(dialog).aonwL10n;
      expect(
        find.descendant(
          of: dialog,
          matching: find.text(l10n.presentationName(_unit.name)),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.cityProductionChangeWarning), findsNothing);
      expect(old.released, startsWith('2 '));
      expect(old.allocated, startsWith('3 '));
      expect(old.freeAfter, contains(' · 0 '));
      await refresh(2);
      expect(find.byType(ProductionChangeDialog), findsNothing);
      old.onConfirm();
      expect(sent, isEmpty);
      final active = await open();
      old.onConfirm();
      expect(sent, isEmpty);
      active.onConfirm();
      active.onConfirm();
      await tester.pumpAndSettle();
      expect(
        (sent.single as StartUnitProductionActionView).resourceOptionIndex,
        1,
      );
      expect(find.byType(ProductionChangeDialog), findsNothing);
    },
  );
}

ProductionOptionsView _options([int revision = 0]) {
  final base = searchOptions(
    resources: const [
      {_oil: 2},
      {_aluminium: 3},
    ],
  );
  return ProductionOptionsView(
    stamp: testSessionStamp(revision: revision),
    cityId: _city,
    currentTarget: const UnitProductionTargetView(_unit),
    investedProduction: 0,
    productionOverflow: 0,
    rushQuote: base.rushQuote,
    buildings: base.buildings,
    units: base.units,
    projects: base.projects,
    wonders: base.wonders,
    specializations: base.specializations,
  );
}

PlayerStrategicResourceInventoryView _inventory() =>
    PlayerStrategicResourceInventoryView(
      availableTypeCount: 1,
      shortageTypeCount: 0,
      attentionCount: 0,
      balances: [
        const PlayerStrategicResourceBalanceView.empty(MapResource.coal),
        _balance(_oil, available: 0, allocated: 2),
        _balance(_aluminium, available: 3, allocated: 1),
      ],
      allocations: const [
        PlayerStrategicResourceAllocationView(
          cityId: _city,
          resource: _oil,
          amount: 2,
        ),
        PlayerStrategicResourceAllocationView(
          cityId: 'other',
          resource: _aluminium,
          amount: 1,
        ),
      ],
      deposits: const [],
      expiringTradeIds: const [],
    );

PlayerStrategicResourceBalanceView _balance(
  MapResource resource, {
  required int available,
  required int allocated,
}) => PlayerStrategicResourceBalanceView(
  resource: resource,
  stockpiled: true,
  controlledDeposits: 0,
  available: available,
  allocated: allocated,
  storedTotal: available + allocated,
  domesticProduction: 0,
  imports: 0,
  exports: 0,
  netPerTurn: 0,
  sourceCount: 0,
  shortage: false,
  noFreeStock: available == 0,
);
