# Browser client

![Two scouts survey a river valley and a distant settlement at sunrise.](images/expedition.jpg)

Single-player with AI and local hotseat run entirely in the browser. The
Flutter client starts a Rust WebAssembly worker for each local session.
Online multiplayer is disabled for this target. No Serverpod stack is needed.

Use the [pinned SDKs](README.md#run-the-game), rustup and Python 3.10 or later.
Run these commands from the repository root.

```sh
make web-setup     # once per pinned toolchain, via rustup
make run-web       # build and serve http://127.0.0.1:7357
```

For a release bundle without a server, run `make build-web`.

Open the HTTP address printed by the server. Override the port with
`WEB_PORT=8000`. Keep the same host, port and browser profile between sessions.
Saves, automatic saves, backups and replays use IndexedDB for that origin.
Clearing site data removes them. Reloading a live map or replay returns to
the menu. Use Load Game to resume a saved turn.

Audio starts after the first click, tap or key press. The browser requests
music directly from the asset URL and loads effects as needed. To check a
cold start, disable the browser cache and reload the menu without interacting.
No music or effect files should be requested until the first input.

## Test in Chrome

Run `make test-web` with Node.js 22+ and Chrome or Chromium available.
Set `CHROME_EXECUTABLE` if the browser is outside the standard paths.
Tests use a separate bundle in `build/web-test` and a fresh profile for each
Flutter target, Wasm and JavaScript. Both run the same Rust worker.

| Check | Expected behavior |
| --- | --- |
| Startup | The production menu and engine handshake succeed. |
| Play | Open all five maps in Hotseat. Check movement, stale revisions and AI. |
| Save and reload | On Dravonia, move a unit, inspect Options and Diplomacy, save, then open a fresh client. The restored position and state digest must match. |
| Storage | Restore saves and replays and exercise rollback on failure. |
| Rendering | Check corners, panning and fog coverage in both phone orientations at fractional zoom. A blank crop or incorrect mask fails the run. |

For a quick check without Flutter or Rust, run `make web-runner-test` and
`node --test tests/web/*.test.mjs`. These exercise the runner and worker
without the compiled module. The runner tests also run in `make ci`.

To check the compiled worker without launching a browser, build a fresh
bundle first. The extra test opens Starter and exports a save.

```sh
make build-web
AONW_WEB_DIR=build/web node --test tests/web/*.test.mjs
```

## Manual tests and other browsers

If Chrome cannot launch headlessly, run
`make test-web WEB_TEST_FLAGS=--manual` in the terminal. In a browser with
Wasm support, open the two printed loopback URLs one at a time, in either
order. Keep each tab in the foreground until the terminal reports its
result. Both pages must pass. To repeat a run with the same build, use
`python3 -B tool/test_web.py build/web-test --manual --timeout 240`.
The timeout is in seconds per target. The second target gets a fresh
timeout as soon as the first target passes.

To test the production loader in Safari, Firefox or Chrome, run one command
at a time. Open the printed URL in the named browser on the same machine
and keep the test tab in the foreground until the terminal reports success.

```sh
make test-web WEB_TEST_FLAGS="--browser safari"
python3 -B tool/test_web.py build/web-test --browser firefox
```

The second command reuses the first build. Any browser can build first
by changing the flag. The runner checks the browser's user agent to catch
an accidentally opened URL in another browser. It reports the Flutter target
chosen by the unmodified bootstrap. On the pinned Flutter SDK, Safari and
Firefox normally select JavaScript and still run the Rust engine in Wasm.
The default Chrome run continues to require both Flutter targets.

For mobile Safari, start an iPhone simulator in Xcode and run
`make test-web WEB_TEST_FLAGS="--browser ios-safari --profile-map"`.
To reuse the test build, run
`python3 -B tool/test_web.py build/web-test --browser ios-safari --profile-map`.
Open the full printed URL in the simulator's Safari with the mobile site
enabled. The server listens only on `127.0.0.1`, which the simulator shares
with the Mac. A physical iPhone has its own loopback address. Record the
simulated device and iOS version with the results.

## Map profiling

Use `--profile-map` with any named browser or with `--manual`. Increase
`--timeout` if needed. Each profiled run must report map profile completion.

The profile resumes Dravonia with reduced motion enabled, hides the results
overlay and drives the viewport input surface with a one-finger pan and a
two-finger pinch. Each gesture gets 12 warm-up updates, then two cycles over
120 frame intervals. Keep the viewport, pixel ratio and foreground tab fixed.
The test checks that the camera moves and returns, that Flame reuses all
reference images and that leaving the game clears those cache entries.

Paint FPS counts distinct Flutter frame timestamps observed during Flame
painting. The report includes the 95th percentile frame interval and the
number of gaps longer than 33.33 ms. The display can present fewer frames.
Memory figures separate encoded page bytes, RGBA8-equivalent image sizes and
cumulative image creation during the measured intervals. When available, the
browser also supplies approximate JS heap samples. These measurements do not
establish peak process or GPU memory. Compare repeated runs on the same
device, browser, viewport and build mode. Timings are diagnostic only.

## Release checklist

Repeat the Dravonia scenario with a mouse and
use a full browser reload between saving and resuming.
Serve the complete `build/web` directory at the origin root over HTTPS or
loopback HTTP. Serve `.wasm` as `application/wasm` and `.mjs` as JavaScript.
Keep the worker, engine, Flutter files and assets from the same build.
Building and testing are local. Only the separate `make deploy-web-files`
command uploads the bundle. Both staging and upload check the bootstrap,
worker, both Flutter targets, Rust engine and local CanvasKit and Skwasm
variants. Missing modules, HTML fallbacks and invalid Wasm headers fail
validation. A failed build leaves the previous bundle in place. After
publishing, run `make health-web` to check the same entry points over HTTP,
including MIME types. Set `WEB_HEALTH_URL` to check a local server. These
probes sample only the start of each file. Use the browser tests to verify
execution and gameplay.
