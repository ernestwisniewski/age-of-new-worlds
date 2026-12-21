use aonw_ai::{AiDifficulty, AiPersona, AiProfile, PlannedCommand};
use aonw_domain::{
    City, CityBuildingType, CityId, CityProductionQueue, CityProductionTarget, CityProjectType,
    HexCoord, MovementUnits, StrategicResourceStockpile, Unit, UnitId, UnitKind,
};
use aonw_local_runtime::{LocalRuntime, OpenSession, ProductionCommandRequest};

use super::{World, profiles::profiled_plan};

#[test]
fn finite_production_replaces_a_continuous_project_only_once() {
    for project in [CityProjectType::Wealth, CityProjectType::Research] {
        let mut runtime = project_session(Some(project), false);
        let plan = profiled_plan(&mut runtime, AiProfile::default());
        assert!(matches!(
            plan.command(),
            PlannedCommand::Production(ProductionCommandRequest::StartBuilding {
                building: CityBuildingType::Granary,
                ..
            })
        ));
        assert!(
            plan.execute(&mut runtime)
                .expect("start granary")
                .is_accepted()
        );
        assert!(matches!(
            profiled_plan(&mut runtime, AiProfile::default()).command(),
            PlannedCommand::EndTurn(_)
        ));
    }
}

#[test]
fn idle_cities_choose_a_project_by_profile_and_leave_it_running() {
    for (persona, expected) in [
        (AiPersona::Balanced, CityProjectType::Wealth),
        (AiPersona::Economic, CityProjectType::Wealth),
        (AiPersona::Scientific, CityProjectType::Research),
    ] {
        let mut runtime = project_session(None, true);
        let profile = AiProfile::new(AiDifficulty::Normal, persona);
        let plan = profiled_plan(&mut runtime, profile);
        assert!(matches!(
            plan.command(),
            PlannedCommand::Production(ProductionCommandRequest::StartCityProject {
                project, ..
            }) if *project == expected
        ));
        assert!(
            plan.execute(&mut runtime)
                .expect("start project")
                .is_accepted()
        );
        assert!(matches!(
            profiled_plan(&mut runtime, profile).command(),
            PlannedCommand::EndTurn(_)
        ));
    }
}

fn project_session(project: Option<CityProjectType>, has_granary: bool) -> LocalRuntime {
    let world = World::new("ai-policy-projects", 5, 1);
    let queue = project.map(|project| {
        CityProductionQueue::try_new(
            CityProductionTarget::Project(project),
            0,
            StrategicResourceStockpile::default(),
        )
        .expect("project")
    });
    let city = City::builder(
        CityId::new("capital").expect("city id"),
        world.actor.clone(),
        "Capital",
        HexCoord::new(0, 0),
    )
    .with_buildings(has_granary.then_some(CityBuildingType::Granary))
    .with_production(queue, 0)
    .build()
    .expect("city");
    // Four warriors fill the city's supply even with the granary's food bonus.
    let units = [1, 2, 3, 4].map(|col| {
        Unit::builder(
            UnitId::new(format!("warrior-{col}")).expect("unit id"),
            world.actor.clone(),
            UnitKind::Warrior,
            "Warrior",
            HexCoord::new(col, 0),
            MovementUnits::ZERO,
        )
        .build()
        .expect("warrior")
    });
    let state = world.state(units, [city]).try_build().expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    runtime
}
