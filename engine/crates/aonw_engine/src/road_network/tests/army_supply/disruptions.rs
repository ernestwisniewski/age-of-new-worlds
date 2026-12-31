use super::*;
use crate::{ArmySupplyMap, EngineContext, GameEngine, UnitActionOptionsQuery};

const GATE: HexCoord = HexCoord::new(0, 0);
const STUB: HexCoord = HexCoord::new(6, 3);

fn soldier(name: &str, player: PlayerId, position: HexCoord) -> Unit {
    Unit::builder(
        UnitId::new(name).unwrap(),
        player,
        UnitKind::Warrior,
        name,
        position,
        MovementUnits::new(6),
    )
    .build()
    .unwrap()
}

fn battle(units: impl IntoIterator<Item = Unit>, segments: &[HexCoord]) -> GameStateBuilder {
    base(
        diplomatic_world(units, DiplomaticRelationStatus::War),
        segments,
    )
}

fn inspect(builder: GameStateBuilder, ocean: &[HexCoord], id: &str) -> ArmySupplyMap {
    let actor = owner();
    let map = terrain(ocean);
    let state = builder.try_build().unwrap();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = UnitId::new(id).unwrap();
    let query = UnitActionOptionsQuery::new(state.revision().get(), &id);
    let before = GameEngine::state_digest(&state);
    let options = GameEngine::unit_action_options(&state, context, query).unwrap();
    let layer = options.supply_map.unwrap();
    let cut = options.supply.unwrap().status == ArmySupplyStatus::Cut;
    assert_eq!(layer.cut_unit_ids.contains(&id), cut);
    assert_eq!(!layer.path_blockades.is_empty(), cut);
    for (index, &hex) in layer.path_blockades.iter().enumerate() {
        assert!(layer.blockades.contains(&hex));
        if !layer.path.contains(&hex) {
            assert_eq!(index, 0);
            assert_eq!(layer.path[0].distance_to(hex), 1);
            let gate = state.transport_network().at(hex).unwrap();
            assert!(gate.is_operational());
            assert_eq!(gate.built_by_player_id(), &actor);
        }
    }
    assert!(
        layer.threatened.iter().all(|hex| {
            !layer.blockades.contains(hex) && !layer.disconnected_roads.contains(hex)
        })
    );
    assert_eq!(GameEngine::state_digest(&state), before);
    layer
}

#[test]
fn disconnected_spur_reports_only_cut_army_units_and_reconnectable_segments() {
    let state = battle(
        [
            soldier("rear", owner(), WEST),
            soldier("enemy", visitor(), LINK),
            soldier("front", owner(), FRONT),
            soldier("stranded", owner(), REMOTE),
            soldier("irrelevant", visitor(), STUB),
            unit(UnitKind::Worker, EAST),
        ],
        &[EAST, STUB, LINK],
    );
    let layer = inspect(state, &[], "front");
    assert_eq!(
        layer.cut_unit_ids,
        ["front", "rear"].map(|id| UnitId::new(id).unwrap())
    );
    assert_eq!(layer.blockades, [LINK]);
    assert_eq!(layer.path_blockades, [LINK]);
    assert_eq!(layer.disconnected_roads, [LINK, EAST]);
}

#[test]
fn bypass_keeps_delivery_open_and_marks_only_the_blocked_segment_as_disconnected() {
    let state = battle(
        [
            soldier("front", owner(), FRONT),
            soldier("enemy", visitor(), LINK),
        ],
        &[LINK, EAST, BYPASS],
    );
    let layer = inspect(state, &[], "front");
    assert_eq!(layer.path, [WEST, BYPASS, EAST, FRONT]);
    assert!(layer.cut_unit_ids.is_empty());
    assert!(layer.path_blockades.is_empty());
    assert_eq!(layer.blockades, [LINK]);
    assert_eq!(layer.disconnected_roads, [LINK]);
    assert_eq!(layer.threatened, [BYPASS, EAST]);
}

#[test]
fn selected_road_path_needs_its_own_blockers_in_travel_order_but_not_another_gate() {
    let state = battle(
        [
            soldier("front", owner(), FRONT),
            soldier("one", visitor(), LINK),
            soldier("two", visitor(), EAST),
            soldier("other-gate", visitor(), GATE),
        ],
        &[GATE, LINK, EAST],
    );
    let layer = inspect(state, &[], "front");
    assert_eq!(layer.path, [WEST, LINK, EAST, FRONT]);
    assert_eq!(layer.blockades, [GATE, LINK, EAST]);
    assert_eq!(layer.path_blockades, [LINK, EAST]);
}

#[test]
fn a_direct_delivery_can_require_a_dispatch_gate_and_a_separate_blocked_corridor() {
    let battle = || {
        battle(
            [
                soldier("rear", owner(), WEST),
                soldier("front", owner(), EAST),
                soldier("corridor", visitor(), LINK),
                soldier("gate", visitor(), GATE),
            ],
            &[GATE],
        )
    };
    let layer = inspect(battle(), &[BYPASS], "front");
    assert_eq!(layer.path, [WEST, LINK, EAST]);
    assert_eq!(layer.path_blockades, [GATE, LINK]);
    assert_eq!(layer.disconnected_roads, [GATE]);
    let home = inspect(battle(), &[BYPASS], "rear");
    assert_eq!(home.path, [WEST]);
    assert_eq!(home.blockades, [GATE, LINK]);
    assert_eq!(home.path_blockades, [GATE]);
}

#[test]
fn a_supplied_selection_can_reveal_another_units_off_road_cut_only_if_no_detour_exists() {
    let battle = || {
        battle(
            [
                soldier("rear", owner(), WEST),
                soldier("front", owner(), EAST),
                soldier("corridor", visitor(), LINK),
            ],
            &[GATE],
        )
    };
    let home = inspect(battle(), &[BYPASS], "rear");
    assert_eq!(home.cut_unit_ids, [UnitId::new("front").unwrap()]);
    assert_eq!(home.blockades, [LINK]);
    assert!(home.disconnected_roads.is_empty());
    assert!(home.path_blockades.is_empty());
    let clear = inspect(battle(), &[], "rear");
    assert!(clear.cut_unit_ids.is_empty());
    assert!(clear.blockades.is_empty());
}

#[test]
fn hidden_obstacles_and_undiscovered_segments_never_contribute_markers() {
    let frontline = || soldier("front", owner(), FRONT);
    let enemy = || soldier("enemy", visitor(), LINK);
    let roads = &[LINK, EAST];
    let world = |units: Vec<_>, visible: &[HexCoord]| {
        inspect(
            battle(units, roads).with_fog_of_war(fog(visible)),
            &[],
            "front",
        )
    };
    let visible = &[WEST, EAST, FRONT];
    let clear = world(vec![frontline()], visible);
    assert_eq!(world(vec![frontline(), enemy()], visible), clear);
    assert!(clear.cut_unit_ids.is_empty());
    assert!(clear.disconnected_roads.is_empty());
    let cut = world(vec![frontline(), enemy()], &[WEST, LINK, FRONT]);
    assert_eq!(cut.disconnected_roads, [LINK]);
    assert_eq!(cut.path_blockades, [LINK]);
}
