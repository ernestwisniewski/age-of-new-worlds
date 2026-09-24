import 'package:aonw_flutter/features/activity/application/activity_session_port.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_timeline_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

final class FakeActivitySession implements ActivitySessionPort {
  FakeActivitySession({required this.player});
  final PlayerMapView player;
  final requests =
      <({int revision, int? cursor, ActivityCategoryView? category})>[];
  int timelineRequests = 0;
  Future<ActivityHistoryView> Function(int, int?, ActivityCategoryView?)?
  onHistory;
  Future<ActivityTimelineView> Function(int)? onTimeline;

  @override
  Future<ActivityHistoryView> activityHistory({
    required int expectedRevision,
    int? beforeSequence,
    ActivityCategoryView? category,
  }) async {
    requests.add((
      revision: expectedRevision,
      cursor: beforeSequence,
      category: category,
    ));
    return onHistory == null
        ? ActivityHistoryView(
            stamp: player.stamp,
            recipientPlayerId: player.actorPlayerId,
            currentTurn: player.turn,
            startedAtRevision: player.stamp.revision,
            truncated: false,
            category: category,
            nextBeforeSequence: null,
            entries: [],
          )
        : onHistory!(expectedRevision, beforeSequence, category);
  }

  @override
  Future<ActivityTimelineView> activityTimeline({
    required int expectedRevision,
  }) async {
    timelineRequests += 1;
    return onTimeline == null
        ? ActivityTimelineView(
            stamp: player.stamp,
            recipientPlayerId: player.actorPlayerId,
            currentTurn: player.turn,
            startedAtRevision: player.stamp.revision,
            truncated: false,
            points: [],
          )
        : onTimeline!(expectedRevision);
  }
}
