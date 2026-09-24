import '../../map/read_model/player_map_view.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';

abstract interface class ActivitySessionPort {
  Future<ActivityHistoryView> activityHistory({
    required int expectedRevision,
    int? beforeSequence,
    ActivityCategoryView? category,
  });
  Future<ActivityTimelineView> activityTimeline({
    required int expectedRevision,
  });
}

final class ActivitySessionException implements Exception {
  const ActivitySessionException({
    required this.code,
    required this.message,
    this.diagnosticCause,
    this.diagnosticStackTrace,
    this.resyncedPlayer,
  });
  final String code;
  final String message;
  final Object? diagnosticCause;
  final StackTrace? diagnosticStackTrace;
  final PlayerMapView? resyncedPlayer;
}
