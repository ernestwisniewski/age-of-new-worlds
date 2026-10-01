use super::*;

#[test]
fn ordinary_merchant_movement_and_skip_do_not_become_exclusive_modes() {
    let route = aonw_domain::MerchantTradeRoute::new(
        aonw_domain::CityId::new("origin").unwrap(),
        aonw_domain::CityId::new("destination").unwrap(),
        path().steps().to_vec(),
        "",
    );
    let unit = Unit::builder(
        UnitId::new("unit").unwrap(),
        player(),
        UnitKind::Merchant,
        "Merchant",
        origin(),
        MovementUnits::ZERO,
    )
    .with_queued_path(Some(path()))
    .with_merchant_trade_route(Some(route))
    .build()
    .unwrap();
    let state = state(&unit, InteractionState::default().after_skip(&unit), 7);
    let options = inspect(&state, true);
    assert_eq!(options.active_order, None);
    assert!(options.is_turn_skipped && options.has_cancelable_order);
    assert!(options.queued_move.unwrap().future_turns.is_some());
    let cancelled = GameEngine::apply_player_owned(
        state,
        context(&map(), &player(), true),
        PlayerCommand::CancelUnitAction(UnitActionCommand::new(7, unit.id())),
    )
    .unwrap();
    let after = cancelled.state().unit(unit.id()).unwrap();
    assert!(after.queued_path().is_none() && after.merchant_trade_route().is_none());
    assert!(
        cancelled
            .state()
            .interaction()
            .turn_skip_restore(unit.id())
            .is_none()
    );
}

#[test]
fn queued_movement_reports_future_turns_using_the_stored_itinerary() {
    let map = map();
    let player = player();
    for (movement, posture, short, expected_future) in [
        (3, UnitPosture::Active, false, Some(2)),
        (0, UnitPosture::Active, false, Some(3)),
        (3, UnitPosture::Active, true, None),
        (3, UnitPosture::Fortified, false, Some(2)),
    ] {
        let path = if short {
            QueuedMovePath::try_new(HexCoord::new(1, 0), path().steps()[..2].to_vec()).unwrap()
        } else {
            path()
        };
        let unit = Unit::builder(
            UnitId::new("unit").unwrap(),
            player.clone(),
            UnitKind::FieldCannon,
            "Cannon",
            origin(),
            MovementUnits::new(movement),
        )
        .with_queued_path(Some(path.clone()))
        .with_posture(posture)
        .build()
        .unwrap();
        let state = state(&unit, InteractionState::default(), 7);
        let options = inspect(&state, true);
        let expected =
            crate::stored_route_step_turns(&unit, RulesetDefinition::standard(), path.steps())
                .and_then(Iterator::last)
                .and_then(|calendar| calendar.checked_sub(1))
                .filter(|future| *future > 0);
        assert_eq!(options.queued_move.unwrap().future_turns, expected);
        assert_eq!(expected, expected_future);
        assert_eq!(
            options.active_order.is_some(),
            posture == UnitPosture::Fortified
        );
        assert!(options.has_cancelable_order);
        assert_eq!(map.bounds(), state.bounds());
    }
}
