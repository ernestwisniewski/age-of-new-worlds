part of 'multiplayer_coordinator.dart';

extension MultiplayerArchives on MultiplayerCoordinator {
  String? get archiveAccountId => _closed ? null : _profileUserId;

  Future<MatchHistoryEntryView> readArchive(String matchId) =>
      _archiveRequest((port) => port.readArchive(matchId));

  Future<String> exportReference(String matchId) =>
      _archiveRequest((port) => port.exportReference(matchId));

  Future<MatchHistoryEntryView> inspectReference(String document) =>
      _archiveRequest((port) => port.inspectReference(document));

  Future<T> _archiveRequest<T>(
    Future<T> Function(OnlineArchivePort) action,
  ) async {
    if (_state is MultiplayerStarting) await initialize();
    final id = archiveAccountId;
    final session = _session;
    if (id == null || session is! OnlineArchivePort) {
      throw const MultiplayerSessionException(
        code: 'authentication_required',
        message: 'The online archive is unavailable.',
      );
    }
    final generation = _generation;
    final result = await action(session as OnlineArchivePort);
    if (!_isCurrent(generation) || archiveAccountId != id) {
      throw const MultiplayerSessionException(
        code: 'history_session_changed',
        message: 'The account changed during the archive request.',
      );
    }
    return result;
  }
}
