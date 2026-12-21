//! Play the maps and scenarios shipped in the client through the public runtime.

#[path = "packaged_start/worker_resume.rs"]
mod worker_resume;

use std::collections::BTreeSet;
use std::fs;
use std::ops::RangeInclusive;
use std::path::Path;

use aonw_content::{
    MapDefinition, MapDocument, MapObjective, RulesetDefinition, ScenarioDefinition,
    ScenarioUnitDefinition,
};
use aonw_contract_mapping::decode_game_state;
use aonw_contracts::{ReplayLogDto, SaveGameDto};
use aonw_domain::{
    GameMode, GameState, HexCoord, MatchIdentity, MatchRules, PaceProfile, Participant,
    PlayerCountry, PlayerId, PlayerKind, TurnMode, Unit, UnitId, UnitKind, WorldArtifactLocation,
};
use aonw_engine::{DomainEvent, MovementCost, terrain_entry_cost};
use aonw_local_runtime::{
    CityFoundingOptionsRequest, FoundCityRequest, LocalRuntime, OpenSession, PersistenceError,
    ProductionCommandRequest, RuntimeQuery, RuntimeQueryResult, TurnCommandRequest,
};
use aonw_projection::PlayerViewSnapshot;

#[test]
fn starter() {
    play("aonw2_starter", "aonw2_local_duel", 2, 2..=2);
}

#[test]
fn dravonia() {
    play("dravonia", "dravonia_local", 4, 3..=4);
}

#[test]
fn dravonia_with_two_of_four_players() {
    play("dravonia", "dravonia_local", 4, 2..=2);
}

#[test]
fn myranth() {
    play("myranth", "myranth_local", 3, 2..=3);
}

#[test]
fn terenos() {
    play("terenos", "terenos_local", 3, 2..=3);
}

#[test]
fn verdantia() {
    play("verdantia", "verdantia_local", 4, 2..=4);
}

fn play(map_id: &str, scenario_id: &str, capacity: usize, player_counts: RangeInclusive<u32>) {
    let assets = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../clients/aonw_flutter/assets");
    let map_bytes = fs::read(assets.join(format!("maps/{map_id}/map.json"))).expect("map asset");
    let scenario_bytes =
        fs::read(assets.join(format!("scenarios/{scenario_id}.json"))).expect("scenario asset");
    let document = MapDocument::from_json(&map_bytes).expect("packaged map");
    let map = document.map();
    let rules = RulesetDefinition::standard();
    let scenario =
        ScenarioDefinition::from_json(&scenario_bytes, map, rules).expect("packaged scenario");
    assert_eq!(map.map_id(), map_id);
    assert_eq!(scenario.scenario_id(), scenario_id);
    let owners = scenario
        .initial_units()
        .iter()
        .map(ScenarioUnitDefinition::owner_player_id)
        .collect::<BTreeSet<_>>();
    assert_eq!(owners.len(), capacity);

    let runs = [
        (TurnMode::Sequential, true, PaceProfile::Normal90),
        (TurnMode::Simultaneous, false, PaceProfile::Unlimited),
        (TurnMode::Sequential, false, PaceProfile::Standard60),
        (TurnMode::Simultaneous, true, PaceProfile::Long120),
    ];
    // Vacancies may occur between occupied seats, including before the first human.
    for mask in 1_usize..(1 << capacity) {
        if !player_counts.contains(&mask.count_ones()) {
            continue;
        }
        for (mode, fog, pace) in runs {
            let identity = roster(mask, mode, pace);
            let seats = identity.participants().len();
            assert_eq!(seats, mask.count_ones() as usize);
            let open = || {
                OpenSession::from_scenario_with_match(
                    map.clone(),
                    rules.clone(),
                    &scenario,
                    identity.participants()[0].id().clone(),
                    identity.clone(),
                    fog,
                )
                .expect("prepare match")
            };
            let mut runtime = LocalRuntime::default();
            let initial = runtime.open(open()).expect("open match");
            assert_eq!(runtime.open(open()).expect("repeat match start"), initial);
            let view = runtime.snapshot().expect("initial view");
            assert_eq!(view.fog().enabled(), fog);
            assert_eq!(view.turn_mode(), mode);
            assert_eq!(view.participants().len(), seats);
            assert_world(&runtime, map, &identity);
            play_until_workers(&mut runtime, &identity, rules);
            if seats == capacity && pace == PaceProfile::Normal90 {
                worker_resume::play(&mut runtime, &identity, map, rules);
            }

            let expected = runtime.snapshot().expect("final view");
            let save = runtime.export_save_json().expect("save");
            let mut restored = LocalRuntime::default();
            restored
                .open_save_json(map.clone(), rules.clone(), &save)
                .expect("resume");
            assert_eq!(restored.snapshot().expect("restored view"), expected);
            let replay = runtime.export_replay_json().expect("replay");
            let verified = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay)
                .expect("replay every command");
            assert_eq!(verified.final_stamp, *expected.stamp());
        }
    }
}

