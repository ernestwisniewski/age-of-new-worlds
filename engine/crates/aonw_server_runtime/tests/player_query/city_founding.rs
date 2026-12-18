use super::*;
use aonw_contracts::client::{CityFoundingPreviewDto, ClientQueryResultDto};
use aonw_domain::{GameState, HexCoord, MovementUnits, Unit, UnitId, UnitKind};
use aonw_server_runtime::PreparedServerWorld;

#[test]
fn founding_previews_match_across_transports_at_one_revision() {
    let mut fixture = fixture([]);
    let map = map(5);
    let rules = RulesetDefinition::standard().clone();
    let actor = player("player-1");
    let settler = Unit::builder(
        UnitId::new("settler").unwrap(),
        actor.clone(),
        UnitKind::Settler,
        "Settler",
        HexCoord::new(2, 0),
        MovementUnits::new(10),
    )
    .build()
    .unwrap();
    fixture.state = GameState::builder(
        fixture.state.revision(),
        fixture.state.turn(),
        map.bounds(),
        rules.occupancy_policy(),
        [settler],
    )
    .with_match_lifecycle(fixture.state.match_lifecycle().clone())
    .try_build()
    .expect("settler fixture");
    fixture.world = PreparedServerWorld::try_new(map.clone(), rules.clone()).expect("server");
    let mut local = LocalRuntime::default();
    local
        .open(OpenSession::from_state(
            map,
            rules,
            fixture.state.clone(),
            actor,
        ))
        .expect("local");
    let before = local.snapshot().unwrap();
    let left = CoordinateDto { col: 1, row: 0 };
    let right = CoordinateDto { col: 3, row: 0 };
    let mut preview = |selected_controlled_hexes, toggle| {
        let query = ClientQueryDto::CityFoundingOptions {
            expected_revision: 7,
            founder_unit_id: "settler".into(),
            draft: Some(CityFoundingPreviewDto {
                selected_controlled_hexes,
                toggle,
            }),
        };
        let outcome = query_player_dto(
            fixture.world.clone(),
            request(&fixture, "player-1", query.clone()),
        )
        .expect("server");
        assert_eq!(outcome, local_query(&mut local, query));
        outcome
    };
    for (selected, toggle, expected, ready) in [
        (vec![left], None, vec![left], false),
        (vec![right], None, vec![right], false),
        (vec![right], Some(left), vec![left, right], true),
        (vec![right], Some(right), vec![], false),
    ] {
        let ServerPlayerQueryOutcomeDto::Success { result } = preview(selected, toggle) else {
            panic!("expected valid founding preview")
        };
        let mut wire = serde_json::to_value(&result).unwrap();
        assert_eq!(
            wire.as_object_mut().unwrap().remove("canConfirm"),
            Some(serde_json::json!(ready))
        );
        assert!(serde_json::from_value::<ClientQueryResultDto>(wire).is_err());
        let ClientQueryResultDto::CityFoundingOptions {
            selected_controlled_hexes,
            can_confirm,
            ..
        } = *result
        else {
            panic!("expected founding options")
        };
        assert_eq!(selected_controlled_hexes, expected);
        assert_eq!(can_confirm, ready);
    }
    assert!(matches!(
        preview(vec![left, left], None),
        ServerPlayerQueryOutcomeDto::Failure { .. }
    ));
    assert_eq!(local.snapshot().unwrap(), before);
}
