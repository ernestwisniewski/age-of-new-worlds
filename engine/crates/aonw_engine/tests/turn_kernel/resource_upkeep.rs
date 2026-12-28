#[path = "fuel_mobility.rs"]
mod fuel_mobility;

use std::collections::BTreeMap;

use aonw_content::RulesetDefinition;
use aonw_domain::{
    City, CityId, CityProductionQueue, CityProductionTarget, EconomyState, GameMode, GameState,
    HexCoord, InitialResourceDistribution, MovementUnits, PaceProfile, PlayerId,
    ResourceTradeAgreement, ResourceType, StrategicResourceStockpile, Unit, UnitId, UnitKind,
};
use aonw_engine::{
    EngineContext, GameEngine, PlayerCommand, TurnCommand, strategic_resource_inventory,
};

use super::{map, player, state};

fn tank_cost() -> i64 {
    let catalog = RulesetDefinition::standard().production();
    let tank = catalog.unit(UnitKind::Tank).unwrap();
    catalog
        .unit_cost(tank.base_cost(), PaceProfile::Unlimited)
        .unwrap()
}

fn stock(oil: i64) -> StrategicResourceStockpile {
    if oil == 0 {
        return StrategicResourceStockpile::default();
    }
    StrategicResourceStockpile::try_new(BTreeMap::from([(ResourceType::Oil, oil)])).unwrap()
}

fn tank(id: &str, owner: &PlayerId, col: i32) -> Unit {
    Unit::builder(
        UnitId::new(id).unwrap(),
        owner.clone(),
        UnitKind::Tank,
        id,
        HexCoord::new(col, 0),
        MovementUnits::ZERO,
    )
    .build()
    .unwrap()
}

fn world(
    mode: GameMode,
    free: [i64; 2],
    deployed: impl IntoIterator<Item = Unit>,
    completed_queue: bool,
    trades: impl IntoIterator<Item = ResourceTradeAgreement>,
) -> GameState {
    let first = player("player-1");
    let second = player("player-2");
    let base = state(mode, [], None);
    let identity = base.match_lifecycle().identity();
    let economy = EconomyState::try_new(
        identity,
        base.bounds(),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::new(),
        BTreeMap::from([(first, stock(free[0])), (second.clone(), stock(free[1]))]),
        InitialResourceDistribution::default(),
    )
    .unwrap();
    let city = completed_queue.then(|| {
        let queue = CityProductionQueue::try_new(
            CityProductionTarget::Unit(UnitKind::Tank),
            tank_cost(),
            stock(2),
        )
        .unwrap();
        City::builder(
            CityId::new("factory").unwrap(),
            second,
            "Factory",
            HexCoord::new(1, 0),
        )
        .with_production(Some(queue), 0)
        .build()
        .unwrap()
    });
    let diplomacy = base
        .diplomacy()
        .try_with_resource_trades(identity, trades)
        .unwrap();
    GameState::builder(
        base.revision(),
        base.turn(),
        base.bounds(),
        base.occupancy_policy(),
        deployed,
    )
    .with_match_lifecycle(base.match_lifecycle().clone())
    .with_cities(city)
    .with_economy(economy)
    .with_diplomacy(diplomacy)
    .try_build()
    .unwrap()
}

fn advance(state: GameState, actor: &str) -> GameState {
    let player = player(actor);
    let command = TurnCommand::new(state.revision().get(), &player);
    let result = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&player, &map(), RulesetDefinition::standard()),
        PlayerCommand::EndTurn(command),
    )
    .unwrap();
    assert!(result.is_accepted(), "{:?}", result.rejection());
    result.into_parts().state
}

fn free_oil(state: &GameState) -> [i64; 2] {
    ["player-1", "player-2"].map(|owner| {
        state
            .economy()
            .strategic_resources()
            .get(&player(owner))
            .and_then(|stock| stock.amounts().get(&ResourceType::Oil))
            .copied()
            .unwrap_or(0)
    })
}

