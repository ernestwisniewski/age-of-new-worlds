# Resource trade offers

The reference diplomacy form derives purchases and reciprocal exchanges from
canonical world inventories in Flutter. AoNW moves this policy to
`GameEngine::resource_trade_offers`: a read-only, revision-bound query for a known
contact, with the recipient taken from `EngineContext`.

The result contains at most seven resource kinds and 42 ordered exchange pairs.
It discloses offer availability, not foreign deposits, stock balances, research,
production sources or gold. The payment cap belongs to the recipient's current
treasury; it is not a forecast of affordability over the agreement's lifetime.
Zero gold still permits a free purchase. War gives an explicit empty result.
Stale revisions, unknown recipients and undiscovered/self contacts are rejected
before any foreign economic inspection.

Contact validation, active duplicate detection and export availability live in
one shared policy module used by the existing commands and the query. A revealed
presence deposit supplies a presence resource; stockpiled exports require the
existing extraction projection, minus committed exports. A large foreign reserve
does not create export capacity. The engine omits imports of presence resources
already controlled domestically, matching the reference recommendations without
narrowing the command's accepted rule set. Every submission is revalidated.

Strategic resource order is defined once in the domain and reused by inventory
and trade inspection. No canonical fields, settlement rules, command rejection
precedence or save/replay fingerprints change. Transport and the Flutter form
are implemented in the next stage.

Core tests cover accepted commands for every returned choice, zero-gold payment
limits, both duplicate legs, existing domestic control, revision and recipient
validation, war, hidden extraction research, finite output commitments and
identical offers despite different private foreign reserves.

Validation: 60 diplomacy/economy/outcome/worker tests pass, including seven new
offer cases. Engine/domain all-target Clippy and the Rust architecture gate pass.
The wider suites found stale fixture manifest API identities from API 34; all
such manifests now match the existing API 40, preserving their negative cases.


API 41 exposes the query through the shared contract mapper, local runtime,
authenticated server queries and strict Dart SDK. The local cache scopes each
request by contact as well as session identity, actor handoff and revision.
Commands invalidate the cache; stale queries cannot reuse accepted offers.
The query remains available to historical engine sessions without a write path.

Transport verification: 33 strict contract tests, 14 server/local query tests,
and 136 SDK tests pass. Server cases cover war, unknown/self contacts, stale
revision, hotseat recipients, save/replay read stability and command invalidation.
The SDK rejects unknown or missing fields, illegal resource types, duplicate or
unordered choices, non-offered exchange targets and contradictory war limits.

Two full performance measurements produce identical stable results for all 285
workloads. Existing 279 workloads retain every numerical ceiling and minimum
iteration count; only 91 API-dependent signatures change. Six new workloads
measure populated offers with 1, 64 and 512 units. Cold queries use 49 allocations,
14 reallocations and 6022 allocated bytes; cached queries use 18, 12 and 3390.
Each returns 549 bytes, with identical costs across army sizes. These fixtures
include one purchase and one exchange; they do not measure maximum 7/42 lists.


The Flutter diplomacy port uses one engine gateway for local, online and replay
inspection. The mapper copies offered resources, ordered pairs and payment caps;
it does not inspect foreign inventories or reproduce extraction and commitment
rules. Opening a contact queries its history and trade offers. Rebuilds and idle
frames do not poll; a new revision, contact or recipient invalidates the result.
Late completions after closure, replacement, AI resolution and private hotseat
handoff cannot restore discarded data. The shared diplomacy inspection reset
clears both history and offers at these lifecycle boundaries.

The composer presents purchases and complete exchange pairs supplied by Rust.
Numeric parsing and bounds from the response are form validation only; all
commands remain authoritative in the engine. War, empty offers, loading and
retry states cannot submit. Read-only replay retains inspection and disables
commands. The strategic-resource panel opens this same composer with the
selected contact. Six locales and 200% text are covered, with three inspected
widget goldens for phone, tablet and desktop. These are form references, not
full-map or physical-device validation.


Flutter validation: 95 focused tests and the full 1808-test suite pass. Static
analysis and both dependency/architecture gates pass without increasing debt.
The native smoke test exercises the real API and confirms query purity; server
and core fixtures cover populated purchases, exchanges and accepted commands.
