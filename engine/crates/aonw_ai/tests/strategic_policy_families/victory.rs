use aonw_ai::{AiProfile, PlannedCommand, StrategicAssessment};

use super::{profiles::profiled_plan, *};

fn game(required: u32) -> World {
    let mut world = World::new("ai-victory", 16, 1);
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
    world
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
