use super::*;
use aonw_contracts::{FieldImprovementDto, FieldImprovementKindDto, client::ImprovementActionDto};

fn site(repair: bool) -> support::Fixture {
    // Both actions are legal here. Ordering one must leave the other layer intact.
    let mut fixture = ready(if repair {
        TransportConditionDto::Operational
    } else {
        TransportConditionDto::Pillaged
    });
    let mut state = encode_game_state(&fixture.state);
    if !repair {
        state.cities[0].owner_player_id = "player-2".into();
    }
    state.field_improvements.push(FieldImprovementDto {
        coordinate: SITE,
        kind: FieldImprovementKindDto::Farm,
        built_by_city_id: Some("home".into()),
        pillaged: repair,
    });
    fixture.state = decode_game_state(state).unwrap();
    fixture
}

#[test]
fn field_actions_preserve_roads_and_only_notify_observers_and_the_owner() {
    for repair in [false, true] {
        let fixture = site(repair);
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
        let before = local_snapshot(&mut local);
        let ClientQueryResultDto::UnitActionOptions {
            improvement_impact: Some(impact),
            road_impact: Some(_),
            ..
        } = query_private_report(&fixture, &mut local)
        else {
            panic!("expected independent actions at the same location");
        };
        assert_eq!(local_snapshot(&mut local), before);
        assert_eq!(impact.improvement, FieldImprovementKindDto::Farm);
        assert_eq!(impact.action == ImprovementActionDto::Repair, repair);
        assert!(impact.yields.food > 0);
        assert_eq!((impact.resource, impact.amount_per_turn), (None, 0));
        let expected_revision = fixture.state.revision().get();
        let unit_id = "guard".into();
        let order = if repair {
            ClientCommandDto::RepairImprovement {
                expected_revision,
                unit_id,
            }
        } else {
            ClientCommandDto::PillageImprovement {
                expected_revision,
                unit_id,
            }
        };
        let deliveries = verify_command_shape("field action", &fixture, &map, order.clone());
        assert_eq!(deliveries.len(), 2);
        for delivery in deliveries {
            let actor = delivery.recipient_player_id == "player-1";
            for fields in [
                &delivery.snapshot.field_improvements,
                &delivery.patch.upserted_field_improvements,
            ] {
                let field = fields.iter().find(|field| field.coordinate == SITE);
                if actor || !repair {
                    let field = field.expect("owner or observer");
                    assert_eq!(field.pillaged, !repair);
                    assert_eq!(field.owned_by_recipient, actor == repair);
                } else {
                    assert!(field.is_none(), "hidden repair leaked");
                }
            }
            assert!(delivery.patch.upserted_roads.is_empty());
            assert!(
                delivery
                    .snapshot
                    .units
                    .iter()
                    .all(|u| actor || u.id != "guard")
            );
        }
        let result = dispatch_local(&mut local, order.clone());
        assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
        assert!(matches!(
            dispatch_local(&mut local, order).outcome,
            ClientCommandOutcomeDto::Rejected { .. }
        ));
        let after = local_snapshot(&mut local);
        assert_eq!(before.roads, after.roads);
        let saved = SaveGameDto::from_json(&local.export_save_json().unwrap()).unwrap();
        if repair {
            let crew = saved.state.units.iter().find(|u| u.id == "guard").unwrap();
            assert_eq!(crew.worker_build_charges, 1);
        }
        verify_reload(&mut local, &map);
    }
}
