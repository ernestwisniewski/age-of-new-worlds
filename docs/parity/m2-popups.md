# Map popup comparisons

These are Flutter widget captures at 390 × 844 logical pixels, Polish locale, 1× pixel ratio and 100% text size. All three columns use Flutter 3.44.2 on macOS ARM64. The reference comes from `aonw` at `c6473641`. The middle column is the client at `f863dc2e`. The last column shows the revised widgets with the same client fixtures.

The fixtures isolate the panels from the map. Some player data and controls differ between the two clients. The comparisons below describe those differences so that a visual match does not require inventing gameplay data.

## Help and objectives

| Archived client | Before | After |
| --- | --- | --- |
| ![Archived help](m2/popups/help_archive.png) | ![Previous help](m2/popups/help_before.png) | ![Revised help](m2/popups/help_after.png) |
| ![Archived objectives](m2/popups/goals_archive.png) | ![Previous objectives](m2/popups/goals_before.png) | ![Revised objectives](m2/popups/goals_after.png) |

The [help menu](../../clients/aonw_flutter/test/features/onboarding/presentation/map_hint_golden_test.dart) uses the same five entries in both clients. Mining and Truce are fixed sample titles. The movement instruction reflects the current controls. Choosing automation opens an explanation before the player can change the setting.

<details>
<summary>Movement and automatic end of turn</summary>

| Archived client | Before | After |
| --- | --- | --- |
| ![Movement hint archive](m2/popups/mode_archive.png) | ![Movement hint before](m2/popups/mode_before.png) | ![Movement hint after](m2/popups/mode_after.png) |
| ![Automatic turn hint archive](m2/popups/automation_archive.png) | ![Automatic turn hint before](m2/popups/automation_before.png) | ![Automatic turn hint after](m2/popups/automation_after.png) |

Both cards use the archived position and minimize control. The updated instructions wrap to show their full text. The automation card shows the current state and a separate action to change it.

</details>

The priority strip and first three objectives preserve the compact spacing. The current client keeps a close button and lets the player scroll to authored map objectives, including the ruins shown above. With only the three suggestions, the Polish panel starts at (60, 86) and measures 286 × 406. The [layout test](../../clients/aonw_flutter/test/features/objectives/presentation/objective_golden_tests.dart) checks this separately.

## Workshop

| Archived client | Before | After |
| --- | --- | --- |
| ![Archived Workshop](m2/popups/workshop_archive.png) | ![Previous Workshop](m2/popups/workshop_before.png) | ![Revised Workshop](m2/popups/workshop_after.png) |

The Workshop costs 15 production, with 0 invested and 3 per turn. Its header, description and facts occupy the same pixels as in the archived frame. The revised card keeps localized numeric formatting and separates the yield change from the before and after values. The [catalog tests](../../clients/aonw_flutter/test/features/production/presentation/production_details_golden_test.dart) also cover a German Warrior and the Great Library in English. Unit cards retain the engine's supply costs and technology adjustments.

## Combat and stability

| Archived client | Before | After |
| --- | --- | --- |
| ![Archived combat](m2/popups/combat_archive.png) | ![Previous combat](m2/popups/combat_before.png) | ![Revised combat](m2/popups/combat_after.png) |
| ![Archived stability](m2/popups/stability_archive.png) | ![Previous stability](m2/popups/stability_before.png) | ![Revised stability](m2/popups/stability_after.png) |

The Polish Warrior faces a German Spearman one hex away. In each client the Warrior starts with 10 HP and the Spearman with 4 HP. The archived preview shows a particular outcome. The [current forecast](../../clients/aonw_flutter/test/features/combat/presentation/combat_preview_modal_test.dart) shows the HP visible to the player and the engine’s damage ranges. Its explanation lists the signed modifiers, where available. Only the attack command resolves the outcome.

The stability panel names the current band and net result separately. It omits inactive sources, keeps the cost categories and displays zero without a minus sign. The [resource tests](../../clients/aonw_flutter/test/features/resources/presentation/resource_breakdown_test.dart) also check the city links from gold and science.

<details>
<summary>Gold, science and strategic resources</summary>

| Archived client | Before | After |
| --- | --- | --- |
| ![Gold breakdown archive](m2/popups/gold_archive.png) | ![Gold breakdown before](m2/popups/gold_before.png) | ![Gold breakdown after](m2/popups/gold_after.png) |
| ![Science breakdown archive](m2/popups/science_archive.png) | ![Science breakdown before](m2/popups/science_before.png) | ![Science breakdown after](m2/popups/science_after.png) |
| ![Resource inventory archive](m2/popups/resources_archive.png) | ![Resource inventory before](m2/popups/resources_before.png) | ![Resource inventory after](m2/popups/resources_after.png) |

Both gold panels show 123 in the treasury and a loss of 25 per turn. The [test fixture](../../clients/aonw_flutter/test/features/resources/presentation/resource_test_fixture.dart) deliberately sets gross income to 999 to verify that the UI preserves the supplied total. The client lists free and paid units separately.

The science panels both show Agriculture and 11 science per turn. The current example includes a city contribution, banked science and research progress. The strategic resource panel links to the full inventory. The current inventory only supplies strategic resources, so the client leaves out the empty bonus and luxury groups.

</details>

## Measurements

For each region, count a pixel once when any compared channel differs from the archived capture. Help counts RGB differences within the panel, excluding the separate shortcut. The Workshop comparison uses RGBA. The smaller Workshop region spans the full width from row 194 up to, but excluding, row 404.

| Region | Pixels checked | Different before | Different after |
| --- | ---: | ---: | ---: |
| Polish help menu at (60, 86), 286 × 413 | 118,118 | 62,420 | 6,671 |
| English help menu at (64, 70), 292 × 399 on a 1280 × 800 display | 116,508 | 58,930 | 5,053 |
| Workshop, full phone frame | 329,160 | 297,889 | 4,648 |
| Workshop, heading through facts | 81,900 | 58,894 | 0 |

The [visual test guide](m2-visuals.md) covers the separate archive checks for technology, diplomacy, discovery and the match outcome. These measurements do not establish full-map parity or device performance.
