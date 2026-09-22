use super::{client_request, production_support, report_with_setup, signature_bytes};
use aonw_contracts::client::{ClientQueryDto, ClientRequestBodyDto};
use aonw_local_runtime::ClientProtocol;
pub(super) fn benchmark(unit_count: usize) {
    for cached in [false, true] {
        let mut base = production_support::opened(unit_count, None);
        let request = client_request(ClientRequestBodyDto::Query {
            query: ClientQueryDto::EmpireOverview {
                expected_revision: 0,
            },
        });
        let response = ClientProtocol::dispatch_json(&mut base, &request);
        let value: serde_json::Value = serde_json::from_str(&response).expect("empire overview");
        let result = &value["outcome"]["response"]["result"];
        assert_eq!(result["type"], "empireOverview");
        assert_eq!(result["statistics"]["units"], unit_count);
        assert_eq!(result["statistics"]["cities"], 1);
        if !cached {
            base = production_support::opened(unit_count, None);
        }
        let suffix = if cached { "_cached" } else { "" };
        report_with_setup(
            &format!("client_json_empire_overview{suffix}"),
            unit_count,
            || base.clone(),
            |mut runtime| {
                let response = ClientProtocol::dispatch_json(&mut runtime, &request);
                (signature_bytes(&response), response.len())
            },
        );
    }
}