#[test]
fn only_reset_players_pay_and_simultaneous_submission_is_free_until_finalization() {
    let armies = [
        tank("one", &player("player-1"), 0),
        tank("two", &player("player-2"), 1),
    ];
    let sequential = world(GameMode::HotSeat, [3, 4], armies.clone(), false, []);
    let handoff = advance(sequential, "player-1");
    assert_eq!(free_oil(&handoff), [3, 3]);

    let simultaneous = world(GameMode::Multiplayer, [3, 4], armies, false, []);
    let partial = advance(simultaneous, "player-1");
    assert_eq!(free_oil(&partial), [3, 4]);
    let repeated = advance(partial.clone(), "player-1");
    assert_eq!(repeated, partial);
    let settled = advance(repeated, "player-2");
    assert_eq!(free_oil(&settled), [2, 3]);
}

#[test]
fn trade_settles_before_upkeep_and_undelivered_imports_cannot_supply_a_tank() {
    for (exportable, expected) in [(2, [0, 1]), (1, [1, 0])] {
        let trade = ResourceTradeAgreement::try_new(
            "fuel".into(),
            player("player-1"),
            player("player-2"),
            ResourceType::Oil,
            0,
            3,
            2,
            None,
        )
        .unwrap();
        let initial = world(
            GameMode::HotSeat,
            [exportable, 0],
            [
                tank("one", &player("player-1"), 0),
                tank("two", &player("player-2"), 1),
            ],
            false,
            [trade],
        );
        let result = advance(initial, "player-1");
        assert_eq!(free_oil(&result), expected);
        let owner = player("player-2");
        let deployed = result.unit(&UnitId::new("two").unwrap()).unwrap();
        assert_eq!(deployed.fuel_limited(), exportable < 2);
        let report = strategic_resource_inventory(
            &result,
            EngineContext::canonical(&owner, &map(), RulesetDefinition::standard()),
        )
        .unwrap();
        let cost = report
            .balances
            .iter()
            .find_map(|balance| balance.unit_upkeep)
            .unwrap();
        // An undelivered shipment can leave tanks limited now even though
        // the next scheduled delivery covers the entire projected demand.
        assert_eq!(cost.shortfall, 0);
        assert_eq!(
            cost.movement_penalty_units,
            if exportable < 2 { 2 } else { 0 }
        );
        assert_eq!(report.attention_count, if exportable < 2 { 2 } else { 1 });
        assert_eq!(
            result.diplomacy().resource_trade_agreements()[0].remaining_turns(),
            2
        );
    }
}

#[test]
fn insufficient_oil_uses_only_free_stock_and_preserves_a_blocked_completed_queue() {
    let owner = player("player-2");
    let initial = world(
        GameMode::HotSeat,
        [3, 1],
        [tank("one", &owner, 0), tank("two", &owner, 1)],
        true,
        [],
    );
    let result = advance(initial, "player-1");
    assert_eq!(free_oil(&result), [3, 0]);
    assert_eq!(result.units().len(), 2);
    let queue = result.cities()[0].production_queue().unwrap();
    assert_eq!(queue.invested_production(), tank_cost());
    assert_eq!(queue.resource_allocation(), &stock(2));
    let balances = strategic_resource_inventory(
        &result,
        EngineContext::canonical(&owner, &map(), RulesetDefinition::standard()),
    )
    .unwrap();
    let oil = balances
        .balances
        .iter()
        .find(|row| row.resource == ResourceType::Oil)
        .unwrap();
    assert_eq!((oil.available, oil.allocated), (0, 2));
    let cost = oil.unit_upkeep.unwrap();
    assert_eq!((cost.per_turn, cost.shortfall), (2, 2));
    assert_eq!(cost.movement_penalty_units, MovementUnits::PER_POINT);
    assert!(
        result
            .units()
            .iter()
            .all(|unit| { unit.fuel_limited() && unit.movement_units() == MovementUnits::new(8) })
    );
}

#[test]
fn a_new_tank_pays_upkeep_when_it_spawns_without_paying_construction_twice() {
    let initial = world(
        GameMode::HotSeat,
        [3, 4],
        [tank("one", &player("player-1"), 0)],
        true,
        [],
    );
    let result = advance(initial, "player-1");
    assert!(result.cities()[0].production_queue().is_none());
    assert_eq!(result.units().len(), 2);
    assert!(result.units().iter().any(|unit| {
        unit.owner_player_id() == &player("player-2") && unit.kind() == UnitKind::Tank
    }));
    assert_eq!(free_oil(&result), [3, 3]);
}
