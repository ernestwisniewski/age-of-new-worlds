# Match outcome presentation

The shared map presents the accepted Rust `GameOutcomeView` in a modal summary.
A winner matching the recipient produces victory. A different winner produces
defeat. No winner produces a draw. A missing recipient with a known winner uses
a neutral completion heading. The UI never runs a victory detector or infers the winner from
scores. Public roster names replace raw IDs. Final scores sort by their received
value, then player ID, and bars only scale their visual lengths.

The reference's compact 460 px panel, colored icon/border, metric bars and return
button are retained. Domination details use the disclosed controlled/total hexes,
hold count and configured threshold. Cultural details are displayed only when the
winner is the current recipient. The panel never reconstructs a rival’s collection.

The application router returns directly to the main menu and clears the completed
map route. Pointer, Enter, gamepad activation and B/Escape share that action and
its navigation sound. The underlying map loses focus, semantics and tooltips.
The overlay blocks camera input and gameplay commands. Replay keeps the
terminal map inspectable without the blocking outcome modal.

## Validation

The [archived comparison](m2-visuals.md#diplomacy-and-match-results) checks the
entire Polish phone victory, German tablet defeat and English desktop draw.
The fixtures share the same scores, names and locale. All three frames match
at normal scale. The separate German phone fixture covers 200% text.

[Overlay tests](../../clients/aonw_flutter/test/features/objectives/presentation/match_outcome_overlay_test.dart)
cover the winner, full standings, recipient privacy, six languages and both
phone orientations. [Router tests](../../clients/aonw_flutter/test/app/navigation/aonw_router_outcome_test.dart)
exercise returning to the menu. Physical device rendering and comparisons for
conquest, domination and cultural results remain open.
