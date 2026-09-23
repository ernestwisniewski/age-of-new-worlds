use super::*;
use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_contracts::activity::{
    ActivitySubjectsDto, ActivityUnitDto, MAX_ACTIVITY_HISTORY_JSON_BYTES,
};
use aonw_contracts::{CoordinateDto, UnitKindDto};
use aonw_domain::{
    GameMode, HexCoord, HexGridBounds, MatchIdentity, MatchLifecycle, MatchRules, Participant,
    PlayerCountry, PlayerKind, PlayerTurnState, StateRevision, TurnLifecycle, UnitOccupancyPolicy,
};
use aonw_engine::GameEngine;
use std::collections::BTreeMap;

fn fixture() -> (GameState, SessionStamp, ActivityHistoryDto) {
    let actor = PlayerId::new("player").expect("actor");
    let identity = MatchIdentity::try_new(
        MatchRules::default(),
        [Participant::try_new(
            actor.clone(),
            "Player",
            0xff00_0000,
            PlayerCountry::Poland,
            PlayerKind::Human,
            None,
        )
        .expect("participant")],
        GameMode::HotSeat,
    )
    .expect("identity");
    let lifecycle = TurnLifecycle::try_new(
        &identity,
        [(actor, PlayerTurnState::Active)].into(),
        [],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("turn lifecycle");
    let state = GameState::builder(
        StateRevision::new(9),
        4,
        HexGridBounds::new(1, 1).expect("bounds"),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .try_build()
    .expect("state");
    let map = MapDefinition::try_new(
        "history",
        GridLayout::OddQFlatTop,
        1,
        1,
        vec![
            TileDefinition::try_new_for_simulation(
                HexCoord::new(0, 0),
                vec![TerrainType::Plains],
                vec![],
                0,
            )
            .expect("tile"),
        ],
        vec![],
    )
    .expect("map");
    let stamp = SessionStamp {
        revision: state.revision(),
        state_digest: GameEngine::state_digest(&state),
        map_hash: map.content_hash().expect("map hash"),
        ruleset_hash: RulesetDefinition::standard()
            .content_hash()
            .expect("ruleset hash"),
    };
    let archive = ActivityHistoryDto {
        format_version: ACTIVITY_HISTORY_FORMAT_VERSION,
        recipient_player_id: "player".into(),
        stamp: encode_client_stamp(stamp),
        started_at_revision: 0,
        next_sequence: 2,
        entries: vec![ActivityRecordDto {
            sequence: 1,
            revision: 7,
            turn: 3,
            category: ActivityCategoryDto::Combat,
            subjects: ActivitySubjectsDto {
                units: vec![ActivityUnitDto {
                    id: "removed-unit".into(),
                    owner_player_id: "player".into(),
                    kind: UnitKindDto::Warrior,
                    name: "Historical name".into(),
                    coordinate: CoordinateDto { col: 0, row: 0 },
                }],
                cities: vec![],
            },
            event: ClientEventDto::UnitKilled {
                attacker_unit_id: "attacker".into(),
                target: aonw_contracts::CombatTargetDto::Unit {
                    unit_id: "removed-unit".into(),
                },
                subject_unit_id: "removed-unit".into(),
            },
        }],
    };
    (state, stamp, archive)
}

#[test]
fn durable_history_round_trips_removed_subjects_without_changing_canonical_state() {
    let (state, stamp, archive) = fixture();
    let json = archive.to_json().expect("JSON");
    let history = decode_activity_history(
        ActivityHistoryDto::from_json(&json).expect("parse"),
        &PlayerId::new("player").expect("actor"),
        stamp,
        &state,
    )
    .expect("restore");
    assert_eq!(encode_activity_history(&history), archive);
    assert_eq!(GameEngine::state_digest(&state), stamp.state_digest);
    assert_eq!(
        history
            .entries()
            .next()
            .expect("entry")
            .data
            .subjects
            .units()[0]
            .name
            .as_ref(),
        "Historical name"
    );
}

#[test]
fn restore_rejects_foreign_stale_unordered_future_and_invalid_subject_context() {
    let (state, stamp, base) = fixture();
    let corruptions: &[fn(&mut ActivityHistoryDto)] = &[
        |v| v.recipient_player_id = "foreign".into(),
        |v| v.stamp.state_digest = "00".repeat(32),
        |v| v.stamp.map_hash = "00".repeat(32),
        |v| v.next_sequence = 1,
        |v| v.entries[0].revision = 10,
        |v| v.entries[0].turn = 5,
        |v| v.entries[0].subjects.units[0].owner_player_id = "foreign".into(),
        |v| v.entries[0].subjects.units[0].coordinate.col = 1,
        |v| v.entries[0].subjects.units[0].name.clear(),
        |v| v.entries[0].subjects.units[0].id.clear(),
        |v| {
            let duplicate = v.entries[0].subjects.units[0].clone();
            v.entries[0].subjects.units.push(duplicate);
        },
    ];
    for corrupt in corruptions {
        let mut archive = base.clone();
        corrupt(&mut archive);
        assert!(
            decode_activity_history(
                archive,
                &PlayerId::new("player").expect("actor"),
                stamp,
                &state
            )
            .is_err()
        );
    }
}

#[test]
fn auxiliary_codec_rejects_unknown_duplicate_version_and_size_violations() {
    let (_, _, archive) = fixture();
    let json = archive.to_json().expect("JSON");
    for invalid in [
        json.replacen('{', "{\"unknown\":0,", 1),
        json.replacen('{', "{\"formatVersion\":1,", 1),
        json.replacen("\"formatVersion\":1", "\"formatVersion\":2", 1),
        " ".repeat(MAX_ACTIVITY_HISTORY_JSON_BYTES + 1),
    ] {
        assert!(ActivityHistoryDto::from_json(&invalid).is_err());
    }
    let mut oversized = archive;
    oversized.entries[0].subjects.units[0].name = "x".repeat(MAX_ACTIVITY_HISTORY_JSON_BYTES);
    assert!(oversized.to_json().is_err());
    oversized.entries[0].subjects.units[0].name = "Unit".into();
    oversized.entries = vec![oversized.entries[0].clone(); 2049];
    assert!(oversized.to_json().is_err());
}
