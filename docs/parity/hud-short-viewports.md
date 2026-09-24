# HUD reachability on short viewports

Below 560 logical pixels of height, with at least 400 pixels of safe width, the
shared side-menu layout places the six feature/save actions beside Settings and
the map mode selector below them. Taller views retain the vertical layout. Safe
insets are included in both coordinates, and all feature overlays consume this
single presentation policy.

Research now shares its summary and browsing controls in one scrollable header
when available height is small relative to text scale. This avoids the previous
zero-height catalogue/overflow while retaining the fixed controls when space is
available. Technology availability, ordering, costs and recommendations remain
Rust projections. Graph inspection and gamepad/keyboard cancellation are unchanged.

Twelve full MapScreen cases cover 844×390 and 667×375, six languages, 200% text
and asymmetric screen usage with 24-pixel side/20-pixel bottom safe insets. They
assert every action's hit region, safe bounds and absence of overlap; touch opens
all five panels and Escape closes each. The tests configure MediaQuery as well
as the render surface. The previous vertical layout placed Save below the screen;
the research browser separately overflowed when its fixed header consumed the
remaining height.

Validation: 79 focused HUD/research/gamepad tests and the full 1901-test Flutter
suite pass, including existing research and replay goldens. Analysis and unchanged
architecture/dependency gates pass. This is automated widget coverage, not a claim
of physical phone or controller testing.
