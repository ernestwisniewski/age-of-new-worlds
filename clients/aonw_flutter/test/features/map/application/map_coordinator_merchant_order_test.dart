import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../logistics/application/unit_logistics_workflow_fixture.dart';
import 'map_merchant_selection_fixture.dart';

void main() {
  for (final mode in MerchantSelectionMode.values) {
    test(
      'saved $mode cancellation issues native cancel for the captured merchant once',
      () async {
        final h = MerchantSelectionFixture(savedOrder: mode);
        addTearDown(h.controller.dispose);
        await h.load();
        final intent = h.controller.captureMerchantOrderCancellation(
          mode,
          expectedOptions: h.options,
        );
        expect(intent, isNotNull);
        h.controller.cancelMerchantOrder(intent: intent!);
        h.controller.cancelMerchantOrder(intent: intent);
        expect(h.session.unitActionCalls, 1);
        expect(h.session.lastUnitAction, UnitActionKindView.cancel);
        expect(h.session.lastUnitActionUnitId, merchantUnitId);
        expect(h.session.lastUnitActionExpectedRevision, 0);
        expect(h.logistics.commands, isEmpty);
        await pumpEventQueue();
      },
    );

    test(
      'old saved $mode cancellation cannot act after a same-stamp reload',
      () async {
        final h = MerchantSelectionFixture(savedOrder: mode);
        addTearDown(h.controller.dispose);
        await h.load();
        final intent = h.controller.captureMerchantOrderCancellation(
          mode,
          expectedOptions: h.options,
        )!;
        await h.load();
        h.controller.cancelMerchantOrder(intent: intent);
        expect(h.session.unitActionCalls, 0);
        expect(
          h.controller.captureMerchantOrderCancellation(
            mode,
            expectedOptions: intent.options,
          ),
          isNull,
        );
      },
    );
  }

  test(
    'captured route cancel cannot target a different selected merchant',
    () async {
      final h = MerchantSelectionFixture(
        savedOrder: MerchantSelectionMode.tradeRoute,
      );
      addTearDown(h.controller.dispose);
      await h.load();
      expect(
        h.controller.captureMerchantOrderCancellation(
          MerchantSelectionMode.travelToCity,
          expectedOptions: h.options,
        ),
        isNull,
      );
      final intent = h.controller.captureMerchantOrderCancellation(
        MerchantSelectionMode.tradeRoute,
        expectedOptions: h.options,
      )!;
      await h.select('merchant-b');
      h.controller.cancelMerchantOrder(intent: intent);
      expect(h.session.unitActionCalls, 0);
    },
  );

  test(
    'wrong saved-order mode and native cancel blocker never produce a cancel intent',
    () async {
      final h = MerchantSelectionFixture(
        savedOrder: MerchantSelectionMode.tradeRoute,
        canCancelOrder: false,
      );
      addTearDown(h.controller.dispose);
      await h.load();
      for (final mode in MerchantSelectionMode.values) {
        expect(
          h.controller.captureMerchantOrderCancellation(
            mode,
            expectedOptions: h.options,
          ),
          isNull,
        );
      }
      expect(h.session.unitActionCalls, 0);
    },
  );

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('saved cancellation requires current action query $field', () async {
      final h = MerchantSelectionFixture(
        savedOrder: MerchantSelectionMode.tradeRoute,
        cancelOptionsStamp: changedLogisticsStamp(field),
      );
      addTearDown(h.controller.dispose);
      await h.load();
      expect(
        h.controller.captureMerchantOrderCancellation(
          MerchantSelectionMode.tradeRoute,
          expectedOptions: h.options,
        ),
        isNull,
      );
      expect(h.session.unitActionCalls, 0);
    });
  }

  test('read-only saved route inspection has no mutation intent', () async {
    final h = MerchantSelectionFixture(
      readOnly: true,
      savedOrder: MerchantSelectionMode.tradeRoute,
    );
    addTearDown(h.controller.dispose);
    await h.load();
    expect(h.options.merchantRouteDestinations, hasLength(1));
    expect(
      h.controller.captureMerchantOrderCancellation(
        MerchantSelectionMode.tradeRoute,
        expectedOptions: h.options,
      ),
      isNull,
    );
    expect(h.session.unitActionCalls, 0);
  });
}