fn roster(mask: usize, mode: TurnMode, pace: PaceProfile) -> MatchIdentity {
    let countries = [
        (PlayerCountry::Poland, 0xff42_85f4),
        (PlayerCountry::Ukraine, 0xffea_4335),
        (PlayerCountry::Germany, 0xff34_a853),
        (PlayerCountry::France, 0xfffb_bc05),
    ];
    let players = countries
        .iter()
        .enumerate()
        .filter(|(index, _)| mask & (1 << index) != 0)
        .map(|(index, &(country, color))| {
            let id = PlayerId::new(format!("player-{}", index + 1)).expect("player id");
            Participant::try_new(
                id.clone(),
                id.as_str(),
                color,
                country,
                PlayerKind::Human,
                None,
            )
            .expect("human player")
        });
    MatchIdentity::try_new_with_turn_mode(
        MatchRules::for_pace_profile(pace),
        players,
        GameMode::HotSeat,
        mode,
    )
    .expect("hot-seat roster")
}

fn assert_world(runtime: &LocalRuntime, map: &MapDefinition, identity: &MatchIdentity) {
    let save = runtime.export_save_json().expect("initial save");
    let dto = SaveGameDto::from_json(&save).expect("initial state");
    let state = decode_game_state(dto.state).expect("canonical state");
    let seats = identity.participants().len();
    assert_eq!(state.match_lifecycle().identity(), identity);
    assert_eq!(state.units().len(), seats * 2);
    assert!(
        state
            .units()
            .iter()
            .all(|unit| identity.contains(unit.owner_player_id()))
    );
    assert!(state.cities().is_empty());
    let mut occupied = state
        .units()
        .iter()
        .map(Unit::position)
        .collect::<BTreeSet<_>>();
    occupied.extend(map.objectives().iter().map(MapObjective::coordinate));
    let distribution = state.economy().initial_resource_distribution();
    assert!(distribution.seed() > 0);
    let placements = distribution.placements();
    assert_eq!(placements.len(), seats * 3);
    let strategic = placements
        .iter()
        .filter(|placement| placement.resource().is_strategic())
        .count();
    assert_eq!(strategic, seats);
    for placement in placements {
        let hex = placement.coordinate();
        assert!(occupied.insert(hex));
        let tile = map.tile_at(hex).expect("resource tile");
        assert!(tile.resources().is_empty());
    }

    let reachable = artifact_routes(map, &state);
    let mut types = BTreeSet::new();
    for artifact in state.artifacts() {
        let WorldArtifactLocation::Map(hex) = artifact.location() else {
            panic!("new artifacts must start on the map");
        };
        assert!(occupied.insert(*hex));
        let tile = map.tile_at(*hex).expect("artifact tile");
        assert!(tile.resources().is_empty());
        assert!(types.insert(artifact.artifact_type()));
        assert!(reachable.contains(hex), "no return route from {hex:?}");
    }
    let victory = identity.match_rules().victory();
    let threshold = usize::try_from(victory.cultural_required_artifacts()).expect("threshold");
    assert!(types.len() >= threshold);
    assert_eq!(types.len(), 8);
}

