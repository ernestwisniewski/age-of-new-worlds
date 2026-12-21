use std::collections::BTreeMap;

use aonw_ai::{AiProfile, PlannedCommand};
use aonw_content::{
    GridLayout, MapDefinition, ResourceType as Deposit, RulesetDefinition, TerrainType,
    TileDefinition,
};
use aonw_domain::{
    City, CityId, DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, EconomyState,
    HexCoord, InitialResourceDistribution, KnowledgeState, PlayerPair, PlayerResearchState,
    ResearchState, ResourceTradeAgreement, ResourceType, TechnologyId, UnitKind, WonderRegistry,
};
use aonw_local_runtime::{DiplomacyRequest, LocalRuntime, OpenSession, ProductionCommandRequest};

use super::{World, city, profiles::profiled_plan, unit};

#[test]
fn an_exchange_unlocks_cavalry_once_and_replays_both_commands() {
    let (mut runtime, map) = Scenario {
        iron: 2,
        ..Scenario::default()
    }
    .open();
    let before = runtime.snapshot().expect("view");
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(
        matches!(
            plan.command(),
            PlannedCommand::Diplomacy(DiplomacyRequest::OpenResourceExchange {
                requested_resource: ResourceType::Horses,
                offered_resource: ResourceType::Iron,
                duration_turns: 8,
                ..
            })
        ),
        "{:?}",
        plan.command()
    );
    assert_eq!(runtime.snapshot().expect("unchanged"), before);
    assert!(plan.execute(&mut runtime).expect("exchange").is_accepted());
    let next = profiled_plan(&mut runtime, AiProfile::default());
    assert!(
        matches!(
            next.command(),
            PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction {
                unit: UnitKind::Cavalry,
                ..
            })
        ),
        "{:?}",
        next.command()
    );
    assert!(next.execute(&mut runtime).expect("cavalry").is_accepted());
    let view = runtime.snapshot().expect("final view");
    assert_eq!(view.diplomacy().resource_trade_agreements().len(), 2);
    let replay = runtime.export_replay_json().expect("replay");
    let verified =
        LocalRuntime::verify_replay_json(map, RulesetDefinition::standard().clone(), &replay)
            .expect("verify replay");
    assert_eq!(verified.entry_count, 2);
    assert_eq!(verified.final_stamp, *view.stamp());
}

#[test]
fn a_funded_import_keeps_the_last_domestic_deposit() {
    let (mut runtime, _) = Scenario::default().open();
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(
        matches!(
            plan.command(),
            PlannedCommand::Diplomacy(DiplomacyRequest::OpenResourceTrade {
                resource: ResourceType::Horses,
                gold_per_turn: 2,
                duration_turns: 8,
                ..
            })
        ),
        "{:?}",
        plan.command()
    );
    assert!(plan.execute(&mut runtime).expect("purchase").is_accepted());
    let next = profiled_plan(&mut runtime, AiProfile::default());
    assert!(matches!(
        next.command(),
        PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction {
            unit: UnitKind::Cavalry,
            ..
        })
    ));
}

#[test]
fn heavy_infantry_uses_local_iron_before_considering_a_purchase() {
    for iron in [0, 1] {
        let (mut runtime, _) = Scenario {
            iron,
            unlock: Some(TechnologyId::Steel),
            offered: Deposit::Iron,
            ..Scenario::default()
        }
        .open();
        if iron == 0 {
            let plan = profiled_plan(&mut runtime, AiProfile::default());
            assert!(
                matches!(
                    plan.command(),
                    PlannedCommand::Diplomacy(DiplomacyRequest::OpenResourceTrade {
                        resource: ResourceType::Iron,
                        ..
                    })
                ),
                "{:?}",
                plan.command()
            );
            assert!(plan.execute(&mut runtime).expect("purchase").is_accepted());
        }
        let plan = profiled_plan(&mut runtime, AiProfile::default());
        assert!(
            matches!(
                plan.command(),
                PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction {
                    unit: UnitKind::HeavyInfantry,
                    ..
                })
            ),
            "{:?}",
            plan.command()
        );
    }
}

#[test]
fn no_reinforcement_demand_means_no_trade() {
    let (mut runtime, _) = Scenario {
        garrisoned: true,
        ..Scenario::default()
    }
    .open();
    let plan = profiled_plan(&mut runtime, AiProfile::default());
    assert!(!plan.assessment().empire().needs_military());
    assert!(!matches!(plan.command(), PlannedCommand::Diplomacy(_)));
}

#[test]
fn unusable_or_unaffordable_imports_leave_the_basic_order_intact() {
    for case in [
        Scenario {
            gold: 16,
            ..Scenario::default()
        },
        Scenario {
            existing_payment: 15,
            ..Scenario::default()
        },
        Scenario {
            war: true,
            ..Scenario::default()
        },
        Scenario {
            unlock: None,
            ..Scenario::default()
        },
        Scenario {
            spare_supply: false,
            ..Scenario::default()
        },
        Scenario {
            offered: Deposit::Marble,
            ..Scenario::default()
        },
    ] {
        let (mut runtime, _) = case.open();
        let plan = profiled_plan(&mut runtime, AiProfile::default());
        assert!(
            matches!(
                plan.command(),
                PlannedCommand::Production(ProductionCommandRequest::StartUnitProduction {
                    unit: UnitKind::Warrior,
                    ..
                })
            ),
            "{case:?} {:?}",
            plan.command()
        );
    }
}

