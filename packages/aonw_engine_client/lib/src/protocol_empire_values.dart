part of 'protocol_query.dart';

final class AonwEmpireStatistics {
  const AonwEmpireStatistics({
    required this.units,
    required this.readyUnits,
    required this.orderedUnits,
    required this.waitingUnits,
    required this.cities,
    required this.population,
    required this.buildings,
    required this.territoryHexes,
    required this.producingCities,
    required this.storedArtifacts,
  });

  factory AonwEmpireStatistics.fromJson(Object? source) {
    final value = readObject(source, 'AonwEmpireStatistics');
    requireKeys(value, const {
      'units',
      'readyUnits',
      'orderedUnits',
      'waitingUnits',
      'cities',
      'population',
      'buildings',
      'territoryHexes',
      'producingCities',
      'storedArtifacts',
    }, 'AonwEmpireStatistics');
    return AonwEmpireStatistics(
      units: readUnsigned(value['units'], 'units'),
      readyUnits: readUnsigned(value['readyUnits'], 'readyUnits'),
      orderedUnits: readUnsigned(value['orderedUnits'], 'orderedUnits'),
      waitingUnits: readUnsigned(value['waitingUnits'], 'waitingUnits'),
      cities: readUnsigned(value['cities'], 'cities'),
      population: readUnsigned(value['population'], 'population'),
      buildings: readUnsigned(value['buildings'], 'buildings'),
      territoryHexes: readUnsigned(value['territoryHexes'], 'territoryHexes'),
      producingCities: readUnsigned(
        value['producingCities'],
        'producingCities',
      ),
      storedArtifacts: readUnsigned(
        value['storedArtifacts'],
        'storedArtifacts',
      ),
    );
  }

  final int units;
  final int readyUnits;
  final int orderedUnits;
  final int waitingUnits;
  final int cities;
  final int population;
  final int buildings;
  final int territoryHexes;
  final int producingCities;
  final int storedArtifacts;
}

final class AonwEmpireCitySummary {
  const AonwEmpireCitySummary({
    required this.cityId,
    required this.population,
    required this.buildings,
    required this.territoryHexes,
    required this.storedArtifacts,
    required this.producing,
    required this.food,
    required this.production,
    required this.gold,
    required this.defense,
    required this.science,
  });

  factory AonwEmpireCitySummary.fromJson(Object? source) {
    final value = readObject(source, 'AonwEmpireCitySummary');
    requireKeys(value, const {
      'cityId',
      'population',
      'buildings',
      'territoryHexes',
      'storedArtifacts',
      'producing',
      'food',
      'production',
      'gold',
      'defense',
      'science',
    }, 'AonwEmpireCitySummary');
    return AonwEmpireCitySummary(
      cityId: readString(value['cityId'], 'cityId'),
      population: readUnsigned(value['population'], 'population'),
      buildings: readUnsigned(value['buildings'], 'buildings'),
      territoryHexes: readUnsigned(value['territoryHexes'], 'territoryHexes'),
      storedArtifacts: readUnsigned(
        value['storedArtifacts'],
        'storedArtifacts',
      ),
      producing: readBool(value['producing'], 'producing'),
      food: readInt(value['food'], 'food'),
      production: readInt(value['production'], 'production'),
      gold: readInt(value['gold'], 'gold'),
      defense: readInt(value['defense'], 'defense'),
      science: readInt(value['science'], 'science'),
    );
  }

  final String cityId;
  final int population;
  final int buildings;
  final int territoryHexes;
  final int storedArtifacts;
  final bool producing;
  final int food;
  final int production;
  final int gold;
  final int defense;
  final int science;
}

final class AonwEmpireUnitSummary {
  const AonwEmpireUnitSummary({
    required this.unitId,
    required this.kind,
    required this.work,
  });

  factory AonwEmpireUnitSummary.fromJson(Object? source) {
    final value = readObject(source, 'AonwEmpireUnitSummary');
    requireKeys(value, const {
      'unitId',
      'kind',
      'work',
    }, 'AonwEmpireUnitSummary');
    return AonwEmpireUnitSummary(
      unitId: readString(value['unitId'], 'unitId'),
      kind: AonwUnitKind.fromJson(value['kind']),
      work: AonwUnitWorkState.fromJson(value['work']),
    );
  }

  final String unitId;
  final AonwUnitKind kind;
  final AonwUnitWorkState work;
}

enum AonwUnitWorkState {
  ready,
  ordered,
  waiting;

  factory AonwUnitWorkState.fromJson(Object? source) {
    final name = readString(source, 'unit work state');
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw FormatException('Unknown unit work state $name.');
  }
}
