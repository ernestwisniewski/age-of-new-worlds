use aonw_domain::{ArtifactId, WorldArtifact, WorldArtifactLocation, WorldArtifactType};

use super::*;

#[test]
fn combat_only_forgets_a_turn_skip_when_its_unit_dies() {
    let actor = player("player_1");
    let owner = player("player_2");
    let target = HexCoord::new(1, 0);
    let map = map();
    for skipped in ["defender", "bystander"] {
        let units = vec![
            unit(
                "attacker",
                &actor,
                UnitKind::Warrior,
                HexCoord::new(0, 0),
                None,
            ),
            unit("defender", &owner, UnitKind::Settler, target, None),
            unit(
                "bystander",
                &owner,
                UnitKind::Warrior,
                HexCoord::new(3, 0),
                None,
            ),
        ];
        let base = state(
            units,
            vec![],
            FogOfWarState::default(),
            DiplomacyState::default(),
        );
        let skip = GameEngine::apply_player_owned(
            base,
            EngineContext::canonical(&owner, &map, RulesetDefinition::standard()),
            PlayerCommand::SkipUnitTurn(aonw_engine::UnitActionCommand::new(11, &unit_id(skipped))),
        )
        .expect("skip");
        assert!(skip.is_accepted());
        let attack = GameEngine::apply_player_owned(
            skip.into_parts().state,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            PlayerCommand::AttackHex(AttackHexCommand::new(12, &unit_id("attacker"), target)),
        )
        .expect("attack");
        let state = attack.state();
        assert!(state.unit(&unit_id("defender")).is_none());
        assert_eq!(
            state.interaction().turn_skip_restore(&unit_id(skipped)),
            (skipped == "bystander").then_some(MovementUnits::new(100))
        );
    }
}

#[test]
fn combat_batch_discards_lost_city_selections_and_killed_founders() {
    use aonw_domain::{
        CityFoundingDraft, CombatBatchStepUpdate, CombatCityStateChange, CombatUnitStateChange,
        InteractionState, PendingInteraction,
    };

    let owner = player("player_2");
    let site = HexCoord::new(0, 0);
    let founder = unit("founder", &owner, UnitKind::Settler, site, None);
    let town = city("town", &owner, HexCoord::new(3, 0), None);
    let draft = CityFoundingDraft::new(founder.id().clone(), owner.clone(), site, []);
    let pending = PendingInteraction::CityExpansionSelection {
        owner_player_id: owner,
        city_id: town.id().clone(),
    };
    let base = GameState::builder(
        StateRevision::INITIAL,
        1,
        map().bounds(),
        UnitOccupancyPolicy::Exclusive,
        [founder],
    )
    .with_cities([town.clone()])
    .with_interaction(InteractionState::new(Some(draft), Some(pending)))
    .try_build()
    .expect("before combat");

    for change in [
        CombatCityStateChange::Remove(town.id().clone()),
        CombatCityStateChange::Replace(Box::new(town.after_combat(player("player_1"), Some(8)))),
    ] {
        let batch = base
            .clone()
            .into_combat_resolution_batch()
            .into_after_step(CombatBatchStepUpdate {
                unit_changes: vec![CombatUnitStateChange::Remove(unit_id("founder"))],
                city_changes: vec![],
                artifact_changes: vec![],
                diplomacy: DiplomacyState::default(),
            })
            .expect("kill founder");
        assert!(batch.state().interaction().city_founding_draft().is_none());
        assert_eq!(
            batch.state().interaction().pending(),
            base.interaction().pending()
        );
        let batch = batch
            .into_after_step(CombatBatchStepUpdate {
                unit_changes: vec![],
                city_changes: vec![change],
                artifact_changes: vec![],
                diplomacy: DiplomacyState::default(),
            })
            .expect("capture or destroy city");
        assert_eq!(batch.state().interaction(), &InteractionState::default());
        batch
            .finish(FogOfWarState::default(), DiplomacyState::default())
            .expect("validated combat");
    }
}

