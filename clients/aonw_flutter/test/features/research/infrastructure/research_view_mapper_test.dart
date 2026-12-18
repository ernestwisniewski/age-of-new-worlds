import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/research/infrastructure/research_view_mapper.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  const mapper = ResearchViewMapper();
  test('scores cover every available choice with a matching estimate', () {
    final scene = testMapScene(cities: [testCityView()]);
    ResearchOptionsView map(List<AonwResearchRecommendation> entries) =>
        mapper.options(
          _projection(
            options: _options(turns: {AonwTechnologyId.agriculture: 2}),
            recommendations: entries,
          ),
          map: scene.map,
          player: scene.player,
          expectedRevision: 0,
        );
    final agriculture = _score(AonwTechnologyId.agriculture, 2);
    final result = map([agriculture]);
    expect(
      result.recommendations.single.technology,
      TechnologyIdView.agriculture,
    );
    expect(result.recommendations.single.score, 100);
    expect(result.recommendations.single.catalogColumn, 3);
    expect(result.recommendations.single.catalogRow, 8);
    expect(result.recommendations.single.turnsRemaining, 2);
    expect(result.recommendations.single.reasons, [
      ResearchRecommendationReasonView.boost,
      ResearchRecommendationReasonView.nearCompletion,
    ]);
    expect(() => result.recommendations.clear(), throwsUnsupportedError);
    expect(
      () => result.recommendations.single.reasons.clear(),
      throwsUnsupportedError,
    );
    expect(() => map([]), throwsFormatException);
    expect(
      () => map([_score(AonwTechnologyId.mining, 2)]),
      throwsFormatException,
    );
    expect(
      () => map([_score(AonwTechnologyId.agriculture, null)]),
      throwsFormatException,
    );
    expect(() => map([agriculture, agriculture]), throwsFormatException);
  });

  test('maps the complete ordered research projection exactly', () {
    final scene = testMapScene(cities: [testCityView()]);
    final result = mapper.options(
      _projection(),
      map: scene.map,
      player: scene.player,
      expectedRevision: 0,
    );

    expect(result.options, hasLength(TechnologyIdView.values.length));
    expect(
      result.options.map((option) => option.technology),
      TechnologyIdView.values,
    );
    expect(result.scienceYield.total, 5);
    expect(result.scienceYield.byCityId, {'preview-city': 5});
    final agriculture = result.options.first;
    expect(agriculture.availability, TechnologyAvailabilityView.available);
    expect(agriculture.effectiveCost, 12);
    expect(agriculture.progress, 6);
    expect(agriculture.boostDiscountBasisPoints, 2500);
    expect(agriculture.era.name, 'settlement');
    expect((agriculture.effects[0] as TechnologyBonusView).amount, 2);
    expect(
      (agriculture.effects[1] as ResourceProductionEffectView).resource.name,
      'iron',
    );
    expect(
      (agriculture.effects[2] as TechnologyMultiplierView).basisPoints,
      1250,
    );
    expect((agriculture.effects[3] as ArmyCombatStatsBonusView).defense, -1);
    expect((agriculture.boosts.first as ImprovementCountBoostView).count, 2);
    final opportunity = agriculture.boosts.last as ResourceControlBoostView;
    expect(opportunity.resources.map((item) => item.name), ['wheat', 'rice']);
    expect(opportunity.discountBasisPoints, 1250);
    expect(opportunity.resources.clear, throwsUnsupportedError);
    expect(agriculture.blockedBy, [TechnologyIdView.hunting]);
    expect(agriculture.unlocks.single.kind, TechnologyUnlockKindView.building);
    expect(agriculture.unlocks.single.target, 'granary');
  });

  test('rejects reordered catalogs and inconsistent science', () {
    final scene = testMapScene(cities: [testCityView()]);
    final reordered = [..._options()];
    final first = reordered.removeAt(0);
    reordered.insert(1, first);

    expect(
      () => mapper.options(
        _projection(options: reordered),
        map: scene.map,
        player: scene.player,
        expectedRevision: 0,
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.options(
        _projection(
          scienceYield: AonwScienceYieldBreakdown(
            total: 6,
            byCityId: const {'preview-city': 5},
            sources: const [
              AonwScienceYieldSource(
                cityId: 'preview-city',
                amount: 5,
                kind: AonwScienceYieldSourceKind.cityScience,
              ),
            ],
          ),
        ),
        map: scene.map,
        player: scene.player,
        expectedRevision: 0,
      ),
      throwsFormatException,
    );
  });

  test('maps active and available ETA without local calculation', () {
    final scene = testMapScene(cities: [testCityView()]);
    final result = mapper.options(
      _projection(
        active: AonwTechnologyId.agriculture,
        options: _options(
          turns: {AonwTechnologyId.agriculture: 19, AonwTechnologyId.mining: 7},
          availability: {
            AonwTechnologyId.agriculture: AonwTechnologyAvailability.active,
            AonwTechnologyId.mining: AonwTechnologyAvailability.available,
          },
        ),
      ),
      map: scene.map,
      player: scene.player,
      expectedRevision: 0,
    );
    expect(result.recommendations.single.technology, TechnologyIdView.mining);
    expect(result.options.first.turnsRemaining, 19);
    expect(
      result.options
          .singleWhere((option) => option.technology == TechnologyIdView.mining)
          .turnsRemaining,
      7,
    );
    expect(result.options[1].turnsRemaining, isNull);
  });

  test('rejects invalid typed ETA and forecasts for blocked options', () {
    final scene = testMapScene(cities: [testCityView()]);
    for (final turns in [
      {AonwTechnologyId.agriculture: 0},
      {AonwTechnologyId.agriculture: -1},
      {AonwTechnologyId.agriculture: 0x100000000},
      {AonwTechnologyId.mining: 2},
    ]) {
      expect(
        () => mapper.options(
          _projection(options: _options(turns: turns)),
          map: scene.map,
          player: scene.player,
          expectedRevision: 0,
        ),
        throwsFormatException,
      );
    }
  });

  test('retains invested science above a newly discounted cost', () {
    final scene = testMapScene(cities: [testCityView()]);
    ResearchOptionsView map(int progress) => mapper.options(
      _projection(
        active: AonwTechnologyId.agriculture,
        options: _options(
          progress: {AonwTechnologyId.agriculture: progress},
          turns: {AonwTechnologyId.agriculture: 1},
          availability: {
            AonwTechnologyId.agriculture: AonwTechnologyAvailability.active,
          },
        ),
      ),
      map: scene.map,
      player: scene.player,
      expectedRevision: 0,
    );
    final active = map(15).options.first;
    expect(active.progress, 15);
    expect(active.effectiveCost, 12);
    expect(active.turnsRemaining, 1);
    expect(() => map(-1), throwsFormatException);
  });

  test('only cancellation accepts an unchanged authoritative revision', () {
    final map = testMapScene().map;
    expect(
      () => mapper.command(
        _accepted(revision: 0),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
      ),
      throwsFormatException,
    );
    expect(
      mapper.command(
        _accepted(revision: 0),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
        allowUnchangedRevision: true,
      ),
      isNull,
    );
    expect(
      () => mapper.command(
        _accepted(revision: 2),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
        allowUnchangedRevision: true,
      ),
      throwsFormatException,
    );
  });

  test('accepts only research command shape and rejection family', () {
    final map = testMapScene().map;

    expect(
      mapper.command(
        _accepted(),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
      ),
      isNull,
    );
    expect(
      mapper.command(
        _rejected(AonwCommandRejectionCode.technologyNotAvailable),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
      ),
      ResearchRejectionCodeView.technologyNotAvailable,
    );
    expect(
      () => mapper.command(
        _rejected(AonwCommandRejectionCode.workerNotFound),
        map: map,
        expectedRevision: 0,
        currentRevision: 0,
      ),
      throwsFormatException,
    );
  });
}

