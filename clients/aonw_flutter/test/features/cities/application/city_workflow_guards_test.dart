import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/application/city_workflow.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

const _cityId = 'preview-city';
const _work = ToggleWorkedHexActionView(
  cityId: _cityId,
  target: (col: 1, row: 0),
);
const _expand = SelectCityExpansionActionView(
  cityId: _cityId,
  target: (col: 2, row: 1),
);

void main() {
  for (final (action, mode, other) in const [
    (_work, CityManagementMode.workedHexes, CityManagementMode.expansion),
    (_expand, CityManagementMode.expansion, CityManagementMode.workedHexes),
  ]) {
    group(mode.name, () {
      test('allows a current target directly and from its map mode', () async {
        await _check(action, allowed: true);
        await _check(action, mode: mode, allowed: true);
      });

      test('ignores a command from a conflicting mode', () async {
        await _check(action, mode: other);
      });

      test('rejects a stale revision or a changed state digest', () async {
        await _check(action, stamp: testSessionStamp(revision: 1));
        await _check(
          action,
          mode: mode,
          stamp: testSessionStamp(stateDigest: 'd' * 64),
        );
      });

      test('rejects an inspection for another city or selection', () async {
        await _check(
          action,
          inspection: testCityInspectionView(cityId: 'other'),
        );
        await _check(action, selectedId: 'other');
      });

      test(
        'rejects a city no longer controlled by the active player',
        () async {
          await _check(action, city: testCityView(ownerPlayerId: 'other'));
          await _check(action, city: testCityView(owned: false));
        },
      );
    });
  }

  test('rejects a worked tile if the inspected center changed', () async {
    await _check(_work, city: testCityView(center: (col: 0, row: 0)));
  });

  test('only accepts targets offered for the specific action', () async {
    await _check(
      const ToggleWorkedHexActionView(
        cityId: _cityId,
        target: (col: 2, row: 1),
      ),
    );
    await _check(
      const SelectCityExpansionActionView(
        cityId: _cityId,
        target: (col: 1, row: 0),
      ),
    );
  });
}

Future<void> _check(
  CityActionView action, {
  bool allowed = false,
  CityManagementMode? mode,
  CityView? city,
  String selectedId = _cityId,
  CityInspectionView? inspection,
  SessionStampView? stamp,
}) async {
  final selected = city ?? testCityView();
  final scene = testMapScene(cities: [selected]);
  final player = targetFeedbackPlayer(scene.player, stamp: stamp);
  final session = FakeGameSession.success(
    scene.withPlayer(player),
    cityInspection: testCityInspectionView(),
    cityResult: CityCommandResultView.accepted(player: player),
  );
  final workflow = CityWorkflow(
    session: session,
    diagnosticReporter: (code, error, _) => fail('$code $error'),
  );
  final initial = GameSessionReady.initial(scene.withPlayer(player))
      .withInteraction(
        MapInteractionState(
          selected: selected.center,
          city: CityState(
            cityId: selectedId,
            managementMode: mode,
            inspection: inspection ?? testCityInspectionView(),
          ),
        ),
      );
  var current = initial;
  workflow.execute(
    action: action,
    readState: () => current,
    publish: (state) => current = state,
    isDisposed: () => false,
  );
  await pumpEventQueue();

  expect(session.cityCommandCalls, allowed ? 1 : 0);
  if (allowed) {
    expect(session.lastCityAction, same(action));
    expect(current.interaction.city?.commandPending, isFalse);
  } else {
    expect(current, same(initial));
  }
}
