use super::*;
use aonw_ai::{AiDifficulty, AiPersona, AiProfile, PlannedCommand};

fn wounded(unit: &Unit, health: u32) -> Unit {
    unit.after_combat(unit.position(), Some(health), 0, false)
}

fn order<const N: usize, const C: usize>(
    world: World,
    units: [Unit; N],
    cities: [City; C],
) -> PlannedCommand {
    profiled_order(world, units, cities, AiProfile::default())
}

fn profiled_order<const N: usize, const C: usize>(
    world: World,
    units: [Unit; N],
    cities: [City; C],
    profile: AiProfile,
) -> PlannedCommand {
    let state = world.state(units, cities).try_build().expect("state");
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            world.map,
            world.rules,
            state,
            world.actor,
        ))
        .expect("open");
    let StrategicPlanningOutcome::Planned(plan) = StrategicPlanner
        .plan_with_profile(&mut runtime, profile)
        .expect("plan")
    else {
        panic!("expected command");
    };
    let command = plan.command().clone();
    assert!(
        plan.execute(&mut runtime)
            .expect("execute plan")
            .is_accepted()
    );
    command
}

#[test]
fn finish_a_visible_wounded_enemy_before_attacking_a_fresh_one() {
    let world = World::new("ai-policy-finish", 3, 1);
    let warrior = unit(
        "warrior",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let fresh = unit(
        "fresh",
        &world.foreign,
        UnitKind::Scout,
        HexCoord::new(0, 0),
    );
    let weak = unit("weak", &world.foreign, UnitKind::Scout, HexCoord::new(2, 0));
    let PlannedCommand::AttackHex(request) = order(world, [warrior, fresh, wounded(&weak, 1)], [])
    else {
        panic!("expected attack");
    };
    assert_eq!(request.defender, weak.position());
}

#[test]
fn count_only_legal_follow_up_attacks_when_focusing_fire() {
    let world = World::new("ai-policy-focus", 4, 1);
    let first = unit(
        "first",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let second = unit(
        "second",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(3, 0),
    );
    let isolated = unit(
        "isolated",
        &world.foreign,
        UnitKind::Scout,
        HexCoord::new(0, 0),
    );
    let shared = unit(
        "shared",
        &world.foreign,
        UnitKind::Scout,
        HexCoord::new(2, 0),
    );
    let PlannedCommand::AttackHex(request) = order(world, [first, second, isolated, shared], [])
    else {
        panic!("expected attack");
    };
    assert_eq!(request.defender, HexCoord::new(2, 0));
}

#[test]
fn prioritize_the_enemy_threatening_an_owned_city() {
    let world = World::new("ai-policy-city-threat", 4, 1);
    let warrior = unit(
        "warrior",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let bait = unit("bait", &world.foreign, UnitKind::Scout, HexCoord::new(0, 0));
    let invader = unit(
        "invader",
        &world.foreign,
        UnitKind::Scout,
        HexCoord::new(2, 0),
    );
    let home = producing_city("home", &world.actor, HexCoord::new(3, 0));
    let PlannedCommand::AttackHex(request) = order(world, [warrior, bait, invader], [home]) else {
        panic!("expected attack");
    };
    assert_eq!(request.defender, HexCoord::new(2, 0));
}

#[test]
fn avoid_lethal_retaliation_unless_the_minimum_damage_already_finishes_the_target() {
    for finishing in [false, true] {
        let world = World::new("ai-policy-counterattack", 2, 1);
        let attacker = unit(
            "attacker",
            &world.actor,
            UnitKind::Scout,
            HexCoord::new(0, 0),
        );
        let scout = unit(
            "scout",
            &world.foreign,
            UnitKind::Scout,
            HexCoord::new(1, 0),
        );
        let defender = if finishing { wounded(&scout, 1) } else { scout };
        // Aggressive scouts accept an even exchange when healthy.
        let profile = AiProfile::new(AiDifficulty::VeryHard, AiPersona::Aggressive);
        let command = profiled_order(world, [wounded(&attacker, 1), defender], [], profile);
        assert_eq!(matches!(command, PlannedCommand::AttackHex(_)), finishing);
    }
}

#[test]
fn prefer_a_ranged_opening_when_it_avoids_retaliation() {
    let world = World::new("ai-policy-ranged", 4, 1);
    let warrior = unit(
        "first",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(0, 0),
    );
    let scout = unit(
        "scout",
        &world.foreign,
        UnitKind::Scout,
        HexCoord::new(1, 0),
    );
    let archer = unit(
        "second",
        &world.actor,
        UnitKind::Archer,
        HexCoord::new(3, 0),
    );
    let PlannedCommand::AttackHex(request) = order(world, [warrior, scout, archer], []) else {
        panic!("expected attack");
    };
    assert_eq!(request.attacker_unit_id.as_str(), "second");
}

#[test]
fn prefer_capturing_a_wounded_city_over_killing_a_civilian() {
    let world = World::new("ai-policy-capture", 3, 1);
    let warrior = unit(
        "warrior",
        &world.actor,
        UnitKind::Warrior,
        HexCoord::new(1, 0),
    );
    let merchant = unit(
        "merchant",
        &world.foreign,
        UnitKind::Merchant,
        HexCoord::new(0, 0),
    );
    let city = City::builder(
        CityId::new("city").expect("city id"),
        world.foreign.clone(),
        "city",
        HexCoord::new(2, 0),
    )
    .with_hit_points(Some(1))
    .build()
    .expect("city");
    let PlannedCommand::AttackHex(request) = order(world, [warrior, merchant], [city]) else {
        panic!("expected attack");
    };
    assert_eq!(request.defender, HexCoord::new(2, 0));
    assert_eq!(
        request.city_conquest_action,
        aonw_domain::CityConquestAction::Capture
    );
}
