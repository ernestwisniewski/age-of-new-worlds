//! Exercise the production planner on the same initial world as the Flutter menu.

use core::num::NonZeroU32;
use std::fs;
use std::path::Path;

use aonw_ai::{PlannedCommandFamily, StrategicPlanner};
use aonw_content::{MapDocument, RulesetDefinition, ScenarioDefinition};
use aonw_domain::{
    GameMode, MatchIdentity, MatchRules, Participant, PlayerCountry, PlayerId, PlayerKind, TurnMode,
};
use aonw_local_runtime::{LocalRuntime, OpenSession};

#[test]
fn each_ai_seat_founds_a_city_and_starts_production() {
    for (map_id, scenario_id, seats) in [
        ("aonw2_starter", "aonw2_local_duel", 2),
        ("dravonia", "dravonia_local", 4),
        ("myranth", "myranth_local", 3),
        ("terenos", "terenos_local", 3),
        ("verdantia", "verdantia_local", 4),
    ] {
        for mode in [TurnMode::Sequential, TurnMode::Simultaneous] {
            play_opening(map_id, scenario_id, seats, mode);
        }
    }
}

fn play_opening(map_id: &str, scenario_id: &str, seats: usize, mode: TurnMode) {
    let assets = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../clients/aonw_flutter/assets");
    let map_bytes = fs::read(assets.join(format!("maps/{map_id}/map.json"))).expect("map");
    let scenario_bytes =
        fs::read(assets.join(format!("scenarios/{scenario_id}.json"))).expect("scenario");
    let map = MapDocument::from_json(&map_bytes).expect("decode map");
    let rules = RulesetDefinition::standard();
    let scenario = ScenarioDefinition::from_json(&scenario_bytes, map.map(), rules)
        .expect("decode starting units");
    let identity = ai_match(seats, mode);
    let request = OpenSession::from_scenario_with_match(
        map.map().clone(),
        rules.clone(),
        &scenario,
        identity.participants()[0].id().clone(),
        identity.clone(),
        true,
    )
    .expect("prepare AI match with fog");
    let mut runtime = LocalRuntime::default();
    runtime.open(request).expect("start match");
    let budget = NonZeroU32::new(128).expect("positive command budget");

    // Founding takes one round. The planner must then see its new city and
    // issue an accepted production command without any manual orders.
    for family in [PlannedCommandFamily::City, PlannedCommandFamily::Production] {
        for participant in identity.participants() {
            let actor = participant.id();
            runtime
                .handoff_hot_seat_actor(actor.clone())
                .expect("hand off to AI");
            let view = runtime.snapshot().expect("AI view");
            let owns_city = view
                .cities()
                .iter()
                .any(|city| city.owner_player_id() == actor);
            assert_eq!(
                owns_city,
                family == PlannedCommandFamily::Production,
                "{map_id} {mode:?} {actor}"
            );
            let report = StrategicPlanner
                .play_turn(&mut runtime, budget)
                .unwrap_or_else(|error| panic!("{map_id} {mode:?} {actor} {family:?}: {error:?}"));
            assert!(report.completed_turn(), "{map_id} {actor} did not finish");
            assert!(
                report.family_usage().contains_key(&family),
                "{map_id} {actor} did not execute {family:?}"
            );
        }
    }
}

fn ai_match(seats: usize, mode: TurnMode) -> MatchIdentity {
    let countries = [
        PlayerCountry::Poland,
        PlayerCountry::Germany,
        PlayerCountry::Ukraine,
        PlayerCountry::France,
    ];
    let players = countries
        .into_iter()
        .take(seats)
        .enumerate()
        .map(|(index, country)| {
            let id = PlayerId::new(format!("player-{}", index + 1)).expect("player id");
            Participant::try_new(
                id.clone(),
                id.as_str(),
                0xff00_0000,
                country,
                PlayerKind::Ai,
                None,
            )
            .expect("AI participant")
        });
    MatchIdentity::try_new_with_turn_mode(MatchRules::default(), players, GameMode::HotSeat, mode)
        .expect("AI roster")
}
