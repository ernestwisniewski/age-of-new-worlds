import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

import '../../support/map_test_fixture.dart';

const unrestForecast = PlayerStabilityBreakdownView(
  baseOrder: 6,
  buildingSources: 3,
  luxurySources: 2,
  technologySources: 2,
  artifactSources: 1,
  wonderSources: 2,
  cityCost: 6,
  populationCost: 3,
  cohesionCost: 2,
  conqueredCityCost: 3,
  warWearinessCost: 5,
  hegemonyTax: 1,
  sourceTotal: 16,
  costTotal: 20,
  relativeStandingAdjustment: -1,
  effectiveNet: -5,
  band: PlayerStabilityBandView.unrest,
);

PlayerMapView stabilityPlayer({
  PlayerStabilityBreakdownView stability = unrestForecast,
  int applied = -2,
  bool atWar = true,
  List<CityView>? cities,
}) {
  final base = testMapScene(
    cols: 8,
    units: [testVisibleUnit()],
    cities:
        cities ??
        [
          for (var i = 0; i < 4; i++)
            testCityView(
              id: 'city-$i',
              name: 'City $i',
              center: (col: 2 * i, row: 1),
              population: 8 - i,
            ),
        ],
    diplomacy: DiplomacyView(
      relations: [
        if (atWar)
          const DiplomaticRelationView(
            counterpartPlayerId: 'other',
            status: DiplomaticRelationStatusView.war,
            relationScore: -60,
            statusExpiresOnTurn: null,
            lastChangedTurn: null,
            lastChangeReason: null,
          ),
      ],
      proposals: const [],
      messages: const [],
      resourceTradeAgreements: const [],
    ),
  ).player;
  final forecast = base.economy.forecast;
  return PlayerMapView(
    actorPlayerId: base.actorPlayerId,
    stamp: base.stamp,
    turnMode: base.turnMode,
    participants: base.participants,
    fog: base.fog,
    research: base.research,
    victory: base.victory,
    turnView: base.turnView,
    diplomacy: base.diplomacy,
    cities: base.cities,
    units: base.units,
    economy: PlayerEconomyView(
      strategicResourceInventory: base.economy.strategicResourceInventory,
      gold: forecast.treasury,
      warWeariness: stability.warWearinessCost,
      stabilityNet: applied,
      strategicResourceShortages: const [],
      strategicResourceStockpile: const [],
      strategicResourceOutput: const [],
      strategicResourceSources: const [],
      forecast: PlayerEconomyForecastView(
        treasury: forecast.treasury,
        cityIncome: forecast.cityIncome,
        projectIncome: forecast.projectIncome,
        grossIncome: forecast.grossIncome,
        netPerTurn: forecast.netPerTurn,
        citySources: forecast.citySources,
        projectSources: forecast.projectSources,
        upkeep: forecast.upkeep,
        stability: stability,
      ),
    ),
  );
}
