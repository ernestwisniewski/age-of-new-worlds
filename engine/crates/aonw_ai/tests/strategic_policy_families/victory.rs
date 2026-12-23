use aonw_ai::{AiProfile, PlannedCommand, StrategicAssessment};

use super::{profiles::profiled_plan, *};

fn game(required: u32) -> World {
    let mut world = World::new("ai-victory", 16, 1);
    enable_cultural_victory(&mut world, required);
    world
}

pub(super) fn enable_cultural_victory(world: &mut World, required: u32) {
    let victory = VictoryRules::try_new(
        false,
        false,
        aonw_domain::RuleNumber::new("60").expect("percent"),
        5,
        true,
        Some(40),
        None,
        true,
        required,
        5,
    )
    .expect("victory");
    world.identity = MatchIdentity::try_new(
        MatchRules::new(GameLengthConfig::default(), victory, BTreeMap::new()),
        world.identity.participants().iter().cloned(),
        GameMode::HotSeat,
    )
    .expect("identity");
}

fn start(world: &World, state: GameState) -> LocalRuntime {
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map.clone(),
            world.rules.clone(),
            state,
            world.actor.clone(),
        ))
        .expect("open");
    runtime
}

fn relic(id: &str, kind: WorldArtifactType, location: WorldArtifactLocation) -> WorldArtifact {
    WorldArtifact::new(ArtifactId::new(id).expect("artifact"), kind, location)
}

#[test]
fn the_scout_bypasses_a_duplicate_for_the_last_missing_type() {
    let world = game(2);
    let full = producing_city("archive", &world.actor, HexCoord::new(0, 0));
    let empty = producing_city("free", &world.actor, HexCoord::new(1, 0));
    let scout = unit("scout", &world.actor, UnitKind::Scout, HexCoord::new(4, 0));
    let target = HexCoord::new(5, 0);
    let artifacts = [
        relic(
            "one",
            WorldArtifactType::HeroSword,
            WorldArtifactLocation::Stored(full.id().clone()),
        ),
        relic(
            "copy",
            WorldArtifactType::HeroSword,
            WorldArtifactLocation::Map(HexCoord::new(3, 0)),
        ),
        relic(
            "two",
            WorldArtifactType::ProphetMask,
            WorldArtifactLocation::Map(target),
        ),
    ];
    let state = world
        .state([scout], [full, empty])
        .with_artifacts(artifacts)
        .try_build()
        .expect("state");
    let mut runtime = start(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("move to site")
    };
    assert_eq!(request.target, target);
}

#[test]
fn a_new_visible_type_can_justify_one_more_storage_city() {
    for (enabled, visible, founder, expected) in [
        (true, true, false, true),
        (true, false, false, false),
        (true, true, true, false),
        (false, true, false, false),
    ] {
        let world = if enabled {
            game(3)
        } else {
            World::new("no-culture", 16, 1)
        };
        let west = producing_city("west", &world.actor, HexCoord::new(0, 0));
        let east = producing_city("east", &world.actor, HexCoord::new(1, 0));
        let at = HexCoord::new(5, 0);
        let artifacts = [
            relic(
                "one",
                WorldArtifactType::HeroSword,
                WorldArtifactLocation::Stored(west.id().clone()),
            ),
            relic(
                "two",
                WorldArtifactType::ProphetMask,
                WorldArtifactLocation::Stored(east.id().clone()),
            ),
            relic(
                "three",
                WorldArtifactType::QueensMirror,
                WorldArtifactLocation::Map(at),
            ),
        ];
        let founders = founder.then(|| {
            unit(
                "founder",
                &world.actor,
                UnitKind::Settler,
                HexCoord::new(3, 0),
            )
        });
        let fog = actor_fog(&world, [at], visible.then_some(at));
        let state = world
            .state(founders, [west, east])
            .with_artifacts(artifacts)
            .with_fog_of_war(fog)
            .try_build()
            .expect("state");
        let runtime = start(&world, state);
        let view = runtime.snapshot().expect("view");
        let assessment = StrategicAssessment::from_snapshot(&view, AiProfile::default());
        assert_eq!(assessment.empire().needs_settler(), expected);
    }
}

