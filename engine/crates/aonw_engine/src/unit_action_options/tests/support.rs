use super::*;

pub(super) fn cancel(
    command: UnitOrderCancelCommand,
    revision: u64,
    id: &UnitId,
) -> PlayerCommand<'_> {
    match command {
        UnitOrderCancelCommand::UnitCancel => {
            PlayerCommand::CancelUnitAction(UnitActionCommand::new(revision, id))
        }
        UnitOrderCancelCommand::WorkerJobCancel => {
            PlayerCommand::CancelWorkerJob(CancelWorkerJobCommand::new(revision, id))
        }
        UnitOrderCancelCommand::WorkerAssignmentCancel => {
            PlayerCommand::CancelWorkerAssignment(CancelWorkerAssignmentCommand::new(revision, id))
        }
    }
}

pub(super) fn inspect(state: &GameState, permission: bool) -> UnitActionOptions {
    let before = state.clone();
    let map = map();
    let player = player();
    let options = GameEngine::unit_action_options(
        state,
        context(&map, &player, permission),
        UnitActionOptionsQuery::new(state.revision().get(), state.units()[0].id()),
    )
    .unwrap();
    assert_eq!(state, &before, "read-only projection");
    options
}

pub(super) fn context<'a>(
    map: &'a MapDefinition,
    player: &'a PlayerId,
    permission: bool,
) -> EngineContext<'a> {
    EngineContext::canonical(player, map, RulesetDefinition::standard())
        .with_action_permission(permission)
}

pub(super) fn unit(
    kind: UnitKind,
    posture: UnitPosture,
    activity: UnitActivity,
    health: Option<u32>,
    movement: u32,
) -> Unit {
    Unit::builder(
        UnitId::new("unit").unwrap(),
        player(),
        kind,
        "Unit",
        origin(),
        MovementUnits::new(movement),
    )
    .with_activity(activity)
    .with_posture(posture)
    .with_hit_points(health)
    .build()
    .unwrap()
}

pub(super) fn state(unit: &Unit, interaction: InteractionState, revision: u64) -> GameState {
    let artifacts = unit.activity().excavating_artifact_id().map(|id| {
        aonw_domain::WorldArtifact::new(
            id.clone(),
            aonw_domain::WorldArtifactType::HeroSword,
            aonw_domain::WorldArtifactLocation::Excavation {
                unit_id: unit.id().clone(),
                coordinate: unit.position(),
                remaining_turns: 2,
            },
        )
    });
    GameState::builder(
        StateRevision::new(revision),
        1,
        map().bounds(),
        UnitOccupancyPolicy::Exclusive,
        [unit.clone()],
    )
    .with_interaction(interaction)
    .with_artifacts(artifacts)
    .try_build()
    .unwrap()
}

pub(super) fn player() -> PlayerId {
    PlayerId::new("player").unwrap()
}
pub(super) fn origin() -> HexCoord {
    HexCoord::new(0, 0)
}
pub(super) fn artifact() -> ArtifactId {
    ArtifactId::new("artifact").unwrap()
}
pub(super) fn job() -> WorkerJob {
    WorkerJob::RoadConstruction {
        target: origin(),
        remaining_turns: 2,
        total_turns: 3,
    }
}
pub(super) fn founding_job() -> CityFoundingJob {
    CityFoundingJob::new(origin(), [origin()], 2, 3)
}

pub(super) fn path() -> QueuedMovePath {
    QueuedMovePath::try_new(
        HexCoord::new(5, 0),
        [
            (0, 0, 0),
            (1, 4, 4),
            (2, 2, 6),
            (3, 4, 10),
            (4, 2, 12),
            (5, 2, 14),
        ]
        .into_iter()
        .map(|(col, cost, cumulative)| {
            MovementStep::new(
                HexCoord::new(col, 0),
                MovementUnits::new(cost),
                MovementUnits::new(cumulative),
            )
        })
        .collect::<Vec<_>>(),
    )
    .unwrap()
}

pub(super) fn map() -> MapDefinition {
    MapDefinition::try_new(
        "unit-order-test",
        GridLayout::OddQFlatTop,
        7,
        1,
        (0..7)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    Vec::new(),
                    0,
                )
                .unwrap()
            })
            .collect(),
        Vec::new(),
    )
    .unwrap()
}
