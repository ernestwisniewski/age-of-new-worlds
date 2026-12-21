use core::num::NonZeroU32;

use aonw_local_runtime::{PlayerArtifactLocationView, TurnCommandRequest};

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
    let (carrier, artifact) = carrier_at(&world, coordinate);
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

#[test]
fn scout_excavates_a_visible_relic_and_returns_past_a_full_store() {
    let mut world = World::new("ai-policy-artifact-trip", 10, 1);
    world.identity = MatchIdentity::try_new_with_turn_mode(
        world.identity.match_rules().clone(),
        world.identity.participants().iter().cloned(),
        GameMode::HotSeat,
        world.identity.turn_mode(),
    )
    .expect("local actors");
    let scout = unit("scout", &world.actor, UnitKind::Scout, HexCoord::new(4, 0))
        .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT))
        .after_auto_explore_started();
    let home = producing_city("home", &world.actor, HexCoord::new(0, 0));
    let full = producing_city("full", &world.actor, HexCoord::new(3, 0));
    let site = HexCoord::new(6, 0);
    let relic = WorldArtifact::new(
        ArtifactId::new("relic").expect("artifact"),
        WorldArtifactType::HeroSword,
        WorldArtifactLocation::Map(site),
    );
    let stored = WorldArtifact::new(
        ArtifactId::new("stored").expect("artifact"),
        WorldArtifactType::QueensMirror,
        WorldArtifactLocation::Stored(full.id().clone()),
    );
    let visible = (0..=6).map(|col| HexCoord::new(col, 0));
    let state = world
        .state([scout], [home.clone(), full])
        .with_artifacts([relic, stored])
        .with_fog_of_war(actor_fog(&world, visible.clone(), visible))
        .try_build()
        .expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map.clone(),
            world.rules.clone(),
            state,
            world.actor.clone(),
        ))
        .expect("open");
    let mut carried = false;
    for round in 0..8 {
        let report = StrategicPlanner
            .play_turn(&mut runtime, NonZeroU32::new(6).expect("budget"))
            .expect("bounded turn");
        assert!(report.completed_turn());
        let view = runtime.snapshot().expect("after submission");
        assert!(
            report
                .family_usage()
                .get(&PlannedCommandFamily::Movement)
                .copied()
                .unwrap_or(0)
                <= 1
        );
        if round == 0 {
            assert_eq!(view.units()[0].col(), 5);
        }
        if round == 1 {
            assert_eq!(view.units()[0].col(), site.col());
            assert!(matches!(
                view.artifacts()[0].location(),
                PlayerArtifactLocationView::Excavation { .. }
            ));
        }
        assert!(
            !report
                .family_usage()
                .contains_key(&PlannedCommandFamily::Logistics)
        );
        carried |= view.units()[0].carried_artifact_id().is_some();
        if view.artifacts()[0].location() == &PlayerArtifactLocationView::Stored(home.id().clone())
        {
            assert!(carried);
            assert_eq!(view.victory().own_cultural().unique_stored_artifacts(), 2);
            let replay = runtime.export_replay_json().expect("replay");
            let verified = LocalRuntime::verify_replay_json(world.map, world.rules, &replay)
                .expect("verify replay");
            assert_eq!(verified.final_stamp, *report.final_stamp());
            return;
        }

        let stamp = runtime
            .handoff_hot_seat_actor(world.foreign.clone())
            .expect("other player");
        let pass = runtime
            .end_turn(TurnCommandRequest {
                expected_revision: stamp.revision.get(),
            })
            .expect("pass");
        assert!(pass.is_accepted());
        runtime
            .handoff_hot_seat_actor(world.actor.clone())
            .expect("scout owner");
    }
    panic!("artifact never reached the free city");
}

fn carrier_at(world: &World, coordinate: HexCoord) -> (Unit, WorldArtifact) {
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
    (carrier, artifact)
}

#[test]
fn the_guard_steps_aside_only_for_a_safe_delivery() {
    for threatened in [false, true] {
        let world = World::new("ai-policy-artifact-guard", 6, 2);
        let center = HexCoord::new(2, 0);
        let home = producing_city("home", &world.actor, center);
        let guard = unit("guard", &world.actor, UnitKind::Warrior, center);
        let (carrier, artifact) = carrier_at(&world, HexCoord::new(3, 0));
        let mut units = vec![guard, carrier];
        if threatened {
            units.push(unit(
                "enemy",
                &world.foreign,
                UnitKind::Warrior,
                HexCoord::new(0, 0),
            ));
        }
        let state = world
            .state(units, [home.clone()])
            .with_artifacts([artifact])
            .try_build()
            .expect("state");
        if threatened {
            assert_family_executes(world, state, PlannedCommandFamily::Turn);
            continue;
        }
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        let report = StrategicPlanner
            .play_turn(&mut runtime, NonZeroU32::new(4).expect("budget"))
            .expect("step aside, enter, store and submit");
        assert!(report.completed_turn());
        let view = runtime.snapshot().expect("after submission");
        assert_eq!(
            view.artifacts()[0].location(),
            &PlayerArtifactLocationView::Stored(home.id().clone())
        );
        let guard = view
            .units()
            .iter()
            .find(|unit| unit.id().as_str() == "guard")
            .expect("guard");
        assert_eq!(
            HexCoord::new(guard.col(), guard.row()).distance_to(center),
            1
        );
    }
}

#[test]
fn a_loaded_scout_waits_when_every_store_is_full() {
    let world = World::new("ai-policy-artifact-full", 5, 1);
    let at = HexCoord::new(1, 0);
    let home = producing_city("home", &world.actor, HexCoord::new(0, 0));
    let (carrier, artifact) = carrier_at(&world, at);
    let stored = WorldArtifact::new(
        ArtifactId::new("stored").expect("artifact"),
        WorldArtifactType::QueensMirror,
        WorldArtifactLocation::Stored(home.id().clone()),
    );
    let visible = [home.center(), at];
    let state = world
        .state([carrier], [home])
        .with_artifacts([artifact, stored])
        .with_fog_of_war(actor_fog(&world, visible, visible))
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}