// Each step must also be affordable on the return trip with the artifact.
fn artifact_routes(map: &MapDefinition, state: &GameState) -> BTreeSet<HexCoord> {
    let warrior = RulesetDefinition::standard()
        .unit(UnitKind::Warrior)
        .expect("warrior");
    let domain = warrior.capabilities().movement_domain.domain();
    let budget = warrior.maximum_movement(true);
    let mut pending = state
        .units()
        .iter()
        .filter(|unit| unit.kind() == UnitKind::Settler)
        .map(Unit::position)
        .collect::<Vec<_>>();
    let mut reached = BTreeSet::new();
    while let Some(hex) = pending.pop() {
        let tile = map.tile_at(hex).expect("route tile");
        let cost = terrain_entry_cost(tile, domain);
        if matches!(cost, MovementCost::Passable(value) if value <= budget) && reached.insert(hex) {
            pending.extend(map.neighbors(hex));
        }
    }
    reached
}

fn play_until_workers(
    runtime: &mut LocalRuntime,
    identity: &MatchIdentity,
    rules: &RulesetDefinition,
) {
    let players = identity.participants();
    let production = rules.production();
    let worker = production.unit(UnitKind::Worker).expect("worker");
    let pace = identity.match_rules().game_length().pace_profile();
    let cost = production
        .unit_cost(worker.base_cost(), pace)
        .expect("cost");
    let mut produced = 0;
    // Sequential turns process the next seat. Allow a final pass for the last seat.
    for round in 0..=cost + 1 {
        let turn = runtime.snapshot().expect("start of round").turn();
        for (index, player) in players.iter().enumerate() {
            runtime
                .handoff_hot_seat_actor(player.id().clone())
                .expect("hand off to active player");
            let view = runtime.snapshot().expect("player view");
            assert_eq!(view.recipient_player_id(), player.id());
            match round {
                0 => found_city(runtime, &view),
                1 => train_worker(runtime, &view),
                _ => {}
            }
            let current = runtime.snapshot().expect("before turn");
            let command = TurnCommandRequest {
                expected_revision: current.stamp().revision.get(),
            };
            let result = match identity.turn_mode() {
                TurnMode::Sequential => runtime.end_turn(command),
                TurnMode::Simultaneous => runtime.submit_turn(command),
            }
            .expect("process turn");
            assert_eq!(result.rejection, None, "end turn for {}", player.id());
            for event in result.events {
                if let DomainEvent::CityProducedUnit(unit) = event {
                    assert_eq!(unit.unit(), UnitKind::Worker);
                    produced += 1;
                }
            }
            let next = runtime.next_local_participant(player.id()).expect("next");
            let expected = players[(index + 1) % players.len()].id();
            assert_eq!(next.as_ref(), Some(expected));
        }
        assert_eq!(runtime.snapshot().expect("next round").turn(), turn + 1);
        if produced == players.len() {
            break;
        }
    }
    assert_eq!(produced, players.len());
    for player in players {
        runtime
            .handoff_hot_seat_actor(player.id().clone())
            .expect("owner");
        let view = runtime.snapshot().expect("completed production");
        assert!(view.units().iter().any(|unit| {
            unit.owner_player_id() == player.id() && unit.kind() == UnitKind::Worker
        }));
    }
}

fn found_city(runtime: &mut LocalRuntime, view: &PlayerViewSnapshot) {
    let player = view.recipient_player_id();
    let owned = |kind| {
        view.units()
            .iter()
            .find(|unit| unit.owner_player_id() == player && unit.kind() == kind)
            .expect("starting unit")
    };
    let settler = owned(UnitKind::Settler);
    let warrior = owned(UnitKind::Warrior);
    assert_eq!(settler.id().as_str(), format!("{player}-settler"));
    assert_eq!(warrior.id().as_str(), format!("{player}-warrior"));
    let expected_revision = view.stamp().revision.get();
    let founder_unit_id = settler.id().clone();
    let RuntimeQueryResult::CityFoundingOptions { options, .. } = runtime
        .query(&RuntimeQuery::CityFoundingOptions(
            CityFoundingOptionsRequest {
                expected_revision,
                founder_unit_id: founder_unit_id.clone(),
                draft: None,
            },
        ))
        .expect("founding on the starting hex")
    else {
        panic!("expected founding options");
    };
    let count = usize::try_from(options.required_controlled_hexes()).expect("territory size");
    let candidates = options.ranked_available_controlled_hexes();
    assert!(
        candidates.len() >= count,
        "insufficient territory for {player}"
    );
    let result = runtime
        .found_city(&FoundCityRequest {
            expected_revision,
            founder_unit_id,
            controlled_hexes: Box::from(&candidates[..count]),
        })
        .expect("start founding");
    assert_eq!(result.rejection, None, "found city for {player}");
}

