import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';

final class ActivityState {
  const ActivityState({
    this.category,
    this.history,
    this.timeline,
    this.loading = false,
    this.failure,
  });
  final ActivityCategoryView? category;
  final ActivityHistoryView? history;
  final ActivityTimelineView? timeline;
  final bool loading;
  final ActivityFailureCode? failure;
}

enum ActivityFailureCode { requestFailed, responseIncompatible }
