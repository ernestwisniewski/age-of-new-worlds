//! Exercise the production planner on the same initial world as the Flutter menu.

use core::num::NonZeroU32;
use std::fs;
use std::path::Path;

use aonw_ai::{PlannedCommandFamily, StrategicPlanner};
use aonw_content::{MapDefinition, MapDocument, RulesetDefinition, ScenarioDefinition};
use aonw_domain::{
    AiDifficulty, AiPersona, AiPlayer, AiStrategyId, GameMode, MatchIdentity, MatchRules,
    Participant, PlayerCountry, PlayerId, PlayerKind, TurnMode,
};
use aonw_local_runtime::{LocalRuntime, OpenSession};

#[path = "packaged_ai_start/full_matches.rs"]
mod full_matches;
#[path = "packaged_ai_start/starter_order.rs"]
mod starter_order;

const STARTER: (&str, &str, usize) = ("aonw2_starter", "aonw2_local_duel", 2);

const MAPS: [(&str, &str, usize); 5] = [
    STARTER,
    ("dravonia", "dravonia_local", 4),
    ("myranth", "myranth_local", 3),
    ("terenos", "terenos_local", 3),
    ("verdantia", "verdantia_local", 4),
];

#[test]
fn each_ai_seat_founds_a_city_and_starts_production() {
    for (map_id, scenario_id, seats) in MAPS {
        for mode in [TurnMode::Sequential, TurnMode::Simultaneous] {
            play_opening(map_id, scenario_id, seats, mode);
        }
    }
}

fn open_game(
    map_id: &str,
    scenario_id: &str,
    identity: &MatchIdentity,
    seed_offset: u64,
    swap_starts: bool,
) -> (LocalRuntime, MapDefinition, u64) {
    let assets = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../clients/aonw_flutter/assets");
    let map_bytes = fs::read(assets.join(format!("maps/{map_id}/map.json"))).expect("map");
    let scenario_bytes =
        fs::read(assets.join(format!("scenarios/{scenario_id}.json"))).expect("scenario");
    let mut document: serde_json::Value =
        serde_json::from_slice(&scenario_bytes).expect("scenario JSON");
    let seed = document["startSeed"].as_u64().expect("map seed") + seed_offset;
    document["startSeed"] = seed.into();
    if swap_starts {
        assert_eq!(map_id, STARTER.0);
        swap_starter_positions(&mut document);
    }
    let scenario_bytes = serde_json::to_vec(&document).expect("seeded scenario");
    let map = MapDocument::from_json(&map_bytes).expect("decode map");
    let rules = RulesetDefinition::standard();
    let scenario = ScenarioDefinition::from_json(&scenario_bytes, map.map(), rules)
        .expect("decode starting units");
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
    (runtime, map.map().clone(), seed)
}

// Exchange only the authored coordinates, keeping ownership, IDs and roster order.
fn swap_starter_positions(document: &mut serde_json::Value) {
    let units = document["initialUnits"].as_array_mut().expect("duel units");
    assert_eq!(units.len(), 4);
    for kind in ["warrior", "settler"] {
        let seat = |id: &str| {
            units
                .iter()
                .position(|unit| unit["ownerPlayerId"] == id && unit["kind"] == kind)
                .expect("one unit per role and seat")
        };
        let indices = [seat("player-1"), seat("player-2")];
        let [first, second] = units.get_disjoint_mut(indices).expect("distinct seats");
        for axis in ["col", "row"] {
            std::mem::swap(&mut first[axis], &mut second[axis]);
        }
    }
}

fn play_opening(map_id: &str, scenario_id: &str, seats: usize, mode: TurnMode) {
    let identity = ai_match(seats, mode, MatchRules::default(), false);
    let (mut runtime, _, _) = open_game(map_id, scenario_id, &identity, 0, false);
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

fn ai_match(seats: usize, mode: TurnMode, rules: MatchRules, human_first: bool) -> MatchIdentity {
    let countries = if human_first {
        [
            PlayerCountry::Poland,
            PlayerCountry::Japan,
            PlayerCountry::Germany,
            PlayerCountry::France,
        ]
    } else {
        [
            PlayerCountry::Poland,
            PlayerCountry::Germany,
            PlayerCountry::Ukraine,
            PlayerCountry::France,
        ]
    };
    let players = countries
        .into_iter()
        .take(seats)
        .enumerate()
        .map(|(index, country)| {
            let id = PlayerId::new(format!("player-{}", index + 1)).expect("player id");
            let human = human_first && index == 0;
            let configuration = (!human).then(|| {
                AiPlayer::new(
                    AiStrategyId::Utility,
                    AiDifficulty::Normal,
                    AiPersona::Balanced,
                    10_000 + i64::try_from(index).expect("seat index"),
                )
            });
            Participant::try_new(
                id.clone(),
                id.as_str(),
                0xff00_0000,
                country,
                if human {
                    PlayerKind::Human
                } else {
                    PlayerKind::Ai
                },
                configuration,
            )
            .expect("AI participant")
        });
    MatchIdentity::try_new_with_turn_mode(rules, players, GameMode::HotSeat, mode)
        .expect("AI roster")
}
