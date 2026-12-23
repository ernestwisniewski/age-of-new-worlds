use super::{activity, decode, encode, runtime_failure, success};
use crate::LocalRuntime;
use aonw_contracts::client::{ClientQueryDto, ClientResponseBodyDto, ClientResponseDto};

pub(super) fn dispatch(runtime: &mut LocalRuntime, query: ClientQueryDto) -> ClientResponseDto {
    if let Some(query) = aonw_contract_mapping::decode_activity_query(&query) {
        return activity::dispatch(runtime, query);
    }
    let participants = runtime.session_ref().map_or(&[][..], |session| {
        session.state().match_lifecycle().identity().participants()
    });
    match decode::query(query, participants) {
        Ok(query) => match runtime.query(&query) {
            Ok(result) => success(ClientResponseBodyDto::Query {
                result: encode::query_result(&result),
            }),
            Err(error) => runtime_failure(error),
        },
        Err(error) => error.into_response(),
    }
}
