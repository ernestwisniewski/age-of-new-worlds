use std::collections::BTreeSet;

use super::*;
use crate::{ArmySupplyMap, EngineContext, GameEngine, UnitActionOptionsQuery};

fn inspect(
    builder: GameStateBuilder,
    ocean: &[HexCoord],
    position: HexCoord,
) -> (ArmySupply, ArmySupplyMap) {
    let state = builder.try_build().unwrap();
    let map = terrain(ocean);
    let mut resolver = ArmySupplyResolver::new(&state, &map, RulesetDefinition::standard());
    let selected = unit(UnitKind::Warrior, position);
    let report = resolver.for_unit(&selected).unwrap();
    let overlay = resolver.map_for_unit(&selected, report);
    assert_eq!(resolver.supplied(&selected), report.source.is_some());
    for set in [
        &overlay.city,
        &overlay.road,
        &overlay.blockades,
        &overlay.threatened,
    ] {
        assert!(set.windows(2).all(|pair| pair[0] < pair[1]));
    }
    assert!(overlay.city.iter().all(|hex| !overlay.road.contains(hex)));
    assert!(
        overlay
            .threatened
            .iter()
            .all(|hex| !overlay.blockades.contains(hex))
    );
    let path = &overlay.path;
    assert_eq!(path.iter().collect::<BTreeSet<_>>().len(), path.len());
    assert!(
        path.windows(2)
            .all(|pair| pair[0].distance_to(pair[1]) == 1)
    );
    if let Some(&first) = path.first() {
        assert_eq!(state.city_at(first).unwrap().owner_player_id(), &owner());
        assert_eq!(path.last(), Some(&position));
    }
    if let Some(distance) = report.distance {
        assert_eq!(
            path.iter().rev().nth(distance as usize).copied(),
            report.source
        );
    }
    (report, overlay)
}

fn enemy(segments: &[HexCoord]) -> GameStateBuilder {
    base(
        occupation(UnitKind::Warrior, DiplomaticRelationStatus::War),
        segments,
    )
}

#[test]
fn routine_queries_skip_only_the_overlay_and_civilians_have_neither_report_nor_map() {
    let map = terrain(&[]);
    let actor = owner();
    let rules = RulesetDefinition::standard();
    let context = EngineContext::canonical(&actor, &map, rules);
    for kind in [UnitKind::Warrior, UnitKind::Worker] {
        let soldier = unit(kind, FRONT);
        let state = base(world([soldier.clone()]), &[LINK, EAST])
            .try_build()
            .unwrap();
        let digest = GameEngine::state_digest(&state);
        let query = UnitActionOptionsQuery::new(state.revision().get(), soldier.id());
        let mut full = GameEngine::unit_action_options(&state, context, query).unwrap();
        let lean =
            GameEngine::unit_action_options(&state, context, query.without_supply_map()).unwrap();
        assert_eq!(full.supply.is_some(), kind == UnitKind::Warrior);
        assert_eq!(full.supply_map.take().is_some(), full.supply.is_some());
        assert_eq!(full, lean);
        assert_eq!(GameEngine::state_digest(&state), digest);
    }
}

#[test]
fn coverage_agrees_with_point_queries_including_detours_and_impassable_destinations() {
    let water = [HexCoord::new(0, 0), HexCoord::new(3, 0)];
    let map = terrain(&water);
    for builder in [
        enemy(&[LINK, EAST, BYPASS]),
        enemy(&[LINK, EAST]),
        base(world([]), &[LINK, EAST]),
    ] {
        let state = builder.try_build().unwrap();
        let mut resolver = ArmySupplyResolver::new(&state, &map, RulesetDefinition::standard());
        let selected = unit(UnitKind::Warrior, FRONT);
        let report = resolver.for_unit(&selected).unwrap();
        let overlay = resolver.map_for_unit(&selected, report);
        for col in 0..7 {
            for row in 0..5 {
                let hex = HexCoord::new(col, row);
                let current = resolver.for_unit(&unit(UnitKind::Warrior, hex)).unwrap();
                let land = !water.contains(&hex);
                assert_eq!(
                    overlay.city.contains(&hex),
                    land && current.status == ArmySupplyStatus::City,
                    "city {hex:?}"
                );
                assert_eq!(
                    overlay.road.contains(&hex),
                    land && current.status == ArmySupplyStatus::Road,
                    "road {hex:?}"
                );
            }
        }
    }
}

