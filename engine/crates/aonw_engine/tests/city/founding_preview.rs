use std::collections::BTreeMap;

use aonw_domain::{GameOutcome, GameOutcomeCondition, GameState, StateRevision};
use aonw_engine::{CanonicalQueryError, CityFoundingOptions};

use super::*;

const CENTER: HexCoord = HexCoord::new(3, 3);
const BRIDGE: HexCoord = HexCoord::new(3, 2);
const OUTER: HexCoord = HexCoord::new(3, 1);
const SIBLING: HexCoord = HexCoord::new(2, 3);

fn preview(
    state: &GameState,
    context: EngineContext<'_>,
    selected: &[HexCoord],
    toggle: Option<HexCoord>,
) -> CityFoundingOptions {
    let founder = unit_id("settler-1");
    let revision = state.revision().get();
    let query = CityFoundingOptionsQuery::new(revision, &founder).with_draft(selected, toggle);
    let QueryResult::CityFoundingOptions(options) =
        GameEngine::query(state, context, GameQuery::CityFoundingOptions(query))
            .expect("valid founding preview")
    else {
        panic!("founding options result")
    };
    let command = FoundCityCommand::new(revision, &founder, options.selected_controlled_hexes());
    let transition =
        GameEngine::apply_player_owned(state.clone(), context, PlayerCommand::FoundCity(command))
            .expect("founding command");
    assert_eq!(options.can_confirm(), transition.is_accepted());
    options
}

