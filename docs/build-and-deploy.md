# Build and deployment runbook

Run commands from the repository root. The Makefile is the executable contract
for local development, verification, and the supported Compose deployments.
Credentials, signing material, and populated `.env` files do not belong in Git.

## First deployment on a new VPS

The default layout places Caddy, Serverpod with its Rust runtime, PostgreSQL
16 with pgvector, and Redis on one host. Use Ubuntu Server 26.04 LTS amd64 or
Debian 13. Build on the target architecture. The Dockerfile provides Dart
and Rust.

**Keep the archived database separate.** The two projects share no migration
versions. This procedure starts an empty database. Preserving players and
matches requires a separately tested conversion on a restored copy. Verify
the client protocol and account flows before moving the API.

### On the VPS

Install Docker Engine with Buildx and the current Compose plugin using
Docker's [Ubuntu](https://docs.docker.com/engine/install/ubuntu/) or
[Debian](https://docs.docker.com/engine/install/debian/) instructions. The
overlays use [`!override`](https://docs.docker.com/reference/compose-file/merge/).
Use a trusted SSH deployment account with Docker access and read access to
the repository. [Docker group access grants root privileges](https://docs.docker.com/engine/install/linux-postinstall/).
Allow inbound HTTP and HTTPS on TCP 80 and 443, restrict SSH to trusted
administrators and keep all other service ports on loopback.

Once the deployment code is on the selected branch, run the following as
the deployment account.

```sh
sudo apt update
sudo apt install git make python3 rsync curl ca-certificates postgresql-client
docker info >/dev/null
docker compose version
sudo install -d -o "$(id -un)" -g "$(id -gn)" /srv/age-of-new-worlds
git clone --branch main https://github.com/ernestwisniewski/age-of-new-worlds.git /srv/age-of-new-worlds
cd /srv/age-of-new-worlds
make server-init PROFILE=prod DOMAIN=aonw.net
make deploy-preflight PROFILE=prod
```

`server-init` creates a private `.env` once (0600), generates credentials,
selects the isolated Compose project `age-of-new-worlds-prod` and prepares
the Caddy directories. Store an encrypted copy of the credentials away from
the VPS. Configure any required Google and Apple settings from `.env.example`
separately. The local example has development credentials and localhost URLs.
Avoid exporting unrelated Compose variables in the VPS shell.

For staging use a separate checkout and host with `PROFILE=staging` and a test
domain. `DOMAIN` configures Caddy and Serverpod. The static pages keep their
canonical links to `aonw.net`, including the architecture redirect and demo.

### On the workstation

Use Python 3.9+, rsync, OpenSSH and the Rust toolchain from
`engine/rust-toolchain.toml`. Configure an SSH alias such as `aonw-vps` for the
**new IP**, verify the server's host key and confirm SSH login first. The
helpers require a known host and use non-interactive authentication.

```sh
export WEB_DEPLOY_HOST=aonw-vps
export REMOTE_DEPLOY_PATH=/srv/age-of-new-worlds
make deploy-test
make deploy-sites DRY_RUN=1
make deploy-server PROFILE=prod MIGRATE=1 DRY_RUN=1
```

The preview stages files locally and prints the remote commands without
connecting. The SSH alias can supply the user and key. Alternatively set
`WEB_DEPLOY_USER` and `WEB_DEPLOY_SSH_KEY`. The backend accepts separate
`REMOTE_DEPLOY_HOST`, `REMOTE_DEPLOY_USER` and `REMOTE_DEPLOY_SSH_KEY` overrides.

For the first live deployment, upload the reviewed files and initialize the
empty database. Keep DNS on the old host until the new origin is ready.

```sh
make deploy-sites-files
make deploy-server PROFILE=prod MIGRATE=1
```

The server checks the migration registry, `/readyz` and `/api/stats` on the
new machine before starting Caddy. Switch the A and applicable AAAA records
for the homepage, `engine` and `api` when ready. Caddy needs the relevant DNS
records for public certificate issuance. Keep `demo` on its working host
until verified separately. Check the public URLs after DNS and TLS are working.

```sh
make health PROFILE=prod
make health-sites
```

Override `HEALTH_URL` (full readiness URL), `HOMEPAGE_HEALTH_URL`,
`ENGINE_DOCS_HEALTH_URL` and `WEB_HEALTH_URL` (site roots) for other domains.
Keep the previous host available for rollback. Reconcile any new writes
before switching a live API back.

## Subsequent deployments

On the VPS run `make deploy PROFILE=prod`, or run `make deploy-server PROFILE=prod`
from the workstation. The VPS checks the clean branch (`BRANCH=main` by default),
pulls from origin with `--ff-only`, validates Caddy, builds the server and
recreates Caddy after the backend checks pass. Use `make deploy-current PROFILE=prod`
to deploy the checked-out revision without pulling, or `make deploy-clean PROFILE=prod`
for a pull and uncached build. Neither prunes shared Docker caches. Inspect
the VPS with `make status PROFILE=prod` and `make logs PROFILE=prod`.

Before any schema change, [back up PostgreSQL and test restoration](postgres-backup.md).
Set `MIGRATE=1` for that deployment only. If a known older schema is found,
the deployment stops the game service, runs a maintenance container and
verifies the resulting version. Schedule downtime. A failed migration can
leave the service stopped. Investigate and recover before retrying. Unknown
versions are rejected even with `MIGRATE=1`.

### Static updates from the workstation

| Target | Effect |
| --- | --- |
| `make build-homepage` | Stage `build/homepage` without Cargo. |
| `make build-engine-docs` | Generate Rustdoc and stage `build/engine-docs`. |
| `make build-sites` | Stage both sites, equivalent to `python3 tool/build_sites.py`. |
| `make deploy-homepage`, `make deploy-engine-docs`, `make deploy-sites` | Build and upload only the selected sites. Append `-files` to reuse staged files. |
| `make deploy-download-files` | Upload prepared public ZIP and APK files from `build/downloads/` to `build/homepage/download/`. |
| `make deploy-web-files` | Upload an existing Flutter bundle from `build/web/` to `build/demo/`. Check with `make health-web`. |
| `make health-sites` | Verify both sites, artwork, architecture pages, Rust API docs, privacy policy and multiplayer statistics. |

Build locally. Never stage directly into the live Caddy mounts. Uploads
preserve `download/` and older hashed assets, back up overwritten files under
`build/site-backups/<UTC timestamp>/` on the VPS and leave the running
containers alone. Monitor disk space and retain backups as needed.
After a static update run `make health-sites`. The individual probes are
`health-homepage`, `health-architecture`, `health-stats` and `health-engine-docs`.

## Browser client

Single-player with AI and local hotseat run entirely in the browser. The
Flutter client starts a Rust WebAssembly worker for each local session.
Online multiplayer is disabled for this target. No Serverpod stack is needed.

Use the pinned Flutter and Rust toolchains and Python 3.10 or later. Run
these commands from the repository root.

```sh
make web-setup     # once per pinned toolchain, via rustup
make build-web     # release bundle in build/web
make run-web       # build and serve http://127.0.0.1:7357
```

Open the HTTP address printed by the server. Override the port with
`WEB_PORT=8000`. Keep the same host, port and browser profile between sessions.
Saves, automatic saves, backups and replays use IndexedDB for that origin.
Clearing site data removes them. Reloading a live map or replay returns to
the menu. Use Load Game to resume a saved turn.

Audio starts after the first click, tap or key press. The browser requests
music directly from the asset URL and loads effects as needed. To check a
cold start, disable the browser cache and reload the menu without interacting.
No music or effect files should be requested until the first input.

Run `make test-web` with Node.js 22+ and Chrome or Chromium available.
Set `CHROME_EXECUTABLE` if the browser is outside the standard paths.
Tests build a separate bundle in `build/web-test` and load the compiled
Rust module. Each headless pass uses a fresh profile. One runs Flutter Wasm,
the other forces the JavaScript build. Both use the same Rust worker.
Checks cover the production menu, engine handshake, movement and stale
revisions, AI, all five maps in hotseat, save and replay restoration, and
storage rollback. The Dravonia check uses Flutter pointer events to select a
different unit, preview a route and confirm one move. It opens Options and
Diplomacy, saves to an isolated IndexedDB database and starts a fresh client
and worker. Loading the slot must recover the same state digest and unit
position. Each check prints its elapsed time for diagnostics.

After resuming Dravonia the test samples the reference layer at several
interior positions. It moves from the clipped top-left corner to the opposite
edge and back to verify that the recorded drawing uses the visible pages.
It reports separate medians for preparing graphic-mode geometry and for
drawing a 512 × 320 crop including pixel readback. Each median uses seven
samples after a warm-up. Compare release builds on the same machine and
browser. The timings are diagnostic.
A blank crop or incorrect corner mask fails the run.
The test also renders a fully hidden area at 0.75× zoom in 402 × 714 and
714 × 402 viewports. It checks for missing fog at the edges and center,
even when CanvasKit rounds down the reported clip bounds. It then reveals
one hex at 0.75× and 1.25× zoom and checks for gaps where the fog shader
meets the opaque background.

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

For a quick check without Flutter or Rust, run `make web-runner-test` and
`node --test tests/web/*.test.mjs`. These exercise the runner and worker
without the compiled module. The runner tests also run in `make ci`.

For a manual release check, repeat the Dravonia scenario with a mouse and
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

## Release verification

Install the pinned dependencies and run the complete qualification gate:

```sh
make bootstrap
make release-check
```

Focused checks are available when iterating:

| Change | Command |
| --- | --- |
| Repository CI | `make ci` |
| Generated Serverpod code | `make generated-code-check` |
| Compose overlays | `make compose-check` |
| Docker build context | `make docker-context-check` |
| Serverpod deployment inputs | `make serverpod-ops-check` |
| PostgreSQL-backed multiplayer | `make server-integration-test` |

When Serverpod generator inputs change, regenerate the output, review it, and
commit the input and generated changes together:

```sh
(cd server && dart pub global run serverpod_cli:serverpod_cli generate)
(cd server && dart pub global run serverpod_cli:serverpod_cli create-migration)
make generated-code-check
```

## Local environment

Create a local environment file and replace every placeholder secret:

```sh
cp .env.example .env
make local-start
make local-multiplayer-smoke
```

The API listens on `http://localhost:8080`. `make local` starts the same stack
and launches the Flutter client on macOS; set `FLUTTER_CLIENT_DEVICE` to choose
another supported device. Stop the stack with:

```sh
make local-down
```

Removing the database volume is a deliberate data reset and is not part of the
normal shutdown procedure.

## Low-level Compose profiles

Build the server image locally with `make docker-build`. Direct Compose commands
bypass the deployment preflight, migration guard and readiness checks. For
troubleshooting, each command pair below shows equivalent ways to select the
matching overlay.

```sh
# staging
make up PROFILE=staging
docker compose -f compose.yml -f compose.staging.yml --profile staging up -d --build

# production
make up PROFILE=prod
docker compose -f compose.yml -f compose.prod.yml --profile prod up -d --build
```

The overlays own the Serverpod run mode. Do not place `SERVERPOD_RUN_MODE` in
the root deployment environment file. Keep Serverpod ports private behind
Caddy or another trusted reverse proxy.

The public operational probes are:

- `/startupz` — application startup completed;
- `/livez` — the process is alive;
- `/readyz` — PostgreSQL and Redis are ready.

Use readiness as the deployment gate:

```sh
make health PROFILE=staging HEALTH_URL=https://api.aonw.net/readyz
make health PROFILE=prod HEALTH_URL=https://api.aonw.net/readyz
```

The Docker build context is default-deny. After changing Docker inputs, maps,
migrations, or `.dockerignore`, run `make docker-context-check` instead of
broadening the context.

## Database changes and recovery

Create schema changes with the pinned Serverpod CLI and keep generated code,
the migration registry, and migration SQL in the same reviewed commit. Keep
`SERVERPOD_APPLY_MIGRATIONS=false` in the VPS environment. Use `MIGRATE=1` for
the selected deployment operation.

Back up PostgreSQL before a schema or application release that changes durable
data. The procedures and verification commands are documented in
[postgres-backup.md](postgres-backup.md). Prefer a forward fix when data written
by the running version is not readable by an older version.

Record the source commit, image identity, migration registry state, selected
Compose overlay, and health evidence for every staging and production release.
