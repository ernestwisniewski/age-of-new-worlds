use super::*;
use aonw_domain::QueuedMovePath;

#[test]
fn reachability_reports_movement_independently_of_manual_control() {
    let actor = PlayerId::new("player-1").expect("actor");
    let map = map(2, 1, &[], &[]);
    for (posture, movement, available) in [
        (UnitPosture::Active, 6, 6),
        (UnitPosture::Active, 0, 0),
        (UnitPosture::AutoExploring, 6, 6),
        (UnitPosture::AutoWorking, 6, 6),
        (UnitPosture::Fortified, 0, 6),
    ] {
        let unit = unit_builder(
            "unit-1",
            &actor,
            HexCoord::new(0, 0),
            movement,
            UnitKind::Warrior,
        )
        .with_posture(posture)
        .build()
        .expect("unit");
        let state = state(3, &map, [unit]);
        let unit_id = UnitId::new("unit-1").expect("id");
        let reachable = find_reachable_tiles(
            &state,
            EngineContext::new(&actor, &map, MovementPlanningView::fog_disabled()),
            ReachableMovementQuery::new(3, &unit_id),
        )
        .expect("reachable");
        assert_eq!(
            reachable.available_movement().get(),
            available,
            "{posture:?}"
        );
        assert!(!reachable.has_queued_path());
    }
}

#[test]
fn reachability_reports_the_existing_order_even_with_movement_left() {
    let actor = PlayerId::new("player-1").expect("actor");
    let map = map(3, 1, &[], &[]);
    let unit_id = UnitId::new("unit-1").expect("id");
    let initial = state(3, &map, [unit("unit-1", &actor, HexCoord::new(0, 0), 6)]);
    let plan = plan_terrain_route(
        &initial,
        EngineContext::new(&actor, &map, MovementPlanningView::fog_disabled()),
        TerrainMovementQuery::new(3, &unit_id, HexCoord::new(2, 0)),
    )
    .expect("route");
    let path = QueuedMovePath::try_new(HexCoord::new(2, 0), plan.steps().to_vec()).expect("path");
    let queued = unit_builder("unit-1", &actor, HexCoord::new(0, 0), 6, UnitKind::Warrior)
        .with_queued_path(Some(path))
        .build()
        .expect("queued unit");
    let state = state(3, &map, [queued]);
    let reachable = find_reachable_tiles(
        &state,
        EngineContext::new(&actor, &map, MovementPlanningView::fog_disabled()),
        ReachableMovementQuery::new(3, &unit_id),
    )
    .expect("reachable");
    assert!(reachable.has_queued_path());
    assert_eq!(reachable.available_movement().get(), 6);
}

#[test]
fn reachability_does_not_expose_foreign_or_trade_route_unit_options() {
    let actor = PlayerId::new("player-1").expect("actor");
    let other = PlayerId::new("player-2").expect("other");
    let map = map(2, 1, &[], &[]);
    let unit_id = UnitId::new("unit-1").expect("id");
    for (owner, kind, error) in [
        (
            &other,
            UnitKind::Warrior,
            TerrainMovementQueryError::UnitNotControlled,
        ),
        (
            &actor,
            UnitKind::Merchant,
            TerrainMovementQueryError::UnitUsesTradeRoutes,
        ),
    ] {
        let unit = unit_builder("unit-1", owner, HexCoord::new(0, 0), 6, kind)
            .build()
            .expect("unit");
        let state = state(3, &map, [unit]);
        assert_eq!(
            find_reachable_tiles(
                &state,
                EngineContext::new(&actor, &map, MovementPlanningView::fog_disabled()),
                ReachableMovementQuery::new(3, &unit_id)
            ),
            Err(error)
        );
    }
}