#[test]
fn an_idle_soldier_secures_the_sixth_type_and_the_ai_wins_after_five_holds() {
    use aonw_local_runtime::TurnCommandRequest;
    use core::num::NonZeroU32;

    let world = game(6);
    let cities = (0..6)
        .map(|col| producing_city(&format!("home-{col}"), &world.actor, HexCoord::new(col, 0)))
        .collect::<Vec<_>>();
    let mut artifacts = [
        WorldArtifactType::AncientImperialCrown,
        WorldArtifactType::HeroSword,
        WorldArtifactType::MerchantsSeal,
        WorldArtifactType::AstronomersTablets,
        WorldArtifactType::QueensMirror,
    ]
    .into_iter()
    .zip(&cities)
    .map(|(kind, city)| {
        relic(
            city.id().as_str(),
            kind,
            WorldArtifactLocation::Stored(city.id().clone()),
        )
    })
    .collect::<Vec<_>>();
    let site = HexCoord::new(7, 0);
    artifacts.push(relic(
        "mask",
        WorldArtifactType::ProphetMask,
        WorldArtifactLocation::Map(site),
    ));
    let soldier = unit(
        "escort",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(6, 0),
    );
    let state = world
        .state([soldier], cities)
        .with_artifacts(artifacts)
        .try_build()
        .expect("state");
    let mut runtime = start(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(plan.command(), PlannedCommand::MoveUnit(request) if request.target == site));

    let mut holds = 0;
    for _ in 0..15 {
        let turn = StrategicPlanner
            .play_turn(&mut runtime, NonZeroU32::new(64).expect("budget"))
            .expect("AI turn");
        assert!(turn.completed_turn());
        let stamp = runtime
            .handoff_hot_seat_actor(world.foreign.clone())
            .expect("rival");
        let pass = runtime
            .end_turn(TurnCommandRequest {
                expected_revision: stamp.revision.get(),
            })
            .expect("pass");
        assert!(pass.is_accepted());
        runtime
            .handoff_hot_seat_actor(world.actor.clone())
            .expect("AI");
        let view = runtime.snapshot().expect("view");
        let progress = view.victory().own_cultural();
        if progress.unique_stored_artifacts() == 6 {
            holds += 1;
        }
        assert_eq!(progress.hold_turns(), holds);
        if view.outcome().is_terminal() {
            assert_eq!(holds, 5);
            assert_eq!(view.outcome().condition(), GameOutcomeCondition::Cultural);
            assert_eq!(view.outcome().winner_player_id(), Some(&world.actor));
            let log = runtime.export_replay_json().expect("export replay");
            let replay =
                LocalRuntime::verify_replay_json(world.map, world.rules, &log).expect("replay");
            assert_eq!(replay.final_stamp, *view.stamp());
            return;
        }
    }
    panic!("failed to secure the last artifact");
}

#[test]
fn an_adjacent_site_does_not_draw_the_last_guard_out_of_the_city() {
    let world = game(1);
    let at = HexCoord::new(1, 0);
    let guard = unit("guard", &world.actor, UnitKind::Warrior, at);
    let home = producing_city("capital", &world.actor, at);
    let artifact = relic(
        "mask",
        WorldArtifactType::ProphetMask,
        WorldArtifactLocation::Map(HexCoord::new(2, 0)),
    );
    let state = world
        .state([guard], [home])
        .with_artifacts([artifact])
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

#[test]
fn the_guard_protects_the_completed_collection_until_the_hold_finishes() {
    let world = game(1);
    let at = HexCoord::new(4, 0);
    let museum = producing_city("archive", &world.actor, at);
    let outer = producing_city("other", &world.actor, HexCoord::new(0, 0));
    let stored = relic(
        "mask",
        WorldArtifactType::ProphetMask,
        WorldArtifactLocation::Stored(museum.id().clone()),
    );
    let guard = unit("guard", &world.actor, UnitKind::Warrior, at);
    let lure = unit(
        "lure",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(10, 0),
    );
    let state = world
        .state([guard, lure], [museum, outer])
        .with_artifacts([stored])
        .try_build()
        .expect("state");
    assert_family_executes(world, state, PlannedCommandFamily::Turn);
}

#[test]
fn reaching_the_land_threshold_recalls_defenders_before_the_first_hold() {
    let mut world = World::new("ai-dominates", 16, 1);
    let rules = VictoryRules::try_new(
        false,
        true,
        aonw_domain::RuleNumber::new("12.5").expect("threshold"),
        5,
        true,
        Some(40),
        None,
        false,
        1,
        1,
    )
    .expect("victory");
    world.identity = MatchIdentity::try_new(
        MatchRules::new(GameLengthConfig::default(), rules, BTreeMap::new()),
        world.identity.participants().iter().cloned(),
        GameMode::HotSeat,
    )
    .expect("identity");
    let at = HexCoord::new(4, 0);
    let capital = producing_city("capital", &world.actor, at);
    let outpost = producing_city("outpost", &world.actor, HexCoord::new(7, 0));
    let guard = unit("guard", &world.actor, UnitKind::Warrior, at);
    let reserve = unit(
        "reserve",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(8, 0),
    );
    let lure = unit(
        "lure",
        &world.foreign,
        UnitKind::Settler,
        HexCoord::new(14, 0),
    );
    let state = world
        .state([guard, reserve, lure], [capital, outpost])
        .try_build()
        .expect("state");
    let mut runtime = start(&world, state);
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    let PlannedCommand::MoveUnit(request) = plan.command() else {
        panic!("recall the reserve")
    };
    assert_eq!(request.unit_id.as_str(), "reserve");
    assert_eq!(request.target, HexCoord::new(7, 0));
}
