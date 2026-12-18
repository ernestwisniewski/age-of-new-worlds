import 'package:aonw_flutter/features/cities/read_model/city_architecture_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/research_map_appearance.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every technology belongs to one of the four archived styles', () {
    final counts = <CityArchitectureView, int>{};
    for (final technology in TechnologyIdView.values) {
      final profile = cityArchitectureFor([
        (technology: technology, catalogColumn: 0),
      ]);
      counts.update(profile, (count) => count + 1, ifAbsent: () => 1);
    }
    expect(counts, {
      CityArchitectureView.growthCivic: 14,
      CityArchitectureView.tradeKnowledgeMaritime: 13,
      CityArchitectureView.militaryFortified: 9,
      CityArchitectureView.industryModern: 18,
    });
  });

  test(
    'the original architecture order breaks ties independent of input order',
    () {
      const growth = (technology: TechnologyIdView.storage, catalogColumn: 2);
      const trade = (technology: TechnologyIdView.navigation, catalogColumn: 2);
      const army = (
        technology: TechnologyIdView.militaryOrganization,
        catalogColumn: 2,
      );
      const industry = (
        technology: TechnologyIdView.stoneworking,
        catalogColumn: 2,
      );
      expect(cityArchitectureFor([]), CityArchitectureView.growthCivic);
      for (final (completed, profile) in [
        ([growth, trade, army, industry], CityArchitectureView.growthCivic),
        ([trade, army, industry], CityArchitectureView.tradeKnowledgeMaritime),
        ([army, industry], CityArchitectureView.militaryFortified),
        ([industry], CityArchitectureView.industryModern),
      ]) {
        expect(cityArchitectureFor(completed), profile);
        expect(cityArchitectureFor(completed.reversed), profile);
      }
    },
  );

  test(
    'every completed technology contributes its catalog column plus one',
    () {
      const early = [
        (technology: TechnologyIdView.agriculture, catalogColumn: 0),
        (technology: TechnologyIdView.animalHusbandry, catalogColumn: 1),
      ];
      expect(
        cityArchitectureFor([
          ...early,
          (technology: TechnologyIdView.navigation, catalogColumn: 2),
        ]),
        CityArchitectureView.growthCivic,
      );
      expect(
        cityArchitectureFor([
          ...early,
          (technology: TechnologyIdView.radio, catalogColumn: 9),
        ]),
        CityArchitectureView.industryModern,
      );
      expect(
        cityArchitectureFor([
          early.first,
          (technology: TechnologyIdView.navigation, catalogColumn: 2),
        ]),
        CityArchitectureView.tradeKnowledgeMaritime,
      );
      expect(
        cityArchitectureFor([
          (technology: TechnologyIdView.strategy, catalogColumn: 5),
        ]),
        CityArchitectureView.militaryFortified,
      );
    },
  );

  test('only recipient-owned improvements follow the dominant era', () {
    for (final (era, column) in [
      (PlayerTechnologyEraView.foundation, 0),
      (PlayerTechnologyEraView.settlement, 0),
      (PlayerTechnologyEraView.expansion, 1),
      (PlayerTechnologyEraView.specialization, 1),
      (PlayerTechnologyEraView.industry, 2),
      (PlayerTechnologyEraView.strategy, 3),
    ]) {
      expect(fieldImprovementColumnFor(era, ownedByRecipient: true), column);
      expect(fieldImprovementColumnFor(era, ownedByRecipient: false), 0);
    }
  });
}