#[test]
fn previews_override_saved_drafts_and_prune_only_disconnected_territory() {
    let map = map(7, 7);
    let actor = player("player-1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let saved = CityFoundingDraft::new(unit_id("settler-1"), actor.clone(), CENTER, [BRIDGE]);
    let state = state(
        &map,
        vec![unit("settler-1", &actor, UnitKind::Settler, CENTER)],
        Vec::new(),
        InteractionState::new(Some(saved), None),
    );
    let original = state.clone();
    let empty = preview(&state, context, &[], None);
    assert!(empty.selected_controlled_hexes().is_empty());
    assert!(!empty.can_confirm());
    assert_eq!(preview(&state, context, &[], Some(OUTER)), empty);
    assert_eq!(preview(&state, context, &[], Some(CENTER)), empty);

    let one = preview(&state, context, &[], Some(BRIDGE));
    assert_eq!(one.selected_controlled_hexes(), [BRIDGE]);
    assert!(one.available_controlled_hexes().contains(&OUTER));
    assert!(one.ranked_available_controlled_hexes().contains(&OUTER));
    assert!(!one.can_confirm());
    let full = preview(
        &state,
        context,
        one.selected_controlled_hexes(),
        Some(OUTER),
    );
    assert_eq!(full.selected_controlled_hexes(), [OUTER, BRIDGE]);
    assert!(full.available_controlled_hexes().is_empty());
    assert!(full.ranked_available_controlled_hexes().is_empty());
    assert!(full.can_confirm());
    assert_eq!(preview(&state, context, &[BRIDGE, OUTER], None), full);
    assert_eq!(
        preview(&state, context, &[BRIDGE, OUTER], Some(SIBLING)),
        full
    );
    assert_eq!(
        preview(&state, context, &[BRIDGE, OUTER], Some(BRIDGE)),
        empty
    );
    assert_eq!(preview(&state, context, &[BRIDGE, OUTER], Some(OUTER)), one);
    assert_eq!(
        preview(&state, context, &[SIBLING, BRIDGE], Some(SIBLING)),
        one
    );
    assert_eq!(state, original);
}

#[test]
fn invalid_drafts_are_rejected_before_toggling_and_after_founder_checks() {
    let map = map(7, 7);
    let actor = player("player-1");
    let other = player("player-2");
    let founder = unit_id("settler-1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let city = City::builder(
        city_id("city-a"),
        other.clone(),
        "Warsaw",
        HexCoord::new(3, 0),
    )
    .with_controlled_hexes([OUTER])
    .build()
    .expect("city");
    let state = state(
        &map,
        vec![unit("settler-1", &actor, UnitKind::Settler, CENTER)],
        vec![city],
        InteractionState::default(),
    );
    let query = CityFoundingOptionsQuery::new(9, &founder);
    let invalid = CanonicalQueryError::City(CommandRejectionCode::CityControlledHexesInvalid);
    for selected in [
        &[CENTER][..],
        &[BRIDGE, BRIDGE],
        &[BRIDGE, OUTER],
        &[BRIDGE, SIBLING, OUTER],
        &[HexCoord::new(3, 5)],
        &[HexCoord::new(3, 6)],
        &[HexCoord::new(-1, 3)],
    ] {
        for toggle in [None, Some(selected[0])] {
            let request = GameQuery::CityFoundingOptions(query.with_draft(selected, toggle));
            assert_eq!(
                GameEngine::query(&state, context, request).unwrap_err(),
                invalid
            );
        }
    }
    let one = preview(&state, context, &[BRIDGE], None);
    assert!(!one.available_controlled_hexes().contains(&OUTER));
    assert_eq!(preview(&state, context, &[BRIDGE], Some(OUTER)), one);

    let foreign = EngineContext::canonical(&other, &map, RulesetDefinition::standard());
    let missing = unit_id("missing");
    for (revision, id, rejection) in [
        (8, &founder, CommandRejectionCode::StaleRevision),
        (9, &missing, CommandRejectionCode::CityFounderNotFound),
        (9, &founder, CommandRejectionCode::CityFounderNotControlled),
    ] {
        let request = CityFoundingOptionsQuery::new(revision, id).with_draft(&[CENTER], None);
        assert_eq!(
            GameEngine::query(&state, foreign, GameQuery::CityFoundingOptions(request))
                .unwrap_err(),
            CanonicalQueryError::City(rejection),
        );
    }
}

#[test]
fn the_first_toggle_cannot_bypass_an_impossible_founding_site() {
    let map = map(1, 2);
    let actor = player("player-1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let state = state(
        &map,
        vec![unit(
            "settler-1",
            &actor,
            UnitKind::Settler,
            HexCoord::new(0, 0),
        )],
        Vec::new(),
        InteractionState::default(),
    );
    let founder = unit_id("settler-1");
    let query =
        CityFoundingOptionsQuery::new(9, &founder).with_draft(&[], Some(HexCoord::new(0, 1)));
    assert_eq!(
        GameEngine::query(&state, context, GameQuery::CityFoundingOptions(query)).unwrap_err(),
        CanonicalQueryError::City(CommandRejectionCode::CityControlledHexesInvalid)
    );
}

#[test]
fn even_complete_previews_cannot_confirm_after_match_end_or_revision_overflow() {
    let map = map(7, 7);
    let actor = player("player-1");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let initial = state(
        &map,
        vec![unit("settler-1", &actor, UnitKind::Settler, CENTER)],
        Vec::new(),
        InteractionState::default(),
    );
    let rebuild = |revision| {
        GameState::builder(
            StateRevision::new(revision),
            initial.turn(),
            initial.bounds(),
            initial.occupancy_policy(),
            initial.units().iter().cloned(),
        )
        .with_match_lifecycle(initial.match_lifecycle().clone())
    };
    let outcome = GameOutcome::try_new(
        initial.match_lifecycle().identity(),
        GameOutcomeCondition::Draw,
        None,
        BTreeMap::new(),
    )
    .expect("draw");
    let terminal = rebuild(9)
        .with_outcome(outcome)
        .try_build()
        .expect("terminal");
    let overflow = rebuild(u64::MAX).try_build().expect("overflow");
    for world in [terminal, overflow] {
        assert!(!preview(&world, context, &[BRIDGE, OUTER], None).can_confirm());
    }
}

#[test]
fn founding_ranks_only_resources_revealed_to_the_founder() {
    use aonw_content::{GridLayout, MapDefinition, ResourceType, TerrainType, TileDefinition};

    let actor = player("player-1");
    let at = |col| HexCoord::new(col, 0);
    let ranked = |resource| {
        let tiles = (0..3).map(|col| {
            let resources = if col == 2 { vec![resource] } else { Vec::new() };
            TileDefinition::try_new_for_simulation(at(col), vec![TerrainType::Plains], resources, 0)
                .expect("tile")
        });
        let map = MapDefinition::try_new(
            "city-test",
            GridLayout::OddQFlatTop,
            3,
            1,
            tiles.collect(),
            Vec::new(),
        )
        .expect("map");
        let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
        let state = state(
            &map,
            vec![unit("settler-1", &actor, UnitKind::Settler, at(1))],
            Vec::new(),
            InteractionState::default(),
        );
        let options = preview(&state, context, &[], None);
        assert_eq!(options.available_controlled_hexes(), [at(0), at(2)]);
        options.ranked_available_controlled_hexes().to_vec()
    };

    assert_eq!(ranked(ResourceType::Horses), [at(0), at(2)]);
    assert_eq!(ranked(ResourceType::Wheat), [at(2), at(0)]);
}
