import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../cities/read_model/city_view.dart';
import '../../research/read_model/research_view.dart';
import '../read_model/map_view.dart';
import '../read_model/research_map_appearance.dart';

List<CityView> mapCityProjections(
  AonwPlayerViewSnapshot snapshot, {
  required String actorPlayerId,
}) {
  final architecture = cityArchitectureFor(
    snapshot.research.completedTechnologies.map(
      (item) => (
        technology: TechnologyIdView.values.byName(item.technology.name),
        catalogColumn: item.catalogColumn,
      ),
    ),
  );
  final baseHitPoints = cityBaseHitPointsForRuleset(snapshot.stamp.rulesetHash);
  final capitals = _capitalIds(snapshot.cities);
  return [
    for (final city in snapshot.cities)
      _mapCity(
        city,
        actorPlayerId: actorPlayerId,
        isCapital: capitals.contains(city.id),
        architecture: architecture,
        baseHitPoints: baseHitPoints,
      ),
  ];
}

// Keep entity order stable for patches. The archive marks the earliest known
// surviving city per founder even when it has changed hands.
Set<String> _capitalIds(List<AonwPlayerCityView> cities) {
  final earliest = <String, ({String id, int order})>{};
  for (final city in cities) {
    final origin = city.origin;
    if (origin == null) continue;
    final founder = origin.foundingOwnerPlayerId ?? city.ownerPlayerId;
    final first = earliest[founder];
    if (first == null || origin.knownOrder < first.order) {
      earliest[founder] = (id: city.id, order: origin.knownOrder);
    }
  }
  return {for (final city in earliest.values) city.id};
}

CityView _mapCity(
  AonwPlayerCityView city, {
  required String actorPlayerId,
  required CityArchitectureView architecture,
  required bool isCapital,
  required int? baseHitPoints,
}) {
  if (city.ownerPlayerId != actorPlayerId && city.ownedDetails != null) {
    throw const FormatException('Foreign city contains private details.');
  }
  return CityView(
    id: city.id,
    isCapital: isCapital,
    ownerPlayerId: city.ownerPlayerId,
    name: city.name,
    center: _cityCoordinate(city.center),
    visibleControlledHexes: [
      for (final coordinate in city.visibleControlledHexes)
        _cityCoordinate(coordinate),
    ],
    hitPoints: city.hitPoints,
    baseHitPoints: baseHitPoints,
    ownedDetails: city.ownedDetails == null
        ? null
        : OwnedCityDetailsView(
            population: city.ownedDetails!.population,
            architecture: architecture,
            storedFood: city.ownedDetails!.storedFood,
            maxHexes: city.ownedDetails!.maxHexes,
            territoryRadius: city.ownedDetails!.territoryRadius,
            workedHexes: [
              for (final coordinate in city.ownedDetails!.workedHexes)
                _cityCoordinate(coordinate),
            ],
            preferredExpansionHex:
                city.ownedDetails!.preferredExpansionHex == null
                ? null
                : _cityCoordinate(city.ownedDetails!.preferredExpansionHex!),
            buildings: [
              for (final building in city.ownedDetails!.buildings)
                building.name,
            ],
            wonders: [
              for (final wonder in city.ownedDetails!.wonders) wonder.name,
            ],
            productionQueue: city.ownedDetails!.productionQueue == null
                ? null
                : _mapProductionQueue(city.ownedDetails!.productionQueue!),
            productionOverflow: city.ownedDetails!.productionOverflow,
            specialization: city.ownedDetails!.specialization?.name,
            roadConnection: city.ownedDetails!.roadConnection,
          ),
  );
}

CityProductionQueueView _mapProductionQueue(AonwCityProductionQueue value) =>
    CityProductionQueueView(
      targetKind: value.target.kind.name,
      target: switch (value.target.kind) {
        AonwCityProductionTargetKind.building =>
          value.target.buildingType!.name,
        AonwCityProductionTargetKind.unit => value.target.unitType!.name,
        AonwCityProductionTargetKind.project => value.target.projectType!.name,
        AonwCityProductionTargetKind.wonder => value.target.wonderType!.name,
      },
      investedProduction: value.investedProduction,
      resourceAllocation: {
        for (final entry in value.resourceAllocation.entries)
          MapResource.values.byName(entry.key.name): entry.value,
      },
    );

MapHexCoordinate _cityCoordinate(AonwCoordinate value) =>
    (col: value.col, row: value.row);
