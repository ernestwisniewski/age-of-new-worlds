import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/turn_activity_view.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';
import 'activity_state.dart';

/// One recipient's recorded milestones. The timeline covers the retained log
/// even when the previous turn does not fit on the first page of history.
final class CompletedTurnSummary {
  const CompletedTurnSummary._(this.turn, this.count, this.highlights);

  final int turn;
  final int count;
  final List<ActivityEntryView> highlights;

  static CompletedTurnSummary? forPlayer(
    PlayerMapView player,
    ActivityState? state,
  ) {
    if (player.turn <= 1 ||
        state == null ||
        state.loading ||
        state.failure != null ||
        state.category != null) {
      return null;
    }
    final history = state.history;
    final timeline = state.timeline;
    if (history == null ||
        timeline == null ||
        !_matches(player, history, timeline)) {
      return null;
    }
    final turn = player.turn - 1;
    final point = timeline.points
        .where((value) => value.turn == turn)
        .firstOrNull;
    if (point == null) return _emptyTurn(turn, history, timeline);
    final count = point.counts.values.fold<int>(0, (a, b) => a + b);
    return CompletedTurnSummary._(turn, count, _highlights(history, turn));
  }

  static List<ActivityEntryView> _highlights(
    ActivityHistoryView history,
    int turn,
  ) {
    final kinds = <TurnActivityKindView>{};
    final highlights = <ActivityEntryView>[];
    for (final entry in history.entries) {
      if (entry.turn != turn || !kinds.add(entry.kind)) continue;
      highlights.add(entry);
      if (highlights.length == 2) break;
    }
    return List.unmodifiable(highlights);
  }

  static bool _matches(
    PlayerMapView player,
    ActivityHistoryView history,
    ActivityTimelineView timeline,
  ) =>
      history.category == null &&
      history.currentTurn == player.turn &&
      timeline.currentTurn == player.turn &&
      history.recipientPlayerId == player.actorPlayerId &&
      timeline.recipientPlayerId == player.actorPlayerId &&
      history.stamp.matches(player.stamp) &&
      timeline.stamp.matches(player.stamp) &&
      history.startedAtRevision == timeline.startedAtRevision &&
      history.truncated == timeline.truncated;

  static CompletedTurnSummary? _emptyTurn(
    int turn,
    ActivityHistoryView history,
    ActivityTimelineView timeline,
  ) {
    // Rust omits empty turns. A gap before the oldest retained event may
    // instead be outside the recording window of a trimmed log or older save.
    final partial = timeline.truncated || timeline.startedAtRevision > 0;
    if (partial && !timeline.points.any((point) => point.turn < turn)) {
      return null;
    }
    if (history.entries.any((entry) => entry.turn == turn)) return null;
    return CompletedTurnSummary._(turn, 0, const []);
  }
}
