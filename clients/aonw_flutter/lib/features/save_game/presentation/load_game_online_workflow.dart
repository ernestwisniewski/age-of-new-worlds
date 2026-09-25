part of 'load_game_screen.dart';

extension _LoadGameOnlineWorkflow on _LoadGameScreenState {
  Future<void> _openHistoryReplay(MatchHistoryEntryView entry) =>
      _openArchiveReplay(entry.match.matchId, () async => entry);

  Future<void> _openActiveReplay(String matchId) =>
      _openArchiveReplay(matchId, () => widget.readOnlineArchive!(matchId));

  Future<void> _openArchiveReplay(
    String matchId,
    Future<MatchHistoryEntryView> Function() read,
  ) async {
    final open = widget.openOnlineReplay;
    final userId = widget.onlineIndex().userId;
    if (_busy || _resumingOnline || open == null || userId == null) return;
    _updateOnline(() {
      _openingReplay = true;
      _activeOnlineReplayId = matchId;
      _replayFailure = null;
    });
    ReplayOpenResultView result;
    try {
      result = await _resolveOnlineReplay(matchId, read, open, userId);
    } on Object {
      result = const ReplayOpenResultView.failed(
        ReplayFailureViewCode.incompatible,
      );
    }
    _finishOnlineReplay(result, userId);
  }

  void _finishOnlineReplay(ReplayOpenResultView result, String userId) {
    if (!mounted) return;
    final sameAccount = widget.onlineIndex().userId == userId;
    _updateOnline(() {
      _openingReplay = false;
      _activeOnlineReplayId = null;
      _replayFailure = sameAccount
          ? result.failure
          : ReplayFailureViewCode.unavailable;
    });
    if (sameAccount && result.started) widget.onReplayOpened();
  }

  Future<void> _exportOnline(String matchId) => _runTransfer(
    action: _LocalSaveTransferAction.exportSave,
    operation: () => widget.onExportOnlineSave!(matchId),
  );

  Future<void> _resumeOnline(String matchId) async {
    _updateOnline(() {
      _resumingOnline = true;
      _activeOnlineMatchId = matchId;
      _onlineFailureCode = null;
      _resumeFailure = null;
      _replayFailure = null;
      _transferResult = null;
    });
    final opened = await widget.resumeOnlineGame(matchId);
    if (!mounted) return;
    _updateOnline(() {
      _resumingOnline = false;
      _activeOnlineMatchId = null;
      if (!opened) _onlineFailureCode = 'multiplayer_match_open_failed';
    });
  }

  Future<ReplayOpenResultView> _resolveOnlineReplay(
    String matchId,
    Future<MatchHistoryEntryView> Function() read,
    Future<ReplayOpenResultView> Function(MatchHistoryEntryView, String) open,
    String userId,
  ) async {
    final entry = await read();
    if (!mounted ||
        widget.onlineIndex().userId != userId ||
        entry.match.matchId != matchId) {
      return const ReplayOpenResultView.failed(
        ReplayFailureViewCode.unavailable,
      );
    }
    return open(entry, userId);
  }

  Future<void> Function(String)? get _activeReplayAction =>
      widget.readOnlineArchive != null && widget.openOnlineReplay != null
      ? _openActiveReplay
      : null;
  Future<void> Function(String)? get _onlineExportAction =>
      widget.onExportOnlineSave != null ? _exportOnline : null;
  MatchHistoryEntryView? get _importedReference =>
      _importedOnline?.onlineAccountId == widget.onlineIndex().userId
      ? _importedOnline?.onlineEntry
      : null;
}
