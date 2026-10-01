//! Rust authors the canonical merchant save consumed by Flutter's native pipeline.
//! Regenerate with `AONW_UPDATE_MERCHANT_NATIVE_FIXTURE=1`; normal runs detect drift.

use aonw_content::{MapDefinition, MapDocument, RulesetDefinition};
use aonw_contracts::SaveGameDto;
use aonw_domain::{
    City, CityId, GameMode, GameState, HexCoord, MatchIdentity, MatchRules, MovementUnits,
    Participant, PlayerCountry, PlayerId, PlayerKind, StateRevision, Unit, UnitId, UnitKind,
};
use aonw_engine::{ExecutionEvidence, LogisticsExecution, MerchantActionAvailability, start_match};
use aonw_local_runtime::{
    LocalRuntime, MerchantCityRequest, OpenSession, RuntimeQuery, RuntimeQueryResult,
    UnitLogisticsOptionsRequest,
};

const SAVE_PATH: &str = concat!(
    env!("CARGO_MANIFEST_DIR"),
    "/../../fixtures/merchant/native_merchant_save.json"
);
const MAP_DOCUMENT: &[u8] = include_bytes!("../../../../content/maps/aonw2_starter/map.json");

#[test]
fn rust_authored_merchant_save_supports_stacked_city_route_travel_and_replay() {
    let map = MapDocument::from_json(MAP_DOCUMENT).expect("starter map");
    let map = map.map().clone();
    let rules = RulesetDefinition::standard().clone();
    let fixture = fixture_document(&authored_session(&map, &rules));
    for cyclic in [true, false] {
        verify_order(&fixture, &map, &rules, cyclic);
    }
}

fn verify_order(fixture: &str, map: &MapDefinition, rules: &RulesetDefinition, cyclic: bool) {
    let mut runtime = LocalRuntime::default();
    let initial_stamp = runtime
        .open_save_json(map.clone(), rules.clone(), fixture)
        .expect("open exact Flutter fixture");
    let before = runtime.export_save_json().expect("before query");
    let RuntimeQueryResult::UnitLogisticsOptions(options) = runtime
        .query(&RuntimeQuery::UnitLogisticsOptions(
            UnitLogisticsOptionsRequest {
                expected_revision: initial_stamp.revision.get(),
                unit_id: unit_id("merchant-native"),
            },
        ))
        .expect("query")
    else {
        panic!("logistics options")
    };
    assert_eq!(
        before,
        runtime.export_save_json().expect("query stays pure")
    );
    assert_eq!(options.movement_units_per_point, MovementUnits::PER_POINT);
    assert_eq!(
        options.merchant_route_availability,
        MerchantActionAvailability::Available
    );
    assert_eq!(
        options.merchant_travel_availability,
        MerchantActionAvailability::Available
    );
    assert_eq!(options.merchant_route_destinations.len(), 1);
    assert_eq!(
        options.merchant_route_destinations,
        options.merchant_travel_destinations
    );
    let candidate = &options.merchant_route_destinations[0];
    assert_eq!(candidate.city_id.as_str(), "merchant-destination");
    assert!(
        candidate.estimated_turns >= 2,
        "spent current turn included"
    );
    assert!(candidate.total_cost.get() > 0);
    let request = MerchantCityRequest {
        expected_revision: initial_stamp.revision.get(),
        unit_id: unit_id("merchant-native"),
        destination_city_id: CityId::new("merchant-destination").expect("city"),
    };
    let accepted = if cyclic {
        runtime.assign_merchant_trade_route(&request)
    } else {
        runtime.move_merchant_to_city(&request)
    }
    .expect("native order");
    assert!(accepted.is_accepted());
    let initial = SaveGameDto::from_json(fixture).expect("initial canonical state");
    let initial_merchant = initial
        .state
        .units
        .iter()
        .find(|unit| unit.id == "merchant-native")
        .expect("initial merchant");
    assert_eq!(initial_merchant.movement_units, 0);
    assert_eq!(
        accepted.stamp.revision.get(),
        initial_stamp.revision.get() + 1
    );
    assert!(matches!(
        accepted.evidence,
        Some(ExecutionEvidence::Logistics(
            LogisticsExecution::MerchantRouteAssigned { .. }
                | LogisticsExecution::MerchantTravelQueued { .. }
        ))
    ));
    verify_persistence(&runtime, map, rules, cyclic, accepted.stamp);
}

