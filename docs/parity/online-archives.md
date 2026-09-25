# Online references and stable replay boundaries

An Online export is a portable locator for a server-owned match. The authenticated
server emits a strict, versioned document containing the match/participant IDs,
map/ruleset identity and engine behavior fingerprint. It contains no credentials,
canonical state, private orders, opponent activity or snapshots. Import verifies
every field against durable membership and persisted Rust content identity; the
file cannot grant participation or revive a resigned/kicked player's commands.
The client binds the locator to its configured server origin and never connects
to a URL from an imported document.

The same archive metadata endpoint supports active and completed matches. Lobby
references can be resumed but have no replay until the game starts. A reference
remains usable after later moves and completion because its identity is immutable.
Old matches without a canonical replay checkpoint report unavailability.

Replay frame and query requests accept an optional `throughRevision`. The first
read chooses the current boundary; a viewer retains that revision for subsequent
seeks and panel queries. The server validates the boundary and position, reads
the journal in a repeatable-read transaction, and applies every recorded command
through the existing Rust runtime. Future revisions are excluded. All output
still belongs only to the authenticated recipient. A boundary at the live head
is also checked against its persisted final snapshot/canonical digest.

Server validation: all 36 PostgreSQL integrations and 115 unit/architecture tests
pass, including reference round-trip before/after completion, another participant,
unauthenticated access, changed hashes/fingerprint/version, extra fields, frozen
history after a live move, invalid/future boundaries, archive drift, recipient
privacy, and historical activity queries. Server analysis passes.

Flutter now exposes replay/export on active Online cards and export in completed
history. Import routes the versioned Online envelope to an authenticated archive
port; local documents continue through Rust validation and atomic local storage.
The imported card supports resume/replay/export as authorized by its metadata and
disappears on account change. Older memberships outside the short active index
are resolved by the same authorized archive endpoint before resync. The client
never stores the locator as a canonical local save.

The shared replay transport retains the first validated frame's absolute ending
revision and sends it on every later frame/query. It rejects changed boundaries,
identities and late account responses. Local/Online/Replay continue to use one
renderer and HUD. Source-specific work remains in ports and adapters.

Client validation: all 1,967 Flutter tests and static analysis pass. New cases
cover account changes before/after asynchronous reads, reference format/origin
and size, platform export cancellation/failure, metadata identity, active/history
actions and imported-card privacy. Eighteen layout cases exercise six languages
at 200% text on portrait/landscape phones and tablets. Three whole-screen Load
Game goldens were visually inspected. Generated code is reproducible, and the
architecture/dependency budgets remain unchanged. Long-archive performance is
being verified separately.
