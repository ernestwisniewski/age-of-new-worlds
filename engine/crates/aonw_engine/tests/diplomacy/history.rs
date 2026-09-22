use aonw_content::RulesetDefinition;
use aonw_domain::{
    DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, DiplomaticScoreChangeReason,
    DiplomaticScoreEntry, GameState, PlayerId, PlayerPair,
};
use aonw_engine::{
    DiplomacyHistory, DiplomacyHistoryError, DiplomacyHistoryQuery, EngineContext, GameEngine,
};

use super::{Fixture, fixture};

#[test]
fn history_pages_are_bounded_chronological_and_pair_local() {
    let f = fixture(None, true, (0, 0), false);
    let state = history_state(&f, 260, 19);
    let inspect = |cursor| query(&f, &state, &f.p1, &f.p2, 11, cursor).unwrap();
    let newest = inspect(None);
    assert_eq!(newest.current_score, 19);
    assert_eq!(newest.earlier_cursor, Some(132));
    assert_eq!(newest.points.len(), 128);
    assert_eq!(newest.points.first().unwrap().delta, 132);
    assert_eq!(newest.points.last().unwrap().delta, 259);
    let middle = inspect(newest.earlier_cursor);
    assert_eq!(middle.earlier_cursor, Some(4));
    assert_eq!(middle.points.first().unwrap().delta, 4);
    let first = inspect(middle.earlier_cursor);
    assert_eq!(first.earlier_cursor, None);
    assert_eq!(first.points.len(), 4);
    let deltas = first
        .points
        .iter()
        .chain(middle.points.iter())
        .chain(newest.points.iter())
        .map(|point| point.delta)
        .collect::<Vec<_>>();
    assert_eq!(deltas, (0..260).collect::<Vec<_>>());
    assert!(newest.points.iter().all(|point| point.turn == 1));
    assert_eq!(
        query(&f, &state, &f.p2, &f.p1, 11, None).unwrap().points,
        newest.points
    );
    assert_eq!(inspect(Some(0)).points.len(), 0);
}

#[test]
fn empty_history_keeps_the_authoritative_current_score() {
    let f = fixture(None, true, (0, 0), false);
    let state = history_state(&f, 0, -39);
    let result = query(&f, &state, &f.p1, &f.p2, 11, None).unwrap();
    assert!(result.points.is_empty());
    assert_eq!(result.earlier_cursor, None);
    assert_eq!(result.current_score, -39);
}

#[test]
fn history_rejects_stale_unknown_and_out_of_range_requests() {
    let f = fixture(None, true, (0, 0), false);
    let state = history_state(&f, 3, 0);
    assert_eq!(
        query(&f, &state, &f.p1, &f.p2, 10, None),
        Err(DiplomacyHistoryError::StaleRevision)
    );
    assert_eq!(
        query(&f, &state, &f.p1, &f.p2, 11, Some(4)),
        Err(DiplomacyHistoryError::InvalidCursor)
    );
    assert_eq!(
        query(&f, &state, &f.p1, &f.p2, 11, Some(u64::MAX)),
        Err(DiplomacyHistoryError::InvalidCursor)
    );
    assert_eq!(
        query(&f, &state, &f.p1, &f.p1, 11, None),
        Err(DiplomacyHistoryError::ContactUnavailable)
    );
    assert_eq!(
        query(&f, &state, &f.p1, &f.p3, 11, None),
        Err(DiplomacyHistoryError::ContactUnavailable)
    );
    assert_eq!(
        query(
            &f,
            &state,
            &PlayerId::new("outsider").unwrap(),
            &f.p2,
            11,
            None
        ),
        Err(DiplomacyHistoryError::PlayerNotInMatch)
    );
}

#[test]
fn history_does_not_publish_evidence_from_a_future_turn() {
    let f = fixture(None, true, (0, 0), false);
    let state = history_state_at(&f, 1, 0, 8);
    assert_eq!(
        query(&f, &state, &f.p1, &f.p2, 11, None),
        Err(DiplomacyHistoryError::InvalidTimeline)
    );
}

fn query(
    f: &Fixture,
    state: &GameState,
    actor: &PlayerId,
    counterpart: &PlayerId,
    revision: u64,
    cursor: Option<u64>,
) -> Result<DiplomacyHistory, DiplomacyHistoryError> {
    GameEngine::diplomacy_history(
        state,
        EngineContext::canonical(actor, &f.map, RulesetDefinition::standard()),
        DiplomacyHistoryQuery::new(revision, counterpart, cursor),
    )
}

fn history_state(f: &Fixture, count: u32, score: i64) -> GameState {
    history_state_at(f, count, score, 1)
}

fn history_state_at(f: &Fixture, count: u32, score: i64, turn: u32) -> GameState {
    let pair = PlayerPair::new(f.p1.clone(), f.p2.clone()).unwrap();
    let other = PlayerPair::new(f.p2.clone(), f.p3.clone()).unwrap();
    let entries = (0..count)
        .map(|ordinal| entry(pair.clone(), ordinal, turn))
        .chain((0..50).map(|ordinal| entry(other.clone(), ordinal, 1)))
        .collect::<Vec<_>>();
    let relation = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::Neutral,
        score,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy = DiplomacyState::try_new(
        f.state.match_lifecycle().identity(),
        [pair, other],
        [relation],
        [],
        [],
        entries,
        [],
    )
    .unwrap();
    GameState::builder(
        f.state.revision(),
        7,
        f.map.bounds(),
        RulesetDefinition::standard().occupancy_policy(),
        [],
    )
    .with_match_lifecycle(f.state.match_lifecycle().clone())
    .with_diplomacy(diplomacy)
    .try_build()
    .unwrap()
}

fn entry(pair: PlayerPair, ordinal: u32, turn: u32) -> DiplomaticScoreEntry {
    DiplomaticScoreEntry::try_new(
        pair,
        turn,
        i64::from(ordinal),
        i64::from(ordinal % 201) - 100,
        DiplomaticScoreChangeReason::Manual,
        Some(format!("source-{ordinal:04}")),
    )
    .unwrap()
}
