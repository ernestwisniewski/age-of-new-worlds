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
unchanged Dart architecture/dependency gates pass.

## Quickplay queue

Quickplay uses the same validated creation path and seat-claim transaction. A
compatibility key includes Rust's map/ruleset hashes, parsed scenario, fog mode,
and normalized canonical match rules and seat IDs/kinds. JSON object ordering
and participant display identity do not split otherwise compatible queues.
Civilization is a preference among available immutable seats; the returned lobby
always reports the actual assigned civilization. Computer seats are rejected.

A PostgreSQL advisory transaction lock serializes each compatibility queue,
including initial creation when no match row exists. At most 64 eligible listings
are scanned. A new queue has a one-minute connection grace period; the existing
lobby lease loop renews availability only while its current host is connected.
Expired queues cannot attract new accounts. An account's active matching lobby or
running match takes priority over new matching, so retries after expiry or start
resume the same membership. Cancellation uses normal seat release/host transfer.

Quickplay marks its joining participant ready. The existing connection watcher
uses the same readiness/presence gate and start transition as the host's manual
start. A full queue without live connections remains in the lobby. Starting
changes host lifecycle/deadline metadata, not canonical game state or replay.
There is no new client polling loop or gameplay policy in Flutter.

Validation: 35 PostgreSQL integrations pass, including four accounts concurrently
filling two two-seat matches in independent transactions, repeat requests before
and after start, expired host recovery, differing fog configuration, cancellation
and the canonical-state invariant. All 115 server tests and server analysis pass.

## Shared client flow

Flutter offers public browsing, public/private creation, invitation joining and
quickplay through typed discovery ports. The public list forwards the actual
available seat from the server, and invitation/quickplay admission uses the
returned participant. Creation keeps the common map/scenario/fog setup. The
waiting room shares private invitation codes through the platform clipboard;
quickplay displays its automatic-start status and the ordinary leave action.

Directory reads are explicit and cursor-bounded, preserve earlier pages on
failure, and never poll in idle. Account generations protect every asynchronous
read/admission, including logout while match assets are loading before dispatch.
Starting a match still requires the existing fresh recipient resync. Flutter
contains no matchmaking, admission, readiness or gameplay policy.

Validation: 159 multiplayer/router tests and all 1,935 Flutter tests pass.
The five entry modes, invitation sharing and waiting rooms are exercised in all
six languages at 200% text scale in both phone orientations. Nine production-font
goldens cover public/private/quickplay at 390×844, 1024×768 and 1440×900; all were
visually inspected. Analysis, generated-code reproducibility, Rust/Dart
architecture and dependency checks pass without increasing complexity budgets.
