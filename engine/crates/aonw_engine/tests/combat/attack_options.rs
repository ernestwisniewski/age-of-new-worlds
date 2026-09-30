use aonw_domain::{
    DiplomaticRelation, GameOutcome, GameOutcomeCondition, UnitActivity, UnitPosture,
};
use aonw_engine::{UnitActionOptionsQuery, UnitAttackOptions};

use super::*;

fn attack_options(state: &GameState, actor: &PlayerId) -> UnitAttackOptions {
    GameEngine::unit_action_options(
        state,
        EngineContext::canonical(actor, &map(), RulesetDefinition::standard()),
        UnitActionOptionsQuery::new(state.revision().get(), &unit_id("attacker")),
    )
    .expect("owned unit options")
    .attack
}

fn attackers(actor: &PlayerId) -> Vec<Unit> {
    vec![unit(
        "attacker",
        actor,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
        None,
    )]
}

#[test]
fn attack_options_match_preview_and_command_for_units_and_cities_without_mutation() {
    let actor = player("player_1");
    let enemy = player("player_2");
    let mut units = attackers(&actor);
    units.push(unit(
        "defender",
        &enemy,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
        None,
    ));
    let world = state(
        units,
        vec![city("enemy-city", &enemy, HexCoord::new(0, 1), None)],
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let before = world.clone();
    let digest = GameEngine::state_digest(&world);
    let options = attack_options(&world, &actor);
    assert!(options.supports_attack);
    assert!(options.can_start_targeting);
    assert_eq!(options.rejection_code, None);
    assert_eq!(options.targets.len(), 2);
    assert!(
        options
            .targets
            .windows(2)
            .all(|pair| pair[0].coordinate < pair[1].coordinate)
    );
    let map = map();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    for target in options.targets {
        let QueryResult::CombatPreview(preview) = GameEngine::query(
            &world,
            context,
            GameQuery::CombatPreview(CombatPreviewQuery::new(
                11,
                &unit_id("attacker"),
                target.coordinate,
            )),
        )
        .expect("offered target preview") else {
            panic!("preview")
        };
        assert_eq!(preview.target, target.target);
        let transition = GameEngine::apply_player_owned(
            world.clone(),
            context,
            PlayerCommand::AttackHex(AttackHexCommand::new(
                11,
                &unit_id("attacker"),
                target.coordinate,
            )),
        )
        .expect("offered target command");
        assert!(transition.is_accepted());
        let Some(ExecutionEvidence::Combat(execution)) = transition.evidence() else {
            panic!("combat evidence")
        };
        assert_eq!(execution.preview, preview);
    }
    assert_eq!(world, before);
    assert_eq!(GameEngine::state_digest(&world), digest);
}

#[test]
fn hidden_and_discovered_targets_do_not_affect_affordance_or_targets() {
    let actor = player("player_1");
    let enemy = player("player_2");
    let fog = actor_fog(
        &actor,
        [HexCoord::new(0, 0), HexCoord::new(0, 1)],
        [HexCoord::new(0, 0)],
    );
    let empty = state(
        attackers(&actor),
        Vec::new(),
        fog.clone(),
        DiplomacyState::default(),
    );
    let mut units = attackers(&actor);
    units.push(unit(
        "hidden-unit",
        &enemy,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
        None,
    ));
    let hidden = state(
        units,
        vec![city("known-city", &enemy, HexCoord::new(0, 1), None)],
        fog,
        DiplomacyState::default(),
    );
    let expected = attack_options(&empty, &actor);
    assert_eq!(attack_options(&hidden, &actor), expected);
    assert!(expected.can_start_targeting && expected.targets.is_empty());
}

#[test]
fn one_target_per_hex_uses_first_unit_before_city_in_a_stack() {
    let actor = player("player_1");
    let enemy = player("player_2");
    let coordinate = HexCoord::new(1, 0);
    let mut units = attackers(&actor);
    // Input order differs from canonical unit identity order.
    units.push(unit(
        "z-defender",
        &enemy,
        UnitKind::Warrior,
        coordinate,
        None,
    ));
    units.push(unit(
        "a-defender",
        &enemy,
        UnitKind::Warrior,
        coordinate,
        None,
    ));
    let world = GameState::builder(
        StateRevision::new(11),
        7,
        map().bounds(),
        UnitOccupancyPolicy::FriendlyStacking,
        units,
    )
    .with_cities([city("enemy-city", &enemy, coordinate, None)])
    .with_match_lifecycle(
        state(
            attackers(&actor),
            Vec::new(),
            FogOfWarState::default(),
            DiplomacyState::default(),
        )
        .match_lifecycle()
        .clone(),
    )
    .try_build()
    .expect("stacked defenders");
    let options = attack_options(&world, &actor);
    assert_eq!(options.targets.len(), 1);
    assert_eq!(
        options.targets[0].target,
        CombatTarget::Unit(unit_id("a-defender"))
    );
    let map = map();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let QueryResult::CombatPreview(preview) = GameEngine::query(
        &world,
        context,
        GameQuery::CombatPreview(CombatPreviewQuery::new(
            11,
            &unit_id("attacker"),
            coordinate,
        )),
    )
    .expect("stack preview") else {
        panic!("preview")
    };
    assert_eq!(preview.target, options.targets[0].target);
    let transition = GameEngine::apply_player_owned(
        world,
        context,
        PlayerCommand::AttackHex(AttackHexCommand::new(11, &unit_id("attacker"), coordinate)),
    )
    .expect("stack attack");
    assert!(transition.is_accepted());
    let Some(ExecutionEvidence::Combat(execution)) = transition.evidence() else {
        panic!("stack combat evidence")
    };
    assert_eq!(execution.preview, preview);
}

#[test]
fn friendly_protected_and_out_of_range_hexes_are_not_legal_options() {
    let actor = player("player_1");
    let enemy = player("player_2");
    let protected = player("player_3");
    let pair = PlayerPair::new(actor.clone(), protected.clone()).expect("pair");
    let relation = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::Friendly,
        10,
        None,
        None,
        None,
    )
    .expect("relation");
    let diplomacy = DiplomacyState::try_new(&identity(), [pair], [relation], [], [], [], [])
        .expect("diplomacy");
    let mut units = attackers(&actor);
    units.push(unit(
        "friendly",
        &actor,
        UnitKind::Warrior,
        HexCoord::new(0, 1),
        None,
    ));
    units.push(unit(
        "protected",
        &protected,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
        None,
    ));
    units.push(unit(
        "distant",
        &enemy,
        UnitKind::Warrior,
        HexCoord::new(3, 2),
        None,
    ));
    let world = state(units, Vec::new(), FogOfWarState::default(), diplomacy);
    let options = attack_options(&world, &actor);
    assert!(options.can_start_targeting && options.targets.is_empty());
}

