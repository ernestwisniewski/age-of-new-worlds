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
privacy, and historical activity queries. Server analysis passes. Client UI and
long-archive performance are the next implementation stages.
