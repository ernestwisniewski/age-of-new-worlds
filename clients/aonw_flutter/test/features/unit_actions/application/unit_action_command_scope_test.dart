import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_command_frame_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../../logistics/application/unit_logistics_workflow_fixture.dart';
import 'unit_action_command_scope_fixture.dart';

void main() {
  test(
    'scope reload during synchronous pending publication prevents native dispatch',
    () {
      final h = UnitActionCommandScopeFixture();
      h.afterPublication = (_) => h.scope = Object();
      h.execute();
      expect(h.session.commands, isEmpty);
      expect(h.publications, hasLength(1));
      expect(h.refreshedUnits, isEmpty);
    },
  );

  test(
    'unit A-B-A during pending publication invalidates correlation before dispatch',
    () {
      final h = UnitActionCommandScopeFixture();
      h.afterPublication = (_) {
        h.select('unit-b');
        h.select();
      };
      h.execute();
      expect(h.session.commands, isEmpty);
      expect(h.state.interaction.actionDeck!.commandPending, isFalse);
    },
  );

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test(
      'changed $field during pending publication prevents native dispatch',
      () {
        final h = UnitActionCommandScopeFixture();
        h.afterPublication = (_) => h.state = h.state.withRecipient(
          h.recipient(stamp: changedLogisticsStamp(field)),
        );
        h.execute();
        expect(h.session.commands, isEmpty);
        expect(h.refreshedUnits, isEmpty);
      },
    );

    for (final accepted in [false, true]) {
      test(
        'late ${accepted ? 'accepted' : 'rejected'} command after $field change cannot publish',
        () async {
          final h = UnitActionCommandScopeFixture();
          h.execute();
          h.state = h.state.withRecipient(
            h.recipient(stamp: changedLogisticsStamp(field)),
          );
          final changed = h.state;
          h.session.commands.single.result.complete(
            accepted ? h.accepted() : h.rejected,
          );
          await pumpEventQueue();
          expect(h.state, same(changed));
          expect(h.publications, hasLength(1));
          expect(h.refreshedUnits, isEmpty);
        },
      );
    }
  }

  for (final accepted in [false, true]) {
    test(
      'late ${accepted ? 'accepted' : 'rejected'} command after actor change cannot publish',
      () async {
        final h = UnitActionCommandScopeFixture();
        h.execute();
        h.state = h.state.withRecipient(
          h.recipient(actor: 'another-player', stamp: testSessionStamp()),
        );
        final changed = h.state;
        h.session.commands.single.result.complete(
          accepted ? h.accepted() : h.rejected,
        );
        await pumpEventQueue();
        expect(h.state, same(changed));
        expect(h.publications, hasLength(1));
        expect(h.refreshedUnits, isEmpty);
      },
    );

    test(
      'late ${accepted ? 'accepted' : 'rejected'} command from old same-stamp scope cannot publish',
      () async {
        final h = UnitActionCommandScopeFixture();
        h.execute();
        h.scope = Object();
        final changed = h.state;
        h.session.commands.single.result.complete(
          accepted ? h.accepted() : h.rejected,
        );
        await pumpEventQueue();
        expect(h.state, same(changed));
        expect(h.publications, hasLength(1));
        expect(h.refreshedUnits, isEmpty);
      },
    );
  }

  test(
    'valid native completion updates projection and refreshes selected features once',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.execute();
      expect(h.session.commands, hasLength(1));
      expect(h.session.commands.single.revision, 0);
      final accepted = h.accepted();
      h.session.commands.single.result.complete(accepted);
      await pumpEventQueue();
      expect(h.state.recipient, same(accepted.player));
      expect(h.state.recipient.stamp.revision, 1);
      expect(
        h.state.recipient
            .controlledUnitById('preview-commander')!
            .movementUnits,
        0,
      );
      expect(h.state.interaction.actionDeck!.commandPending, isFalse);
      expect(h.state.interaction.unitLogistics!.loading, isTrue);
      expect(h.refreshedUnits, ['preview-commander']);
      expect(h.diagnostics, isEmpty);
    },
  );

  test(
    'already observed exact accepted stamp permits its matching completion',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      final accepted = h.accepted();
      h.state = h.state.withRecipient(accepted.player!);
      h.session.commands.single.result.complete(accepted);
      await pumpEventQueue();
      expect(h.state.interaction.actionDeck!.commandPending, isFalse);
      expect(h.refreshedUnits, ['preview-commander']);
    },
  );

  test(
    'reload during accepted publication prevents old feature refresh callbacks',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.afterPublication = (state) {
        if (!state.interaction.actionDeck!.commandPending) h.scope = Object();
      };
      h.session.commands.single.result.complete(h.accepted());
      await pumpEventQueue();
      expect(h.state.recipient.stamp.revision, 1);
      expect(h.refreshedUnits, isEmpty);
    },
  );

  test(
    'late transport errors cannot report diagnostics or alter a new scope',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.scope = Object();
      h.session.commands.single.result.completeError(
        StateError('Old transport failure.'),
      );
      await pumpEventQueue();
      expect(h.diagnostics, isEmpty);
      expect(h.publications, hasLength(1));
      expect(h.refreshedUnits, isEmpty);
    },
  );

  test(
    'foreign resynced recipient cannot replace state or report its stale cause',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.session.commands.single.result.completeError(
        UnitActionSessionException(
          code: 'recipient_resynchronized',
          message: 'A different recipient.',
          resyncedPlayer: h.recipient(actor: 'another-player'),
          diagnosticCause: StateError('Foreign scope.'),
        ),
      );
      await pumpEventQueue();
      expect(h.state.recipient.actorPlayerId, 'preview-player');
      expect(h.diagnostics, isEmpty);
      expect(h.publications, hasLength(1));
    },
  );

  test(
    'incompatible accepted revision becomes visible protocol failure without projection changes',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.session.commands.single.result.complete(
        h.accepted(player: h.recipient(stamp: testSessionStamp(revision: 3))),
      );
      await pumpEventQueue();
      expect(h.state.recipient.stamp.revision, 0);
      expect(h.state.interaction.actionDeck!.commandPending, isFalse);
      expect(
        h.state.interaction.actionDeck!.failure!.code,
        UnitActionFailureViewCode.responseIncompatible,
      );
    },
  );

  test(
    'wrong source identity becomes protocol failure without adopting native projection',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.session.commands.single.result.complete(
        UnitActionResultView.accepted(
          action: UnitActionKindView.cancel,
          unitId: 'unit-b',
          player: h.recipient(),
        ),
      );
      await pumpEventQueue();
      expect(h.state.recipient.stamp.revision, 0);
      expect(
        h.state.interaction.actionDeck!.failure!.code,
        UnitActionFailureViewCode.responseIncompatible,
      );
    },
  );

  for (final phase in [
    const LocalAiTurnState.resolving(),
    const LocalAiTurnState.running('ai-player'),
    const LocalAiTurnState.failed(LocalAiTurnFailureViewCode.requestFailed),
  ]) {
    test(
      'AI ${phase.phase} cannot dispatch or complete routine gameplay',
      () async {
        final h = UnitActionCommandScopeFixture();
        h.execute();
        h.state = h.state.withLocalAiTurn(phase);
        final changed = h.state;
        h.session.commands.single.result.complete(h.accepted());
        await pumpEventQueue();
        expect(h.state, same(changed));
        h.execute();
        expect(h.session.commands, hasLength(1));
        expect(h.refreshedUnits, isEmpty);
      },
    );
  }

  for (final handoff in [
    const LocalHandoffState.switching(
      playerId: 'another-player',
      playerName: 'Other',
    ),
    const LocalHandoffState.awaitingConfirmation(
      playerId: 'another-player',
      playerName: 'Other',
    ),
    const LocalHandoffState.failed(
      playerId: 'another-player',
      playerName: 'Other',
    ),
  ]) {
    test('handoff ${handoff.phase} suppresses routine completion', () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.state = h.state.withLocalHandoff(handoff);
      final changed = h.state;
      h.session.commands.single.result.complete(h.accepted());
      await pumpEventQueue();
      expect(h.state, same(changed));
      expect(h.refreshedUnits, isEmpty);
    });
  }

  test(
    'historical command frame suppresses routine completion and diagnostics',
    () async {
      final h = UnitActionCommandScopeFixture();
      h.execute();
      h.state = h.state.withRecipient(
        h.state.recipient,
        commandFrame: MapCommandFrameView(player: h.state.recipient),
      );
      final changed = h.state;
      h.session.commands.single.result.completeError(
        StateError('Historical response.'),
      );
      await pumpEventQueue();
      expect(h.state, same(changed));
      expect(h.diagnostics, isEmpty);
      expect(h.refreshedUnits, isEmpty);
    },
  );
}
