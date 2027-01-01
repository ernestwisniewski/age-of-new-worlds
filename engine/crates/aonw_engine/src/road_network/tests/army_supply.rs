use aonw_content::{GridLayout, MapDefinition, TerrainType, TileDefinition};

use super::*;
use crate::{ArmySupply, ArmySupplyStatus, army_supply::ArmySupplyResolver};

const FRONT: HexCoord = HexCoord::new(3, 1);
const REMOTE: HexCoord = HexCoord::new(4, 1);

pub(super) fn terrain(ocean: &[HexCoord]) -> MapDefinition {
    let mut tiles = Vec::new();
    for row in 0..5 {
        for col in 0..7 {
            let hex = HexCoord::new(col, row);
            let ground = if ocean.contains(&hex) {
                TerrainType::Ocean
            } else {
                TerrainType::Plains
            };
            tiles.push(
                TileDefinition::try_new_for_simulation(hex, vec![ground], vec![], 0).unwrap(),
            );
        }
    }
    MapDefinition::try_new("army-supply", GridLayout::OddQFlatTop, 7, 5, tiles, vec![]).unwrap()
}

fn unit(kind: UnitKind, position: HexCoord) -> Unit {
    Unit::builder(
        UnitId::new("local-unit").unwrap(),
        owner(),
        kind,
        "Unit",
        position,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
}

fn base(builder: GameStateBuilder, segments: &[HexCoord]) -> GameStateBuilder {
    builder
        .with_cities([city("west", WEST)])
        .with_transport_network(roads(segments))
}

fn supply(builder: GameStateBuilder, position: HexCoord) -> ArmySupply {
    let state = builder.try_build().unwrap();
    let map = terrain(&[]);
    ArmySupplyResolver::new(&state, &map, RulesetDefinition::standard())
        .for_unit(&unit(UnitKind::Warrior, position))
        .unwrap()
}

fn unavailable(status: ArmySupplyStatus) -> ArmySupply {
    ArmySupply {
        status,
        source: None,
        range: None,
        distance: None,
        recovery_per_turn: 1,
    }
}

#[test]
fn only_land_combat_units_get_an_army_supply_report() {
    let state = world([]).try_build().unwrap();
    let map = terrain(&[]);
    let mut resolver = ArmySupplyResolver::new(&state, &map, RulesetDefinition::standard());
    for kind in [
        UnitKind::Settler,
        UnitKind::Worker,
        UnitKind::Warship,
        UnitKind::ReconPlane,
    ] {
        assert_eq!(resolver.for_unit(&unit(kind, WEST)), None);
    }
    for kind in [UnitKind::Warrior, UnitKind::Tank] {
        assert_eq!(
            resolver.for_unit(&unit(kind, WEST)).unwrap().distance,
            Some(0)
        );
    }
}

#[test]
fn direct_supply_prefers_nearest_city_and_does_not_stack_with_roads() {
    let city_supply = ArmySupply {
        status: ArmySupplyStatus::City,
        source: Some(WEST),
        distance: Some(2),
        range: Some(2),
        recovery_per_turn: 2,
    };
    assert_eq!(supply(base(world([]), &[LINK, EAST]), EAST), city_supply);
    assert_eq!(
        supply(world([]), EAST),
        ArmySupply {
            source: Some(EAST),
            distance: Some(0),
            ..city_supply
        }
    );
    assert_eq!(
        supply(world([]), LINK),
        ArmySupply {
            distance: Some(1),
            ..city_supply
        }
    );
}

#[test]
fn isolated_cities_need_at_least_one_open_adjacent_road_of_their_own() {
    let no_road = unavailable(ArmySupplyStatus::NoRoad);
    for at in [WEST, LINK, EAST] {
        assert_eq!(supply(base(world([]), &[]), at), no_road);
        // Founding on an isolated road replaces its tile with a city anchor.
        assert_eq!(supply(base(world([]), &[WEST]), at), no_road);
        assert_eq!(supply(base(world([]), &[EAST]), at), no_road);
    }
    for (builder, condition) in [
        (visitor(), TransportCondition::Operational),
        (owner(), TransportCondition::Pillaged),
    ] {
        let segment = TransportSegment::road(LINK, condition, builder, None);
        let state = base(world([]), &[])
            .with_transport_network(TransportNetwork::try_new([segment]).unwrap());
        assert_eq!(supply(state, WEST), no_road);
    }
    assert_eq!(
        supply(base(world([]), &[LINK]), WEST).status,
        ArmySupplyStatus::City
    );
}

#[test]
fn a_visible_blockade_of_the_last_city_road_takes_precedence_over_an_isolated_city() {
    let enemy = |segments: &[HexCoord]| {
        base(
            occupation(UnitKind::Warrior, DiplomaticRelationStatus::War),
            segments,
        )
    };
    let cut = unavailable(ArmySupplyStatus::Cut);
    assert_eq!(supply(enemy(&[LINK]), WEST), cut);
    let two_cities =
        enemy(&[LINK]).with_cities([city("west", WEST), city("south", HexCoord::new(0, 3))]);
    assert_eq!(supply(two_cities, HexCoord::new(0, 2)), cut);
    let supplied = supply(base(world([]), &[LINK]), WEST);
    assert_eq!(supply(enemy(&[LINK, BYPASS]), WEST), supplied);
    assert_eq!(
        supply(enemy(&[LINK]).with_fog_of_war(fog(&[])), WEST),
        supplied
    );
    assert_eq!(
        supply(enemy(&[]), WEST),
        unavailable(ArmySupplyStatus::NoRoad)
    );
}

#[test]
fn direct_supply_needs_known_passable_ground_and_can_bypass_a_blockade() {
    // This road serves the city without touching either delivery route to EAST.
    let access = HexCoord::new(0, 0);
    let enemy = || {
        base(
            occupation(UnitKind::Warrior, DiplomaticRelationStatus::War),
            &[access],
        )
    };
    assert_eq!(supply(enemy(), EAST).status, ArmySupplyStatus::City);
    assert_eq!(
        supply(enemy().with_fog_of_war(fog(&[LINK])), EAST),
        unavailable(ArmySupplyStatus::Cut)
    );
    assert_eq!(
        supply(enemy().with_fog_of_war(fog(&[])), EAST).status,
        ArmySupplyStatus::City
    );
    let garrison = unit(UnitKind::Warrior, EAST);
    let check = |builder: GameStateBuilder, ocean: &[HexCoord]| {
        let state = builder.try_build().unwrap();
        let map = terrain(ocean);
        ArmySupplyResolver::new(&state, &map, RulesetDefinition::standard())
            .for_unit(&garrison)
            .unwrap()
    };
    let far = unavailable(ArmySupplyStatus::OutOfRange);
    assert_eq!(check(enemy(), &[LINK, BYPASS]), far);
    assert_eq!(check(base(world([]), &[]), &[LINK, BYPASS]), far);
    let hidden = || base(world([]), &[access]).with_fog_of_war(fog(&[]));
    assert_eq!(check(hidden(), &[LINK]), far);
    assert_eq!(check(hidden(), &[LINK, BYPASS]), far);
}

#[test]
fn disclosed_foreign_territory_stays_closed_even_without_a_war_blockade() {
    let foreign = City::builder(
        CityId::new("other").unwrap(),
        visitor(),
        "Other",
        HexCoord::new(1, 2),
    )
    .with_controlled_hexes([LINK, BYPASS])
    .build()
    .unwrap();
    let blocked = |dest| {
        let state = occupation(UnitKind::Warrior, DiplomaticRelationStatus::War)
            .with_cities([city("west", WEST), foreign.clone()])
            .with_transport_network(roads(&[LINK, EAST]));
        supply(state, dest)
    };
    let far = unavailable(ArmySupplyStatus::OutOfRange);
    assert_eq!(blocked(EAST), far);
    assert_eq!(blocked(FRONT), far);
}

#[test]
fn a_single_city_spur_extends_supply_only_one_hex_from_the_active_road() {
    let spur = |segments: &[HexCoord]| base(world([]), segments);
    let far = unavailable(ArmySupplyStatus::OutOfRange);
    let delivery = ArmySupply {
        status: ArmySupplyStatus::Road,
        source: Some(EAST),
        distance: Some(1),
        range: Some(1),
        recovery_per_turn: 2,
    };
    assert_eq!(supply(spur(&[LINK]), FRONT), far);
    assert_eq!(supply(spur(&[EAST]), FRONT), far);
    assert_eq!(supply(spur(&[LINK, EAST]), REMOTE), far);
    assert_eq!(supply(spur(&[LINK, EAST]), FRONT), delivery);
    assert_eq!(
        supply(spur(&[LINK, EAST, FRONT]), FRONT),
        ArmySupply {
            source: Some(FRONT),
            distance: Some(0),
            ..delivery
        }
    );
    for (builder, condition) in [
        (visitor(), TransportCondition::Operational),
        (owner(), TransportCondition::Pillaged),
    ] {
        let segments = TransportNetwork::try_new([
            TransportSegment::road(LINK, condition, builder, None),
            TransportSegment::road(EAST, TransportCondition::Operational, owner(), None),
        ])
        .unwrap();
        assert_eq!(
            supply(spur(&[]).with_transport_network(segments), FRONT),
            far
        );
    }
}

#[test]
fn only_a_visible_enemy_cutting_the_last_usable_route_causes_a_cut_report() {
    let enemy = |segments: &[HexCoord]| {
        base(
            occupation(UnitKind::Warrior, DiplomaticRelationStatus::War),
            segments,
        )
    };
    let road = supply(base(world([]), &[LINK, EAST]), FRONT);
    assert_eq!(
        supply(enemy(&[LINK, EAST]), FRONT),
        unavailable(ArmySupplyStatus::Cut)
    );
    assert_eq!(supply(enemy(&[LINK, EAST, BYPASS]), FRONT), road);
    assert_eq!(
        supply(enemy(&[LINK, EAST]).with_fog_of_war(fog(&[])), FRONT),
        road
    );
    let peace = occupation(UnitKind::Warrior, DiplomaticRelationStatus::Neutral);
    assert_eq!(supply(base(peace, &[LINK, EAST]), FRONT), road);
    assert_eq!(
        supply(enemy(&[LINK, FRONT]), FRONT),
        unavailable(ArmySupplyStatus::OutOfRange)
    );
}

mod disruptions;
mod overlay;
mod recovery;
