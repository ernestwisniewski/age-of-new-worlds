import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/turn_activity_view.dart';
import '../read_model/activity_history_view.dart';

enum ActivityNotificationPriority { routine, important }

final class ActivityNotification {
  const ActivityNotification(this.entry, this.priority);
  final ActivityEntryView entry;
  final ActivityNotificationPriority priority;
}

/// Bounded presentation state; authoritative details remain in activity history.
final class ActivityNotificationInbox {
  Object? _scope;
  int _baselineRevision = 0;
  int _highestSequence = 0;
  List<ActivityNotification> _items = const [];

  List<ActivityNotification> get items => _items;

  bool synchronize(Object scope, int revision) {
    if (_scope == scope && revision >= _baselineRevision) return false;
    _scope = scope;
    _baselineRevision = revision;
    _highestSequence = 0;
    _items = const [];
    return true;
  }

  bool accepts(ActivityHistoryView history, PlayerMapView player) =>
      history.recipientPlayerId == player.actorPlayerId &&
      history.currentTurn == player.turn &&
      history.category == null &&
      activityNotificationStamp(history.stamp) ==
          activityNotificationStamp(player.stamp);

  void observe(ActivityHistoryView history, PlayerMapView player) {
    if (!accepts(history, player)) return;
    final additions = <ActivityNotification>[];
    for (final entry in history.entries) {
      if (entry.sequence <= _highestSequence ||
          entry.revision <= _baselineRevision) {
        continue;
      }
      final priority = _priority(entry.kind);
      if (priority != null) {
        additions.add(ActivityNotification(entry, priority));
      }
    }
    for (final entry in history.entries) {
      if (entry.sequence > _highestSequence) _highestSequence = entry.sequence;
    }
    final next = [..._items, ...additions]..sort(_compare);
    _items = List.unmodifiable(next.take(2));
  }

  void dismiss(int sequence) => _items = List.unmodifiable(
    _items.where((item) => item.entry.sequence != sequence),
  );

  void clear() => _items = const [];
}

(int, String, String, String) activityNotificationStamp(
  SessionStampView stamp,
) => (stamp.revision, stamp.stateDigest, stamp.mapHash, stamp.rulesetHash);

int _compare(ActivityNotification first, ActivityNotification second) {
  final priority = second.priority.index.compareTo(first.priority.index);
  return priority != 0
      ? priority
      : second.entry.sequence.compareTo(first.entry.sequence);
}

ActivityNotificationPriority? _priority(TurnActivityKindView kind) {
  if (_importantEvents.contains(kind)) {
    return ActivityNotificationPriority.important;
  }
  if (_routineEvents.contains(kind)) {
    return ActivityNotificationPriority.routine;
  }
  return null;
}

const _importantEvents = {
  TurnActivityKindView.cityCaptured,
  TurnActivityKindView.cityDestroyed,
  TurnActivityKindView.unitKilled,
  TurnActivityKindView.dominationThresholdReached,
};

const _routineEvents = {
  TurnActivityKindView.cityFounded,
  TurnActivityKindView.cityBuiltBuilding,
  TurnActivityKindView.cityProducedUnit,
  TurnActivityKindView.cityBuiltWonder,
  TurnActivityKindView.wonderProductionRefunded,
  TurnActivityKindView.workerCompletedJob,
  TurnActivityKindView.mapObjectiveSecured,
  TurnActivityKindView.artifactExcavationStarted,
  TurnActivityKindView.artifactCarried,
  TurnActivityKindView.artifactStored,
};
