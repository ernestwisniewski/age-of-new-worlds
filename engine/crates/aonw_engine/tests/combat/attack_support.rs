use aonw_engine::UnitActionOptionsQuery;

use super::*;

#[test]
fn offensive_capability_survives_exhaustion_and_inactive_lifecycle() {
    let actor = player("player_1");
    for (kind, supported) in [(UnitKind::Worker, false), (UnitKind::Warrior, true)] {
        for inactive in [false, true] {
            let attacker = Unit::builder(
                unit_id("attacker"),
                actor.clone(),
                kind,
                "attacker",
                HexCoord::new(0, 0),
                MovementUnits::ZERO,
            )
            .build()
            .expect("attacker");
            let initial = state(
                vec![attacker],
                Vec::new(),
                FogOfWarState::default(),
                DiplomacyState::default(),
            );
            let world = if inactive {
                inactive_world(&initial, &actor)
            } else {
                initial
            };
            let options = GameEngine::unit_action_options(
                &world,
                EngineContext::canonical(&actor, &map(), RulesetDefinition::standard()),
                UnitActionOptionsQuery::new(11, &unit_id("attacker")),
            )
            .expect("owned options")
            .attack;
            assert_eq!(options.supports_attack, supported);
            assert!(!options.can_start_targeting);
            assert!(options.targets.is_empty());
            assert_eq!(
                options.rejection_code,
                Some(if inactive {
                    CommandRejectionCode::TurnPlayerNotActive
                } else {
                    CommandRejectionCode::AttackerExhausted
                })
            );
        }
    }
}

fn inactive_world(initial: &GameState, actor: &PlayerId) -> GameState {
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
            .map(|id| {
                let status = if &id == actor {
                    PlayerTurnState::Finished
                } else {
                    PlayerTurnState::Active
                };
                (id, status)
            })
            .collect(),
        players,
        [actor.clone()],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("inactive lifecycle");
    GameState::builder(
        initial.revision(),
        initial.turn(),
        initial.bounds(),
        initial.occupancy_policy(),
        initial.units().iter().cloned(),
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .try_build()
    .expect("inactive world")
}
