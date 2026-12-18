//! Frozen victory bytes for historical receipt verification only.
//! Field order, tie breaks and labels participate in the old digest.

use std::collections::BTreeMap;

use aonw_contracts::client::{
    CulturalVictoryProgressDto, DominationVictoryProgressDto as Territory, MapObjectiveProgressDto,
    PlayerVictoryViewDto as Facts,
};
use serde::Serialize;

#[allow(clippy::struct_excessive_bools)]
#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
pub(super) struct LegacyVictory {
    guidance: Guidance,
    status: Status,
    conquest_enabled: bool,
    domination_enabled: bool,
    domination_required_control_percent: serde_json::Number,
    domination_required_hold_turns: u32,
    cultural_enabled: bool,
    cultural_required_artifacts: u32,
    cultural_required_hold_turns: u32,
    score_fallback_enabled: bool,
    turn_limit: Option<u32>,
    remaining_turns: Option<u32>,
    score_by_player_id: BTreeMap<String, i64>,
    domination: Vec<Domination>,
    own_cultural: CulturalVictoryProgressDto,
    map_objectives: Vec<MapObjectiveProgressDto>,
}

#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
struct Domination {
    player_id: String,
    controlled_passable_hexes: u32,
    total_passable_hexes: u32,
    hold_turns: u32,
}

#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
struct Guidance {
    goal: &'static str,
    remaining: u32,
    threat: Option<Threat>,
}

#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
struct Threat {
    player_id: String,
    level: &'static str,
    missing_control_hexes: u32,
    remaining_hold_turns: u32,
}

#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
struct Status {
    kind: Kind,
    critical: bool,
    leader_player_id: Option<String>,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
enum Kind {
    None,
    Conquest,
    Domination,
    Culture,
    Score,
}

pub(super) fn project(actor: &str, victory: &Facts) -> LegacyVictory {
    let threat = rival_threat(victory, actor);
    let status = status(victory, actor, threat.as_ref());
    let (goal, remaining) = goal(victory, actor, status.kind);
    LegacyVictory {
        guidance: Guidance {
            goal,
            remaining,
            threat,
        },
        status,
        conquest_enabled: victory.conquest_enabled,
        domination_enabled: victory.domination_enabled,
        domination_required_control_percent: victory.domination_required_control_percent.clone(),
        domination_required_hold_turns: victory.domination_required_hold_turns,
        cultural_enabled: victory.cultural_enabled,
        cultural_required_artifacts: victory.cultural_required_artifacts,
        cultural_required_hold_turns: victory.cultural_required_hold_turns,
        score_fallback_enabled: victory.score_fallback_enabled,
        turn_limit: victory.turn_limit,
        remaining_turns: victory.remaining_turns,
        score_by_player_id: victory.score_by_player_id.clone(),
        domination: victory
            .domination
            .iter()
            .map(|entry| Domination {
                player_id: entry.player_id.clone(),
                controlled_passable_hexes: entry.controlled_passable_hexes,
                total_passable_hexes: entry.total_passable_hexes,
                hold_turns: entry.hold_turns,
            })
            .collect(),
        own_cultural: victory.own_cultural,
        map_objectives: victory.map_objectives.clone(),
    }
}

fn leader<'a>(victory: &'a Facts, excluded: Option<&str>) -> Option<&'a Territory> {
    if !victory.domination_enabled {
        return None;
    }
    victory
        .domination
        .iter()
        .filter(|entry| {
            entry.total_passable_hexes > 0 && excluded != Some(entry.player_id.as_str())
        })
        .max_by(|left, right| {
            left.controlled_passable_hexes
                .cmp(&right.controlled_passable_hexes)
                .then_with(|| left.hold_turns.cmp(&right.hold_turns))
                .then_with(|| right.player_id.cmp(&left.player_id))
        })
}

