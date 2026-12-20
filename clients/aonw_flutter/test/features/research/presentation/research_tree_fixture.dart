part of 'research_overlay_test.dart';

// Keep all board slots in the widget fixture. Supply the visible opening
// branch and its unlocks independently of a native session.
ResearchOptionsView _openingTree() {
  const agriculture = TechnologyIdView.agriculture;
  const mining = TechnologyIdView.mining;
  const hunting = TechnologyIdView.hunting;
  const settlement = PlayerTechnologyEraView.settlement;

  const building = TechnologyUnlockKindView.building;
  const improvement = TechnologyUnlockKindView.improvement;
  const unit = TechnologyUnlockKindView.unit;
  const wonder = TechnologyUnlockKindView.wonder;
  final base = testResearchOptionsView();
  final branch = [
    _branchOption(
      agriculture,
      PlayerTechnologyEraView.foundation,
      6,
      [],
      [
        (improvement, 'farm'),
        (improvement, 'riverFarm'),
        (improvement, 'orchard'),
      ],
      availability: TechnologyAvailabilityView.active,
      progress: 2,
      turns: 2,
    ),
    _branchOption(
      mining,
      PlayerTechnologyEraView.foundation,
      6,
      [],
      [(improvement, 'mine')],
      availability: TechnologyAvailabilityView.available,
      turns: 3,
    ),
    _branchOption(
      hunting,
      PlayerTechnologyEraView.foundation,
      7,
      [],
      [(improvement, 'camp'), (unit, 'archer')],
      availability: TechnologyAvailabilityView.available,
      turns: 4,
    ),
    _branchOption(
      TechnologyIdView.animalHusbandry,
      settlement,
      6,
      [agriculture],
      [
        (improvement, 'pasture'),
        (TechnologyUnlockKindView.resourceVisibility, 'horses'),
      ],
    ),
    _branchOption(
      TechnologyIdView.trade,
      settlement,
      7,
      [agriculture],
      [
        (building, 'merchantHall'),
        (unit, 'merchant'),
        (improvement, 'vineyard'),
        (improvement, 'tradingPost'),
      ],
    ),
    _branchOption(
      TechnologyIdView.writing,
      settlement,
      8,
      [agriculture],
      [(building, 'archive'), (wonder, 'greatLibrary')],
    ),
    _branchOption(
      TechnologyIdView.fishing,
      settlement,
      6,
      [hunting],
      [(improvement, 'fishingBoats')],
    ),
    ..._laterOptions(),
  ];
  final present = branch.map((option) => option.technology).toSet();
  return ResearchOptionsView(
    stamp: base.stamp,
    playerId: base.playerId,
    activeTechnology: agriculture,
    scienceOverflow: 0,
    scienceYield: ScienceYieldBreakdownView(
      total: 2,
      byCityId: const {'city': 2},
      sources: const [],
    ),
    options: [
      ...branch,
      for (final id in TechnologyIdView.values)
        if (!present.contains(id)) _treeOption(id, []),
    ],
  );
}

List<ResearchOptionView> _laterOptions() {
  const agriculture = TechnologyIdView.agriculture;
  const expansion = PlayerTechnologyEraView.expansion;
  const specialization = PlayerTechnologyEraView.specialization;
  const building = TechnologyUnlockKindView.building;
  const improvement = TechnologyUnlockKindView.improvement;
  const wonder = TechnologyUnlockKindView.wonder;
  return [
    _branchOption(
      TechnologyIdView.storage,
      expansion,
      11,
      [agriculture],
      [(building, 'storehouse')],
    ),
    _branchOption(
      TechnologyIdView.waterEngineering,
      expansion,
      12,
      [agriculture],
      [(building, 'waterMill'), (wonder, 'hangingGardens')],
    ),
    _branchOption(
      TechnologyIdView.advancedTrade,
      expansion,
      14,
      [TechnologyIdView.trade],
      [(building, 'marketplace'), (improvement, 'plantation')],
    ),
    _branchOption(
      TechnologyIdView.mathematics,
      expansion,
      15,
      [TechnologyIdView.writing, TechnologyIdView.construction],
      [(building, 'surveyorsOffice')],
    ),
    _branchOption(
      TechnologyIdView.irrigation,
      specialization,
      18,
      [TechnologyIdView.waterEngineering],
      [(building, 'aqueduct')],
    ),
    _branchOption(
      TechnologyIdView.administration,
      specialization,
      20,
      [TechnologyIdView.construction, TechnologyIdView.advancedTrade],
      [(building, 'townHall'), (building, 'monument')],
    ),
    _branchOption(
      TechnologyIdView.banking,
      specialization,
      19,
      [TechnologyIdView.advancedTrade],
      [(building, 'bank'), (wonder, 'centralBank')],
    ),
  ];
}

ResearchOptionView _branchOption(
  TechnologyIdView id,
  PlayerTechnologyEraView era,
  int cost,
  List<TechnologyIdView> parents,
  List<(TechnologyUnlockKindView, String)> unlocks, {
  TechnologyAvailabilityView availability =
      TechnologyAvailabilityView.lockedByPrerequisites,
  int progress = 0,
  int? turns,
}) => ResearchOptionView(
  era: era,
  technology: id,
  availability: availability,
  effectiveCost: cost,
  progress: progress,
  turnsRemaining: turns,
  boostDiscountBasisPoints: 0,
  prerequisites: parents,
  blockedBy: [],
  unlocks: [
    for (final (kind, target) in unlocks)
      TechnologyUnlockView(kind: kind, target: target),
  ],
);
