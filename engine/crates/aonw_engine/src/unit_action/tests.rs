use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    GameState, HexCoord, HexGridBounds, MovementUnits, PlayerId, StateRevision, Unit, UnitId,
    UnitKind, UnitOccupancyPolicy, UnitPosture,
};

use super::{UnitActionCommand, UnitActionError, UnitActionKind, apply_unit_action};
use crate::EngineContext;

fn world() -> (GameState, MapDefinition, PlayerId, UnitId) {
    let player = PlayerId::new("player-1").expect("player");
    let unit_id = UnitId::new("unit-1").expect("unit");
    let unit = Unit::builder(
        unit_id.clone(),
        player.clone(),
        UnitKind::Commander,
        "Commander",
        HexCoord::new(0, 0),
        MovementUnits::new(6),
    )
    .build()
    .expect("unit");
    let state = GameState::try_new(
        StateRevision::new(3),
        1,
        HexGridBounds::new(1, 1).expect("bounds"),
        UnitOccupancyPolicy::Exclusive,
        [unit],
    )
    .expect("state");
    let map = MapDefinition::try_new(
        "unit-actions",
        GridLayout::OddQFlatTop,
        1,
        1,
        vec![
            TileDefinition::try_new_for_simulation(
                HexCoord::new(0, 0),
                vec![TerrainType::Grassland],
                Vec::new(),
                0,
            )
            .expect("tile"),
        ],
        Vec::new(),
    )
    .expect("map");
    (state, map, player, unit_id)
}

#[test]
fn validation_order_is_revision_identity_control_then_activity() {
    let (state, map, player, unit_id) = world();
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
    assert_eq!(
        apply_unit_action(
            &state,
            context,
            UnitActionCommand::new(2, &unit_id),
            UnitActionKind::Fortify,
        )
        .map(|_| ()),
        Err(UnitActionError::StaleRevision)
    );
    let missing = UnitId::new("missing").expect("unit");
    assert_eq!(
        apply_unit_action(
            &state,
            context,
            UnitActionCommand::new(3, &missing),
            UnitActionKind::Fortify,
        )
        .map(|_| ()),
        Err(UnitActionError::UnitNotFound)
    );
}

#[test]
fn skip_cancel_and_fortify_are_deterministic() {
    let (state, map, player, unit_id) = world();
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
    let skipped = apply_unit_action(
        &state,
        context,
        UnitActionCommand::new(3, &unit_id),
        UnitActionKind::Skip,
    )
    .expect("skip");
    assert_eq!(skipped.unit.movement_units(), MovementUnits::ZERO);
    assert_eq!(skipped.revision, StateRevision::new(4));

    let fortified = apply_unit_action(
        &state,
        context,
        UnitActionCommand::new(3, &unit_id),
        UnitActionKind::Fortify,
    )
    .expect("fortify");
    assert_eq!(fortified.unit.posture(), UnitPosture::Fortified);
}

#[test]
fn recipient_routine_affordances_match_command_preconditions() {
    let (_, map, player, unit_id) = world();
    for (revision, movement, posture, activity) in routine_cases() {
        let unit = Unit::builder(
            unit_id.clone(),
            player.clone(),
            UnitKind::Commander,
            "Commander",
            HexCoord::new(0, 0),
            MovementUnits::new(movement),
        )
        .with_posture(posture)
        .with_activity(activity)
        .build()
        .expect("unit");
        let state = GameState::try_new(
            StateRevision::new(revision),
            1,
            map.bounds(),
            UnitOccupancyPolicy::Exclusive,
            [unit],
        )
        .expect("state");
        let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
        let unit = state.unit(&unit_id).expect("unit");
        let actions = crate::GameEngine::unit_action_options(
            &state,
            context,
            crate::UnitActionOptionsQuery::new(revision, &unit_id),
        )
        .expect("actions");
        assert_eq!(actions.movement_units, movement);
        assert_eq!(actions.movement_units_per_point, MovementUnits::PER_POINT);
        assert!(actions.maximum_movement_units.is_some());
        for (kind, available, rejection) in [
            (
                UnitActionKind::Fortify,
                actions.can_fortify,
                actions.fortify_rejection_code,
            ),
            (
                UnitActionKind::Skip,
                actions.can_skip,
                actions.skip_rejection_code,
            ),
            (
                UnitActionKind::Cancel,
                actions.can_cancel,
                actions.cancel_rejection_code,
            ),
        ] {
            let result = apply_unit_action(
                &state,
                context,
                UnitActionCommand::new(revision, &unit_id),
                kind,
            );
            assert_eq!(available, result.is_ok(), "{kind:?} at {revision}");
            assert_eq!(rejection, result.err().map(UnitActionError::code));
        }
        assert_eq!(
            actions.has_cancelable_order,
            posture != UnitPosture::Active || unit.activity().blocks_manual_movement()
        );
    }
}

