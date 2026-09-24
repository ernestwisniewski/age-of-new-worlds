use aonw_contract_mapping::{ActivityQuery, activity_query_error_code};
use aonw_contracts::client::{ClientResponseBodyDto, ClientResponseDto};

use super::{failure, runtime_failure, success};
use crate::{LocalRuntime, RuntimeError};

pub(super) fn dispatch(runtime: &LocalRuntime, query: ActivityQuery) -> ClientResponseDto {
    match runtime.query_activity(query) {
        Ok(result) => success(ClientResponseBodyDto::Query { result }),
        Err(RuntimeError::ActivityHistory(error)) => failure(
            activity_query_error_code(error),
            format!("invalid activity query: {error:?}"),
        ),
        Err(error) => runtime_failure(error),
    }
}