#[test]
fn attacker_blockers_do_not_enumerate_enemy_targets() {
    let actor = player("player_1");
    let enemy = player("player_2");
    for (kind, movement, activity, expected) in [
        (
            UnitKind::Warrior,
            MovementUnits::ZERO,
            UnitActivity::default(),
            CommandRejectionCode::AttackerExhausted,
        ),
        (
            UnitKind::Worker,
            MovementUnits::new(6),
            UnitActivity::new(None, None, Some(HexCoord::new(0, 0)), None),
            CommandRejectionCode::AttackerUnavailable,
        ),
        (
            UnitKind::Worker,
            MovementUnits::new(6),
            UnitActivity::default(),
            CommandRejectionCode::AttackerCannotAttack,
        ),
    ] {
        let attacker = Unit::builder(
            unit_id("attacker"),
            actor.clone(),
            kind,
            "attacker",
            HexCoord::new(0, 0),
            movement,
        )
        .with_activity(activity)
        .build()
        .expect("attacker");
        let world = state(
            vec![
                attacker,
                unit(
                    "enemy",
                    &enemy,
                    UnitKind::Warrior,
                    HexCoord::new(1, 0),
                    None,
                ),
            ],
            Vec::new(),
            FogOfWarState::default(),
            DiplomacyState::default(),
        );
        let options = attack_options(&world, &actor);
        assert_eq!(options.supports_attack, kind == UnitKind::Warrior);
        assert!(!options.can_start_targeting);
        assert_eq!(options.rejection_code, Some(expected));
        assert!(options.targets.is_empty());
    }
}

