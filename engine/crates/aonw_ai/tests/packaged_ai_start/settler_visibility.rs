//! Paired Starter duels with the same live sight and different initial discoveries.

use core::num::NonZeroU32;
use std::collections::{BTreeMap, BTreeSet};

use aonw_ai::StrategicPlanner;
use aonw_content::MapDefinition;
use aonw_domain::{
    AiPlayer, FogOfWarState, GameState, HexCoord, MatchIdentity, MatchRules, PaceProfile,
    PlayerFogState, PlayerId, TurnMode, UnitId, UnitKind, UnitPosture,
};
use aonw_engine::UnitWorkState;
use aonw_local_runtime::{
    AiRuntimeProfile, AiTurnDriver, AiTurnExecution, CityPlanningRequest, LocalRuntime,
    PlayerUnitView, PlayerViewSnapshot, ReachableRequest, RuntimeQuery, RuntimeQueryResult,
    SessionStamp,
};
use serde_json::{Value, json};

use super::{
    Opening, STARTER, ai_match,
    full_matches::{Series, play_with_driver},
    open_game,
};

// Chart terrain once. Fog, current sight, diplomacy and normal exploration stay enabled.
pub(super) fn chart(state: &GameState, map: &MapDefinition) -> GameState {
    let players = state.fog_of_war().players().iter().map(|fog| {
        PlayerFogState::new(
            fog.player_id().clone(),
            map.tiles()
                .iter()
                .map(aonw_content::TileDefinition::coordinate),
            fog.visible_hexes().iter().copied(),
        )
    });
    let fog = FogOfWarState::try_new(players).expect("one entry per seat");
    let charted = state
        .clone()
        .into_started_match(
            state.match_lifecycle().clone(),
            fog,
            state.diplomacy().clone(),
        )
        .expect("charted opening");
    // All map generation and seat assignment must precede the intervention.
    assert_eq!(charted.economy(), state.economy());
    assert_eq!(charted.artifacts(), state.artifacts());
    assert_eq!(charted.units(), state.units());
    assert_eq!(charted.match_lifecycle(), state.match_lifecycle());
    charted
}

#[derive(Default)]
struct Survey {
    starting_settlers: BTreeSet<UnitId>,
    by_seat: BTreeMap<String, Option<Value>>,
}

impl AiTurnDriver for Survey {
    fn play_turn(
        &mut self,
        runtime: &mut LocalRuntime,
        configuration: AiPlayer,
        command_budget: NonZeroU32,
        runtime_profile: AiRuntimeProfile,
    ) -> Result<AiTurnExecution, Box<str>> {
        self.observe(runtime);
        AiTurnDriver::play_turn(
            &mut StrategicPlanner,
            runtime,
            configuration,
            command_budget,
            runtime_profile,
        )
    }
}

impl Survey {
    fn observe(&mut self, runtime: &mut LocalRuntime) {
        let view = runtime.snapshot().expect("planner's view");
        let actor = view.recipient_player_id();
        let mut settlers = view
            .units()
            .iter()
            .filter(|unit| unit.owner_player_id() == actor && unit.kind() == UnitKind::Settler);
        let Some(sample) = self.by_seat.get_mut(actor.as_str()) else {
            // Remember the scenario units even if a capital is founded late.
            self.starting_settlers
                .extend(settlers.map(|unit| unit.id().clone()));
            self.by_seat.insert(actor.as_str().to_owned(), None);
            return;
        };
        if sample.is_some() {
            return;
        }
        if let Some(unit) = settlers.find(|unit| {
            !self.starting_settlers.contains(unit.id())
                && unit.posture() == UnitPosture::Active
                && unit.movement_units() > 0
                && unit.carried_artifact_id().is_none()
                && unit
                    .owned_details()
                    .is_some_and(|details| details.work() == UnitWorkState::Ready)
        }) {
            *sample = Some(options(runtime, &view, unit));
        }
    }
}

fn options(
    runtime: &mut LocalRuntime,
    view: &PlayerViewSnapshot,
    settler: &PlayerUnitView,
) -> Value {
    let expected_revision = view.stamp().revision.get();
    let planning = RuntimeQuery::CityPlanning(CityPlanningRequest { expected_revision });
    let RuntimeQueryResult::CityPlanning { planning, .. } =
        runtime.query(&planning).expect("planning")
    else {
        unreachable!("city planning response")
    };
    let movement = RuntimeQuery::Reachable(ReachableRequest {
        expected_revision,
        unit_id: settler.id().clone(),
    });
    let RuntimeQueryResult::Reachable(reachable) =
        runtime.query(&movement).expect("settler movement")
    else {
        unreachable!("reachable response")
    };
    let origin = HexCoord::new(settler.col(), settler.row());
    let mut sites = Vec::new();
    let mut safe_moves = Vec::new();
    let mut safe_sites = Vec::new();
    let mut full_ring = Vec::new();
    // Disclosed candidates need not be visible now or legal for founding.
    for tile in &reachable.tiles {
        let hex = tile.coordinate;
        if hex == origin {
            continue;
        }
        let coordinate = [hex.col(), hex.row()];
        let site = planning.city_sites.binary_search(&hex).is_ok();
        if site {
            sites.push(coordinate);
        }
        if view.fog().visible_hexes().binary_search(&hex).is_ok()
            && !view.units().iter().any(|unit| {
                HexCoord::new(unit.col(), unit.row()) == hex
                    || unit.threatened_hexes().contains(&hex)
            })
        {
            safe_moves.push(coordinate);
            if site {
                safe_sites.push(coordinate);
                // The settlement policy wants all six neighbors known and unclaimed.
                if hex
                    .neighbors()
                    .all(|adjacent| planning.growth_tiles.binary_search(&adjacent).is_ok())
                {
                    full_ring.push(coordinate);
                }
            }
        }
    }
    json!({
        "turn": view.turn(), "unit": settler.id().as_str(),
        "origin": [origin.col(), origin.row()],
        "discovered": view.fog().discovered_hexes().len(),
        "citySites": planning.city_sites.len(),
        "reachableSites": sites, "safeMoves": safe_moves, "safeSites": safe_sites,
        "safeFullRingSites": full_ring,
    })
}

