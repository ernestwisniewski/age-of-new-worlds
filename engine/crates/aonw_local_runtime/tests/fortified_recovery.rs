//! Reviewed native health transitions, canonical persistence and replay.
//! Regenerate only after reviewing known HP assertions with
//! `AONW_UPDATE_RECOVERY_FIXTURE=1 cargo test -p aonw_local_runtime --test fortified_recovery`.

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_contracts::{
    SaveGameDto,
    client::{CLIENT_API_VERSION, ClientCommandDto, ClientRequestBodyDto, ClientRequestDto},
};
use aonw_domain::{
    GameMode, GameState, HexCoord, MatchIdentity, MatchRules, MovementUnits, Participant,
    PlayerCountry, PlayerId, PlayerKind, StateRevision, Unit, UnitId, UnitKind, UnitPosture,
};
use aonw_engine::{ENGINE_BEHAVIOR_FINGERPRINT, start_match};
use aonw_local_runtime::{ClientProtocol, LocalRuntime, OpenSession};

const FIXTURE_PATH: &str = concat!(
    env!("CARGO_MANIFEST_DIR"),
    "/../../fixtures/recovery/fortified_recovery.json"
);

#[test]
fn reviewed_owner_turn_recovery_round_trips_save_and_replay() {
    let map = map();
    let rules = RulesetDefinition::standard().clone();
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            rules.clone(),
            state(&map),
            player("player-1"),
        ))
        .unwrap();
    let before = runtime.export_save_json().unwrap();
    assert_health(&before, [Some(7), Some(9)]);
    let first = end_turn(&mut runtime, 7);
    assert_health(&runtime.export_save_json().unwrap(), [Some(7), None]);
    runtime.handoff_hot_seat_actor(player("player-2")).unwrap();
    let second = end_turn(&mut runtime, 8);
    let final_save = runtime.export_save_json().unwrap();
    assert_health(&final_save, [Some(8), None]);
    let final_stamp = *runtime.snapshot().unwrap().stamp();
    let mut restored = LocalRuntime::default();
    assert_eq!(
        restored
            .open_save_json(map.clone(), rules.clone(), &final_save)
            .unwrap(),
        final_stamp
    );
    assert_eq!(restored.snapshot().unwrap(), runtime.snapshot().unwrap());
    let replay = runtime.export_replay_json().unwrap();
    let verified = LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &replay).unwrap();
    assert_eq!(verified.entry_count, 2);
    assert_eq!(verified.final_stamp, final_stamp);
    let document = serde_json::json!({
        "behaviorFingerprint": ENGINE_BEHAVIOR_FINGERPRINT,
        "initialSave": serde_json::from_str::<serde_json::Value>(&before).unwrap(),
        "turnResponses": [first, second],
        "finalSave": serde_json::from_str::<serde_json::Value>(&final_save).unwrap(),
    });
    reviewed_fixture(&document);
    assert_old_behavior_rejected(&mut restored, &map, &rules, &before);
}

fn assert_old_behavior_rejected(
    runtime: &mut LocalRuntime,
    map: &MapDefinition,
    rules: &RulesetDefinition,
    save: &str,
) {
    let before = runtime.snapshot().unwrap();
    let mut old: serde_json::Value = serde_json::from_str(save).unwrap();
    old["behaviorFingerprint"] = serde_json::json!("aonw-engine/0.1.0/behavior-4");
    assert!(matches!(
        runtime.open_save_json(map.clone(), rules.clone(), &old.to_string()),
        Err(aonw_local_runtime::PersistenceError::BehaviorFingerprintMismatch)
    ));
    assert_eq!(runtime.snapshot().unwrap(), before);
}

fn end_turn(runtime: &mut LocalRuntime, expected_revision: u64) -> serde_json::Value {
    let request = ClientRequestDto {
        api_version: CLIENT_API_VERSION,
        request: ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::EndTurn { expected_revision },
        },
    }
    .to_json()
    .unwrap();
    let response = ClientProtocol::dispatch_json(runtime, &request);
    let response: serde_json::Value = serde_json::from_str(&response).unwrap();
    assert_eq!(response["outcome"]["status"], "success");
    assert_eq!(
        response["outcome"]["response"]["result"]["outcome"]["status"],
        "accepted"
    );
    response
}

fn assert_health(save: &str, expected: [Option<u32>; 2]) {
    let save = SaveGameDto::from_json(save).unwrap();
    assert_eq!(save.state.units.len(), expected.len());
    for (unit, expected) in save.state.units.iter().zip(expected) {
        assert_eq!(unit.hit_points, expected);
        assert_eq!(unit.posture, aonw_contracts::UnitPostureDto::Fortified);
        assert_eq!(unit.movement_units, 0);
        assert!(unit.queued_path.is_none());
    }
}

fn reviewed_fixture(expected: &serde_json::Value) {
    if std::env::var("AONW_UPDATE_RECOVERY_FIXTURE").as_deref() == Ok("1") {
        std::fs::create_dir_all(std::path::Path::new(FIXTURE_PATH).parent().unwrap()).unwrap();
        std::fs::write(
            FIXTURE_PATH,
            format!("{}\n", serde_json::to_string_pretty(expected).unwrap()),
        )
        .unwrap();
    }
    let actual: serde_json::Value = serde_json::from_str(
        &std::fs::read_to_string(FIXTURE_PATH)
            .expect("reviewed recovery fixture; author via explicit update flag"),
    )
    .unwrap();
    assert_eq!(&actual, expected, "reviewed recovery transition drift");
}

fn state(map: &MapDefinition) -> GameState {
    let units = [("unit-1", "player-1", 0, 7), ("unit-2", "player-2", 1, 9)]
        .into_iter()
        .map(|(id, owner, col, health)| {
            Unit::builder(
                UnitId::new(id).unwrap(),
                player(owner),
                UnitKind::Warrior,
                id,
                HexCoord::new(col, 0),
                MovementUnits::ZERO,
            )
            .with_hit_points(Some(health))
            .with_posture(UnitPosture::Fortified)
            .build()
            .unwrap()
        });
    let seed = GameState::try_new(
        StateRevision::new(7),
        7,
        map.bounds(),
        RulesetDefinition::standard().occupancy_policy(),
        units,
    )
    .unwrap();
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        [participant("player-1"), participant("player-2")],
        GameMode::HotSeat,
    )
    .unwrap();
    start_match(seed, map, identity, true).unwrap()
}

fn map() -> MapDefinition {
    MapDefinition::try_new(
        "recovery",
        GridLayout::OddQFlatTop,
        2,
        1,
        (0..2)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(col, 0),
                    vec![TerrainType::Plains],
                    Vec::new(),
                    0,
                )
                .unwrap()
            })
            .collect(),
        Vec::new(),
    )
    .unwrap()
}

fn player(id: &str) -> PlayerId {
    PlayerId::new(id).unwrap()
}

fn participant(id: &str) -> Participant {
    Participant::try_new(
        player(id),
        id,
        0xff3d_5a80,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .unwrap()
}
