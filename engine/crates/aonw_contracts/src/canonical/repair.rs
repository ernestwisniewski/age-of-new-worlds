use std::collections::BTreeSet;

use serde::{Deserialize, Deserializer, de::Error};

use super::{CoordinateDto, FieldImprovementKindDto};

pub(crate) fn valid_path(path: &[CoordinateDto]) -> bool {
    valid_tiles(path, &[]) && path.windows(2).all(|pair| neighbors(pair[0], pair[1]))
}

pub(crate) fn valid_tiles(a: &[CoordinateDto], b: &[CoordinateDto]) -> bool {
    let mut seen = BTreeSet::new();
    a.len() + b.len() <= 1200
        && a.iter()
            .chain(b)
            .all(|hex| hex.col >= 0 && hex.row >= 0 && seen.insert((hex.col, hex.row)))
}

pub(crate) fn neighbors(a: CoordinateDto, b: CoordinateDto) -> bool {
    let dq = i64::from(a.col) - i64::from(b.col);
    let dr = i64::from(a.row - a.col / 2) - i64::from(b.row - b.col / 2);
    dq.abs() + dr.abs() + (dq + dr).abs() == 2
}

pub(crate) fn repair_path<'de, D: serde::Deserializer<'de>>(
    input: D,
) -> Result<Vec<CoordinateDto>, D::Error> {
    #[derive(Deserialize)]
    #[serde(transparent)]
    struct Site(#[serde(deserialize_with = "CoordinateDto::read_road_site")] CoordinateDto);

    let path: Vec<_> = Vec::<Site>::deserialize(input)?
        .into_iter()
        .map(|site| site.0)
        .collect();
    if path.is_empty() || !valid_path(&path) {
        return Err(serde::de::Error::custom("invalid repair route"));
    }
    Ok(path)
}

type RepairJob = (
    CoordinateDto,
    Vec<CoordinateDto>,
    u32,
    u32,
    FieldImprovementKindDto,
);

/// Save files and private projections retain the same route after the first move.
pub(crate) fn read_job<'de, D: Deserializer<'de>>(input: D) -> Result<RepairJob, D::Error> {
    #[derive(Deserialize)]
    #[serde(rename_all = "camelCase", deny_unknown_fields)]
    struct Job {
        #[serde(deserialize_with = "CoordinateDto::read_road_site")]
        target: CoordinateDto,
        #[serde(deserialize_with = "repair_path")]
        path: Vec<CoordinateDto>,
        remaining_turns: u32,
        total_turns: u32,
        improvement: FieldImprovementKindDto,
    }

    let Job {
        target,
        path,
        remaining_turns,
        total_turns,
        improvement,
    } = Job::deserialize(input)?;
    if path.first() != Some(&target)
        || usize::try_from(remaining_turns) != Ok(path.len())
        || remaining_turns > total_turns
        || total_turns >= 1200
        || !improvement.can_be_pillaged()
    {
        return Err(D::Error::custom("invalid field repair job"));
    }
    Ok((target, path, remaining_turns, total_turns, improvement))
}
