part of 'activity_notification_host.dart';

extension _ActivityNotificationLifecycle on _ActivityNotificationHostState {
  void _synchronize() {
    _damage.observe(widget.session, widget.player);
    final stamp = activityNotificationStamp(widget.player.stamp);
    if (_inbox.synchronize(_scope, widget.player.stamp.revision)) {
      _cancelTimer();
      _held = false;
      _attemptedStamp = stamp;
      _request++;
      _inFlight = false;
    }
    _syncTimer();
    if (!_paused) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final stamp = activityNotificationStamp(widget.player.stamp);
    if (!_canRead(stamp)) return;
    _attemptedStamp = stamp;
    _inFlight = true;
    final request = ++_request;
    final scope = _scope;
    try {
      final history = await widget.readLatest();
      _receive(request, scope, stamp, history);
    } on Object {
      // Optional presentation reads never replace the authoritative game state.
    } finally {
      if (_currentRequest(request)) {
        _inFlight = false;
        unawaited(_refresh());
      }
    }
  }

  bool _canRead(Object stamp) =>
      !_paused && !_inFlight && _attemptedStamp != stamp;
  bool _currentRequest(int request) => mounted && request == _request;

  void _receive(
    int request,
    Object scope,
    Object stamp,
    ActivityHistoryView? history,
  ) {
    if (!_currentRequest(request)) return;
    if (_paused) {
      _attemptedStamp = null;
      return;
    }
    if (scope != _scope ||
        stamp != activityNotificationStamp(widget.player.stamp) ||
        history == null) {
      return;
    }
    _change(() => _inbox.observe(history, widget.player));
    _syncTimer();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
    _timed = null;
  }

  void _syncTimer() {
    final item = _inbox.visibleRoutine;
    if (_paused ||
        widget.deferDisplay ||
        _damage.pending.isNotEmpty ||
        item == null) {
      _cancelTimer();
      _held = false;
      return;
    }
    // A changed group gets a full reading interval. Rereading the same page
    // or inserting a separate important card must not extend it.
    if (_held || identical(item, _timed)) return;
    _cancelTimer();
    _timed = item;
    _timer = Timer(widget.duration, () => _dismiss(item.entry.sequence));
  }

  void _interact(int sequence, bool held) {
    if (_inbox.visibleRoutine?.entry.sequence != sequence) return;
    _held = held;
    if (held) {
      _cancelTimer();
    } else {
      _syncTimer();
    }
  }

  void _dismiss(int sequence) {
    _change(() => _inbox.dismiss(sequence));
    _syncTimer();
  }

  void _openHistory() {
    _change(_inbox.clear);
    _syncTimer();
    widget.onHistory();
  }
}
