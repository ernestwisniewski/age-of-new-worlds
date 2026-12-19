'use strict';

// Each dedicated worker owns one Rust instance and one local game session.
const encode = new TextEncoder();
const decode = new TextDecoder('utf-8', { fatal: true });
let engine;
let session;
let stopped = false;
let pending = Promise.resolve();

function readString(pointer, size) {
  if (!pointer && size) throw new Error('Invalid byte range');
  return decode.decode(new Uint8Array(engine.memory.buffer, pointer >>> 0, size));
}

async function start() {
  const url = new URL('aonw_engine.wasm', self.location.href);
  url.search = self.location.search;
  const { instance } = await WebAssembly.instantiateStreaming(
    fetch(url, { mode: 'same-origin' }),
  );
  engine = instance.exports;
  if (engine.aonw_flutter_is_available() !== 1 ||
      typeof engine.aonw_flutter_web_input !== 'function') {
    throw new Error('Engine unavailable');
  }

  const identity = {
    clientApiVersion: engine.aonw_flutter_client_api_version(),
    buildIdentity: readString(
      engine.aonw_flutter_build_identity_data(),
      engine.aonw_flutter_build_identity_len(),
    ),
  };
  session = engine.aonw_flutter_session_new();
  if (!session) throw new Error('Session allocation failed');
  self.postMessage(JSON.stringify(identity));
}

function dispatch(request) {
  // Keep the protocol opaque. In particular, JS must never round 64-bit values.
  const bytes = encode.encode(request);
  const input = engine.aonw_flutter_web_input(bytes.length);
  if (!input) throw new Error('Input allocation failed');
  // Each allocation can grow Wasm memory and detach the previous buffer.
  new Uint8Array(engine.memory.buffer, input >>> 0, bytes.length).set(bytes);
  const response = engine.aonw_flutter_session_request(session, input, bytes.length);
  if (!response) throw new Error('Missing response');
  try {
    self.postMessage(readString(
      engine.aonw_flutter_response_data(response),
      engine.aonw_flutter_response_len(response),
    ));
  } finally {
    engine.aonw_flutter_response_free(response);
  }
}

function handle(data) {
  if (stopped) return;
  if (data === 'init' && !engine) return start();
  if (!session || data === 'init' || typeof data !== 'string') {
    throw new Error('Unexpected worker message');
  }
  if (data === 'close') {
    engine.aonw_flutter_session_free(session);
    stopped = true;
    self.postMessage('closed');
    self.close();
    return;
  }
  dispatch(data);
}

// Queue even the asynchronous initialization, preserving Dart's request order.
self.onmessage = ({ data }) => {
  pending = pending.then(() => handle(data)).catch(() => {
    // A trap may invalidate the instance. Discard it without re-entering Rust.
    stopped = true;
    self.postMessage(session ? 'fatal:request_failed' : 'fatal:startup_failed');
    self.close();
  });
};