#[test]
fn surviving_units_gain_separate_typed_experience_events() {
    let actor = player("player_1");
    let defender_owner = player("player_2");
    let attacker_id = unit_id("attacker");
    let defender_id = unit_id("defender");
    let state = state(
        vec![
            unit(
                "attacker",
                &actor,
                UnitKind::Warrior,
                HexCoord::new(0, 0),
                None,
            ),
            unit(
                "defender",
                &defender_owner,
                UnitKind::Warrior,
                HexCoord::new(1, 0),
                None,
            ),
        ],
        Vec::new(),
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let map = map();
    let transition = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::AttackHex(AttackHexCommand::new(11, &attacker_id, HexCoord::new(1, 0))),
    )
    .expect("attack");

    assert_eq!(
        transition
            .state()
            .unit(&attacker_id)
            .expect("attacker")
            .experience_points(),
        1
    );
    assert_eq!(
        transition
            .state()
            .unit(&defender_id)
            .expect("defender")
            .experience_points(),
        1
    );
    let subjects = transition
        .events()
        .iter()
        .filter_map(|event| match event {
            DomainEvent::UnitGainedExperience(value) => value.subject_unit_id(),
            _ => None,
        })
        .collect::<Vec<_>>();
    assert_eq!(subjects, [&attacker_id, &defender_id]);
    let Some(ExecutionEvidence::Combat(execution)) = transition.evidence() else {
        panic!("combat evidence")
    };
    assert_eq!(execution.rolls.len(), 2);
    assert!(execution.outcome.retaliation_damage > 0);
}

#[test]
fn retreat_consumes_defender_movement_without_a_retaliation_roll() {
    let actor = player("player_1");
    let defender_owner = player("player_2");
    let attacker_id = unit_id("archer");
    let defender_id = unit_id("defender");
    let state = state(
        vec![
            unit(
                "archer",
                &actor,
                UnitKind::Archer,
                HexCoord::new(0, 0),
                None,
            ),
            unit(
                "defender",
                &defender_owner,
                UnitKind::Warrior,
                HexCoord::new(1, 0),
                Some(2),
            ),
        ],
        Vec::new(),
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let map = map();
    let transition = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::AttackHex(AttackHexCommand::new(11, &attacker_id, HexCoord::new(1, 0))),
    )
    .expect("attack");
    let Some(ExecutionEvidence::Combat(execution)) = transition.evidence() else {
        panic!("combat evidence")
    };
    assert!(execution.outcome.defender_retreat.is_some());
    assert_eq!(execution.rolls.len(), 1);
    assert_eq!(
        transition
            .state()
            .unit(&defender_id)
            .expect("retreated defender")
            .movement_units(),
        MovementUnits::ZERO
    );
    assert!(matches!(
        transition.events().get(2),
        Some(DomainEvent::UnitRetreated(_))
    ));
}

#[test]
fn retreat_interrupts_excavation_but_keeps_an_already_carried_artifact() {
    let actor = player("player_1");
    let defender_owner = player("player_2");
    let site = HexCoord::new(1, 0);
    let map = map();
    let id = ArtifactId::new("sword").expect("artifact id");
    let digger = unit(
        "defender",
        &defender_owner,
        UnitKind::Warrior,
        site,
        Some(2),
    )
    .after_artifact_excavation_started(id.clone());
    let carrier = digger
        .after_artifact_excavation_completed(&id)
        .expect("carry");
    for (defender, location, expected) in [
        (
            digger,
            WorldArtifactLocation::Excavation {
                unit_id: unit_id("defender"),
                coordinate: site,
                remaining_turns: 1,
            },
            WorldArtifactLocation::Map(site),
        ),
        (
            carrier,
            WorldArtifactLocation::Carried(unit_id("defender")),
            WorldArtifactLocation::Carried(unit_id("defender")),
        ),
    ] {
        let archer = unit(
            "archer",
            &actor,
            UnitKind::Archer,
            HexCoord::new(0, 0),
            None,
        );
        let artifact = WorldArtifact::new(id.clone(), WorldArtifactType::HeroSword, location);
        let state = state_with_artifacts(vec![archer, defender], vec![], vec![artifact]);
        let archer_id = unit_id("archer");
        let attack = AttackHexCommand::new(11, &archer_id, site);
        let transition = GameEngine::apply_player_owned(
            state,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            PlayerCommand::AttackHex(attack),
        )
        .expect("attack");
        let state = transition.state();
        let survivor = state.unit(&unit_id("defender")).expect("defender");
        assert_ne!(survivor.position(), site);
        assert!(survivor.activity().excavating_artifact_id().is_none());
        assert_eq!(state.artifact(&id).expect("artifact").location(), &expected);
    }
}