fn run_batch(opening: Opening, reverse_order: bool) -> Vec<(SessionStamp, Value)> {
    let series = Series::Paired {
        opening,
        swap_countries: false,
        reverse_order,
    };
    (0..10)
        .map(|offset| {
            let mut survey = Survey::default();
            let game =
                play_with_driver(STARTER, TurnMode::Simultaneous, offset, series, &mut survey);
            assert_eq!(survey.by_seat.len(), 2);
            let row = json!({
                "seed": game.seed, "charted": opening == Opening::Charted,
                "secondPlanner": game.last_actor.as_str(), "settlers": survey.by_seat,
                "firstAttackTurn": game.events.first_attack_turn,
                "firstAttackKilledSettler": game.events.first_attack_killed_settler,
                "settlerDepartures": game.events.departures,
                "firstSettlerLossTurn": game.events.first_settler_loss_turn,
                "secondCityTurn": game.events.second_city_turn,
                "winner": game.outcome.winner_player_id().map(PlayerId::as_str),
                "verifiedCommands": game.verified_commands,
            });
            (game.initial, row)
        })
        .collect()
}

#[test]
#[ignore = "40 Starter duels with fixed starts and paired initial discovery"]
fn compare_discovery() {
    let batches = [Opening::Authored, Opening::Charted].map(|opening| {
        [false, true].map(|reverse| std::thread::spawn(move || run_batch(opening, reverse)))
    });
    let [ordinary, charted] = batches.map(|orders| {
        let [forward, reverse] = orders.map(|games| games.join().expect("visibility duels"));
        forward
            .into_iter()
            .zip(reverse)
            .flat_map(|((start_a, a), (start_b, b))| {
                assert_eq!(start_a, start_b);
                assert_eq!(a["seed"], b["seed"]);
                [a, b]
            })
    });
    for (a, b) in ordinary.zip(charted) {
        assert_eq!(a["seed"], b["seed"]);
        assert_eq!(a["secondPlanner"], b["secondPlanner"]);
        println!("{a}\n{b}");
    }
}

fn duel() -> MatchIdentity {
    ai_match(
        2,
        TurnMode::Simultaneous,
        MatchRules::for_pace_profile(PaceProfile::Normal90),
        false,
        false,
    )
}

#[test]
fn charting_changes_discovery_but_keeps_live_sight() {
    let identity = duel();
    let open = |opening| open_game(STARTER.0, STARTER.1, &identity, 0, opening);
    let (mut original, map, seed) = open(Opening::Authored);
    let (mut charted, _, other_seed) = open(Opening::Charted);
    assert_eq!(seed, other_seed);
    for seat in identity.participants() {
        original
            .handoff_hot_seat_actor(seat.id().clone())
            .expect("original view");
        charted
            .handoff_hot_seat_actor(seat.id().clone())
            .expect("charted view");
        let a = original.snapshot().expect("original");
        let b = charted.snapshot().expect("charted");
        assert!(a.fog().enabled() && b.fog().enabled());
        assert_eq!(a.fog().visible_hexes(), b.fog().visible_hexes());
        assert_eq!(a.units(), b.units());
        assert!(a.fog().discovered_hexes().len() < map.tiles().len());
        assert_eq!(b.fog().discovered_hexes().len(), map.tiles().len());
    }
}

#[test]
fn survey_skips_the_initial_settler_and_records_the_first_ready_turn_once() {
    let identity = duel();
    let (mut runtime, _, _) = open_game(STARTER.0, STARTER.1, &identity, 0, Opening::Authored);
    let mut survey = Survey::default();
    let budget = NonZeroU32::new(256).expect("Flutter command budget");
    for _ in 0..18 {
        for seat in identity.participants() {
            runtime
                .advance_ai_turn(
                    seat.id().clone(),
                    budget,
                    AiRuntimeProfile::Standard,
                    &mut survey,
                )
                .expect("complete opening turn");
        }
    }
    assert!(survey.by_seat["player-1"].is_none());
    let sample = survey.by_seat["player-2"]
        .as_ref()
        .expect("additional settler");
    assert_eq!(sample["turn"], 17);
    assert_eq!(sample["safeSites"], json!([[5, 1], [6, 2]]));
    assert_eq!(sample["safeFullRingSites"], json!([]));
}