#[derive(Clone, Copy, Debug)]
struct Scenario {
    iron: i32,
    gold: i64,
    existing_payment: i64,
    unlock: Option<TechnologyId>,
    offered: Deposit,
    garrisoned: bool,
    spare_supply: bool,
    war: bool,
}

impl Default for Scenario {
    fn default() -> Self {
        Self {
            iron: 1,
            gold: 100,
            existing_payment: 0,
            unlock: Some(TechnologyId::HorsebackRiding),
            offered: Deposit::Horses,
            garrisoned: false,
            spare_supply: true,
            war: false,
        }
    }
}

impl Scenario {
    fn open(self) -> (LocalRuntime, MapDefinition) {
        let mut world = World::new("ai-policy-trade", 10, 1);
        world.map = self.map();
        let actor = &world.actor;
        let foreign = &world.foreign;
        let economy = EconomyState::try_new(
            &world.identity,
            world.map.bounds(),
            BTreeMap::from([(actor.clone(), self.gold), (foreign.clone(), 10)]),
            BTreeMap::new(),
            BTreeMap::new(),
            BTreeMap::new(),
            InitialResourceDistribution::default(),
        )
        .expect("economy");
        let cities = [
            City::builder(
                CityId::new("capital").expect("id"),
                actor.clone(),
                "Capital",
                HexCoord::new(0, 0),
            )
            .with_controlled_hexes([HexCoord::new(1, 0), HexCoord::new(2, 0)])
            .build()
            .expect("capital"),
            city("outpost", actor, HexCoord::new(5, 0)),
            City::builder(
                CityId::new("supplier").expect("id"),
                foreign.clone(),
                "Supplier",
                HexCoord::new(9, 0),
            )
            .with_controlled_hexes([HexCoord::new(7, 0), HexCoord::new(8, 0)])
            .build()
            .expect("supplier"),
        ];
        let mut units = vec![
            unit("guard", actor, UnitKind::Warrior, HexCoord::new(1, 0)),
            unit("worker-one", actor, UnitKind::Worker, HexCoord::new(2, 0)),
            unit("worker-two", actor, UnitKind::Worker, HexCoord::new(3, 0)),
        ];
        if self.garrisoned {
            units.push(unit(
                "guard-two",
                actor,
                UnitKind::Warrior,
                HexCoord::new(4, 0),
            ));
        }
        if !self.spare_supply {
            // The six units leave enough supply for a warrior only.
            units.push(unit("scout", actor, UnitKind::Scout, HexCoord::new(4, 0)));
            units.push(unit(
                "scout-two",
                actor,
                UnitKind::Scout,
                HexCoord::new(6, 0),
            ));
            units.push(unit(
                "merchant",
                actor,
                UnitKind::Merchant,
                HexCoord::new(5, 0),
            ));
        }
        let state = world
            .state(units, cities)
            .with_diplomacy(self.diplomacy(&world))
            .with_economy(economy)
            .with_knowledge(self.knowledge(&world))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map.clone(),
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        (runtime, world.map)
    }

    fn diplomacy(self, world: &World) -> DiplomacyState {
        let pair = PlayerPair::new(world.actor.clone(), world.foreign.clone()).expect("contact");
        let relation = self.war.then(|| {
            DiplomaticRelation::try_new(
                pair.clone(),
                DiplomaticRelationStatus::War,
                -70,
                None,
                Some(2),
                None,
            )
            .expect("war")
        });
        let agreement = (self.existing_payment > 0).then(|| {
            ResourceTradeAgreement::try_new(
                "prior".into(),
                world.foreign.clone(),
                world.actor.clone(),
                ResourceType::Marble,
                self.existing_payment,
                7,
                1,
                None,
            )
            .expect("agreement")
        });
        DiplomacyState::try_new(&world.identity, [pair], relation, [], [], [], agreement)
            .expect("diplomacy")
    }

    fn knowledge(self, world: &World) -> KnowledgeState {
        let mut completed = vec![
            TechnologyId::Agriculture,
            TechnologyId::AnimalHusbandry,
            TechnologyId::Hunting,
        ];
        completed.extend(self.unlock);
        KnowledgeState::new(
            ResearchState::try_new([
                (
                    world.actor.clone(),
                    PlayerResearchState::try_new(completed, Some(TechnologyId::Mining), [], 0)
                        .expect("actor research"),
                ),
                (
                    world.foreign.clone(),
                    PlayerResearchState::try_new(
                        [TechnologyId::Agriculture, TechnologyId::AnimalHusbandry],
                        None,
                        [],
                        0,
                    )
                    .expect("exporter research"),
                ),
            ])
            .expect("research"),
            WonderRegistry::default(),
        )
    }

    fn map(self) -> MapDefinition {
        let tiles = (0..10)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    match col {
                        1 | 2 if col <= self.iron => vec![Deposit::Iron],
                        7 => vec![Deposit::Marble],
                        8 => vec![self.offered],
                        _ => vec![],
                    },
                    0,
                )
                .expect("tile")
            })
            .collect();
        MapDefinition::try_new(
            "ai-policy-trade",
            GridLayout::OddQFlatTop,
            10,
            1,
            tiles,
            Vec::new(),
        )
        .expect("map")
    }
}
