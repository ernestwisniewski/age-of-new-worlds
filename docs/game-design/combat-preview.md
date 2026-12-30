# Combat and recovery

## Before an attack

The [attack query](../../engine/crates/aonw_engine/src/combat/attack_options.rs)
checks the acting unit and filters targets by visibility. An eligible unit
can enter targeting mode even when its target list is empty.

A [preview](../../clients/aonw_flutter/lib/features/combat/read_model/combat_view.dart)
belongs to one attacker, target coordinate and state revision. It shows the
defender, distance, modifiers and damage ranges, including retaliation
when available. Discard a late result if the player changes targets.
Inspection spends no movement and issues no command.

## After confirmation

[Rust](../../engine/crates/aonw_engine/src/combat/) validates the attack again
and resolves the result. Draw damage, retreats, losses and city capture
from the returned events. Never infer the actual damage from a preview.
Reduced motion can shorten effects. A reconnect must leave the same
positions and health without duplicating effects.

A retreat clears the queued movement path because it starts on the old
hex. Combat without displacement preserves the path. A retreat also
interrupts excavation and leaves the artifact on the original hex.
A retreating carrier keeps an artifact it already collected.
[Combat tests](../../engine/crates/aonw_engine/tests/combat/mechanics.rs)
also check that losing a unit or city clears its pending orders while
preserving unrelated selections.

## Healing

**Heal** starts fortification. At the owner's movement reset, a wounded
fortified unit with [army supply](road-network.md#army-supply) recovers
two hit points. Other wounded fortified units recover one. The unit keeps
zero movement until you cancel fortification, which also stops recovery.
Simultaneous games settle healing once for the whole turn. A unit at
full health can omit its explicit hit point value.

The [recovery rules](../../engine/crates/aonw_engine/src/unit_recovery.rs)
use the effective maximum, including army composition and modifiers.
Flutter uses `canHeal`, posture and the reported recovery rate to label the control. Check the
[turn tests](../../engine/crates/aonw_engine/tests/turn_kernel/unit_recovery.rs)
and [save/replay fixture](../../engine/fixtures/recovery/fortified_recovery.json)
when changing this rule.
