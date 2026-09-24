part of 'activity_workflow.dart';

const _incompatible = ActivitySessionException(
  code: 'invalid_session_protocol',
  message: 'Activity pages do not share the requested recipient boundary.',
);

ActivityHistoryView _merge(
  ActivityHistoryView page,
  ActivityHistoryView? prior,
  PlayerMapView player,
  ActivityCategoryView? category,
) {
  if (_stamp(page.stamp) != _stamp(player.stamp) ||
      page.recipientPlayerId != player.actorPlayerId ||
      page.currentTurn != player.turn ||
      page.category != category) {
    throw _incompatible;
  }
  if (prior == null) return page;
  if (page.startedAtRevision != prior.startedAtRevision ||
      page.truncated != prior.truncated ||
      page.entries.any(
        (entry) => entry.sequence >= prior.nextBeforeSequence!,
      ) ||
      prior.entries.length + page.entries.length > 2048) {
    throw _incompatible;
  }
  return ActivityHistoryView(
    stamp: page.stamp,
    recipientPlayerId: page.recipientPlayerId,
    currentTurn: page.currentTurn,
    startedAtRevision: page.startedAtRevision,
    truncated: page.truncated,
    category: category,
    nextBeforeSequence: page.nextBeforeSequence,
    entries: [...prior.entries, ...page.entries],
  );
}

void _validateTimeline(
  ActivityTimelineView timeline,
  ActivityHistoryView history,
  PlayerMapView player,
) {
  if (_stamp(timeline.stamp) != _stamp(player.stamp) ||
      timeline.recipientPlayerId != player.actorPlayerId ||
      timeline.currentTurn != player.turn ||
      timeline.startedAtRevision != history.startedAtRevision ||
      timeline.truncated != history.truncated) {
    throw _incompatible;
  }
}
