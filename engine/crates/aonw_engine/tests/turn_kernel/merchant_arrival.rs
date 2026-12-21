use super::*;
use aonw_domain::{City, CityId, FogOfWarState, PlayerFogState};
use aonw_engine::{AssignMerchantTradeRouteCommand, MoveMerchantToCityCommand};

const ORIGIN: HexCoord = HexCoord::new(0, 0);
const DESTINATION: HexCoord = HexCoord::new(1, 0);

#[test]
fn merchants_wait_for_a_foreign_occupant_then_resume_both_kinds_of_order() {
    for cyclic in [false, true] {
        for hidden in [false, true] {
            let merchant = ordered_merchant(cyclic);
            let enemy = unit("unit-2", &player("player-2"));
            let waiting = settle(merchant, Some(enemy), hidden);
            assert_eq!(waiting.position(), ORIGIN);
            assert_eq!(waiting.merchant_trade_route().is_some(), cyclic);
            assert_eq!(waiting.queued_path().is_some(), !cyclic);
            let arrived = settle(waiting, None, false);
            assert_eq!(arrived.position(), DESTINATION);
            assert_eq!(arrived.merchant_trade_route().is_some(), cyclic);
            assert!(arrived.queued_path().is_none());
        }
    }
}

#[test]
fn merchants_still_share_owned_cities_with_friendly_troops() {
    for cyclic in [false, true] {
        let guard = unit("unit-2", &player("player-1"));
        let arrived = settle(ordered_merchant(cyclic), Some(guard), false);
        assert_eq!(arrived.position(), DESTINATION);
    }
}

fn ordered_merchant(cyclic: bool) -> Unit {
    let actor = player("player-1");
    let id = UnitId::new("merchant").expect("merchant");
    let merchant = Unit::builder(
        id.clone(),
        actor.clone(),
        UnitKind::Merchant,
        "merchant",
        ORIGIN,
        MovementUnits::ZERO,
    )
    .build()
    .expect("merchant");
    let initial = world(merchant, None, false);
    let city = CityId::new("destination").expect("destination");
    let command = if cyclic {
        PlayerCommand::AssignMerchantTradeRoute(AssignMerchantTradeRouteCommand::new(7, &id, &city))
    } else {
        PlayerCommand::MoveMerchantToCity(MoveMerchantToCityCommand::new(7, &id, &city))
    };
    let transition = GameEngine::apply_player_owned(
        initial,
        EngineContext::canonical(&actor, &map(), RulesetDefinition::standard()),
        command,
    )
    .expect("merchant order");
    assert!(transition.is_accepted(), "{:?}", transition.rejection());
    transition.state().unit(&id).expect("merchant").clone()
}

fn settle(merchant: Unit, occupant: Option<Unit>, hidden: bool) -> Unit {
    let actor = player("player-1");
    let id = merchant.id().clone();
    let initial = world(merchant, occupant, hidden);
    let transition = GameEngine::apply_player_owned(
        initial,
        EngineContext::canonical(&actor, &map(), RulesetDefinition::standard()),
        PlayerCommand::SubmitTurn(TurnCommand::new(7, &actor)),
    )
    .expect("settle merchant order");
    assert!(transition.is_accepted(), "{:?}", transition.rejection());
    assert_eq!(transition.state().turn(), 8);
    let Some(ExecutionEvidence::TurnKernel(evidence)) = transition.evidence() else {
        panic!("turn evidence")
    };
    let merchant = transition.state().unit(&id).expect("merchant").clone();
    assert_eq!(
        evidence.movement_executions().is_empty(),
        merchant.position() == ORIGIN
    );
    merchant
}

fn world(merchant: Unit, occupant: Option<Unit>, hidden: bool) -> GameState {
    let actor = player("player-1");
    let base = state(GameMode::Multiplayer, [player("player-2")], None);
    let fog = if hidden {
        FogOfWarState::try_new([
            PlayerFogState::new(actor.clone(), [], [ORIGIN]),
            PlayerFogState::new(player("player-2"), [], [DESTINATION]),
        ])
        .expect("fog")
    } else {
        FogOfWarState::default()
    };
    let city = |id, center| City::new(CityId::new(id).expect("city"), actor.clone(), center, []);
    GameState::builder(
        StateRevision::new(7),
        7,
        map().bounds(),
        UnitOccupancyPolicy::FriendlyStacking,
        std::iter::once(merchant).chain(occupant),
    )
    .with_match_lifecycle(base.match_lifecycle().clone())
    .with_cities([city("origin", ORIGIN), city("destination", DESTINATION)])
    .with_fog_of_war(fog)
    .try_build()
    .expect("settlement state")
}
