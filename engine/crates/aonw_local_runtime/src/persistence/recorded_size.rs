use std::io::{self, Write};

use super::REPLAY_RECORDER_PAYLOAD_BYTES;

// Checkpoints contain the whole map. Count the encoded bytes without keeping
// a second copy of the world just to determine its size.
pub(super) fn json_bytes(value: &impl serde::Serialize) -> usize {
    let mut counter = ByteCount(0);
    serde_json::to_writer(&mut counter, value).map_or(REPLAY_RECORDER_PAYLOAD_BYTES, |()| counter.0)
}

struct ByteCount(usize);

impl Write for ByteCount {
    fn write(&mut self, bytes: &[u8]) -> io::Result<usize> {
        self.0 = self.0.saturating_add(bytes.len());
        Ok(bytes.len())
    }

    fn flush(&mut self) -> io::Result<()> {
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use aonw_contracts::ReplayLogDto;

    use super::json_bytes;
    use crate::persistence::{REPLAY_RECORDER_PAYLOAD_BYTES, ReplayRecorder};

    #[test]
    fn byte_count_includes_utf8_and_json_escaping() {
        let value = serde_json::json!({"name": "Łódź\n\"1\"", "entries": [0, 1, 25]});
        assert_eq!(
            json_bytes(&value),
            serde_json::to_vec(&value).unwrap().len()
        );
    }

    #[test]
    fn recorder_keeps_an_exact_fit_and_requests_a_checkpoint_one_byte_over() {
        let archive = include_str!("../../../../fixtures/persistence/starter_founding_replay.json");
        let mut segment = ReplayLogDto::from_json(archive).unwrap().segments.remove(0);
        let entry = segment.entries.remove(0);
        let required = serde_json::to_vec(&entry).unwrap().len() + 1;
        let mut exact = ReplayRecorder::with_checkpoint(segment);
        exact.current.bytes = REPLAY_RECORDER_PAYLOAD_BYTES - required;
        let mut over = exact.clone();
        over.current.bytes += 1;

        assert!(exact.try_push(entry.clone()));
        assert_eq!(exact.current.bytes, REPLAY_RECORDER_PAYLOAD_BYTES);
        assert_eq!(exact.current_entry_count(), 1);
        assert!(!over.try_push(entry));
        assert_eq!(over.current_entry_count(), 0);
    }
}
