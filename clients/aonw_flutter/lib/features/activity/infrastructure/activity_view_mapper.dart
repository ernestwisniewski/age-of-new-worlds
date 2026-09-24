import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/turn_activity_view.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';
import 'activity_fact_mapper.dart';

final class ActivityViewMapper {
  const ActivityViewMapper();

  ActivityHistoryView history(
    AonwActivityHistoryResult wire, {
    required MapView map,
    required PlayerMapView player,
    required int expectedRevision,
    required int? beforeSequence,
    required ActivityCategoryView? category,
  }) {
    _validateIdentity(
      wire.stamp,
      wire.recipientPlayerId,
      wire.currentTurn,
      map,
      player,
      expectedRevision,
    );
    if (wire.category?.name != category?.name ||
        (beforeSequence != null &&
            wire.entries.any((entry) => entry.sequence >= beforeSequence))) {
      throw const FormatException(
        'Activity page does not match the requested filter or cursor.',
      );
    }
    return ActivityHistoryView(
      stamp: player.stamp,
      recipientPlayerId: wire.recipientPlayerId,
      currentTurn: wire.currentTurn,
      startedAtRevision: wire.startedAtRevision,
      truncated: wire.truncated,
      category: category,
      nextBeforeSequence: wire.nextBeforeSequence,
      entries: [for (final entry in wire.entries) _entry(entry, map)],
    );
  }

  ActivityTimelineView timeline(
    AonwActivityTimelineResult wire, {
    required MapView map,
    required PlayerMapView player,
    required int expectedRevision,
  }) {
    _validateIdentity(
      wire.stamp,
      wire.recipientPlayerId,
      wire.currentTurn,
      map,
      player,
      expectedRevision,
    );
    return ActivityTimelineView(
      stamp: player.stamp,
      recipientPlayerId: wire.recipientPlayerId,
      currentTurn: wire.currentTurn,
      startedAtRevision: wire.startedAtRevision,
      truncated: wire.truncated,
      points: [
        for (final point in wire.points)
          ActivityTimelinePointView(
            turn: point.turn,
            counts: {
              ActivityCategoryView.combat: point.combat,
              ActivityCategoryView.city: point.city,
              ActivityCategoryView.diplomacy: point.diplomacy,
              ActivityCategoryView.technology: point.technology,
              ActivityCategoryView.other: point.other,
            },
          ),
      ],
    );
  }
}

ActivityEntryView _entry(AonwActivityRecord wire, MapView map) =>
    ActivityEntryView(
      sequence: wire.sequence,
      revision: wire.revision,
      turn: wire.turn,
      category: ActivityCategoryView.values.byName(wire.category.name),
      kind: TurnActivityKindView.values.byName(wire.event.kind.name),
      facts: activityFacts(wire.event),
      coordinate: switch (wire.event) {
        AonwCityClaimedHexEvent(:final coordinate) ||
        AonwMapObjectiveSecuredEvent(
          :final coordinate,
        ) => _coordinate(coordinate, map),
        AonwWorkerCompletedJobEvent(:final target) => _coordinate(target, map),
        _ => null,
      },
      subjects: [
        for (final city in wire.subjects.cities)
          ActivitySubjectView(
            id: city.id,
            ownerPlayerId: city.ownerPlayerId,
            name: city.name,
            coordinate: _coordinate(city.coordinate, map),
          ),
        for (final unit in wire.subjects.units)
          ActivitySubjectView(
            id: unit.id,
            ownerPlayerId: unit.ownerPlayerId,
            name: unit.name,
            unitKind: VisibleUnitKind.values.byName(unit.kind.name),
            coordinate: _coordinate(unit.coordinate, map),
          ),
      ],
    );

MapHexCoordinate _coordinate(AonwCoordinate value, MapView map) {
  final coordinate = (col: value.col, row: value.row);
  if (!map.contains(coordinate)) {
    throw const FormatException('Historical subject is outside the map.');
  }
  return coordinate;
}

void _validateIdentity(
  AonwSessionStamp stamp,
  String recipient,
  int turn,
  MapView map,
  PlayerMapView player,
  int revision,
) {
  final current = player.stamp;
  if (revision != current.revision ||
      recipient != player.actorPlayerId ||
      turn != player.turn ||
      (stamp.revision, stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
          (
            revision,
            current.stateDigest,
            current.mapHash,
            current.rulesetHash,
          ) ||
      stamp.mapHash != map.contentHash) {
    throw const FormatException(
      'Activity response belongs to another recipient state.',
    );
  }
}
