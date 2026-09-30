//! Rust authors and validates the canonical save used by Flutter's native army test.
//!
//! Regenerate explicitly with `AONW_UPDATE_ARMY_NATIVE_FIXTURE=1`; normal runs detect drift.

use aonw_content::{MapDefinition, MapDocument, RulesetDefinition};
use aonw_contracts::{SaveGameDto, TroopKindDto};
use aonw_domain::{
    ArmyTroop, GameMode, GameState, HexCoord, MatchIdentity, MatchRules, MovementUnits,
    Participant, PlayerCountry, PlayerId, PlayerKind, StateRevision, TroopKind, Unit, UnitId,
    UnitKind,
};
use aonw_engine::{ExecutionEvidence, LogisticsExecution, start_match};
use aonw_local_runtime::{
    DetachTroopRequest, LocalRuntime, OpenSession, RuntimeQuery, RuntimeQueryResult,
    UnitLogisticsOptionsRequest,
};

const SAVE_PATH: &str = concat!(
    env!("CARGO_MANIFEST_DIR"),
    "/../../fixtures/army/native_detachment_save.json"
);
const MAP_DOCUMENT: &[u8] = include_bytes!("../../../../content/maps/aonw2_starter/map.json");

#[test]
fn rust_authored_army_save_detaches_and_replays_without_losing_progression() {
    let map = MapDocument::from_json(MAP_DOCUMENT).expect("starter map");
    let map = map.map().clone();
    let rules = RulesetDefinition::standard().clone();
    let fixture = fixture_document(&authored_session(&map, &rules));
    let source_id = unit_id("army-commander");

    let mut runtime = LocalRuntime::default();
    let initial_stamp = runtime
        .open_save_json(map.clone(), rules.clone(), &fixture)
        .expect("open the exact fixture consumed by Flutter");
    let initial = SaveGameDto::from_json(&fixture).expect("canonical fixture");
    let RuntimeQueryResult::UnitLogisticsOptions(options) = runtime
        .query(&RuntimeQuery::UnitLogisticsOptions(
            UnitLogisticsOptionsRequest {
                expected_revision: initial_stamp.revision.get(),
                unit_id: source_id.clone(),
            },
        ))
        .expect("native options")
    else {
        panic!("logistics query expected")
    };
    assert_eq!(options.detachments.len(), 3);
    let destination = options
        .detachments
        .iter()
        .find(|option| option.troop_kind == TroopKind::Archer)
        .expect("archer option")
        .destination;
    let detached = runtime
        .detach_troop(&DetachTroopRequest {
            expected_revision: initial_stamp.revision.get(),
            unit_id: source_id,
            troop_kind: TroopKind::Archer,
        })
        .expect("native detachment");
    assert!(detached.is_accepted());
    assert_eq!(
        detached.stamp.revision.get(),
        initial_stamp.revision.get() + 1
    );
    assert!(
        matches!(detached.evidence, Some(ExecutionEvidence::Logistics(
        LogisticsExecution::TroopDetached { ref detached_unit_id, destination: actual, .. }
    )) if detached_unit_id.as_str() == "army-commander_archer_1" && actual == destination)
    );
    let save = runtime.export_save_json().expect("save detached army");
    let final_save = SaveGameDto::from_json(&save).expect("final canonical save");
    assert_eq!(
        final_save.state.intended_attacks, initial.state.intended_attacks,
        "detachment must not change combat orders"
    );
    assert_eq!(final_save.state.artifacts, initial.state.artifacts);
    let source = final_save
        .state
        .units
        .iter()
        .find(|unit| unit.id == "army-commander")
        .expect("source preserved");
    assert_eq!(source.movement_units, 0);
    assert_eq!(source.hit_points, Some(3));
    assert_eq!(source.experience_points, 7);
    assert_eq!(
        source
            .army
            .iter()
            .map(|troop| (troop.kind, troop.count))
            .collect::<Vec<_>>(),
        [(TroopKindDto::Warrior, 2), (TroopKindDto::Settler, 1)]
    );
    let archer = final_save
        .state
        .units
        .iter()
        .find(|unit| unit.id == "army-commander_archer_1")
        .expect("new unit preserved");
    assert_eq!(archer.experience_points, 0);
    assert_eq!(archer.hit_points, None);
    assert_eq!(
        archer.movement_units,
        rules
            .maximum_movement(UnitKind::Archer, false)
            .expect("archer movement definition")
            .get()
    );

    let mut restored = LocalRuntime::default();
    assert_eq!(
        restored
            .open_save_json(map.clone(), rules.clone(), &save)
            .expect("restore"),
        detached.stamp
    );
    assert_eq!(
        restored.snapshot().expect("restored projection"),
        runtime.snapshot().expect("current projection")
    );
    let replay = runtime.export_replay_json().expect("detachment replay");
    let verified = LocalRuntime::verify_replay_json(map, rules, &replay).expect("verify replay");
    assert_eq!(verified.entry_count, 1);
    assert_eq!(verified.final_stamp, detached.stamp);
}

fn authored_session(map: &MapDefinition, rules: &RulesetDefinition) -> LocalRuntime {
    let actor = player("player-1");
    let foreign = player("player-2");
    let source_id = unit_id("army-commander");
    let source = Unit::builder(
        source_id.clone(),
        actor.clone(),
        UnitKind::Commander,
        "Army commander",
        HexCoord::new(2, 1),
        MovementUnits::ZERO,
    )
    .with_army([
        ArmyTroop::new(TroopKind::Warrior, 2),
        ArmyTroop::new(TroopKind::Archer, 1),
        ArmyTroop::new(TroopKind::Settler, 1),
    ])
    .with_hit_points(Some(3))
    .with_experience_points(7)
    .build()
    .expect("source army");
    let enemy = Unit::builder(
        unit_id("foreign-warrior"),
        foreign.clone(),
        UnitKind::Warrior,
        "Foreign warrior",
        HexCoord::new(5, 5),
        MovementUnits::new(6),
    )
    .build()
    .expect("foreign unit");
    let seed = GameState::try_new(
        StateRevision::new(9),
        4,
        map.bounds(),
        rules.occupancy_policy(),
        [source, enemy],
    )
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
        .expect("author canonical session");
    authored
}

fn fixture_document(authored: &LocalRuntime) -> String {
    let document = authored.export_save_json().expect("Rust save serializer");
    let expected: serde_json::Value = serde_json::from_str(&document).expect("save JSON");
    if std::env::var("AONW_UPDATE_ARMY_NATIVE_FIXTURE").as_deref() == Ok("1") {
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
