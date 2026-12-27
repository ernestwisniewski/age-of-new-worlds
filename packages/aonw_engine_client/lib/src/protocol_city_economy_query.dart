part of 'protocol_query.dart';

final class AonwCityEconomyDetailsResult extends AonwQueryResult {
  const AonwCityEconomyDetailsResult({
    required this.stamp,
    required this.cityId,
    required this.details,
  });

  factory AonwCityEconomyDetailsResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'cityId',
      'details',
    }, 'city economy details');
    return AonwCityEconomyDetailsResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      cityId: readString(value['cityId'], 'city economy identity'),
      details: AonwCityEconomyDetails.fromJson(value['details']),
    );
  }

  final AonwSessionStamp stamp;
  final String cityId;
  final AonwCityEconomyDetails details;
}

final class AonwCityEconomyDetails {
  AonwCityEconomyDetails({
    required List<AonwCityYieldContribution> tileContributions,
    required this.tileYield,
    required List<AonwCityEconomySource> sources,
    required this.grossYield,
    required this.netYield,
    required this.growth,
    required this.science,
    required this.cohesion,
    required this.maxControlledHexes,
    required this.project,
  }) : tileContributions = List.unmodifiable(tileContributions),
       sources = List.unmodifiable(sources);

  factory AonwCityEconomyDetails.fromJson(Object? source) {
    final value = readObject(source, 'city economy details');
    requireKeys(value, const {
      'tileContributions',
      'tileYield',
      'sources',
      'grossYield',
      'netYield',
      'growth',
      'science',
      'cohesion',
      'maxControlledHexes',
      'project',
    }, 'city economy details');
    return AonwCityEconomyDetails(
      tileContributions: readList(
        value['tileContributions'],
        'city tile contributions',
        (item, _) => AonwCityYieldContribution.fromJson(item),
      ),
      tileYield: AonwYieldValue.fromJson(value['tileYield']),
      sources: readList(
        value['sources'],
        'city income sources',
        (item, _) => AonwCityEconomySource.fromJson(item),
      ),
      grossYield: AonwYieldValue.fromJson(value['grossYield']),
      netYield: AonwYieldValue.fromJson(value['netYield']),
      growth: AonwCityGrowthDetails.fromJson(value['growth']),
      science: AonwCityScienceDetails.fromJson(value['science']),
      cohesion: AonwCityCohesionDetails.fromJson(value['cohesion']),
      maxControlledHexes: readInt(value['maxControlledHexes'], 'city capacity'),
      project: value['project'] == null
          ? null
          : AonwCityEconomyProject.fromJson(value['project']),
    );
  }

  final List<AonwCityYieldContribution> tileContributions;
  final AonwYieldValue tileYield;
  final List<AonwCityEconomySource> sources;
  final AonwYieldValue grossYield;
  final AonwYieldValue netYield;
  final AonwCityGrowthDetails growth;
  final AonwCityScienceDetails science;
  final AonwCityCohesionDetails cohesion;
  final int maxControlledHexes;
  final AonwCityEconomyProject? project;
}

final class AonwCityEconomySource {
  const AonwCityEconomySource({
    required this.kind,
    required this.count,
    required this.value,
  });

  factory AonwCityEconomySource.fromJson(Object? source) {
    final value = readObject(source, 'AonwCityEconomySource');
    requireKeys(value, const {
      'kind',
      'count',
      'value',
    }, 'AonwCityEconomySource');
    return AonwCityEconomySource(
      kind: AonwCityEconomySourceKind.fromJson(value['kind']),
      count: readUnsigned(value['count'], 'count'),
      value: AonwYieldValue.fromJson(value['value']),
    );
  }

  final AonwCityEconomySourceKind kind;
  final int count;
  final AonwYieldValue value;
}

enum AonwCityEconomySourceKind {
  center,
  population,
  worker,
  passiveImprovement,
  artifact,
  buildings,
  wonders,
  technology,
  specialization,
  technologyGoldBonus,
  wonderGoldBonus,
  stability,
  wonderProductionBonus,
  populationUpkeep,
  wealthProject,
  roadConnection;

  factory AonwCityEconomySourceKind.fromJson(Object? source) {
    final name = readString(source, 'city economy source');
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    throw FormatException('Unknown city economy source $name.');
  }
}