#[test]
fn an_open_spur_routes_to_the_road_source_then_to_the_unit() {
    for roads in [&[LINK, EAST][..], &[LINK, EAST, FRONT][..]] {
        let (report, overlay) = inspect(base(world([]), roads), &[], FRONT);
        assert_eq!(report.status, ArmySupplyStatus::Road);
        assert_eq!(overlay.path, [WEST, LINK, EAST, FRONT]);
        assert!(overlay.city.contains(&EAST));
        assert!(overlay.road.contains(&FRONT));
        assert!(overlay.blockades.is_empty());
        assert!(overlay.threatened.is_empty());
    }
    let (_, city) = inspect(base(world([]), &[LINK, EAST]), &[], EAST);
    assert_eq!(city.path, [WEST, BYPASS, EAST]);
    let (_, home) = inspect(base(world([]), &[LINK]), &[], WEST);
    assert_eq!(home.path, [WEST]);
}

#[test]
fn a_blockade_marks_the_interruption_and_a_bypass_remains_usable_but_threatened() {
    let (cut, interrupted) = inspect(enemy(&[LINK, EAST]), &[], FRONT);
    assert_eq!(cut.status, ArmySupplyStatus::Cut);
    assert_eq!(interrupted.path, [WEST, LINK, EAST, FRONT]);
    assert_eq!(interrupted.blockades, [LINK]);
    assert!(interrupted.city.is_empty() && interrupted.road.is_empty());
    assert!(interrupted.threatened.is_empty());
    let (road, alternate) = inspect(enemy(&[LINK, EAST, BYPASS]), &[], FRONT);
    assert_eq!(road.status, ArmySupplyStatus::Road);
    assert_eq!(alternate.path, [WEST, BYPASS, EAST, FRONT]);
    assert_eq!(alternate.blockades, [LINK]);
    assert_eq!(alternate.threatened, [BYPASS, EAST]);
}

#[test]
fn cut_can_be_off_the_city_path_or_on_the_only_traversable_intermediate() {
    let (cut, home) = inspect(enemy(&[LINK]), &[], WEST);
    assert_eq!(cut.status, ArmySupplyStatus::Cut);
    assert_eq!(home.path, [WEST]);
    assert_eq!(home.blockades, [LINK]);
    let (cut, corridor) = inspect(enemy(&[HexCoord::new(0, 0)]), &[BYPASS], EAST);
    assert_eq!(cut.status, ArmySupplyStatus::Cut);
    assert_eq!(corridor.path, [WEST, LINK, EAST]);
    assert_eq!(corridor.blockades, [LINK]);
    assert!(!corridor.city.contains(&EAST));
}

#[test]
fn isolated_and_out_of_range_positions_have_no_speculative_path() {
    let (report, empty) = inspect(base(world([]), &[EAST]), &[], WEST);
    assert_eq!(report.status, ArmySupplyStatus::NoRoad);
    assert_eq!(empty, ArmySupplyMap::default());
    let (report, far) = inspect(base(world([]), &[LINK, EAST]), &[], REMOTE);
    assert_eq!(report.status, ArmySupplyStatus::OutOfRange);
    assert!(far.path.is_empty());
    assert!(!far.city.is_empty() && !far.road.is_empty());
}

#[test]
fn unknown_terrain_and_unseen_enemies_cannot_change_coverage_paths_or_threat_markers() {
    let segments = [LINK, EAST];
    let known = [WEST, LINK, EAST, FRONT];
    let vision = || fog(&[WEST, EAST, FRONT]); // LINK discovered but no longer visible.
    let clear = inspect(
        base(world([]), &segments).with_fog_of_war(vision()),
        &[],
        FRONT,
    );
    let hidden = inspect(enemy(&segments).with_fog_of_war(vision()), &[BYPASS], FRONT);
    assert_eq!(clear, hidden);
    assert_eq!(hidden.1.path, known);
    assert!(
        hidden
            .1
            .city
            .iter()
            .chain(&hidden.1.road)
            .all(|hex| known.contains(hex))
    );
    assert!(hidden.1.blockades.is_empty() && hidden.1.threatened.is_empty());
    let neutral = occupation(UnitKind::Warrior, DiplomaticRelationStatus::Neutral);
    let peaceful = inspect(base(neutral, &segments), &[], FRONT);
    assert_eq!(peaceful, inspect(base(world([]), &segments), &[], FRONT));
}

#[test]
fn incomplete_fog_permits_only_owned_infrastructure_and_endpoints_on_a_hidden_path() {
    // LINK is the only discovered tile. The recipient already knows the city,
    // unit and both road segments, but not the surrounding terrain.
    let world = base(world([]), &[LINK, EAST]).with_fog_of_war(fog(&[]));
    let (report, map) = inspect(world, &[], FRONT);
    assert_eq!(report.status, ArmySupplyStatus::Road);
    assert_eq!(map.path, [WEST, LINK, EAST, FRONT]);
    assert_eq!(map.city, [LINK]);
    assert!(map.road.is_empty());
    assert!(map.blockades.is_empty() && map.threatened.is_empty());
}
