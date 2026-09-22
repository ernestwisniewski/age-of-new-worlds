use super::{client_request, map, report_with_setup, signature_bytes, turn_support};
use aonw_content::RulesetDefinition;
use aonw_contracts::client::{ClientQueryDto, ClientRequestBodyDto};
use aonw_local_runtime::ClientProtocol;

pub(super) fn benchmark() {
    for count in [0, 128, 4096] {
        for cached in [false, true] {
            let (mut base, _, second) = turn_support::opened_history_runtime(
                map(),
                RulesetDefinition::standard().clone(),
                count,
            );
            let request = client_request(ClientRequestBodyDto::Query {
                query: ClientQueryDto::DiplomacyHistory {
                    expected_revision: 0,
                    counterpart_player_id: second.as_str().into(),
                    before_ordinal: None,
                },
            });
            let response = ClientProtocol::dispatch_json(&mut base, &request);
            let value: serde_json::Value = serde_json::from_str(&response).unwrap();
            let result = &value["outcome"]["response"]["result"];
            assert_eq!(result["type"], "diplomacyHistory");
            assert_eq!(result["points"].as_array().unwrap().len(), count.min(128));
            assert_eq!(
                result["earlierCursor"],
                if count > 128 {
                    serde_json::json!(count - 128)
                } else {
                    serde_json::Value::Null
                }
            );
            if !cached {
                base = turn_support::opened_history_runtime(
                    map(),
                    RulesetDefinition::standard().clone(),
                    count,
                )
                .0;
            }
            let suffix = if cached { "_cached" } else { "" };
            report_with_setup(
                &format!("client_json_diplomacy_history_{count}{suffix}"),
                1,
                || base.clone(),
                |mut runtime| {
                    let response = ClientProtocol::dispatch_json(&mut runtime, &request);
                    (signature_bytes(&response), response.len())
                },
            );
        }
    }
}