#[test]
fn posture_does_not_override_canonical_attack_validation() {
    let actor = player("player_1");
    let attacker = Unit::builder(
        unit_id("attacker"),
        actor.clone(),
        UnitKind::Warrior,
        "attacker",
        HexCoord::new(0, 0),
        MovementUnits::new(6),
    )
    .with_posture(UnitPosture::Fortified)
    .build()
    .expect("attacker");
    let world = state(
        vec![attacker],
        Vec::new(),
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    assert!(attack_options(&world, &actor).can_start_targeting);
}

#[test]
fn inactive_submitted_removed_terminal_and_overflow_states_block_targeting() {
    let actor = player("player_1");
    let initial = state(
        attackers(&actor),
        Vec::new(),
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    for mode in 0..4 {
        let identity = identity();
        let players = identity
            .participants()
            .iter()
            .map(|p| p.id().clone())
            .collect::<Vec<_>>();
        let removed = mode >= 2;
        let lifecycle = TurnLifecycle::try_new(
            &identity,
            players
                .iter()
                .cloned()
                .map(|id| {
                    let status = if id == actor {
                        PlayerTurnState::Finished
                    } else {
                        PlayerTurnState::Active
                    };
                    (id, status)
                })
                .collect(),
            players.into_iter().filter(|id| !removed || id != &actor),
            if mode == 1 {
                vec![actor.clone()]
            } else {
                Vec::new()
            },
            BTreeMap::new(),
            [],
            if mode == 2 {
                vec![actor.clone()]
            } else {
                Vec::new()
            },
            None,
        );
        // The final removed case uses resignation rather than kick.
        let lifecycle = if mode == 3 {
            TurnLifecycle::try_new_with_resigned(
                &identity,
                BTreeMap::from([
                    (actor.clone(), PlayerTurnState::Finished),
                    (player("player_2"), PlayerTurnState::Active),
                    (player("player_3"), PlayerTurnState::Active),
                ]),
                [player("player_2"), player("player_3")],
                [],
                BTreeMap::new(),
                [],
                [],
                [actor.clone()],
                None,
            )
        } else {
            lifecycle
        }
        .expect("lifecycle");
        let world = rebuild(&initial, 11)
            .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
            .try_build()
            .expect("lifecycle state");
        let options = attack_options(&world, &actor);
        assert!(options.supports_attack);
        assert_eq!(
            options.rejection_code,
            Some(CommandRejectionCode::TurnPlayerNotActive)
        );
        assert!(options.targets.is_empty() && !options.can_start_targeting);
    }
    let outcome = GameOutcome::try_new(
        initial.match_lifecycle().identity(),
        GameOutcomeCondition::Draw,
        None,
        BTreeMap::new(),
    )
    .expect("terminal");
    let terminal = rebuild(&initial, 11)
        .with_outcome(outcome)
        .try_build()
        .expect("terminal world");
    assert_eq!(
        attack_options(&terminal, &actor).rejection_code,
        Some(CommandRejectionCode::MatchFinished)
    );
    let overflow = rebuild(&initial, u64::MAX)
        .try_build()
        .expect("overflow world");
    assert_eq!(
        attack_options(&overflow, &actor).rejection_code,
        Some(CommandRejectionCode::StateRevisionOverflow)
    );
}

#[test]
fn selected_unit_query_checks_stale_missing_and_foreign_before_attack_facts() {
    let actor = player("player_1");
    let foreign = player("player_2");
    let world = state(
        attackers(&actor),
        Vec::new(),
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let map = map();
    for (revision, id, querying, expected) in [
        (10, "missing", &foreign, CommandRejectionCode::StaleRevision),
        (11, "missing", &actor, CommandRejectionCode::UnitNotFound),
        (
            11,
            "attacker",
            &foreign,
            CommandRejectionCode::UnitNotControlled,
        ),
    ] {
        assert_eq!(
            GameEngine::unit_action_options(
                &world,
                EngineContext::canonical(querying, &map, RulesetDefinition::standard()),
                UnitActionOptionsQuery::new(revision, &unit_id(id))
            ),
            Err(expected)
        );
    }
}

fn rebuild(state: &GameState, revision: u64) -> aonw_domain::GameStateBuilder {
    GameState::builder(
        StateRevision::new(revision),
        state.turn(),
        state.bounds(),
        state.occupancy_policy(),
        state.units().iter().cloned(),
    )
    .with_cities(state.cities().iter().cloned())
    .with_match_lifecycle(state.match_lifecycle().clone())
}
