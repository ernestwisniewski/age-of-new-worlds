use std::collections::BTreeMap;

use aonw_domain::{
    ArmyTroop, GameMode, HexCoord, HexGridBounds, KnowledgeState, MatchIdentity, MatchLifecycle,
    MatchRules, MovementUnits, Participant, PlayerCountry, PlayerId, PlayerKind,
    PlayerResearchState, PlayerTurnState, ResearchState, StateRevision, TechnologyId, TroopKind,
    TurnLifecycle, Unit, UnitActivity, UnitId, UnitKind, UnitOccupancyPolicy, WonderRegistry,
};

use super::*;

fn recover_without_supply(
    state: &GameState,
    ruleset: &RulesetDefinition,
    unit: Unit,
) -> Result<Unit, CommandRejectionCode> {
    recover_fortified_unit(state, ruleset, unit, |_| None)
}

#[test]
fn wounded_fact_uses_explicit_health_and_is_independent_of_posture() {
    for posture in [UnitPosture::Active, UnitPosture::Fortified] {
        for (health, expected) in [
            (None, false),
            (Some(7), true),
            (Some(10), false),
            (Some(11), false),
        ] {
            let unit = unit(health, posture);
            let state = state(&unit);
            let before = crate::GameEngine::state_digest(&state);
            assert_eq!(
                unit_can_heal(&state, RulesetDefinition::standard(), &unit),
                expected
            );
            assert_eq!(crate::GameEngine::state_digest(&state), before);
        }
    }
}

#[test]
fn recovery_adds_one_and_normalizes_full_health_without_changing_other_fields() {
    for (health, expected) in [
        (Some(7), Some(8)),
        (Some(9), None),
        (None, None),
        (Some(10), Some(10)),
        (Some(11), Some(11)),
    ] {
        let unit = unit(health, UnitPosture::Fortified);
        let state = state(&unit);
        let expected_unit = unit.after_health_recovery(expected);
        let recovered =
            recover_without_supply(&state, RulesetDefinition::standard(), unit).unwrap();
        assert_eq!(recovered, expected_unit);
    }
    let active = unit(Some(7), UnitPosture::Active);
    assert_eq!(
        recover_without_supply(
            &state(&active),
            RulesetDefinition::standard(),
            active.clone()
        ),
        Ok(active)
    );
}

#[test]
fn recovery_preserves_independent_work_and_ignores_its_manual_movement_blocker() {
    let unit = Unit::builder(
        UnitId::new("unit").unwrap(),
        PlayerId::new("player").unwrap(),
        UnitKind::Warrior,
        "Warrior",
        HexCoord::new(0, 0),
        MovementUnits::ZERO,
    )
    .with_posture(UnitPosture::Fortified)
    .with_hit_points(Some(7))
    .with_activity(UnitActivity::new(
        None,
        None,
        Some(HexCoord::new(0, 0)),
        None,
    ))
    .with_experience_points(12)
    .build()
    .unwrap();
    let recovered =
        recover_without_supply(&state(&unit), RulesetDefinition::standard(), unit.clone()).unwrap();
    assert_eq!(recovered, unit.after_health_recovery(Some(8)));
}

#[test]
fn recovery_shares_the_army_and_technology_modified_combat_maximum() {
    let owner = PlayerId::new("player").unwrap();
    let unit = Unit::builder(
        UnitId::new("unit").unwrap(),
        owner.clone(),
        UnitKind::Commander,
        "Commander",
        HexCoord::new(0, 0),
        MovementUnits::ZERO,
    )
    .with_army([
        ArmyTroop::new(TroopKind::Warrior, 1),
        ArmyTroop::new(TroopKind::Archer, 1),
    ])
    .with_hit_points(Some(13))
    .with_posture(UnitPosture::Fortified)
    .build()
    .unwrap();
    let research = ResearchState::try_new([(
        owner.clone(),
        PlayerResearchState::try_new([TechnologyId::MilitaryOrganization], None, [], 0).unwrap(),
    )])
    .unwrap();
    let participant = Participant::try_new(
        owner.clone(),
        "Player",
        0xff00_0000,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .unwrap();
    let identity =
        MatchIdentity::try_new(MatchRules::default(), [participant], GameMode::HotSeat).unwrap();
    let turn = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([(owner.clone(), PlayerTurnState::Active)]),
        [owner],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .unwrap();
    let state = GameState::builder(
        StateRevision::new(0),
        1,
        bounds(),
        UnitOccupancyPolicy::Exclusive,
        [unit.clone()],
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .with_knowledge(KnowledgeState::new(research, WonderRegistry::default()))
    .try_build()
    .unwrap();
    assert_eq!(
        unit_max_hit_points(&state, RulesetDefinition::standard(), &unit),
        Some(14)
    );
    assert!(unit_can_heal(&state, RulesetDefinition::standard(), &unit));
    let recovered =
        recover_without_supply(&state, RulesetDefinition::standard(), unit.clone()).unwrap();
    assert_eq!(recovered, unit.after_health_recovery(None));
}

#[test]
fn unavailable_maximum_rejects_only_a_recovery_that_needs_it() {
    let build = |health| {
        Unit::builder(
            UnitId::new("unit").unwrap(),
            PlayerId::new("player").unwrap(),
            UnitKind::Commander,
            "Commander",
            HexCoord::new(0, 0),
            MovementUnits::ZERO,
        )
        .with_army([ArmyTroop::new(TroopKind::Warrior, u32::MAX)])
        .with_posture(UnitPosture::Fortified)
        .with_hit_points(health)
        .build()
        .unwrap()
    };
    let healthy = build(None);
    assert_eq!(
        recover_without_supply(
            &state(&healthy),
            RulesetDefinition::standard(),
            healthy.clone()
        ),
        Ok(healthy)
    );
    let wounded = build(Some(1));
    let state = state(&wounded);
    let before = crate::GameEngine::state_digest(&state);
    assert!(!unit_can_heal(
        &state,
        RulesetDefinition::standard(),
        &wounded
    ));
    assert_eq!(
        recover_without_supply(&state, RulesetDefinition::standard(), wounded),
        Err(CommandRejectionCode::UnitDefinitionMissing)
    );
    assert_eq!(crate::GameEngine::state_digest(&state), before);
}

fn unit(health: Option<u32>, posture: UnitPosture) -> Unit {
    Unit::builder(
        UnitId::new("unit").unwrap(),
        PlayerId::new("player").unwrap(),
        UnitKind::Warrior,
        "Warrior",
        HexCoord::new(0, 0),
        MovementUnits::ZERO,
    )
    .with_hit_points(health)
    .with_posture(posture)
    .build()
    .unwrap()
}

fn bounds() -> HexGridBounds {
    HexGridBounds::new(2, 1).unwrap()
}

fn state(unit: &Unit) -> GameState {
    GameState::try_new(
        StateRevision::new(0),
        1,
        bounds(),
        UnitOccupancyPolicy::Exclusive,
        [unit.clone()],
    )
    .unwrap()
}
