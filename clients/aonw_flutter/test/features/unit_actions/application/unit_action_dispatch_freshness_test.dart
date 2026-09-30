import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/application/unit_action_workflow.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_command_runner.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('stale query $field cannot dispatch a routine action', () {
      final stamp = SessionStampView(
        revision: field == 'revision' ? 1 : 0,
        stateDigest: field == 'stateDigest' ? 'd' * 64 : 'b' * 64,
        mapHash: field == 'mapHash' ? 'd' * 64 : 'a' * 64,
        rulesetHash: field == 'rulesetHash' ? 'd' * 64 : 'c' * 64,
      );
      final fixture = _Fixture(stamp: stamp);
      fixture.execute();
      expect(fixture.session.unitActionCalls, 0);
      expect(fixture.published, isEmpty);
    });
  }

  test('loading retained capabilities cannot dispatch', () {
    final fixture = _Fixture(loading: true);
    fixture.execute();
    expect(fixture.session.unitActionCalls, 0);
    expect(fixture.published, isEmpty);
  });

  test('AI presentation cannot dispatch retained capabilities', () {
    final fixture = _Fixture();
    fixture.state = fixture.state.withLocalAiTurn(
      const LocalAiTurnState.running('player-2'),
    );
    fixture.execute();
    expect(fixture.session.unitActionCalls, 0);
    expect(fixture.published, isEmpty);
  });

  test(
    'current query permits one command and retains command feedback',
    () async {
      final fixture = _Fixture();
      fixture.execute();
      fixture.execute();
      expect(fixture.session.unitActionCalls, 1);
      expect(fixture.session.lastUnitActionExpectedRevision, 0);
      await pumpEventQueue();
      expect(
        fixture.state.interaction.actionDeck?.failure?.rejectionCode,
        UnitActionRejectionCodeView.unitBusy,
      );
    },
  );
}

final class _Fixture {
  _Fixture({SessionStampView? stamp, bool loading = false}) {
    final scene = testMapScene(units: [testVisibleUnit()]);
    session = FakeGameSession.success(
      scene,
      unitActionResult: const UnitActionResultView.rejected(
        action: UnitActionKindView.skip,
        unitId: 'preview-commander',
        code: UnitActionRejectionCodeView.unitBusy,
      ),
    );
    state = GameSessionReady.initial(scene).withInteraction(
      MapInteractionState(
        selected: (col: 0, row: 0),
        selectedUnitId: 'preview-commander',
        actionDeck: ActionDeckViewState(
          unitId: 'preview-commander',
          loading: loading,
          options: testUnitActionOptions(stamp: stamp ?? scene.player.stamp),
        ),
      ),
    );
    workflow = UnitActionWorkflow(
      runner: UnitActionCommandRunner(
        session: session,
        diagnosticReporter: (_, _, _) {},
      ),
    );
  }

  late final FakeGameSession session;
  late final UnitActionWorkflow workflow;
  late GameSessionReady state;
  final published = <GameSessionReady>[];

  void execute() => workflow.execute(
    action: UnitActionKindView.skip,
    readState: () => state,
    publish: (value) {
      state = value;
      published.add(value);
    },
    isDisposed: () => false,
    onSelectionRetained: (_) {},
  );
}
