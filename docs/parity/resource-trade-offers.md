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
