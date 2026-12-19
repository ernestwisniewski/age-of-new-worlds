import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:js_interop';

import 'package:aonw_engine_client/src/api.dart';
import 'package:aonw_engine_client/src/native_identity.dart';
import 'package:web/web.dart' as web;

// Browser loading is asynchronous. Never advertise compatibility until the
// worker has returned the version exported by the loaded Rust module.
AonwNativeIdentity _identity = const AonwNativeIdentity(
  status: AonwNativeIdentityStatus.unavailable,
  clientApiVersion: 0,
  buildIdentity: '',
);

AonwNativeIdentity get aonwEngineClientIdentity => _identity;
bool get aonwEngineClientAvailable => _identity.isCompatible;

Future<AonwEngineSession?> createAonwEngineSession() async {
  const version = String.fromEnvironment('AONW_WEB_ENGINE_VERSION');
  final uri = Uri(
    path: 'aonw_worker.js',
    queryParameters: version.isEmpty ? null : {'v': version},
  );
  _WebEngineSession? session;
  try {
    session = _WebEngineSession(web.Worker(uri.toString().toJS));
    final response = jsonDecode(await session._send('init'));
    if (response case {
      'clientApiVersion': final int api,
      'buildIdentity': final String build,
    }) {
      _identity = AonwNativeIdentity.evaluate(
        runtimeAvailable: true,
        clientApiVersion: api,
        buildIdentity: build,
      );
      if (_identity.isCompatible) return session;
    } else {
      _identity = const AonwNativeIdentity.unreadable();
    }
  } on Object {
    _identity = const AonwNativeIdentity.unreadable();
  }
  session?._terminate();
  return null;
}

/// Exactly one worker per session. A trap or timeout invalidates the entire
/// queue: a late reply must never be delivered to a subsequent command.
final class _WebEngineSession implements AonwEngineSession {
  _WebEngineSession(this._worker) {
    _worker
      ..onmessage = _receive.toJS
      ..onmessageerror = _onError.toJS
      ..onerror = _onError.toJS;
  }

  final web.Worker _worker;
  final Queue<Completer<String>> _pending = Queue<Completer<String>>();
  Timer? _timer;
  bool _terminated = false;
  Future<void>? _closing;

  @override
  Future<String> requestJson(String request) {
    if (_terminated || _closing != null) {
      throw StateError('Engine session is closed.');
    }
    if (request == 'init' || request == 'close') {
      throw const FormatException('Expected an engine JSON request.');
    }
    return _send(request);
  }

  Future<String> _send(String data) {
    final reply = Completer<String>();
    _pending.add(reply);
    if (_pending.length == 1) _startTimeout();
    try {
      _worker.postMessage(data.toJS);
    } on Object {
      _terminate();
    }
    return reply.future;
  }

  void _startTimeout() {
    _timer = Timer(const Duration(seconds: 90), _terminate);
  }

  void _receive(web.MessageEvent event) {
    final data = event.data;
    if (_pending.isEmpty || data == null || !data.isA<JSString>()) {
      _terminate();
      return;
    }
    final value = (data as JSString).toDart;
    if (value.startsWith('fatal:')) {
      _terminate();
      return;
    }
    _timer?.cancel();
    _pending.removeFirst().complete(value);
    if (_pending.isNotEmpty) _startTimeout();
  }

  void _onError(web.Event _) => _terminate();

  void _terminate() {
    if (_terminated) return;
    _terminated = true;
    _timer?.cancel();
    _worker.terminate();
    while (_pending.isNotEmpty) {
      _pending.removeFirst().completeError(StateError('Engine worker failed.'));
    }
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    if (_terminated) return;
    try {
      if (await _send('close') != 'closed') {
        throw StateError('Unexpected engine close response.');
      }
    } finally {
      _terminate();
    }
  }
}
