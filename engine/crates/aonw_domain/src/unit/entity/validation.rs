use super::{HexCoord, QueuedMovePath, UnitActivity, UnitBuildError};

pub(super) fn validate_queued_path_origin(
    position: HexCoord,
    queued_path: Option<&QueuedMovePath>,
) -> Result<(), UnitBuildError> {
    let Some(path) = queued_path else {
        return Ok(());
    };
    let actual = path
        .steps()
        .first()
        .map_or(path.target(), |step| step.coordinate());
    if actual == position {
        return Ok(());
    }
    Err(UnitBuildError::QueuedPathOriginMismatch {
        expected: position,
        actual,
    })
}

pub(super) fn validate_activity(activity: &UnitActivity) -> Result<(), UnitBuildError> {
    let worker_duration = activity
        .worker_job()
        .map(|job| (job.remaining_turns(), job.total_turns()));
    let founding_duration = activity
        .city_founding_job()
        .map(|job| (job.remaining_turns(), job.total_turns()));
    if [worker_duration, founding_duration]
        .into_iter()
        .flatten()
        .any(|(remaining, total)| total == 0 || remaining > total)
    {
        return Err(UnitBuildError::InvalidJobDuration);
    }
    Ok(())
}
