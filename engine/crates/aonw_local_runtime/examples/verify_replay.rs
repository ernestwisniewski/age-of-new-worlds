//! Verify an external replay and optionally the save captured at its last command.

use std::{env, error::Error, fs, io::Read, path::Path};

use aonw_content::{MapDocument, RulesetDefinition};
use aonw_contracts::{MAX_REPLAY_LOG_JSON_BYTES, MAX_SAVE_GAME_JSON_BYTES, SaveGameDto};
use aonw_local_runtime::LocalRuntime;

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<_> = env::args_os().skip(1).collect();
    if !(2..=3).contains(&args.len()) {
        return Err("Usage: verify_replay MAP.json REPLAY.json [FINAL_SAVE.json]".into());
    }
    let map = MapDocument::from_json(&fs::read(&args[0])?)?;
    let rules = RulesetDefinition::standard();
    let verified = LocalRuntime::verify_replay_json(
        map.map().clone(),
        rules.clone(),
        &read_archive(args[1].as_ref(), MAX_REPLAY_LOG_JSON_BYTES)?,
    )?;
    if let Some(path) = args.get(2) {
        let save = read_archive(path.as_ref(), MAX_SAVE_GAME_JSON_BYTES)?;
        let stamp =
            LocalRuntime::default().open_save_json(map.map().clone(), rules.clone(), &save)?;
        if stamp != verified.final_stamp
            || SaveGameDto::from_json(&save)?.event_offset != verified.final_event_offset
        {
            return Err("The save does not match the final replay checkpoint".into());
        }
    }
    println!(
        "Verified {} commands, revision {}, event offset {}, state digest {}",
        verified.entry_count,
        verified.final_stamp.revision.get(),
        verified.final_event_offset,
        verified.final_stamp.state_digest,
    );
    Ok(())
}

fn read_archive(path: &Path, limit: usize) -> std::io::Result<String> {
    let mut input = String::new();
    fs::File::open(path)?
        .take(limit as u64 + 1)
        .read_to_string(&mut input)?;
    Ok(input)
}