AonwResearchRecommendation _score(AonwTechnologyId technology, int? turns) =>
    AonwResearchRecommendation(
      technology: technology,
      catalogColumn: 3,
      catalogRow: 8,
      score: 100,
      turnsRemaining: turns,
      reasons: [
        AonwResearchRecommendationReason.boost,
        AonwResearchRecommendationReason.nearCompletion,
      ],
    );

AonwResearchOptionsResult _projection({
  List<AonwResearchOption>? options,
  AonwTechnologyId? active,
  AonwScienceYieldBreakdown? scienceYield,
  List<AonwResearchRecommendation>? recommendations,
}) => AonwResearchOptionsResult(
  stamp: _stamp(),
  playerId: 'preview-player',
  activeTechnology: active,
  scienceOverflow: 3,
  scienceYield:
      scienceYield ??
      AonwScienceYieldBreakdown(
        total: 5,
        byCityId: const {'preview-city': 5},
        sources: const [
          AonwScienceYieldSource(
            cityId: 'preview-city',
            amount: 5,
            kind: AonwScienceYieldSourceKind.cityScience,
          ),
        ],
      ),
  options: options ?? _options(),
  recommendations:
      recommendations ??
      [
        for (final option in options ?? _options())
          if (option.availability == AonwTechnologyAvailability.available)
            _score(option.technology, option.turnsRemaining),
      ],
);

