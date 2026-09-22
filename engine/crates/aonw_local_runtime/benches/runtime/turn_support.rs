use std::collections::{BTreeMap, BTreeSet};

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    GameMode, GameState, HexCoord, MatchIdentity, MatchLifecycle, MatchRules, Participant,
    PlayerCountry, PlayerId, PlayerKind, PlayerTurnState, StateRevision, TurnLifecycle, Unit,
    UnitId, UnitKind,
};
use aonw_local_runtime::{LocalRuntime, OpenSession};

pub(super) fn opened_turn_runtime(
    map: MapDefinition,
    ruleset: RulesetDefinition,
    unit_count: usize,
) -> (LocalRuntime, PlayerId, PlayerId) {
    opened_runtime(map, ruleset, unit_count, None)
}

pub(super) fn opened_history_runtime(
    map: MapDefinition,
    ruleset: RulesetDefinition,
    history_points: usize,
) -> (LocalRuntime, PlayerId, PlayerId) {
    opened_runtime(map, ruleset, 1, Some(history_points))
}

fn opened_runtime(
    map: MapDefinition,
    ruleset: RulesetDefinition,
    unit_count: usize,
    history_points: Option<usize>,
) -> (LocalRuntime, PlayerId, PlayerId) {
    let first = PlayerId::new("player-1").expect("first player");
    let second = PlayerId::new("player-2").expect("second player");
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        [
            participant(first.clone(), "One"),
            participant(second.clone(), "Two"),
        ],
        GameMode::Multiplayer,
    )
    .expect("match identity");
    let lifecycle = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([
            (first.clone(), PlayerTurnState::Active),
            (second.clone(), PlayerTurnState::Active),
        ]),
        BTreeSet::from([first.clone(), second.clone()]),
        BTreeSet::new(),
        BTreeMap::new(),
        BTreeSet::new(),
        BTreeSet::new(),
        None,
    )
    .expect("turn lifecycle");
    let definition = ruleset
        .unit(UnitKind::Commander)
        .expect("commander definition");
    let units = positions(unit_count).enumerate().map(|(index, position)| {
        Unit::builder(
            UnitId::new(format!("turn-unit-{index}")).expect("unit id"),
            first.clone(),
            UnitKind::Commander,
            "Commander",
            position,
            definition.maximum_movement(false),
        )
        .build()
        .expect("unit")
    });
    let diplomacy = history_points.map_or_else(aonw_domain::DiplomacyState::default, |count| {
        let pair = aonw_domain::PlayerPair::new(first.clone(), second.clone()).unwrap();
        let entries = (0..count)
            .map(|ordinal| {
                aonw_domain::DiplomaticScoreEntry::try_new(
                    pair.clone(),
                    1,
                    1,
                    0,
                    aonw_domain::DiplomaticScoreChangeReason::Manual,
                    Some(format!("private-source-{ordinal:08}")),
                )
                .unwrap()
            })
            .collect::<Vec<_>>();
        aonw_domain::DiplomacyState::try_new(&identity, [pair], [], [], [], entries, []).unwrap()
    });
    let state = GameState::builder(
        StateRevision::INITIAL,
        1,
        map.bounds(),
        ruleset.occupancy_policy(),
        units,
    )
    .with_diplomacy(diplomacy)
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .try_build()
    .expect("turn state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(map, ruleset, state, first.clone()))
        .expect("open turn runtime");
    (runtime, first, second)
}

fn participant(id: PlayerId, name: &str) -> Participant {
    Participant::try_new(
        id,
        name,
        0xff00_0000,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .expect("participant")
}

fn positions(unit_count: usize) -> impl Iterator<Item = HexCoord> {
    (0..30)
        .flat_map(|row| (0..40).map(move |col| HexCoord::new(col, row)))
        .take(unit_count)
}
