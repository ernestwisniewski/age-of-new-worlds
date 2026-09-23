use crate::PersistenceCodecError;
use serde::{Deserialize, Serialize};

pub(crate) fn parse_bounded<T>(input: &str, maximum: usize) -> Result<T, PersistenceCodecError>
where
    T: for<'input> Deserialize<'input>,
{
    if input.len() > maximum {
        return Err(PersistenceCodecError::TooLarge {
            actual: input.len(),
            maximum,
        });
    }
    serde_json::from_str(input).map_err(PersistenceCodecError::Json)
}

pub(crate) fn serialize_bounded<T>(
    value: &T,
    maximum: usize,
) -> Result<String, PersistenceCodecError>
where
    T: Serialize,
{
    serialize_bounded_with_capacity(value, maximum, 1024 * 1024)
}

pub(crate) fn serialize_bounded_with_capacity<T>(
    value: &T,
    maximum: usize,
    initial_capacity: usize,
) -> Result<String, PersistenceCodecError>
where
    T: Serialize,
{
    let mut output = BoundedWriter::new(maximum, initial_capacity);
    let serialized = serde_json::to_writer(&mut output, value);
    if output.overflowed {
        return Err(PersistenceCodecError::TooLarge {
            actual: maximum.saturating_add(1),
            maximum,
        });
    }
    serialized.map_err(PersistenceCodecError::Json)?;
    String::from_utf8(output.bytes).map_err(|error| {
        PersistenceCodecError::Json(serde_json::Error::io(std::io::Error::new(
            std::io::ErrorKind::InvalidData,
            error,
        )))
    })
}

struct BoundedWriter {
    bytes: Vec<u8>,
    maximum: usize,
    overflowed: bool,
}

impl BoundedWriter {
    fn new(maximum: usize, initial_capacity: usize) -> Self {
        Self {
            bytes: Vec::with_capacity(maximum.min(initial_capacity)),
            maximum,
            overflowed: false,
        }
    }
}

impl std::io::Write for BoundedWriter {
    fn write(&mut self, buffer: &[u8]) -> std::io::Result<usize> {
        let Some(next_len) = self.bytes.len().checked_add(buffer.len()) else {
            self.overflowed = true;
            return Err(std::io::Error::other("persistence size overflow"));
        };
        if next_len > self.maximum {
            self.overflowed = true;
            return Err(std::io::Error::other("persistence size limit exceeded"));
        }
        self.bytes.extend_from_slice(buffer);
        Ok(buffer.len())
    }

    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}
