import '../../cities/read_model/city_architecture_view.dart';
import '../../research/read_model/research_view.dart';
import 'player_map_view.dart';

/// Completed technologies contribute their authored column plus one.
/// The sprite row order also breaks ties, including the empty starting set.
CityArchitectureView cityArchitectureFor(
  Iterable<({TechnologyIdView technology, int catalogColumn})> completed,
) {
  final scores = List<int>.filled(CityArchitectureView.values.length, 0);
  for (final item in completed) {
    scores[_architecture[item.technology]!.index] += item.catalogColumn + 1;
  }
  var best = CityArchitectureView.growthCivic;
  for (final profile in CityArchitectureView.values) {
    if (scores[profile.index] > scores[best.index]) best = profile;
  }
  return best;
}

/// An improvement with no known recipient ownership uses the neutral sprite.
int fieldImprovementColumnFor(
  PlayerTechnologyEraView era, {
  required bool ownedByRecipient,
}) {
  if (!ownedByRecipient) return 0;
  return switch (era) {
    PlayerTechnologyEraView.foundation ||
    PlayerTechnologyEraView.settlement => 0,
    PlayerTechnologyEraView.expansion ||
    PlayerTechnologyEraView.specialization => 1,
    PlayerTechnologyEraView.industry => 2,
    PlayerTechnologyEraView.strategy => 3,
  };
}

const _architecture = <TechnologyIdView, CityArchitectureView>{
  TechnologyIdView.agriculture: CityArchitectureView.growthCivic,
  TechnologyIdView.animalHusbandry: CityArchitectureView.growthCivic,
  TechnologyIdView.storage: CityArchitectureView.growthCivic,
  TechnologyIdView.waterEngineering: CityArchitectureView.growthCivic,
  TechnologyIdView.irrigation: CityArchitectureView.growthCivic,
  TechnologyIdView.construction: CityArchitectureView.growthCivic,
  TechnologyIdView.medicine: CityArchitectureView.growthCivic,
  TechnologyIdView.administration: CityArchitectureView.growthCivic,
  TechnologyIdView.civilService: CityArchitectureView.growthCivic,
  TechnologyIdView.law: CityArchitectureView.growthCivic,
  TechnologyIdView.urbanPlanning: CityArchitectureView.growthCivic,
  TechnologyIdView.bureaucracy: CityArchitectureView.growthCivic,
  TechnologyIdView.specialization: CityArchitectureView.growthCivic,
  TechnologyIdView.urbanization: CityArchitectureView.growthCivic,
  TechnologyIdView.trade: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.writing: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.advancedTrade: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.banking: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.economy: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.education: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.mathematics: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.scientificMethod:
      CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.fishing: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.navigation: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.shipbuilding: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.cartography: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.navalDoctrine: CityArchitectureView.tradeKnowledgeMaritime,
  TechnologyIdView.hunting: CityArchitectureView.militaryFortified,
  TechnologyIdView.militaryOrganization: CityArchitectureView.militaryFortified,
  TechnologyIdView.horsebackRiding: CityArchitectureView.militaryFortified,
  TechnologyIdView.logistics: CityArchitectureView.militaryFortified,
  TechnologyIdView.tactics: CityArchitectureView.militaryFortified,
  TechnologyIdView.fortifications: CityArchitectureView.militaryFortified,
  TechnologyIdView.siegecraft: CityArchitectureView.militaryFortified,
  TechnologyIdView.strategy: CityArchitectureView.militaryFortified,
  TechnologyIdView.nationalism: CityArchitectureView.militaryFortified,
  TechnologyIdView.mining: CityArchitectureView.industryModern,
  TechnologyIdView.woodworking: CityArchitectureView.industryModern,
  TechnologyIdView.craftsmanship: CityArchitectureView.industryModern,
  TechnologyIdView.stoneworking: CityArchitectureView.industryModern,
  TechnologyIdView.metallurgy: CityArchitectureView.industryModern,
  TechnologyIdView.engineering: CityArchitectureView.industryModern,
  TechnologyIdView.guilds: CityArchitectureView.industryModern,
  TechnologyIdView.ironWorking: CityArchitectureView.industryModern,
  TechnologyIdView.coalMining: CityArchitectureView.industryModern,
  TechnologyIdView.machinery: CityArchitectureView.industryModern,
  TechnologyIdView.steel: CityArchitectureView.industryModern,
  TechnologyIdView.steamPower: CityArchitectureView.industryModern,
  TechnologyIdView.electricity: CityArchitectureView.industryModern,
  TechnologyIdView.combustion: CityArchitectureView.industryModern,
  TechnologyIdView.flight: CityArchitectureView.industryModern,
  TechnologyIdView.massProduction: CityArchitectureView.industryModern,
  TechnologyIdView.radio: CityArchitectureView.industryModern,
  TechnologyIdView.nuclearPhysics: CityArchitectureView.industryModern,
};
