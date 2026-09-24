import '../../map/read_model/player_map_view.dart';
import 'activity_history_view.dart';

final class ActivityTimelinePointView {
  ActivityTimelinePointView({
    required this.turn,
    required Map<ActivityCategoryView, int> counts,
  }) : counts = Map.unmodifiable(counts);
  final int turn;
  final Map<ActivityCategoryView, int> counts;
}

final class ActivityTimelineView {
  ActivityTimelineView({
    required this.stamp,
    required this.recipientPlayerId,
    required this.currentTurn,
    required this.startedAtRevision,
    required this.truncated,
    required List<ActivityTimelinePointView> points,
  }) : points = List.unmodifiable(points);
  final SessionStampView stamp;
  final String recipientPlayerId;
  final int currentTurn;
  final int startedAtRevision;
  final bool truncated;
  final List<ActivityTimelinePointView> points;
}
