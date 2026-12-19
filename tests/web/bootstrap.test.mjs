import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { runInNewContext } from 'node:vm';

const source = readFileSync(new URL(
  '../../clients/aonw_flutter/web/flutter_bootstrap.js', import.meta.url,
), 'utf8').replace('{{flutter_js}}', '').replace('{{flutter_build_config}}', '');

function boot(hash) {
  const calls = [];
  runInNewContext(source, {
    location: { pathname: '/demo/', search: '?lang=pl', hash },
    history: {
      state: { pref: 1 },
      replaceState(state, title, url) {
        assert.equal(state.pref, 1);
        calls.push(url);
      },
    },
    _flutter: { loader: { load() { calls.push('loaded'); } } },
  });
  return calls;
}

test('reloading session-only routes starts at the menu before Flutter loads', () => {
  for (const hash of ['#/map', '#/map?x=3', '#/replay', '#/multiplayer']) {
    assert.deepEqual(boot(hash), ['/demo/?lang=pl', 'loaded']);
  }
});

test('public routes and the browser test entry retain their URL', () => {
  for (const hash of ['', '#/', '#/load-game', '#/new-game', '#/hotseat', '#/help']) {
    assert.deepEqual(boot(hash), ['loaded']);
  }
});