fn verify_persistence(
    runtime: &LocalRuntime,
    map: &MapDefinition,
    rules: &RulesetDefinition,
    cyclic: bool,
    stamp: aonw_local_runtime::SessionStamp,
) {
    let save = runtime.export_save_json().expect("save order");
    let stored = SaveGameDto::from_json(&save).expect("canonical save");
    let merchant = stored
        .state
        .units
        .iter()
        .find(|unit| unit.id == "merchant-native")
        .expect("merchant");
    assert_eq!(merchant.movement_units, 0);
    assert_eq!(merchant.merchant_trade_route.is_some(), cyclic);
    assert_eq!(merchant.queued_path.is_some(), !cyclic);
    assert!(
        stored
            .state
            .units
            .iter()
            .any(|unit| unit.id == "merchant-city-guard")
    );
    let mut restored = LocalRuntime::default();
    assert_eq!(
        restored
            .open_save_json(map.clone(), rules.clone(), &save)
            .expect("restore"),
        stamp
    );
    assert_eq!(
        restored.snapshot().expect("restored"),
        runtime.snapshot().expect("current")
    );
    let replay = runtime.export_replay_json().expect("replay");
    let verified = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay)
        .expect("verify replay");
    assert_eq!(verified.entry_count, 1);
    assert_eq!(verified.final_stamp, stamp);
}

fn authored_session(map: &MapDefinition, rules: &RulesetDefinition) -> LocalRuntime {
    let actor = player("player-1");
    let foreign = player("player-2");
    let origin = HexCoord::new(2, 1);
    let destination = HexCoord::new(4, 4);
    let merchant = Unit::builder(
        unit_id("merchant-native"),
        actor.clone(),
        UnitKind::Merchant,
        "Native merchant",
        origin,
        MovementUnits::ZERO,
    )
    .build()
    .expect("merchant");
    let guard = Unit::builder(
        unit_id("merchant-city-guard"),
        actor.clone(),
        UnitKind::Warrior,
        "City guard",
        destination,
        MovementUnits::new(6),
    )
    .build()
    .expect("guard");
    let enemy = Unit::builder(
        unit_id("foreign-warrior"),
        foreign.clone(),
        UnitKind::Warrior,
        "Foreign warrior",
        HexCoord::new(5, 5),
        MovementUnits::new(6),
    )
    .build()
    .expect("foreign");
    let cities = [
        City::builder(
            CityId::new("merchant-origin").expect("city"),
            actor.clone(),
            "Kraków",
            origin,
        )
        .build()
        .expect("origin"),
        City::builder(
            CityId::new("merchant-destination").expect("city"),
            actor.clone(),
            "Gdańsk",
            destination,
        )
        .build()
        .expect("destination"),
    ];
    let seed = GameState::builder(
        StateRevision::new(9),
        4,
        map.bounds(),
        rules.occupancy_policy(),
        [merchant, guard, enemy],
    )
    .with_cities(cities)
    .try_build()
    .expect("seed");
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        [participant(&actor), participant(&foreign)],
        GameMode::HotSeat,
    )
    .expect("identity");
    let state = start_match(seed, map, identity, true).expect("started match");
    let mut authored = LocalRuntime::default();
    authored
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            state,
            actor,
        ))
        .expect("author session");
    authored
}

fn fixture_document(authored: &LocalRuntime) -> String {
    let document = authored.export_save_json().expect("Rust save serializer");
    let expected: serde_json::Value = serde_json::from_str(&document).expect("save JSON");
    if std::env::var("AONW_UPDATE_MERCHANT_NATIVE_FIXTURE").as_deref() == Ok("1") {
        std::fs::create_dir_all(
            std::path::Path::new(SAVE_PATH)
                .parent()
                .expect("fixture dir"),
        )
        .expect("create fixture dir");
        std::fs::write(
            SAVE_PATH,
            format!(
                "{}\n",
                serde_json::to_string_pretty(&expected).expect("pretty save")
            ),
        )
        .expect("write Rust-authored fixture");
    }
    let fixture = std::fs::read_to_string(SAVE_PATH).expect("checked-in Rust-authored save");
    let actual: serde_json::Value = serde_json::from_str(&fixture).expect("fixture JSON");
    assert_eq!(
        actual, expected,
        "fixture drift: regenerate through this Rust author"
    );

    fixture
}

fn player(id: &str) -> PlayerId {
    PlayerId::new(id).expect("player id")
}
fn unit_id(id: &str) -> UnitId {
    UnitId::new(id).expect("unit id")
}
fn participant(id: &PlayerId) -> Participant {
    Participant::try_new(
        id.clone(),
        id.as_str(),
        0xff3d_5a80,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .expect("participant")
}
