import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/cities/infrastructure/city_view_mapper.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/city_economy_protocol_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  const mapper = CityViewMapper();
  final map = testMapScene(cols: 4, rows: 4).map;

  CityFoundingOptionsView founding({
    bool canConfirm = false,
    bool complete = false,
    String? stateDigest,
  }) => mapper.founding(
    AonwCityFoundingOptionsResult(
      stamp: _stamp(),
      founderUnitId: 'preview-commander',
      center: const AonwCoordinate(col: 0, row: 0),
      selectedControlledHexes: complete
          ? const [AonwCoordinate(col: 0, row: 1)]
          : const [],
      availableControlledHexes: complete
          ? const []
          : const [AonwCoordinate(col: 1, row: 0)],
      rankedAvailableControlledHexes: complete
          ? const []
          : const [AonwCoordinate(col: 1, row: 0)],
      requiredControlledHexes: 1,
      maximumRadius: 2,
      canConfirm: canConfirm,
    ),
    map: map,
    founder: testVisibleUnit(),
    expectedStamp: testSessionStamp(stateDigest: stateDigest),
    expectedRevision: 0,
  );

  test('maps engine-owned founding options without deriving territory', () {
    final result = founding();
    expect(result.availableControlledHexes, const [(col: 1, row: 0)]);
    expect(result.rankedAvailableControlledHexes, const [(col: 1, row: 0)]);
    expect(result.requiredControlledHexes, 1);
    expect(result.canConfirm, isFalse);
    expect(founding(complete: true).canConfirm, isFalse);
    expect(founding(complete: true, canConfirm: true).canConfirm, isTrue);
  });

  test('rejects inconsistent or stale founding options', () {
    expect(() => founding(canConfirm: true), throwsFormatException);
    expect(() => founding(stateDigest: 'd' * 64), throwsFormatException);
  });

  test('maps exact worked expansion and yield projections', () {
    final inspection = mapper.inspection(
      worked: AonwCityWorkedHexOptionsResult(
        stamp: _stamp(),
        cityId: 'preview-city',
        center: const AonwCoordinate(col: 1, row: 1),
        controlledHexes: const [AonwCoordinate(col: 1, row: 0)],
        availableHexes: const [AonwCoordinate(col: 1, row: 0)],
        selectedHexes: const [],
        effectiveHexes: const [AonwCoordinate(col: 1, row: 0)],
        limit: 1,
      ),
      expansion: AonwCityExpansionOptionsResult(
        stamp: _stamp(),
        cityId: 'preview-city',
        controlledHexes: const [AonwCoordinate(col: 1, row: 0)],
        preferredHex: null,
        candidates: const [
          AonwCityExpansionCandidate(
            coordinate: AonwCoordinate(col: 2, row: 1),
            score: -1,
            distance: 1,
            tileYield: AonwYieldValue(
              food: 1,
              production: 2,
              gold: 3,
              defense: 4,
            ),
          ),
        ],
      ),
      economy: AonwCityEconomyDetailsResult.fromJson(
        cityEconomyProtocolFixture(stamp: _stamp()),
      ),
      expectedStamp: testSessionStamp(),
      controlledCityIds: {'preview-city'},
      map: map,
      city: testCityView(),
      expectedRevision: 0,
    );

    expect(inspection.expansion.candidates.single.score, -1);
    expect(
      inspection.expansion.candidates.single.tileYield,
      isA<YieldValueView>()
          .having((value) => value.food, 'food', 1)
          .having((value) => value.production, 'production', 2)
          .having((value) => value.gold, 'gold', 3)
          .having((value) => value.defense, 'defense', 4),
    );
    expect(inspection.cityYield.total.defense, 2);
    expect(inspection.economy.science.capAdjustment, -3);
    expect(inspection.economy.growth.foodDeposit, 5);
    expect(inspection.economy.project!.output, 3);
    expect(inspection.workedHexes.effectiveHexes, const [(col: 1, row: 0)]);
  });

  test('fails closed for unrelated city command residue', () {
    expect(
      () => mapper.command(
        _command(
          outcome: const AonwCommandRejected(
            AonwCommandRejectionCode.attackerNotFound,
          ),
        ),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
      ),
      throwsFormatException,
    );
    expect(
      mapper
          .command(
            _command(outcome: const AonwCommandAccepted(), revision: 1),
            map: map,
            expectedRevision: 0,
            currentRevision: 0,
          )
          .rejection,
      isNull,
    );
  });
}

AonwCommandResult _command({
  required AonwCommandOutcome outcome,
  int revision = 0,
}) => AonwCommandResult(
  stamp: _stamp(revision: revision),
  outcome: outcome,
  events: const [],
  evidence: null,
  viewPatch: _patch(toRevision: revision),
);

AonwSessionStamp _stamp({int revision = 0}) => AonwSessionStamp(
  revision: revision,
  stateDigest: 'b' * 64,
  mapHash: 'a' * 64,
  rulesetHash: 'c' * 64,
);

AonwPlayerViewPatch _patch({int toRevision = 0}) => AonwPlayerViewPatch(
  fromRevision: 0,
  toRevision: toRevision,
  turn: 1,
  turnMode: AonwTurnMode.sequential,
  turnLifecycle: null,
  outcome: null,
  upsertedUnits: const [],
  removedUnitIds: const [],
  upsertedCities: const [],
  removedCityIds: const [],
  upsertedArtifacts: const [],
  removedArtifactIds: const [],
  upsertedFieldImprovements: const [],
  removedFieldImprovementCoordinates: const [],
  upsertedRoads: const [],
  removedRoadCoordinates: const [],
  pendingAction: null,
  cityFoundingDraft: null,
  diplomacy: null,
);
