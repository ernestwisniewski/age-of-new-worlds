use super::*;
use aonw_contracts::{
    SaveGameDto, TransportConditionDto, UnitKindDto, UnitPostureDto, client::RoadImpactDto,
};

#[path = "field_actions.rs"]
mod field_actions;

const SITE: CoordinateDto = CoordinateDto { col: 2, row: 0 };

// The rival can only see the first road. On the second tile it should
// learn about damage to its own road, but never a hidden foreign repair.
fn ready(action: TransportConditionDto) -> support::Fixture {
    let mut fixture = supply_disruptions::occupied_road(true);
    let mut state = encode_game_state(&fixture.state);
    let unit = state.units.iter_mut().find(|u| u.id == "guard").unwrap();
    unit.col = SITE.col;
    unit.posture = UnitPostureDto::Active;
    unit.movement_units = 2;
    let road = state
        .transport_network
        .iter_mut()
        .find(|road| road.coordinate == SITE)
        .unwrap();
    match action {
        TransportConditionDto::Pillaged => road.built_by_player_id = "player-2".into(),
        TransportConditionDto::Operational => {
            unit.kind = UnitKindDto::Worker;
            unit.hit_points = None;
            unit.worker_build_charges = 1;
            road.condition = TransportConditionDto::Pillaged;
        }
    }
    fixture.state = decode_game_state(state).unwrap();
    fixture
}

#[test]
fn previews_match_for_a_single_supply_spur_on_both_hosts() {
    use TransportConditionDto::{Operational, Pillaged};
    for action in [Pillaged, Operational] {
        let mut fixture = ready(action);
        let mut state = encode_game_state(&fixture.state);
        // City at 0, dispatch road at 1, target road at 2, army at 3.
        // The last tile depends on the spur, outside direct city range.
        let builder = if action == Pillaged {
            "player-2"
        } else {
            "player-1"
        };
        state.cities[0].owner_player_id = builder.into();
        let guard = state.units.iter_mut().find(|u| u.id == "blocker").unwrap();
        guard.col = 3;
        guard.owner_player_id = builder.into();
        for road in &mut state.transport_network {
            road.built_by_player_id = builder.into();
        }
        fixture.state = decode_game_state(state).unwrap();
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                support::map(4),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .unwrap();
        let before = local_snapshot(&mut local);
        let ClientQueryResultDto::UnitActionOptions { road_impact, .. } =
            query_private_report(&fixture, &mut local)
        else {
            panic!("missing road action options")
        };
        assert_eq!(
            road_impact,
            Some(RoadImpactDto {
                cities: 0,
                units: 1
            })
        );
        assert_eq!(local_snapshot(&mut local), before);
    }
}

#[test]
fn road_actions_match_across_hosts_without_revealing_hidden_work() {
    use TransportConditionDto::{Operational, Pillaged};
    for action in [Pillaged, Operational] {
        let fixture = ready(action);
        let map = support::map(4);
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                map.clone(),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .unwrap();
        let ClientQueryResultDto::UnitActionOptions {
            can_pillage_road,
            can_repair_road,
            road_impact,
            ..
        } = query_private_report(&fixture, &mut local)
        else {
            panic!("expected road options")
        };
        assert_eq!(can_pillage_road, action == Pillaged);
        assert_eq!(can_repair_road, action == Operational);
        assert_eq!(
            road_impact,
            Some(RoadImpactDto {
                cities: 0,
                units: 0
            })
        );
        let expected_revision = fixture.state.revision().get();
        let unit_id = "guard".into();
        let command = match action {
            Pillaged => ClientCommandDto::PillageRoad {
                expected_revision,
                unit_id,
            },
            Operational => ClientCommandDto::RepairRoad {
                expected_revision,
                unit_id,
            },
        };
        let deliveries = verify_command_shape("road action", &fixture, &map, command.clone());
        assert_eq!(deliveries.len(), 2);
        for delivery in deliveries {
            let actor = delivery.recipient_player_id == "player-1";
            let disclosed = actor || action == Pillaged;
            let damage = !actor && action == Pillaged;
            for roads in [&delivery.snapshot.roads, &delivery.patch.upserted_roads] {
                assert_eq!(
                    roads.iter().any(|r| r.coordinate == SITE && r.owned_damage),
                    damage
                );
            }
            let road = |roads: &[aonw_contracts::client::RoadViewDto]| {
                roads
                    .iter()
                    .find(|r| r.coordinate == SITE)
                    .map(|r| r.condition)
            };
            assert_eq!(road(&delivery.snapshot.roads), disclosed.then_some(action));
            assert_eq!(
                road(&delivery.patch.upserted_roads),
                disclosed.then_some(action)
            );
            assert!(
                delivery
                    .snapshot
                    .units
                    .iter()
                    .all(|u| actor || u.id != "guard")
            );
        }
        let result = dispatch_local(&mut local, command.clone());
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        assert!(matches!(
            dispatch_local(&mut local, command).outcome,
            ClientCommandOutcomeDto::Rejected { .. }
        ));
        verify_reload(&mut local, &map);
    }
}

fn verify_reload(local: &mut LocalRuntime, map: &aonw_content::MapDefinition) {
    let rules = RulesetDefinition::standard();
    let save = local.export_save_json().unwrap();
    let replay = local.export_replay_json().unwrap();
    let verification =
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(&verification.final_stamp, local.snapshot().unwrap().stamp());
    let mut state = SaveGameDto::from_json(&save).unwrap().state;
    let unit = state.units.iter_mut().find(|u| u.id == "guard").unwrap();
    assert!(unit.road_action_spent);
    assert_eq!(unit.movement_units, 0);
    unit.movement_units = 1;
    assert!(decode_game_state(state).is_err());
    let mut restored = LocalRuntime::default();
    restored
        .open_save_json(map.clone(), rules.clone(), &save)
        .unwrap();
    assert_eq!(local_snapshot(&mut restored), local_snapshot(local));
    let revision = local_snapshot(local).stamp.revision;
    let fortify = ClientCommandDto::FortifyUnit {
        expected_revision: revision,
        unit_id: "guard".into(),
    };
    let cancel = ClientCommandDto::CancelUnitAction {
        expected_revision: revision + 1,
        unit_id: "guard".into(),
    };
    for command in [fortify, cancel] {
        assert_eq!(
            dispatch_local(&mut restored, command).outcome,
            ClientCommandOutcomeDto::Accepted
        );
    }
    let snapshot = local_snapshot(&mut restored);
    assert_eq!(
        snapshot
            .units
            .iter()
            .find(|u| u.id == "guard")
            .unwrap()
            .movement_units,
        0
    );
}
