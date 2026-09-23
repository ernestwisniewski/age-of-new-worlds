use aonw_domain::{
    CityBuildingType, CityProductionQueue, CityProductionTarget, HexCoord, MovementUnits,
    StrategicResourceStockpile, Unit, UnitId, UnitKind,
};
use aonw_engine::{AttackHexCommand, DomainEvent, GameEngine, PlayerCommand};

use super::support::{Fixture, player};
use crate::activity::{ActivityCategory, project_recipient_activity};

#[test]
fn combat_history_keeps_removed_subjects_once_and_requires_disclosed_evidence() {
    let mut f = Fixture::new();
    let units = [
        combat_unit("attacker", "test-player", UnitKind::Warrior, 0),
        combat_unit("defender", "player-2", UnitKind::Settler, 1),
    ];
    f.replace_entities(units.into(), Vec::new());
    let attacker = UnitId::new("attacker").expect("unit id");
    let result = GameEngine::apply_player_owned(
        f.state.clone(),
        f.context("test-player"),
        PlayerCommand::AttackHex(AttackHexCommand::new(9, &attacker, HexCoord::new(1, 0))),
    )
    .expect("attack");
    assert!(result.is_accepted(), "{:?}", result.rejection());
    let before = f.project(&f.state, "test-player");
    let after = f.project(result.state(), "test-player");
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("history");
    assert_eq!(entries.len(), 2);
    assert!(matches!(entries[0].event(), DomainEvent::CombatResolved(_)));
    assert!(matches!(entries[1].event(), DomainEvent::UnitKilled(_)));
    assert_eq!(entries[1].category(), ActivityCategory::Combat);
    let subjects = entries[1].subjects().units();
    assert_eq!(subjects.len(), 2);
    assert_eq!(subjects[0].id.as_str(), "attacker");
    assert_eq!(subjects[1].id.as_str(), "defender");
    assert_eq!(subjects[1].name.as_ref(), "Historical defender");
    assert!(
        after
            .units()
            .iter()
            .all(|unit| unit.id().as_str() != "defender")
    );
    assert!(
        project_recipient_activity(&before, &after, result.events(), None)
            .expect("no evidence")
            .is_empty()
    );
}

#[test]
fn completed_building_captures_only_its_city_context() {
    let mut f = Fixture::new();
    let queue = CityProductionQueue::try_new(
        CityProductionTarget::Building(CityBuildingType::Granary),
        1000,
        StrategicResourceStockpile::default(),
    )
    .expect("queue");
    let city = f.state.cities()[0]
        .try_with_production(Some(queue), 0)
        .expect("production");
    f.replace_entities(f.state.units().to_vec(), vec![city]);
    let result = f.complete_work();
    let before = f.project(&f.state, "test-player");
    let after = f.project(result.state(), "test-player");
    let entries = project_recipient_activity(&before, &after, result.events(), result.evidence())
        .expect("history");
    let building = entries
        .iter()
        .find(|entry| matches!(entry.event(), DomainEvent::CityBuiltBuilding(_)))
        .expect("building milestone");
    assert_eq!(building.category(), ActivityCategory::City);
    assert!(building.subjects().units().is_empty());
    let cities = building.subjects().cities();
    assert_eq!(cities.len(), 1);
    assert_eq!(cities[0].id.as_str(), "city");
    assert_eq!(cities[0].name.as_ref(), "Recorded city");
    assert_eq!(cities[0].coordinate, HexCoord::new(0, 1));
}

fn combat_unit(id: &str, owner: &str, kind: UnitKind, col: i32) -> Unit {
    Unit::builder(
        UnitId::new(id).expect("unit"),
        player(owner),
        kind,
        format!("Historical {id}"),
        HexCoord::new(col, 0),
        MovementUnits::new(100),
    )
    .build()
    .expect("combat unit")
}
