import 'dart:async';

import 'package:aonw_flutter/features/combat/application/combat_session_port.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/combat/application/combat_workflow.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_command_frame_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

part 'combat_workflow_fixture.dart';
part 'combat_workflow_harness.dart';
part 'combat_workflow_freshness_cases.dart';
part 'combat_workflow_dispatch_cases.dart';
part 'combat_workflow_gating_cases.dart';
part 'combat_workflow_publication_cases.dart';

void main() {
  _freshnessCases();
  _dispatchCases();
  _gatingCases();
  _publicationCases();
  test('correlates preview and dispatches only one accepted attack', () async {
    final preview = _preview();
    final session = _CombatSession(preview: preview);
    final workflow = CombatWorkflow(
      session: session,
      diagnosticReporter: (_, _, _) {},
    );
    var state = _ready();

    workflow.preview(
      attackerUnitId: 'attacker',
      defender: (col: 1, row: 0),
      readState: () => state,
      publish: (value) => state = value,
      isDisposed: () => false,
    );
    await pumpEventQueue();
    expect(state.interaction.combat?.preview, same(preview));

    final pending = Completer<CombatCommandResultView>();
    session.pendingAttack = pending;
    workflow.attack(
      readState: () => state,
      publish: (value) => state = value,
      isDisposed: () => false,
    );
    workflow.attack(
      readState: () => state,
      publish: (value) => state = value,
      isDisposed: () => false,
    );
    expect(session.attackCalls, 1);

    pending.complete(
      CombatCommandResultView.accepted(
        player: _player(revision: 1),
        execution: _execution(preview),
      ),
    );
    await pumpEventQueue();
    expect(state.recipient.stamp.revision, 1);
    expect(state.interaction.combat?.lastExecution, isNotNull);
    expect(state.interaction.actionDeck, isNull);
    expect(workflow.canAttack(state), isFalse);
    workflow.attack(
      readState: () => state,
      publish: (value) => state = value,
      isDisposed: () => false,
    );
    expect(session.attackCalls, 1);
  });

  test(
    'ignores a late preview after a newer target wins correlation',
    () async {
      final first = Completer<CombatPreviewView>();
      final second = Completer<CombatPreviewView>();
      final session = _CombatSession(previewQueue: [first, second]);
      final workflow = CombatWorkflow(
        session: session,
        diagnosticReporter: (_, _, _) {},
      );
      var state = _ready();

      for (final target in [(col: 1, row: 0), (col: 2, row: 0)]) {
        workflow.preview(
          attackerUnitId: 'attacker',
          defender: target,
          readState: () => state,
          publish: (value) => state = value,
          isDisposed: () => false,
        );
      }
      second.complete(
        _preview(defender: (col: 2, row: 0), targetId: 'defender-2'),
      );
      await pumpEventQueue();
      first.complete(_preview());
      await pumpEventQueue();

      expect(state.interaction.combat?.defenderCoordinate, (col: 2, row: 0));
      expect(state.interaction.combat?.preview?.defenderCoordinate, (
        col: 2,
        row: 0,
      ));
    },
  );
}
