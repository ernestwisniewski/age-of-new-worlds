//! Map-only impact of visible blockades. Movement and settlement never need
//! the roster or a list of disconnected segments.

use std::collections::BTreeSet;

use aonw_domain::{HexCoord, PlayerId, Unit};

use super::{
    ArmySupply, ArmySupplyMap, ArmySupplyResolver, ArmySupplyStatus, blockaded, foreign_territory,
    own_road,
};

impl ArmySupplyResolver<'_> {
    pub(crate) fn add_disruptions(
        &mut self,
        selected: &Unit,
        report: ArmySupply,
        layer: &mut ArmySupplyMap,
    ) {
        let owner = selected.owner_player_id();
        // Another unit might have a blocked two-hop corridor even when
        // all roads and the selected unit's delivery remain open.
        if layer.blockades.is_empty()
            && !self.state.units().iter().any(|other| {
                other.owner_player_id() != owner
                    && blockaded(self.state, owner, self.ruleset, other.position())
            })
        {
            return;
        }

        layer.disconnected_roads = self.disconnected_roads(owner);
        let mut blockers: BTreeSet<_> = layer.blockades.iter().copied().collect();
        if report.status == ArmySupplyStatus::Cut {
            layer.path_blockades = self.path_blockades(owner, &layer.path, &blockers);
        }

        // Reuse the same cached active and restored components as the
        // selected delivery. Don't plan a path for every other unit.
        for unit in self.state.units() {
            if unit.owner_player_id() == owner
                && self
                    .for_unit(unit)
                    .is_some_and(|s| s.status == ArmySupplyStatus::Cut)
            {
                layer.cut_unit_ids.push(unit.id().clone());
                self.blocked_corridors(owner, unit.position(), &mut blockers);
            }
        }
        layer.cut_unit_ids.sort_unstable();
        layer.blockades = blockers.into_iter().collect();
    }

    fn disconnected_roads(&self, owner: &PlayerId) -> Vec<HexCoord> {
        // The coverage query already populated both indices for a blocked network.
        let Some(roads) = self.roads.get(owner) else {
            return Vec::new();
        };
        let Some(restored) = &roads.without_blockades else {
            return Vec::new();
        };
        restored
            .keys()
            .copied()
            .filter(|&hex| {
                !roads.active.contains_key(&hex)
                    && own_road(self.state, owner, hex)
                    && self.known_land(owner, hex)
            })
            .collect()
    }

    fn path_blockades(
        &self,
        owner: &PlayerId,
        path: &[HexCoord],
        blockers: &BTreeSet<HexCoord>,
    ) -> Vec<HexCoord> {
        let Some(&center) = path.first() else {
            return Vec::new();
        };
        let mut required: Vec<_> = path
            .iter()
            .copied()
            .filter(|h| blockers.contains(h))
            .collect();
        // Dispatch needs one open adjacent road, which need not lie on a
        // direct city delivery. Prefer a gate already on the projected path.
        let mut closed = false;
        if !self.can_dispatch(owner, center, &mut closed)
            && closed
            && !required
                .iter()
                .any(|&hex| center.distance_to(hex) == 1 && own_road(self.state, owner, hex))
            && let Some(gate) = center
                .neighbors()
                .filter(|&hex| {
                    own_road(self.state, owner, hex)
                        && !foreign_territory(self.state, owner, hex)
                        && blockers.contains(&hex)
                })
                .min()
        {
            required.insert(0, gate);
        }
        required
    }

    fn blocked_corridors(
        &self,
        owner: &PlayerId,
        position: HexCoord,
        blockers: &mut BTreeSet<HexCoord>,
    ) {
        for city in self.state.cities() {
            let center = city.center();
            if city.owner_player_id() != owner || center.distance_to(position) != 2 {
                continue;
            }
            let mut closed = false;
            if !self.can_dispatch(owner, center, &mut closed) && !closed {
                continue;
            }
            let mut cut = false;
            if !self.can_cross(owner, position, center, &mut cut) && cut {
                blockers.extend(center.neighbors().filter(|&hex| {
                    hex.distance_to(position) == 1
                        && self.known_land(owner, hex)
                        && !foreign_territory(self.state, owner, hex)
                        && blockaded(self.state, owner, self.ruleset, hex)
                }));
            }
        }
    }
}
