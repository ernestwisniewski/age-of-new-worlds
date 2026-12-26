import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/application/city_workflow.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

const _cityId = 'preview-city';
const _target = (col: 1, row: 0);
const _other = (col: 0, row: 1);
const _action = ToggleWorkedHexActionView(cityId: _cityId, target: _target);

void main() {
  for (final pinned in [true, false]) {
    test('reports signed net output after setting pinned=$pinned', () async {
      final city = await _toggle(
        before: _inspection(revision: 0, pinned: !pinned),
        after: _inspection(pinned: pinned),
      );
      final change = city.workedChange!;
      final sign = pinned ? 1 : -1;
      expect(change.pinned, pinned);
      expect(change.food, 2 * sign);
      expect(change.production, -sign);
      expect(change.gold, 3 * sign);
      expect(change.science, 4 * sign);
      expect(change.defense, 5 * sign);
    });
  }

  test('unpinning can leave the same tile in automatic use', () async {
    final city = await _toggle(
      before: _inspection(revision: 0),
      after: _inspection(pinned: false, automatic: true),
    );
    final change = city.workedChange!;
    expect(change.pinned, isFalse);
    expect([
      change.food,
      change.production,
      change.gold,
      change.science,
      change.defense,
    ], everyElement(0));
  });

  test('a rejected command cannot repeat previous feedback', () async {
    final first = await _toggle();
    expect(first.workedChange, isNotNull);
    final rejected = await _toggle(
      rejected: true,
      previous: first.workedChange,
    );
    expect(rejected.failure?.code, CityFailureCode.rejected);
    expect(rejected.workedChange, isNull);
  });

  test(
    'leaving management or invalidating the inspection clears feedback',
    () async {
      final city = await _toggle();
      expect(city.workedChange, isNotNull);
      expect(city.copyWith(clearManagementMode: true).workedChange, isNull);
      expect(city.copyWith(clearInspection: true).workedChange, isNull);
      expect(
        city
            .copyWith(managementMode: CityManagementMode.expansion)
            .workedChange,
        isNull,
      );
      expect((await _toggle(mode: null)).workedChange, isNull);
    },
  );

  test('skips unchanged pins and unrelated revisions', () async {
    expect(
      (await _toggle(after: _inspection(pinned: false))).workedChange,
      isNull,
    );
    final skipped = await _toggle(revision: 2, after: _inspection(revision: 2));
    expect(skipped.workedChange, isNull);
  });

  test('never compares a stale or foreign economy', () async {
    final stale = await _toggle(
      before: _inspection(revision: 0, pinned: false, stale: true),
    );
    expect(stale.workedChange, isNull);
    expect(
      (await _toggle(after: _inspection(stale: true))).workedChange,
      isNull,
    );
    expect(
      (await _toggle(after: _inspection(economyCity: 'other'))).workedChange,
      isNull,
    );
  });
}

Future<CityState> _toggle({
  CityInspectionView? before,
  CityInspectionView? after,
  int revision = 1,
  CityManagementMode? mode = CityManagementMode.workedHexes,
  bool rejected = false,
  CityWorkedChange? previous,
}) async {
  final city = testCityView();
  final scene = testMapScene(cities: [city]);
  final session = FakeGameSession.success(
    scene,
    cityInspection: after ?? _inspection(),
    cityResult: rejected
        ? const CityCommandResultView.rejected(
            rejectionCode: CityRejectionCodeView.workedHexUnavailable,
          )
        : CityCommandResultView.accepted(
            player: targetFeedbackPlayer(
              scene.player,
              stamp: testSessionStamp(revision: revision),
            ),
          ),
  );
  final workflow = CityWorkflow(
    session: session,
    diagnosticReporter: (code, error, _) => fail('$code $error'),
  );
  var current = GameSessionReady.initial(scene).withInteraction(
    MapInteractionState(
      selected: city.center,
      city: CityState(
        cityId: city.id,
        managementMode: mode,
        inspection: before ?? _inspection(revision: 0, pinned: false),
        workedChange: previous,
      ),
    ),
  );
  workflow.execute(
    action: _action,
    readState: () => current,
    publish: (state) {
      current = state;
      final city = current.interaction.city!;
      if (city.commandPending || city.loading) {
        expect(city.workedChange, isNull);
      }
    },
    isDisposed: () => false,
  );
  await pumpEventQueue();
  expect(session.cityCommandCalls, 1);
  expect(session.cityInspectionCalls, rejected ? 0 : 1);
  return current.interaction.city!;
}

CityInspectionView _inspection({
  int revision = 1,
  bool pinned = true,
  bool automatic = false,
  bool stale = false,
  String economyCity = _cityId,
}) {
  final base = testCityInspectionView();
  final economy = base.economy;
  final stamp = testSessionStamp(revision: revision);
  final worked = pinned || automatic;
  return CityInspectionView(
    workedHexes: CityWorkedHexOptionsView(
      stamp: stamp,
      cityId: _cityId,
      center: base.workedHexes.center,
      controlledHexes: const [_target, _other],
      availableHexes: pinned ? const [_target] : const [_target, _other],
      selectedHexes: pinned ? const [_target] : const [],
      effectiveHexes: [worked ? _target : _other],
      limit: 1,
    ),
    expansion: CityExpansionOptionsView(
      stamp: stamp,
      cityId: _cityId,
      controlledHexes: const [_target, _other],
      preferredHex: null,
      candidates: base.expansion.candidates,
    ),
    cityYield: CityYieldView(
      stamp: stamp,
      cityId: _cityId,
      contributions: const [],
      total: base.cityYield.total,
    ),
    economy: CityEconomyView(
      stamp: stale
          ? testSessionStamp(revision: revision, stateDigest: 'd' * 64)
          : stamp,
      cityId: economyCity,
      sources: economy.sources,
      grossYield: economy.grossYield,
      netYield: worked
          ? const YieldValueView(food: 3, production: 0, gold: 4, defense: 5)
          : economy.netYield,
      growth: economy.growth,
      science: worked
          ? const CityScienceDetailsView(
              base: 2,
              buildings: 0,
              specialization: 0,
              technology: 0,
              capAdjustment: 0,
              artifacts: 0,
              wonders: 0,
              project: 4,
              total: 6,
            )
          : economy.science,
      cohesion: economy.cohesion,
      maxControlledHexes: economy.maxControlledHexes,
      project: null,
    ),
  );
}
