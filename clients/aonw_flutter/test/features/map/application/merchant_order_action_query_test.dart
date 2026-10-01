import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import 'map_merchant_selection_fixture.dart';
import 'merchant_order_action_query_fixture.dart';

void main() {
  for (final mode in MerchantSelectionMode.values) {
    test(
      '$mode saved token expires on an ActionDeck-only same-stamp query',
      () async {
        final h = await MerchantOrderActionQueryFixture.load(mode);
        addTearDown(h.merchant.controller.dispose);
        final original = h.state;
        final logs = original.interaction.unitLogistics!;
        h.refreshActionDeck();
        h.cancel();
        expect(h.actions.commands, isEmpty);
        await pumpEventQueue();
        final deck = h.state.interaction.actionDeck!;
        expect(h.state.recipient, same(original.recipient));
        expect(h.state.interaction.unitLogistics, same(logs));
        expect(deck.options, same(h.saved.unitAction.options));
        expect(
          deck.queryCorrelationId,
          isNot(h.saved.unitAction.queryCorrelationId),
        );
        h.cancel();
        expect(h.actions.commands, isEmpty);
        h.cancel(h.freshEntry());
        expect(h.actions.commands, hasLength(1));
        expect(h.actions.commands.single.action, UnitActionKindView.cancel);
        expect(h.actions.commands.single.unitId, merchantUnitId);
        expect(
          h.actions.commands.single.revision,
          original.recipient.stamp.revision,
        );
      },
    );

    for (final response in ['accepted', 'rejected', 'resynced']) {
      test(
        '$mode cancellation $response cannot complete after ActionDeck-only requery',
        () async {
          final h = await MerchantOrderActionQueryFixture.load(mode);
          addTearDown(h.merchant.controller.dispose);
          h.cancel();
          expect(h.actions.commands, hasLength(1));
          h.refreshActionDeck();
          await pumpEventQueue();
          final current = h.state;
          final count = h.publications.length;
          final command = h.actions.commands.single;
          final player = targetFeedbackPlayer(
            h.state.recipient,
            stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
          );
          switch (response) {
            case 'accepted':
              command.result.complete(
                UnitActionResultView.accepted(
                  action: UnitActionKindView.cancel,
                  unitId: merchantUnitId,
                  player: player,
                ),
              );
            case 'rejected':
              command.result.complete(
                const UnitActionResultView.rejected(
                  action: UnitActionKindView.cancel,
                  unitId: merchantUnitId,
                  code: UnitActionRejectionCodeView.unitBusy,
                ),
              );
            case 'resynced':
              command.result.completeError(
                UnitActionSessionException(
                  code: 'recipient_resynchronized',
                  message: 'test',
                  diagnosticCause: const FormatException('old response'),
                  resyncedPlayer: player,
                ),
              );
          }
          await pumpEventQueue();
          expect(h.state, same(current));
          expect(h.publications, hasLength(count));
          expect(h.diagnostics, isEmpty);
          expect(h.refreshed, isEmpty);
        },
      );
    }

    test(
      '$mode context invalidated during pending publication prevents transport',
      () async {
        final h = await MerchantOrderActionQueryFixture.load(mode);
        addTearDown(h.merchant.controller.dispose);
        h.afterPublication = (_) => h.contextCurrent = false;
        h.cancel();
        expect(h.actions.commands, isEmpty);
        expect(h.publications, hasLength(1));
      },
    );

    test(
      '$mode local Merchant guard remains active through completion',
      () async {
        final h = await MerchantOrderActionQueryFixture.load(mode);
        addTearDown(h.merchant.controller.dispose);
        h.cancel();
        h.contextCurrent = false;
        final current = h.state;
        h.actions.commands.single.result.completeError(
          const UnitActionSessionException(
            code: 'request_failed',
            message: 'test',
            diagnosticCause: FormatException('obsolete Merchant context'),
          ),
        );
        await pumpEventQueue();
        expect(h.state, same(current));
        expect(h.publications, hasLength(1));
        expect(h.diagnostics, isEmpty);
        expect(h.refreshed, isEmpty);
      },
    );
  }
}