#[test]
fn lifecycle_blocks_actions_without_hiding_owned_order_facts() {
    let (state, map, player, unit_id) = world();
    let unit = state.unit(&unit_id).expect("unit").after_fortify();
    let state = GameState::builder(
        state.revision(),
        1,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [unit],
    )
    .try_build()
    .expect("state");
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard())
        .with_action_permission(false);
    let actions = crate::GameEngine::unit_action_options(
        &state,
        context,
        crate::UnitActionOptionsQuery::new(state.revision().get(), &unit_id),
    )
    .expect("actions");
    assert!(!actions.can_fortify && !actions.can_skip && !actions.can_cancel);
    assert!(actions.has_cancelable_order);
    assert_eq!(
        actions.cancel_rejection_code,
        Some(crate::CommandRejectionCode::TurnPlayerNotActive)
    );

    let outcome = aonw_domain::GameOutcome::try_new(
        state.match_lifecycle().identity(),
        aonw_domain::GameOutcomeCondition::Draw,
        None,
        std::collections::BTreeMap::new(),
    )
    .expect("outcome");
    let state = GameState::builder(
        state.revision(),
        1,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        state.units().iter().cloned(),
    )
    .with_outcome(outcome)
    .try_build()
    .expect("terminal state");
    let actions = crate::GameEngine::unit_action_options(
        &state,
        EngineContext::canonical(&player, &map, RulesetDefinition::standard()),
        crate::UnitActionOptionsQuery::new(state.revision().get(), &unit_id),
    )
    .expect("actions");
    assert!(!actions.can_fortify && !actions.can_skip && !actions.can_cancel);
    assert_eq!(
        actions.fortify_rejection_code,
        Some(crate::CommandRejectionCode::MatchFinished)
    );

    let foreign = PlayerId::new("foreign").expect("player");
    let actions = crate::GameEngine::unit_action_options(
        &state,
        EngineContext::canonical(&foreign, &map, RulesetDefinition::standard()),
        crate::UnitActionOptionsQuery::new(state.revision().get(), &unit_id),
    );
    assert_eq!(actions, Err(crate::CommandRejectionCode::UnitNotControlled));
}

#[test]
fn routine_action_query_checks_revision_before_identity_and_privacy() {
    let (state, map, player, unit_id) = world();
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
    let missing = UnitId::new("missing").expect("unit");
    assert_eq!(
        crate::GameEngine::unit_action_options(
            &state,
            context,
            crate::UnitActionOptionsQuery::new(2, &missing)
        ),
        Err(crate::CommandRejectionCode::StaleRevision)
    );
    assert_eq!(
        crate::GameEngine::unit_action_options(
            &state,
            context,
            crate::UnitActionOptionsQuery::new(3, &missing)
        ),
        Err(crate::CommandRejectionCode::UnitNotFound)
    );
    assert!(
        crate::GameEngine::unit_action_options(
            &state,
            context,
            crate::UnitActionOptionsQuery::new(3, &unit_id)
        )
        .is_ok()
    );
}

fn routine_cases() -> [(u64, u32, UnitPosture, aonw_domain::UnitActivity); 7] {
    [
        (
            3,
            6,
            UnitPosture::Active,
            aonw_domain::UnitActivity::default(),
        ),
        (
            3,
            0,
            UnitPosture::Active,
            aonw_domain::UnitActivity::default(),
        ),
        (
            3,
            0,
            UnitPosture::Fortified,
            aonw_domain::UnitActivity::default(),
        ),
        (
            3,
            6,
            UnitPosture::AutoExploring,
            aonw_domain::UnitActivity::default(),
        ),
        (
            3,
            6,
            UnitPosture::AutoWorking,
            aonw_domain::UnitActivity::default(),
        ),
        (
            3,
            0,
            UnitPosture::Active,
            aonw_domain::UnitActivity::new(None, None, Some(HexCoord::new(0, 0)), None),
        ),
        (
            u64::MAX,
            6,
            UnitPosture::Active,
            aonw_domain::UnitActivity::default(),
        ),
    ]
}
