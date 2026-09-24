# Authoritative lobby discovery and invitations

New matches default to private admission. Publication belongs to the server's
account/membership context and is stored separately from Rust's canonical game.
It never changes the roster's civilization, revision, digest, event offset or
replay. Flutter and other clients use the same authenticated endpoints.

A private lobby receives a random UUID invitation. The listing table is
server-only and the code appears only in a member's waiting-room view. Both
invitation joining and the original explicit-seat endpoint enforce admission
under the match row lock. An existing active member can reconnect without the
code. Full or closed lobbies reject new invitation claims; releasing a seat or
transferring the host preserves the invitation until the lobby closes.

Public discovery returns metadata and unoccupied human seats from the
Rust-validated roster. It excludes private matches, the caller's own memberships,
closed/full lobbies and hosts without a current connection lease. It exposes no
snapshots, account identifiers, canonical state or invitation codes. Pages scan
at most 32 listings, with an exclusive descending cursor that still advances
when all scanned entries are filtered. Seat claims recheck current occupancy;
a listing does not reserve a seat.

Pre-existing matches without a listing preserve their previous explicit-seat
admission behavior. The additive migration leaves canonical saves and replay
unchanged. All newly created matches receive a publication record atomically
with their host and recipient snapshots.

Validation: 32 PostgreSQL integrations (including private bypass attempts,
unknown/closed invitations, rejoining, host transfer, occupied/disconnected
public lobbies and filtered page continuation), 115 server unit/architecture
tests and the generated client round-trip pass. Server/client analysis and the
unchanged Dart architecture/dependency gates pass. Client browsing, sharing and
quickplay are subsequent stages.
