import 'dart:math' as math;

import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/turn_activity_view.dart';
import '../read_model/activity_history_view.dart';

enum ActivityNotificationPriority { routine, important }

final class ActivityNotification {
  ActivityNotification(this.entry, this.priority)
    : counts = Map.unmodifiable({entry.kind: 1});

  ActivityNotification._group(this.entry, Map<TurnActivityKindView, int> counts)
    : priority = ActivityNotificationPriority.routine,
      counts = Map.unmodifiable(counts);

  // Keep the first card's identity while its contents change under the pointer
  // or keyboard focus. Only a single event can have a location action.
  final ActivityEntryView entry;
  final ActivityNotificationPriority priority;
  final Map<TurnActivityKindView, int> counts;

  int get count => counts.values.reduce((sum, value) => sum + value);
  bool get grouped => count > 1;
}

/// Bounded presentation state; authoritative details remain in activity history.
final class ActivityNotificationInbox {
  Object? _scope;
  int _baselineRevision = 0;
  int _highestSequence = 0;
  List<ActivityNotification> _important = const [];
  ActivityNotification? _routine;

  ActivityNotification? get visibleRoutine =>
      _important.length < 2 ? _routine : null;

  List<ActivityNotification> get items =>
      List.unmodifiable([..._important, ?visibleRoutine]);

  bool synchronize(Object scope, int revision) {
    if (_scope == scope && revision >= _baselineRevision) return false;
    _scope = scope;
    _baselineRevision = revision;
    _highestSequence = 0;
    clear();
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
    final previousSequence = _highestSequence;
    final important = [..._important];
    final routine = <ActivityEntryView>[];
    final seen = <int>{};
    for (final entry in history.entries) {
      _highestSequence = math.max(_highestSequence, entry.sequence);
      if (entry.sequence <= previousSequence ||
          entry.revision <= _baselineRevision ||
          !seen.add(entry.sequence)) {
        continue;
      }
      if (_importantEvents.contains(entry.kind)) {
        important.add(
          ActivityNotification(entry, ActivityNotificationPriority.important),
        );
      } else if (_routineEvents.contains(entry.kind)) {
        routine.add(entry);
      }
    }
    important.sort((a, b) => b.entry.sequence.compareTo(a.entry.sequence));
    _important = List.unmodifiable(important.take(2));
    if (routine.isNotEmpty) _routine = _combine(routine);
  }

  ActivityNotification _combine(List<ActivityEntryView> fresh) {
    final previous = _routine;
    if (previous == null && fresh.length == 1) {
      return ActivityNotification(
        fresh.single,
        ActivityNotificationPriority.routine,
      );
    }
    // Keep only counts, in order of most recent occurrence. A partial page
    // contributes exactly its new events, never gaps between sequence numbers.
    fresh.sort((a, b) => b.sequence.compareTo(a.sequence));
    final counts = <TurnActivityKindView, int>{};
    for (final entry in fresh) {
      counts[entry.kind] = (counts[entry.kind] ?? 0) + 1;
    }
    previous?.counts.forEach((kind, count) {
      counts[kind] = (counts[kind] ?? 0) + count;
    });
    return ActivityNotification._group(previous?.entry ?? fresh.first, counts);
  }

  void dismiss(int sequence) {
    if (_routine?.entry.sequence == sequence) _routine = null;
    _important = List.unmodifiable(
      _important.where((item) => item.entry.sequence != sequence),
    );
  }

  void clear() {
    _important = const [];
    _routine = null;
  }
}

(int, String, String, String) activityNotificationStamp(
  SessionStampView stamp,
) => (stamp.revision, stamp.stateDigest, stamp.mapHash, stamp.rulesetHash);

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
