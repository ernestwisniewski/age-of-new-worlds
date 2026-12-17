# Critical end-to-end journeys

Unit tests are complemented by native, database and real HTTP journeys.

| Journey | Boundary | Command |
| --- | --- | --- |
| Native local client | Flutter integration runner, packaged Native Assets engine, production composition, and secure storage | `make flutter-client-device-test` |
| Database host | PostgreSQL transactions, lobby policies, journal integrity and replay | `make server-integration-test` |
| Public multiplayer | Authentication, invitations, live presence, ready/start, gameplay commands, reconnect and resync | `make test-start-online` |

The local integration test is
`clients/aonw_flutter/integration_test/inspect_map_native_test.dart`. It loads
the packaged native artifact rather than a fake Dart gateway.

`make test-start-online` resolves dependencies and runs
`bash tool/run_server_integration.sh public-client`. The runner creates a fresh PostgreSQL volume and random loopback
ports, starts the hardened public Serverpod host, runs the generated SDK journey
and the Flutter transport journey, then removes only its own server/database.
Set `DART` and `FLUTTER` if they are outside PATH. Docker must be available.
No existing development services or accounts are changed.

Both clients join a private invitation and hold presence subscriptions before
ready/start. The SDK also round-trips an authorized online reference and reads an
active replay. Flutter queries Rust for research, reachable destinations, combat
preview and founding territory, then dispatches selection, movement, attack and
founding through `ServerpodGameTransport`. Both players submit, tokens rotate,
and resync reveals the city completed by the turn kernel. A subsequent worked-hex
command verifies continued gameplay after reconnection. The fixture authors only
starting terrain and positions. The engine executes all gameplay rules.

The Flutter journey then creates a two-human lobby on each of the five
packaged maps. Only the list of participants is narrowed to the two accounts.
Each game uses the unmodified map and scenario documents. After the guest
disconnects, the host orders a city. A fresh client restores the guest account
with its saved refresh token, opens the same lobby through the gameplay
gateway and verifies the revision, state digest, content identity and private
unit details.

Server integration tests run serially with the integration profile and exercise
the database-backed host. For a running local product journey, OrbStack or
Docker Desktop must be available:

```sh
make local-start
make local-multiplayer-smoke
make local-down
```

`local-multiplayer-smoke` invokes
`packages/aonw_server_client/tool/critical_e2e.dart` against the public local
API. The actor comes from the authenticated session; retries preserve command
idempotency and recipient projections remain private.

## Failure ownership

- native local failure: artifact loading, session creation, projection, secure
  storage, or command dispatch;
- auth or HTTP failure: Serverpod session boundary;
- command outcome/history mismatch: transaction or idempotency layer;
- reconnect/resync mismatch: recipient projection, catch-up, or token rotation.

Keep focused unit tests for narrow behavior, but retain these journeys at the
real native, persistence, and transport boundaries.
