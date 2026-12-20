import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { test } from 'node:test';
import { runInNewContext } from 'node:vm';

const webDir = process.env.AONW_WEB_DIR;
const source = readFileSync(webDir
  ? join(webDir, 'aonw_worker.js')
  : new URL('../../clients/aonw_flutter/web/aonw_worker.js', import.meta.url), 'utf8');

// Load the exact browser script, sending requests before the Wasm fetch resolves.
async function exchange(messages, wasm, fetch) {
  const replies = [];
  let closeCount = 0;
  let closed;
  const done = new Promise((resolve) => { closed = resolve; });
  const self = {
    location: new URL('https://example.test/games/aonw_worker.js?v=123'),
    postMessage: (data) => replies.push(data),
    close() { closeCount++; closed(); },
  };
  runInNewContext(source, {
    self, WebAssembly: wasm, URL, TextEncoder, TextDecoder, Uint8Array, fetch,
  });
  for (const data of messages) self.onmessage({ data });
  await done;
  await new Promise(setImmediate);
  assert.equal(closeCount, 1);
  return replies;
}

function fakeEngine() {
  const memory = new WebAssembly.Memory({ initial: 1 });
  const name = new TextEncoder().encode('test/0.0.1');
  new Uint8Array(memory.buffer, 4, name.length).set(name);
  const released = [];
  let size;
  const exports = {
    memory,
    aonw_flutter_is_available: () => 1,
    aonw_flutter_client_api_version: () => 91,
    aonw_flutter_build_identity_data: () => 4,
    aonw_flutter_build_identity_len: () => name.length,
    aonw_flutter_session_new: () => 32,
    aonw_flutter_session_free: (ptr) => released.push(ptr),
    aonw_flutter_web_input() { memory.grow(1); return 1024; },
    aonw_flutter_session_request(session, input, length) {
      assert.equal(session, 32);
      assert.equal(input, 1024);
      size = length;
      memory.grow(1);
      return 64;
    },
    aonw_flutter_response_data: () => 1024,
    aonw_flutter_response_len: () => size,
    aonw_flutter_response_free: (ptr) => released.push(ptr),
  };
  const wasm = { instantiateStreaming: async () => ({ instance: { exports } }) };
  return { exports, wasm, released };
}

test('retains the build query, preserves UTF-8 and numeric text, frees handles in order', async () => {
  const { wasm, released } = fakeEngine();
  const inputs = ['{"name":"Żółć 🌊"}', '{"seed":9223372036854775807}'];
  const urls = [];
  const replies = await exchange(['init', ...inputs, 'close'], wasm, (url) => urls.push(url.href));
  assert.deepEqual(urls, ['https://example.test/games/aonw_engine.wasm?v=123']);
  assert.deepEqual(JSON.parse(replies[0]), { clientApiVersion: 91, buildIdentity: 'test/0.0.1' });
  assert.deepEqual(replies.slice(1), [...inputs, 'closed']);
  assert.deepEqual(released, [64, 64, 32]);
});

test('rejects missing engine and invalid startup sequences', async () => {
  const { wasm, exports } = fakeEngine();
  exports.aonw_flutter_is_available = () => 0;
  for (const messages of [['init', 'close'], ['{}'], ['close']]) {
    assert.deepEqual(await exchange(messages, wasm, () => {}), ['fatal:startup_failed']);
  }
});

test('rejects an HTML fallback page served in place of the Wasm module', async () => {
  const replies = await exchange(['init', '{}', 'close'], WebAssembly, async () =>
    new Response('<html></html>', { headers: { 'Content-Type': 'text/html' } }));
  assert.deepEqual(replies, ['fatal:startup_failed']);
});

test('discards a trapped session and pending calls without leaking the request', async () => {
  const { wasm, exports, released } = fakeEngine();
  exports.aonw_flutter_session_request = () => { throw new Error('confidential'); };
  const replies = await exchange(['init', '{}', '{}', 'close'], wasm, () => {});
  assert.deepEqual(replies.slice(1), ['fatal:request_failed']);
  assert.deepEqual(released, []);
});

test('releases the response even when its byte range is invalid', async () => {
  const { wasm, exports, released } = fakeEngine();
  exports.aonw_flutter_response_data = () => 0;
  const replies = await exchange(['init', '{}'], wasm, () => {});
  assert.deepEqual(replies.slice(1), ['fatal:request_failed']);
  assert.deepEqual(released, [64]);
});

test('compiled worker opens the starter map and exports a save', {
  skip: !webDir && 'set AONW_WEB_DIR to the built web directory',
}, async () => {
  const asset = (path) => readFileSync(new URL('../../clients/aonw_flutter/assets/' + path,
    import.meta.url), 'utf8');
  const mapDocument = asset('maps/aonw2_starter/map.json');
  const scenarioDocument = asset('scenarios/aonw2_starter.json');
  const identity = readFileSync(new URL(
    '../../packages/aonw_engine_client/lib/src/native_identity.dart', import.meta.url), 'utf8');
  const apiVersion = Number(identity.match(/aonwClientApiVersion = (\d+)/)[1]);
  const buildIdentity = identity.match(/aonwExpectedNativeBuildIdentity = '([^']+)'/)[1];
  const requests = [
    { type: 'capabilities' },
    { type: 'inspectMap', mapDocument },
    { type: 'openSession', mapDocument, scenarioDocument, actorPlayerId: 'preview-player' },
    { type: 'snapshot' },
    { type: 'exportSave' },
  ].map((request) => JSON.stringify({ apiVersion, request }));
  const bytes = readFileSync(join(webDir, 'aonw_engine.wasm'));
  const module = await WebAssembly.compile(bytes);
  assert.equal(WebAssembly.Module.customSections(module, 'name').length, 0,
    'The release engine should omit the Rust symbol table');
  const replies = await exchange(['init', ...requests, 'close'], WebAssembly, async () =>
    new Response(bytes, { headers: { 'Content-Type': 'application/wasm' } }));
  assert.deepEqual(JSON.parse(replies.shift()), { clientApiVersion: apiVersion, buildIdentity });
  assert.equal(replies.pop(), 'closed');
  assert.equal(replies.length, requests.length);
  const outcomes = replies.map((message) => JSON.parse(message).outcome);
  for (const outcome of outcomes) assert.equal(outcome.status, 'success', outcome.error?.code);
  assert.equal(outcomes[1].response.map.mapId, 'aonw2_starter');
  assert.equal(outcomes[1].response.map.tiles.length, 49);
});
