//! Compare cover on the recruiting turn with the owner's view immediately
//! after settlement, before either side has issued orders in the new round.
use aonw_domain::{CityProductionTarget, HexCoord, PlayerId, UnitKind};
use aonw_local_runtime::{LocalRuntime, PlayerViewSnapshot};
use serde_json::{Value, json};

use super::{Opening, STARTER, expansion, starter_order};

#[test]
#[ignore = "compare deployment and the first opposing orders on eighty mirrored Starter worlds"]
fn compare_initiative() {
    for worlds in [2300..2340, 2400..2440] {
        starter_order::check_rotations(STARTER, worlds.clone());
        starter_order::compare_orders(STARTER, Opening::SwapSeats, worlds, &[false], true);
    }
}

#[derive(Clone)]
struct Queue {
    turn: u32,
    owner: PlayerId,
    city: String,
    center: HexCoord,
    before: Value,
}

#[derive(Default)]
pub(super) struct Deployments {
    pending: Vec<Queue>,
    samples: Vec<(Queue, String, Value)>,
}

pub(super) fn cover(view: &PlayerViewSnapshot, center: HexCoord) -> Value {
    let owner = view.recipient_player_id();
    let mut guards = Vec::new();
    let mut patrols = Vec::new();
    let mut occupied = false;
    for unit in view.units() {
        let at = HexCoord::new(unit.col(), unit.row());
        occupied |= at == center;
        if !expansion::military(unit.kind()) {
            continue;
        }
        let distance = at.distance_to(center);
        if unit.owner_player_id() == owner {
            if distance <= 1 {
                guards.push([at.col(), at.row()]);
            }
        } else if distance <= 3 {
            patrols.push([at.col(), at.row()]);
        }
    }
    json!({"centerOccupied": occupied, "guards":guards, "patrols":patrols})
}

impl Deployments {
    pub(super) fn observe(&mut self, runtime: &LocalRuntime, view: &PlayerViewSnapshot) {
        // Only the first planner sees the untouched start of a new round.
        // Inspect both owners on a copy, never changing the actor in the duel.
        if self.pending.first().is_some_and(|q| q.turn < view.turn()) {
            let mut copy = runtime.simulation_clone();
            for queue in self.pending.drain(..) {
                assert_eq!(queue.turn + 1, view.turn());
                copy.handoff_hot_seat_actor(queue.owner.clone())
                    .expect("owner");
                let settled = copy.snapshot().expect("after production");
                for settler in settled.units().iter().filter(|u| {
                    u.owner_player_id() == &queue.owner && u.kind() == UnitKind::Settler
                }) {
                    let at = HexCoord::new(settler.col(), settler.row());
                    let sample = json!({
                        "at":[at.col(),at.row()], "center":[queue.center.col(),queue.center.row()],
                        "before":queue.before, "after":cover(&settled, queue.center),
                        "underAttack":settled.units().iter().any(|u| u.threatened_hexes().contains(&at)),
                        "adjacentGuards":settled.units().iter().filter(|u| {
                            u.owner_player_id() == &queue.owner && expansion::military(u.kind())
                                && HexCoord::new(u.col(),u.row()).distance_to(at)==1
                        }).count(),
                    });
                    self.samples
                        .push((queue.clone(), settler.id().as_str().to_owned(), sample));
                }
            }
        }
        if view.turn() > 43 {
            return;
        }
        for city in view
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == view.recipient_player_id())
        {
            if city
                .owned_details()
                .and_then(|d| d.production_queue())
                .is_some_and(|q| q.target() == CityProductionTarget::Unit(UnitKind::Settler))
            {
                self.pending.push(Queue {
                    turn: view.turn(),
                    owner: view.recipient_player_id().clone(),
                    city: city.id().as_str().to_owned(),
                    center: city.center(),
                    before: cover(view, city.center()),
                });
            }
        }
    }

    pub(super) fn attach(&self, owner: &str, recruit: &mut Value) {
        // A founder or a replacement can reuse the same id in another round.
        if let Some((_, _, sample)) = self.samples.iter().find(|(q, id, _)| {
            q.owner.as_str() == owner
                && recruit["city"] == q.city
                && recruit["finish"] == q.turn
                && recruit["unit"] == *id
        }) {
            recruit["deployment"] = sample.clone();
        }
    }
}

fn recruit(offset: u64, player: &str) -> (Value, Value) {
    use super::{full_matches::Series, settler_visibility::survey_duel};
    let (game, survey) = survey_duel(
        STARTER,
        offset,
        Series::Paired {
            opening: Opening::Authored,
            swap_countries: false,
            reverse_order: false,
        },
        true,
    );
    (
        game.events.departures_after_second_city(&survey)[player].take(),
        survey,
    )
}

#[test]
fn the_owner_can_act_but_has_no_exit_after_deployment() {
    let (recruit, survey) = recruit(1913, "player-1");
    assert_eq!(recruit["deployment"]["at"], json!([6, 2]));
    assert_eq!(recruit["deployment"]["at"], recruit["spawn"]);
    assert_eq!(recruit["initiative"]["ownerActed"], true);
    assert_eq!(recruit["initiative"]["opposingOrders"], json!([]));
    assert_eq!(recruit["initiative"]["attackBeforeOwner"], false);
    assert_eq!(recruit["initiative"]["lossBeforeOwner"], false);
    assert_eq!(recruit["loss"], 32);
    let stop = survey["player-1"]["thirdStops"]
        .as_array()
        .unwrap()
        .iter()
        .find(|s| s["unit"] == recruit["unit"] && s["turn"] == 32)
        .expect("planning opportunity");
    assert_eq!(stop["decision"]["safeExits"], json!([]));
}

#[test]
fn the_opponent_can_attack_a_recruit_before_its_first_ready_view() {
    let (recruit, _) = recruit(2309, "player-2");
    assert_eq!(recruit["finish"], 35);
    assert_eq!(recruit["deployment"]["center"], json!([4, 4]));
    assert_eq!(recruit["deployment"]["at"], json!([5, 3]));
    assert_eq!(recruit["deployment"]["underAttack"], false);
    assert_eq!(recruit["deployment"]["adjacentGuards"], 1);
    assert_eq!(recruit["loss"], 36);
    assert!(recruit["spawn"].is_null());
    assert_eq!(recruit["readyTurns"], json!([]));
    let orders = &recruit["initiative"]["opposingOrders"];
    assert_eq!(orders.as_array().unwrap().last().unwrap(), "attackHex");
    assert_eq!(recruit["initiative"]["attackBeforeOwner"], true);
    assert_eq!(recruit["initiative"]["lossBeforeOwner"], true);
    assert_eq!(recruit["initiative"]["ownerActed"], false);
}

#[test]
fn the_reserve_takes_the_exposed_tile_before_the_settler_appears() {
    let (recruit, _) = recruit(1925, "player-2");
    assert_eq!(recruit["finish"], 32);
    let at = json!([5, 3]);
    let deployment = &recruit["deployment"];
    assert_eq!(deployment["at"], json!([5, 4]));
    assert!(
        !deployment["before"]["guards"]
            .as_array()
            .unwrap()
            .contains(&at)
    );
    assert!(
        deployment["after"]["guards"]
            .as_array()
            .unwrap()
            .contains(&at)
    );
    assert_eq!(recruit["initiative"]["ownerActed"], true);
    assert_eq!(recruit["initiative"]["attackBeforeOwner"], false);
    assert_eq!(recruit["movesBeforeAttack"][0]["turn"], 33);
    assert!(recruit["loss"].is_null());
}
