part of 'engine_game_session_gateway.dart';

final class _EngineGameActivitySession implements ActivitySessionPort {
  const _EngineGameActivitySession(this._owner);
  final EngineGameSessionGateway _owner;

  @override
  Future<ActivityHistoryView> activityHistory({
    required int expectedRevision,
    int? beforeSequence,
    ActivityCategoryView? category,
  }) => _owner._serialize(
    () => const EngineActivityGateway().history(
      readContext: _owner._context,
      send: _owner._send,
      expectedRevision: expectedRevision,
      beforeSequence: beforeSequence,
      category: category,
    ),
  );

  @override
  Future<ActivityTimelineView> activityTimeline({
    required int expectedRevision,
  }) => _owner._serialize(
    () => const EngineActivityGateway().timeline(
      readContext: _owner._context,
      send: _owner._send,
      expectedRevision: expectedRevision,
    ),
  );
}