fn train_worker(runtime: &mut LocalRuntime, view: &PlayerViewSnapshot) {
    let player = view.recipient_player_id();
    let city = view
        .cities()
        .iter()
        .find(|city| city.owner_player_id() == player)
        .expect("first city");
    assert!(
        view.units()
            .iter()
            .all(|unit| { unit.owner_player_id() != player || unit.kind() != UnitKind::Settler })
    );
    let result = runtime
        .production(&ProductionCommandRequest::StartUnitProduction {
            expected_revision: view.stamp().revision.get(),
            city_id: city.id().clone(),
            unit: UnitKind::Worker,
            resource_option_index: None,
        })
        .expect("queue worker");
    assert_eq!(result.rejection, None, "train worker for {player}");
}

// The v47 Flutter capture is immutable. A version 5 archive must not run
// under new supply rules, even if its first order only schedules a city.
#[test]
fn archived_founding_rejects_incompatible_rules_but_the_same_opening_still_round_trips() {
    let old_save = include_str!("../../../fixtures/persistence/starter_founding_save.json");
    let old_replay = include_str!("../../../fixtures/persistence/starter_founding_replay.json");
    let document = MapDocument::from_json(include_bytes!(
        "../../../../clients/aonw_flutter/assets/maps/aonw2_starter/map.json"
    ))
    .expect("Starter map");
    let map = document.map();
    let rules = RulesetDefinition::standard();
    let mut runtime = LocalRuntime::default();
    assert!(matches!(
        runtime.open_save_json(map.clone(), rules.clone(), old_save),
        Err(PersistenceError::BehaviorFingerprintMismatch)
    ));
    assert!(matches!(
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), old_replay),
        Err(PersistenceError::BehaviorFingerprintMismatch)
    ));

    // Reissue the original order from the captured world under the new rules.
    let replay = ReplayLogDto::from_json(old_replay).expect("archived replay");
    let initial =
        decode_game_state(replay.segments[0].initial_state.clone()).expect("initial state");
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            initial,
            PlayerId::new("player-1").expect("actor"),
        ))
        .expect("start from captured world");
    let result = runtime
        .found_city(&FoundCityRequest {
            expected_revision: 0,
            founder_unit_id: UnitId::new("player-1-settler").expect("settler"),
            controlled_hexes: Box::new([HexCoord::new(1, 0), HexCoord::new(2, 2)]),
        })
        .expect("found city");
    assert_eq!(result.rejection, None);
    let save = runtime.export_save_json().expect("save");
    let replay = runtime.export_replay_json().expect("replay");
    let mut runtime = LocalRuntime::default();
    let restored = runtime
        .open_save_json(map.clone(), rules.clone(), &save)
        .expect("restore new save");
    let verification = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay)
        .expect("verify new replay");
    assert_eq!(verification.final_stamp, restored);
    let restored_save = runtime.export_save_json().expect("export after restore");
    let dto = SaveGameDto::from_json(&restored_save).expect("restored save");
    let archived = SaveGameDto::from_json(old_save).expect("archived save");
    assert_eq!(dto.state_digest, archived.state_digest);
    let state = decode_game_state(dto.state).expect("restored world");
    assert_eq!(state.artifacts().len(), 8);
    let resources = state.economy().initial_resource_distribution();
    assert_eq!(resources.seed(), 1001);
    assert_eq!(resources.placements().len(), 6);
    let job = state
        .units()
        .iter()
        .find(|unit| unit.id().as_str() == "player-1-settler")
        .and_then(|unit| unit.activity().city_founding_job())
        .expect("pending foundation");
    assert_eq!(job.remaining_turns(), 1);
    assert_eq!(
        job.controlled_hexes(),
        [HexCoord::new(1, 0), HexCoord::new(2, 2)]
    );
}
