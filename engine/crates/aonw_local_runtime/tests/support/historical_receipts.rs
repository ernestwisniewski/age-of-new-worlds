use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_contracts::ReplayLogDto;
use aonw_local_runtime::{LocalRuntime, PersistenceError, PlayerViewSnapshot};

// These digests were captured from the pre-migration binary, independently of
// the compatibility encoder. Every frame must still use the current projection.
pub(super) fn check(
    map: &MapDefinition,
    rules: &RulesetDefinition,
    current: &str,
    expected: &PlayerViewSnapshot,
    original: &[&str],
) {
    let mut archive = ReplayLogDto::from_json(current).unwrap();
    assert_eq!(archive.segments[0].entries.len(), original.len());
    for (index, &hash) in original.iter().enumerate() {
        let digest = &mut archive.segments[0].entries[index]
            .result
            .recipient_result_hash;
        let current = digest
            .strip_prefix("projection-2:")
            .expect("versioned receipt");
        if current != hash {
            // A valid historical digest is invalid in a current projection.
            hash.clone_into(digest);
            digest.insert_str(0, "projection-2:");
            assert!(matches!(
                LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &archive.to_json().unwrap()),
                Err(PersistenceError::ReplayResultMismatch {entry, ..}) if entry == index
            ));
        }
        hash.clone_into(
            &mut archive.segments[0].entries[index]
                .result
                .recipient_result_hash,
        );
    }
    let mut playback = LocalRuntime::default();
    let initial = playback
        .open_replay_json(
            map.clone(),
            rules.clone(),
            &archive.to_json().unwrap(),
            expected.recipient_player_id().clone(),
        )
        .expect("verify untagged receipts");
    for position in 1..=initial.entry_count {
        let frame = playback
            .seek_replay(position)
            .expect("advance historical replay");
        assert!(frame.command.is_some());
    }
    assert_eq!(&playback.snapshot().unwrap(), expected);

    let last = archive.segments[0].entries.len() - 1;
    let digest = &mut archive.segments[0].entries[last]
        .result
        .recipient_result_hash;
    let replacement = if digest.starts_with('0') { "1" } else { "0" };
    digest.replace_range(0..1, replacement);
    assert!(matches!(
        LocalRuntime::verify_replay_json(map.clone(), rules.clone(), &archive.to_json().unwrap()),
        Err(PersistenceError::ReplayResultMismatch {entry, ..}) if entry == last
    ));
}
