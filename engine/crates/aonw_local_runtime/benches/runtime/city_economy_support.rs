use aonw_contracts::client::{ClientQueryDto, ClientRequestBodyDto};
use aonw_domain::{CityProductionTarget, CityProjectType};
use aonw_local_runtime::ClientProtocol;

use super::{client_request, production_support, report_with_setup, signature_bytes};

pub(super) fn benchmark(unit_count: usize) {
    for (name, project) in [
        ("idle", None),
        ("research", Some(CityProjectType::Research)),
        ("wealth", Some(CityProjectType::Wealth)),
    ] {
        for cached in [false, true] {
            let target = project.map(CityProductionTarget::Project);
            let mut base = production_support::opened(unit_count, target);
            let request = client_request(ClientRequestBodyDto::Query {
                query: ClientQueryDto::CityEconomyDetails {
                    expected_revision: 0,
                    city_id: "capital".to_owned(),
                },
            });
            let response = ClientProtocol::dispatch_json(&mut base, &request);
            let value: serde_json::Value = serde_json::from_str(&response).expect("city economy");
            let result = &value["outcome"]["response"]["result"];
            assert_eq!(result["type"], "cityEconomyDetails");
            assert_eq!(
                result["details"]["sources"]
                    .as_array()
                    .expect("sources")
                    .len(),
                15
            );
            assert_eq!(result["details"]["project"].is_null(), project.is_none());
            if !cached {
                base = production_support::opened(unit_count, target);
            }
            let suffix = if cached { "_cached" } else { "" };
            report_with_setup(
                &format!("client_json_city_economy_{name}{suffix}"),
                unit_count,
                || base.clone(),
                |mut runtime| {
                    let response = ClientProtocol::dispatch_json(&mut runtime, &request);
                    (signature_bytes(&response), response.len())
                },
            );
        }
    }
}
