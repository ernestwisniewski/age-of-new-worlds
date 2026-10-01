import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_selection_fixture.dart';

void main() {
  test(
    'pending destination blocks primary and explicit turn navigation',
    () async {
      final fixture = MerchantSelectionFixture();
      addTearDown(fixture.controller.dispose);
      await fixture.load();
      fixture.open();
      final intent = fixture.intent;
      fixture.controller.selectMerchantDestination(
        'route-city',
        intent: intent,
      );
      expect(fixture.ready.interaction.unitLogistics!.commandPending, isTrue);
      final queries = fixture.session.pendingTurnActionsRevisions.length;
      final focused = <PendingTurnActionView>[];
      for (final target in [null, const PendingResearchTurnActionView()]) {
        await fixture.controller.navigateTurnActions(
          step: 1,
          target: target,
          endWhenEmpty: true,
          inputAvailable: () => true,
          onFocused: focused.add,
        );
      }
      await fixture.controller.navigateTurnActions(
        step: -1,
        inputAvailable: () => true,
        onFocused: focused.add,
      );
      expect(focused, isEmpty);
      expect(fixture.intent, same(intent));
      expect(fixture.session.endTurnCalls, 0);
      expect(fixture.logistics.commands, hasLength(1));
      expect(fixture.session.pendingTurnActionsRevisions.length, queries);

      fixture.logistics.commands.single.result.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode: UnitLogisticsRejectionCodeView.merchantRouteNotFound,
        ),
      );
      await pumpEventQueue();
      await fixture.controller.navigateTurnActions(
        step: 1,
        endWhenEmpty: true,
        inputAvailable: () => true,
        onFocused: focused.add,
      );
      expect(focused.single, isA<PendingUnitTurnActionView>());
      expect(fixture.intent, same(intent));
      expect(fixture.session.endTurnCalls, 0);
      expect(fixture.logistics.commands, hasLength(1));
      expect(fixture.session.pendingTurnActionsRevisions.length, queries);
    },
  );
}