fn rival_threat(victory: &Facts, actor: &str) -> Option<Threat> {
    let rival = leader(victory, Some(actor))?;
    let required = victory.domination_required_hold_turns;
    let at_threshold = rival.target_progress_percent == 100;
    let remaining = required.saturating_sub(if at_threshold { rival.hold_turns } else { 0 });
    let level = if at_threshold {
        if required <= 3 || remaining <= 1 {
            "imminent"
        } else {
            "holding"
        }
    } else {
        match required {
            0..=2 if rival.target_progress_percent >= 90 => "approaching",
            3 if rival.target_progress_percent >= 95 => "approaching",
            _ => return None,
        }
    };
    Some(Threat {
        player_id: rival.player_id.clone(),
        level,
        missing_control_hexes: rival.missing_control_hexes,
        remaining_hold_turns: remaining,
    })
}

fn status(victory: &Facts, actor: &str, threat: Option<&Threat>) -> Status {
    let deadline = victory.remaining_turns.is_some_and(|turns| turns <= 5);
    let territory = leader(victory, None);
    let (kind, critical, player) = if deadline {
        (Kind::Score, true, score_leader(victory))
    } else if culture_before(victory, territory) {
        (
            Kind::Culture,
            victory.own_cultural.hold_turns > 0,
            Some(actor),
        )
    } else if let Some(entry) = territory {
        (
            Kind::Domination,
            threat.is_some_and(|value| value.level != "holding"),
            Some(entry.player_id.as_str()),
        )
    } else if victory.remaining_turns.is_some() {
        (Kind::Score, false, score_leader(victory))
    } else if victory.conquest_enabled {
        (Kind::Conquest, false, None)
    } else {
        (Kind::None, false, None)
    };
    Status {
        kind,
        critical,
        // The historical view stored this identity as an index in public scores.
        leader_player_id: player
            .filter(|id| victory.score_by_player_id.contains_key(*id))
            .map(str::to_owned),
    }
}

fn score_leader(victory: &Facts) -> Option<&str> {
    let best = victory.score_by_player_id.values().max()?;
    let mut leaders = victory
        .score_by_player_id
        .iter()
        .filter(|(_, score)| *score == best);
    let first = leaders.next()?.0;
    leaders.next().is_none().then_some(first)
}

fn culture_before(victory: &Facts, territory: Option<&Territory>) -> bool {
    let own = victory.own_cultural;
    if !victory.cultural_enabled || own.unique_stored_artifacts == 0 {
        return false;
    }
    let Some(entry) = territory.filter(|value| value.target_progress_percent == 100) else {
        return true;
    };
    own.unique_stored_artifacts >= victory.cultural_required_artifacts
        && victory
            .cultural_required_hold_turns
            .saturating_sub(own.hold_turns)
            < victory
                .domination_required_hold_turns
                .saturating_sub(entry.hold_turns)
}

fn goal(victory: &Facts, actor: &str, kind: Kind) -> (&'static str, u32) {
    match kind {
        Kind::None => ("none", 0),
        Kind::Conquest => ("conquest", 0),
        Kind::Score => ("awaitScore", victory.remaining_turns.unwrap_or_default()),
        Kind::Culture => {
            let own = victory.own_cultural;
            let missing = victory
                .cultural_required_artifacts
                .saturating_sub(own.unique_stored_artifacts);
            if missing > 0 {
                ("collectArtifacts", missing)
            } else {
                hold(
                    "holdArtifacts",
                    victory.cultural_required_hold_turns,
                    own.hold_turns,
                )
            }
        }
        Kind::Domination => {
            let Some(own) = victory
                .domination
                .iter()
                .find(|entry| entry.player_id == actor && entry.total_passable_hexes > 0)
            else {
                return ("none", 0);
            };
            if own.missing_control_hexes > 0 {
                ("expandTerritory", own.missing_control_hexes)
            } else {
                hold(
                    "holdTerritory",
                    victory.domination_required_hold_turns,
                    own.hold_turns,
                )
            }
        }
    }
}

fn hold(name: &'static str, required: u32, held: u32) -> (&'static str, u32) {
    let remaining = required.saturating_sub(held);
    if remaining == 0 {
        ("ready", 0)
    } else {
        (name, remaining)
    }
}

#[cfg(test)]
mod tests;