List<AonwResearchOption> _options({
  Map<AonwTechnologyId, int> progress = const {},
  Map<AonwTechnologyId, int> turns = const {},
  Map<AonwTechnologyId, AonwTechnologyAvailability> availability = const {},
}) => [
  for (final technology in AonwTechnologyId.values)
    AonwResearchOption(
      era: AonwTechnologyEra.settlement,
      effects: const [
        AonwTechnologyBonus(AonwTechnologyBonusKind.cityScienceBonus, 2),
        AonwResourceProductionEffect(AonwResourceType.iron, 1),
        AonwTechnologyMultiplier(
          AonwTechnologyMultiplierKind.armyStrengthMultiplier,
          1250,
        ),
        AonwArmyCombatStatsBonus(attack: 2, defense: -1, hitPoints: 3),
      ],
      boosts: [
        const AonwTechnologyBoost(
          condition: AonwImprovementCountCondition(
            AonwFieldImprovementKind.mine,
            2,
          ),
          discountBasisPoints: 2500,
        ),
        AonwTechnologyBoost(
          condition: AonwResourceControlCondition([
            AonwResourceType.wheat,
            AonwResourceType.rice,
          ]),
          discountBasisPoints: 1250,
        ),
      ],
      technology: technology,
      availability:
          availability[technology] ??
          (technology == AonwTechnologyId.agriculture
              ? AonwTechnologyAvailability.available
              : AonwTechnologyAvailability.lockedByPrerequisites),
      effectiveCost: technology == AonwTechnologyId.agriculture ? 12 : 20,
      progress:
          progress[technology] ??
          (technology == AonwTechnologyId.agriculture ? 6 : 0),
      turnsRemaining: turns[technology],
      boostDiscountBasisPoints: technology == AonwTechnologyId.agriculture
          ? 2500
          : 0,
      prerequisites: const [],
      blockedBy: technology == AonwTechnologyId.agriculture
          ? const [AonwTechnologyId.hunting]
          : const [],
      unlocks: technology == AonwTechnologyId.agriculture
          ? const [AonwTechnologyBuildingUnlock(AonwCityBuildingType.granary)]
          : const [],
    ),
];

AonwCommandResult _accepted({int revision = 1}) => AonwCommandResult(
  stamp: _stamp(revision: revision),
  outcome: const AonwCommandAccepted(),
  events: const [],
  evidence: null,
  viewPatch: _patch(toRevision: revision),
);

AonwCommandResult _rejected(AonwCommandRejectionCode code) => AonwCommandResult(
  stamp: _stamp(),
  outcome: AonwCommandRejected(code),
  events: const [],
  evidence: null,
  viewPatch: _patch(),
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
