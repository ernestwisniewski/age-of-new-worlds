part of 'activity_notification_host.dart';

extension _ActivityNotificationLifecycle on _ActivityNotificationHostState {
  void _synchronize() {
    final stamp = activityNotificationStamp(widget.player.stamp);
    if (_inbox.synchronize(_scope, widget.player.stamp.revision)) {
      _cancelTimers();
      _held.clear();
      _attemptedStamp = stamp;
      _request++;
      _inFlight = false;
    }
    if (_paused) {
      _cancelTimers();
      _held.clear();
      return;
    }
    _syncTimers();
    unawaited(_refresh());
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
    _syncTimers();
  }

  void _cancelTimers() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _syncTimers() {
    if (widget.deferDisplay) {
      _cancelTimers();
      _held.clear();
      return;
    }
    final ids = {for (final item in _inbox.items) item.entry.sequence};
    for (final id in _timers.keys.toList()) {
      if (!ids.contains(id)) _timers.remove(id)?.cancel();
    }
    _held.retainAll(ids);
    for (final item in _inbox.items) {
      final id = item.entry.sequence;
      if (item.priority == ActivityNotificationPriority.routine &&
          !_held.contains(id) &&
          !_timers.containsKey(id)) {
        _timers[id] = Timer(widget.duration, () => _dismiss(id));
      }
    }
  }

  void _interact(int sequence, bool held) {
    if (held) {
      _held.add(sequence);
      _timers.remove(sequence)?.cancel();
    } else {
      _held.remove(sequence);
      if (!_paused) _syncTimers();
    }
  }

  void _dismiss(int sequence) {
    _timers.remove(sequence)?.cancel();
    _held.remove(sequence);
    _change(() => _inbox.dismiss(sequence));
  }

  void _openHistory() {
    _cancelTimers();
    _held.clear();
    _change(_inbox.clear);
    widget.onHistory();
  }
}