#[test]
fn stored_city_artifacts_modify_defense_and_drop_only_on_destruction() {
    let actor = player("player_1");
    let defender_owner = player("player_2");
    let attacker_id = unit_id("tank");
    let city_id = city_id("city");
    let artifact_id = ArtifactId::new("crown").expect("artifact id");
    let artifact = WorldArtifact::new(
        artifact_id.clone(),
        WorldArtifactType::AncientImperialCrown,
        WorldArtifactLocation::Stored(city_id.clone()),
    );
    let base = state_with_artifacts(
        vec![unit(
            "tank",
            &actor,
            UnitKind::Tank,
            HexCoord::new(0, 0),
            None,
        )],
        vec![city("city", &defender_owner, HexCoord::new(1, 0), Some(1))],
        vec![artifact],
    );
    let map = map();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let QueryResult::CombatPreview(preview) = GameEngine::query(
        &base,
        context,
        GameQuery::CombatPreview(CombatPreviewQuery::new(
            11,
            &attacker_id,
            HexCoord::new(1, 0),
        )),
    )
    .expect("preview") else {
        panic!("combat preview")
    };
    assert_eq!(preview.defender.defense, 3);
    assert_eq!(preview.defender.hit_points, 17);

    let captured = GameEngine::apply_player_owned(
        base.clone(),
        context,
        PlayerCommand::AttackHex(AttackHexCommand::new(11, &attacker_id, HexCoord::new(1, 0))),
    )
    .expect("capture");
    assert!(matches!(
        captured
            .state()
            .artifacts()
            .iter()
            .find(|value| value.id() == &artifact_id)
            .expect("artifact")
            .location(),
        WorldArtifactLocation::Stored(value) if value == &city_id
    ));

    let destroyed = GameEngine::apply_player_owned(
        base,
        context,
        PlayerCommand::AttackHex(
            AttackHexCommand::new(11, &attacker_id, HexCoord::new(1, 0))
                .with_city_conquest_action(CityConquestAction::Destroy),
        ),
    )
    .expect("destroy");
    assert!(matches!(
        destroyed
            .state()
            .artifacts()
            .iter()
            .find(|value| value.id() == &artifact_id)
            .expect("artifact")
            .location(),
        WorldArtifactLocation::Map(value) if *value == HexCoord::new(1, 0)
    ));
}

#[test]
fn surviving_city_keeps_ownership_and_records_remaining_health() {
    let actor = player("player_1");
    let defender = player("player_2");
    let attacker_id = unit_id("warrior");
    let city_id = city_id("city");
    let state = state(
        vec![unit(
            "warrior",
            &actor,
            UnitKind::Warrior,
            HexCoord::new(0, 0),
            None,
        )],
        vec![city("city", &defender, HexCoord::new(1, 0), None)],
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let map = map();
    let transition = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::AttackHex(AttackHexCommand::new(11, &attacker_id, HexCoord::new(1, 0))),
    )
    .expect("attack");
    let city = transition.state().city(&city_id).expect("surviving city");
    assert_eq!(city.owner_player_id(), &defender);
    assert!(city.hit_points().is_some_and(|value| value < 16));
    assert!(!transition.events().iter().any(|event| matches!(
        event,
        DomainEvent::CityCaptured(_) | DomainEvent::CityDestroyed(_)
    )));
}

fn state_with_artifacts(
    units: Vec<Unit>,
    cities: Vec<City>,
    artifacts: Vec<WorldArtifact>,
) -> GameState {
    let identity = identity();
    let players = identity
        .participants()
        .iter()
        .map(|participant| participant.id().clone())
        .collect::<Vec<_>>();
    let lifecycle = TurnLifecycle::try_new(
        &identity,
        players
            .iter()
            .cloned()
            .map(|id| (id, PlayerTurnState::Active))
            .collect::<BTreeMap<_, _>>(),
        players,
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("turn lifecycle");
    GameState::builder(
        StateRevision::new(11),
        7,
        map().bounds(),
        UnitOccupancyPolicy::Exclusive,
        units,
    )
    .with_cities(cities)
    .with_artifacts(artifacts)
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .try_build()
    .expect("state")
}
