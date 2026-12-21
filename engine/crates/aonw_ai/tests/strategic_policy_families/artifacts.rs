use super::*;

#[test]
fn policy_starts_visible_artifact_excavation() {
    let world = World::new("ai-policy-artifact", 4, 1);
    let coordinate = HexCoord::new(0, 0);
    let unit = unit("excavator", &world.actor, UnitKind::Scout, coordinate);
    let artifact = WorldArtifact::new(
        ArtifactId::new("artifact-1").expect("artifact id"),
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Map(coordinate),
    );
    let fog = actor_fog(&world, [], [coordinate]);
    let state = world
        .state([unit], [])
        .with_artifacts([artifact])
        .with_fog_of_war(fog)
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Artifact);
}

#[test]
fn policy_stores_a_carried_artifact_in_the_city_under_the_unit() {
    let world = World::new("ai-policy-artifact-store", 3, 1);
    let coordinate = HexCoord::new(0, 0);
    let artifact_id = ArtifactId::new("artifact-1").expect("artifact id");
    let carrier = Unit::builder(
        UnitId::new("carrier").expect("unit id"),
        world.actor.clone(),
        UnitKind::Scout,
        "carrier",
        coordinate,
        MovementUnits::new(10),
    )
    .with_carried_artifact(Some(artifact_id.clone()))
    .build()
    .expect("carrier");
    let artifact = WorldArtifact::new(
        artifact_id,
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Carried(carrier.id().clone()),
    );
    let state = world
        .state([carrier], [city("capital", &world.actor, coordinate)])
        .with_artifacts([artifact])
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Artifact);
}

#[test]
fn policy_ignores_an_artifact_without_an_eligible_unit() {
    let world = World::new("ai-policy-artifact-unreachable", 2, 1);
    let artifact = WorldArtifact::new(
        ArtifactId::new("artifact-1").expect("artifact id"),
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Map(HexCoord::new(1, 0)),
    );
    let state = world
        .state([], [])
        .with_artifacts([artifact])
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

#[test]
fn an_artifact_on_the_founding_site_does_not_divert_the_settler() {
    let world = World::new("ai-policy-founder-ruin", 5, 5);
    let at = HexCoord::new(2, 2);
    let settler = unit("settler", &world.actor, UnitKind::Settler, at);
    let artifact = WorldArtifact::new(
        ArtifactId::new("artifact-1").expect("artifact id"),
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Map(at),
    );
    let state = world
        .state([settler], [])
        .with_artifacts([artifact])
        .with_fog_of_war(actor_fog(&world, [], [at]))
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::City);
}

#[test]
fn a_skipped_warrior_waits_until_its_next_turn_to_excavate() {
    let world = World::new("ai-policy-skipped-ruin", 2, 1);
    let at = HexCoord::new(0, 0);
    let warrior = unit("warrior", &world.actor, UnitKind::Warrior, at).after_skip_turn();
    let pending = PendingInteraction::UnitTurnSkip {
        owner_player_id: world.actor.clone(),
        unit_id: warrior.id().clone(),
        restore_movement: MovementUnits::new(10),
    };
    let artifact = WorldArtifact::new(
        ArtifactId::new("artifact-1").expect("artifact id"),
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Map(at),
    );
    let state = world
        .state([warrior], [])
        .with_artifacts([artifact])
        .with_fog_of_war(actor_fog(&world, [], [at]))
        .with_interaction(InteractionState::new(None, Some(pending)))
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}
