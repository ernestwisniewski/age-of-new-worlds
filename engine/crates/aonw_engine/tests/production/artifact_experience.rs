use aonw_domain::{
    ArtifactId, ArtifactStateUpdate, City, CityId, CityProductionTarget, HexCoord, UnitKind,
    WorldArtifact, WorldArtifactLocation, WorldArtifactType,
};
use aonw_engine::{EngineContext, GameEngine, PlayerCommand, RushProductionCommand, TurnCommand};

use super::{map, paced_unit_cost, player, queued_city, state_with_accounts};

#[test]
fn hero_sword_grants_experience_only_in_the_producing_city_on_turn_and_rush() {
    let map = map();
    let actor = player();
    let context =
        EngineContext::canonical(&actor, &map, aonw_content::RulesetDefinition::standard());
    let capital = CityId::new("capital").expect("capital");
    let outpost = CityId::new("outpost").expect("outpost");
    let city = queued_city(
        &capital,
        &actor,
        CityProductionTarget::Unit(UnitKind::Warrior),
        paced_unit_cost(UnitKind::Warrior) - 1,
    );
    let other = City::new(outpost.clone(), actor.clone(), HexCoord::new(0, 0), []);
    let base = state_with_accounts(&map, &actor, vec![city, other], Vec::new(), 2, None);
    for (kind, host, expected) in [
        (WorldArtifactType::HeroSword, &capital, 2),
        (WorldArtifactType::HeroSword, &outpost, 0),
        (WorldArtifactType::QueensMirror, &capital, 0),
    ] {
        let state = base
            .clone()
            .into_after_artifact(ArtifactStateUpdate {
                revision: base.revision(),
                units: Vec::new(),
                artifacts: vec![WorldArtifact::new(
                    ArtifactId::new("relic").expect("artifact"),
                    kind,
                    WorldArtifactLocation::Stored(host.clone()),
                )],
                economy: base.economy().clone(),
            })
            .expect("stored artifact");
        for command in [
            PlayerCommand::SubmitTurn(TurnCommand::new(9, &actor)),
            PlayerCommand::RushProduction(RushProductionCommand::new(9, &capital)),
        ] {
            let transition = GameEngine::apply_player_owned(state.clone(), context, command)
                .expect("unit production");
            assert!(transition.is_accepted());
            let [produced] = transition.state().units() else {
                panic!("expected exactly one produced warrior")
            };
            assert_eq!(produced.kind(), UnitKind::Warrior);
            assert_eq!(
                produced.experience_points(),
                expected,
                "{kind:?} in {host:?}"
            );
        }
    }
}
