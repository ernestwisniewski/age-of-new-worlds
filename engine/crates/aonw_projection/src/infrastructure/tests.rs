use aonw_domain::{
    City, CityId, FieldImprovement, FieldImprovementKind, FogOfWarState, GameOutcome, GameState,
    HexCoord, HexGridBounds, InfrastructureState, PlayerFogState, PlayerId, StateRevision,
    TransportCondition, TransportNetwork, TransportSegment, UnitOccupancyPolicy,
};

use super::visible_infrastructure;
use crate::{PlayerDiplomacyView, PlayerTurnLifecycleView, ProjectedView, diff_view};

const SITE: HexCoord = HexCoord::new(1, 0);

fn player(name: &str) -> PlayerId {
    PlayerId::new(name).expect("player")
}

fn world(visible: bool, changed: bool) -> GameState {
    world_with_field(visible, changed, changed)
}

fn world_with_field(visible: bool, changed: bool, pillaged: bool) -> GameState {
    let owner = player("owner");
    let city_id = CityId::new("city").expect("city");
    let city = City::builder(city_id.clone(), owner.clone(), "City", HexCoord::new(0, 0))
        .with_controlled_hexes([SITE])
        .build()
        .expect("city");
    let (kind, condition) = if changed {
        (FieldImprovementKind::Mine, TransportCondition::Pillaged)
    } else {
        (FieldImprovementKind::Farm, TransportCondition::Operational)
    };
    let road = TransportSegment::road(SITE, condition, owner.clone(), None);
    let infrastructure = InfrastructureState::try_new(
        [
            FieldImprovement::new(SITE, kind, (!changed).then_some(city_id))
                .with_pillaged(pillaged),
        ],
        TransportNetwork::try_new([road]).expect("road"),
    )
    .expect("infrastructure");
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(player("visitor"), [SITE], visible.then_some(SITE)),
        PlayerFogState::new(owner, [], []),
    ])
    .expect("fog");
    GameState::builder(
        StateRevision::INITIAL,
        0,
        HexGridBounds::new(2, 1).expect("bounds"),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_cities([city])
    .with_infrastructure(infrastructure)
    .with_fog_of_war(fog)
    .try_build()
    .expect("state")
}

#[test]
fn the_recipient_keeps_owned_fields_and_roads_outside_vision() {
    // Includes both a recorded builder and an improvement known through city control alone.
    for state in [world(false, false), world(false, true)] {
        let (fields, roads) = visible_infrastructure(
            &state,
            &player("owner"),
            &aonw_engine::road_network::RoadNetwork::default(),
        );
        assert_eq!(fields.len(), 1);
        assert!(fields[0].owned_by_recipient());
        assert_eq!(roads.len(), 1);
        assert_eq!(roads[0].coordinate(), SITE);
        assert_eq!(
            roads[0].owned_damage(),
            roads[0].condition() == TransportCondition::Pillaged
        );
    }
}

#[test]
fn discovering_terrain_does_not_subscribe_a_visitor_to_construction_or_damage() {
    let view = |visible, changed| {
        let infrastructure = visible_infrastructure(
            &world(visible, changed),
            &player("visitor"),
            &aonw_engine::road_network::RoadNetwork::default(),
        );
        ProjectedView::new(
            PlayerTurnLifecycleView::default(),
            GameOutcome::ongoing(),
            PlayerDiplomacyView::default(),
            Vec::new(),
            Vec::new(),
            Vec::new(),
            infrastructure,
        )
    };
    let visible = view(true, false);
    let discovered = view(false, false);
    let hidden_change = view(false, true);

    let lost = diff_view(1, 2, &visible, &discovered);
    assert_eq!(&*lost.removed_field_improvement_coordinates, &[SITE]);
    assert_eq!(&*lost.removed_road_coordinates, &[SITE]);
    let hidden = diff_view(2, 3, &discovered, &hidden_change);
    assert!(hidden.upserted_field_improvements.is_empty());
    assert!(hidden.removed_field_improvement_coordinates.is_empty());
    assert!(hidden.upserted_roads.is_empty());
    assert!(hidden.removed_road_coordinates.is_empty());

    let regained = diff_view(3, 4, &hidden_change, &view(true, true));
    assert_eq!(regained.upserted_field_improvements.len(), 1);
    let field = regained.upserted_field_improvements[0];
    assert_eq!(field.improvement(), FieldImprovementKind::Mine);
    assert!(!field.owned_by_recipient());
    assert!(field.is_pillaged());
    assert_eq!(regained.upserted_roads.len(), 1);
    assert!(!regained.upserted_roads[0].owned_damage());
    assert_eq!(
        regained.upserted_roads[0].condition(),
        TransportCondition::Pillaged
    );
}

#[test]
fn only_the_builder_gets_a_damage_marker_and_repairs_clear_it() {
    let view = |recipient: &str, damaged| {
        let state = world(true, damaged);
        let actor = player(recipient);
        let network = aonw_engine::road_network::RoadNetwork::for_player(
            &state,
            &actor,
            aonw_content::RulesetDefinition::standard(),
        );
        ProjectedView::new(
            PlayerTurnLifecycleView::default(),
            GameOutcome::ongoing(),
            PlayerDiplomacyView::default(),
            Vec::new(),
            Vec::new(),
            Vec::new(),
            visible_infrastructure(&state, &actor, &network),
        )
    };
    for recipient in ["owner", "visitor"] {
        let operational = view(recipient, false);
        let damaged = view(recipient, true);
        let owner = recipient == "owner";
        let broken = diff_view(1, 2, &operational, &damaged);
        assert_eq!(broken.upserted_roads.len(), 1);
        assert_eq!(broken.upserted_roads[0].owned_damage(), owner);
        assert_eq!(broken.upserted_roads[0].network(), None);
        let restored = diff_view(2, 3, &damaged, &operational);
        assert_eq!(restored.upserted_roads.len(), 1);
        assert!(!restored.upserted_roads[0].owned_damage());
        assert_eq!(restored.upserted_roads[0].network().is_some(), owner);
    }
}

#[test]
fn changing_only_a_field_condition_patches_the_owner_and_current_observers() {
    let view = |recipient: &str, visible, damaged| {
        let state = world_with_field(visible, false, damaged);
        ProjectedView::new(
            PlayerTurnLifecycleView::default(),
            GameOutcome::ongoing(),
            PlayerDiplomacyView::default(),
            Vec::new(),
            Vec::new(),
            Vec::new(),
            visible_infrastructure(
                &state,
                &player(recipient),
                &aonw_engine::road_network::RoadNetwork::default(),
            ),
        )
    };
    for (recipient, visible) in [("owner", false), ("visitor", true), ("visitor", false)] {
        let clean = view(recipient, visible, false);
        let damaged = view(recipient, visible, true);
        for (before, after, pillaged) in [(&clean, &damaged, true), (&damaged, &clean, false)] {
            let patch = diff_view(1, 2, before, after);
            assert!(patch.upserted_roads.is_empty());
            assert!(patch.removed_field_improvement_coordinates.is_empty());
            if recipient == "owner" || visible {
                assert_eq!(patch.upserted_field_improvements.len(), 1);
                let field = patch.upserted_field_improvements[0];
                assert_eq!(field.coordinate(), SITE);
                assert_eq!(field.owned_by_recipient(), recipient == "owner");
                assert_eq!(field.is_pillaged(), pillaged);
            } else {
                assert!(patch.upserted_field_improvements.is_empty());
            }
        }
    }
}
