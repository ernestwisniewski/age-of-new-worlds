# Multiplayer staging and device checks

Use a shared HTTPS API for device testing. The Flutter project includes
a [macOS runner](../clients/aonw_flutter/docs/release.md). TestFlight
requires an iOS runner, native Rust packaging for iOS and signing setup.
The [browser client](web.md) supports local play only.

## Required services

- Serverpod API reachable over HTTPS;
- PostgreSQL and Redis reachable from Serverpod;
- the database schema matching the server build,
- strong service, JWT, refresh-token, email-hash, database, and Redis secrets;
- reverse proxy forwarding the Serverpod HTTP API;
- the same engine, protocol, map, and ruleset artifacts on every API instance.

Keep all Serverpod ports private. The reverse proxy must replace untrusted
client-IP headers with one validated address before forwarding them to
authentication rate limiting.

## Local rehearsal

Follow [local multiplayer setup](README.md#local-multiplayer) and run
`make server-integration-test` and `make test-start-online` for isolated
database and client tests. The local API is `http://127.0.0.1:8080`.

## Staging

The staging overlay sets the Serverpod run mode. Leave `SERVERPOD_RUN_MODE`
out of `.env`.

```env
SERVERPOD_SERVER_ID=staging
SERVERPOD_API_SERVER_PUBLIC_HOST=api.aonw.net
SERVERPOD_API_SERVER_PUBLIC_PORT=443
SERVERPOD_API_SERVER_PUBLIC_SCHEME=https
SERVERPOD_WEB_SERVER_PUBLIC_HOST=api.aonw.net
SERVERPOD_WEB_SERVER_PUBLIC_PORT=443
SERVERPOD_WEB_SERVER_PUBLIC_SCHEME=https
```

```sh
docker compose -f compose.yml -f compose.staging.yml --profile staging up -d --build

curl -fsS https://api.aonw.net/startupz
curl -fsS https://api.aonw.net/livez
curl -fsS https://api.aonw.net/readyz
```

For a production-like single host, use the production overlay. An external
PostgreSQL or Redis service needs an explicit deployment override that removes
the bundled service and its `depends_on`; selecting fewer services on the
command line is not enough.

```sh
docker compose -f compose.yml -f compose.prod.yml --profile prod up -d --build
```

## Two-device acceptance

Use two independent accounts on separate devices.

1. Authenticate both accounts and verify refresh-token rotation.
2. Create a match on one device, join it on the other, and confirm both private
   recipient snapshots.
3. Submit a command and verify the expected state revision and event offset on
   both devices.
4. Retry the accepted command with the same ID and verify that no duplicate
   event is stored or rendered.
5. From the same account, reuse that ID with a different valid payload while
   the match is running. Verify that the [original result](multiplayer-protocol.md#command-flow)
   returns and the revision stays unchanged.
6. Interrupt one request, return to the app, and verify `resync` convergence.
7. Restart the API and repeat resync from both devices.
8. Verify that neither account receives hidden units, commands, routes, or
   coordinates belonging only to the other recipient.

The detailed failure drills are in
[multiplayer-chaos-alerts.md](multiplayer-chaos-alerts.md). The protocol contract
is in [multiplayer-protocol.md](multiplayer-protocol.md).
