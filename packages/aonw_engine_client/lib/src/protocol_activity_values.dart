import 'package:aonw_engine_client/src/protocol_coordinate.dart';
import 'package:aonw_engine_client/src/protocol_event.dart';
import 'package:aonw_engine_client/src/protocol_json.dart';
import 'package:aonw_engine_client/src/protocol_values.dart';

enum AonwActivityCategory {
  combat,
  city,
  diplomacy,
  technology,
  other;

  factory AonwActivityCategory.fromJson(Object? source) {
    final name = readString(source, 'activity category');
    return values.firstWhere(
      (entry) => entry.name == name,
      orElse: () => throw FormatException('Unknown activity category $name.'),
    );
  }
}

final class AonwActivityUnit {
  const AonwActivityUnit({
    required this.id,
    required this.ownerPlayerId,
    required this.kind,
    required this.name,
    required this.coordinate,
  });

  factory AonwActivityUnit.fromJson(Object? source) {
    final value = readObject(source, 'activity unit');
    requireKeys(value, const {
      'id',
      'ownerPlayerId',
      'kind',
      'name',
      'coordinate',
    }, 'activity unit');
    return AonwActivityUnit(
      id: _identity(value['id']),
      ownerPlayerId: _identity(value['ownerPlayerId']),
      kind: AonwUnitKind.fromJson(value['kind']),
      name: readString(value['name'], 'activity unit name'),
      coordinate: _coordinate(value['coordinate']),
    );
  }

  final String id;
  final String ownerPlayerId;
  final AonwUnitKind kind;
  final String name;
  final AonwCoordinate coordinate;
}

final class AonwActivityCity {
  const AonwActivityCity({
    required this.id,
    required this.ownerPlayerId,
    required this.name,
    required this.coordinate,
  });

  factory AonwActivityCity.fromJson(Object? source) {
    final value = readObject(source, 'activity city');
    requireKeys(value, const {
      'id',
      'ownerPlayerId',
      'name',
      'coordinate',
    }, 'activity city');
    return AonwActivityCity(
      id: _identity(value['id']),
      ownerPlayerId: _identity(value['ownerPlayerId']),
      name: readString(value['name'], 'activity city name'),
      coordinate: _coordinate(value['coordinate']),
    );
  }

  final String id;
  final String ownerPlayerId;
  final String name;
  final AonwCoordinate coordinate;
}

final class AonwActivitySubjects {
  AonwActivitySubjects({
    required List<AonwActivityUnit> units,
    required List<AonwActivityCity> cities,
  }) : units = List.unmodifiable(units),
       cities = List.unmodifiable(cities);

  factory AonwActivitySubjects.fromJson(Object? source) {
    final value = readObject(source, 'activity subjects');
    requireKeys(value, const {'units', 'cities'}, 'activity subjects');
    final units = readList(
      value['units'],
      'activity units',
      (v, _) => AonwActivityUnit.fromJson(v),
    );
    final cities = readList(
      value['cities'],
      'activity cities',
      (v, _) => AonwActivityCity.fromJson(v),
    );
    if (units.length > 3 || cities.length > 1) {
      throw const FormatException(
        'Activity context exceeds its subject bounds.',
      );
    }
    for (var i = 1; i < units.length; i++) {
      if (units[i - 1].id.compareTo(units[i].id) >= 0) {
        throw const FormatException(
          'Activity unit identities must be ordered and unique.',
        );
      }
    }
    return AonwActivitySubjects(units: units, cities: cities);
  }

  final List<AonwActivityUnit> units;
  final List<AonwActivityCity> cities;
}

final class AonwActivityRecord {
  const AonwActivityRecord({
    required this.sequence,
    required this.revision,
    required this.turn,
    required this.category,
    required this.subjects,
    required this.event,
  });

  factory AonwActivityRecord.fromJson(Object? source) {
    final value = readObject(source, 'activity record');
    requireKeys(value, const {
      'sequence',
      'revision',
      'turn',
      'category',
      'subjects',
      'event',
    }, 'activity record');
    final sequence = readUnsigned(value['sequence'], 'activity sequence');
    if (sequence == 0)
      throw const FormatException('Activity sequences start at one.');
    return AonwActivityRecord(
      sequence: sequence,
      revision: readUnsigned(value['revision'], 'activity revision'),
      turn: readUnsigned(value['turn'], 'activity turn'),
      category: AonwActivityCategory.fromJson(value['category']),
      subjects: AonwActivitySubjects.fromJson(value['subjects']),
      event: AonwClientEvent.fromJson(value['event']),
    );
  }

  final int sequence;
  final int revision;
  final int turn;
  final AonwActivityCategory category;
  final AonwActivitySubjects subjects;
  final AonwClientEvent event;
}

String _identity(Object? source) {
  final value = readString(source, 'activity identity');
  if (value.isEmpty)
    throw const FormatException('Activity identity cannot be empty.');
  return value;
}

AonwCoordinate _coordinate(Object? source) {
  final value = AonwCoordinate.fromJson(source);
  if (value.col < 0 || value.row < 0) {
    throw const FormatException('Activity coordinate is outside the map.');
  }
  return value;
}
