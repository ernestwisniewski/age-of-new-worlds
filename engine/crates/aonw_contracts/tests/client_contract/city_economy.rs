use aonw_contracts::client::{CLIENT_API_VERSION, ClientQueryDto, ClientResponseDto};

const FIXTURE: &str =
    include_str!("../../../../fixtures/client_protocol/city_economy_details_response.json");

#[test]
fn city_economy_fixture_round_trips_all_sources_and_nullable_fields() {
    let original: serde_json::Value = serde_json::from_str(FIXTURE).expect("fixture");
    for absent in [false, true] {
        let mut value = original.clone();
        if absent {
            value["outcome"]["response"]["result"]["details"]["project"] = serde_json::Value::Null;
            value["outcome"]["response"]["result"]["details"]["growth"]["estimatedTurns"] =
                serde_json::Value::Null;
        }
        let response: ClientResponseDto =
            serde_json::from_value(value.clone()).expect("strict fixture");
        assert_eq!(response.api_version, CLIENT_API_VERSION);
        assert_eq!(serde_json::to_value(response).expect("round trip"), value);
    }
}

#[test]
fn city_economy_evidence_rejects_missing_unknown_and_invalid_nested_fields() {
    let original: serde_json::Value = serde_json::from_str(FIXTURE).expect("fixture");
    let mut paths = Vec::new();
    object_paths(
        &original["outcome"]["response"]["result"],
        "/outcome/response/result",
        &mut paths,
    );
    for path in paths {
        let fields = original.pointer(&path).unwrap().as_object().unwrap();
        for key in fields.keys() {
            let mut changed = original.clone();
            changed
                .pointer_mut(&path)
                .unwrap()
                .as_object_mut()
                .unwrap()
                .remove(key);
            assert!(
                serde_json::from_value::<ClientResponseDto>(changed).is_err(),
                "missing {path}/{key}"
            );
        }
        let mut changed = original.clone();
        changed
            .pointer_mut(&path)
            .unwrap()
            .as_object_mut()
            .unwrap()
            .insert("foreignCitySecret".to_owned(), serde_json::json!("hidden"));
        assert!(
            serde_json::from_value::<ClientResponseDto>(changed).is_err(),
            "unknown {path}"
        );
    }
    for path in [
        "sources/0/count",
        "growth/estimatedTurns",
        "cohesion/distance",
    ] {
        for invalid in [
            serde_json::json!(-1),
            serde_json::json!(1.5),
            serde_json::json!("2"),
            serde_json::json!(true),
        ] {
            let mut changed = original.clone();
            *changed
                .pointer_mut(&format!("/outcome/response/result/details/{path}"))
                .unwrap() = invalid;
            assert!(
                serde_json::from_value::<ClientResponseDto>(changed).is_err(),
                "invalid {path}"
            );
        }
    }
    for path in ["sources/0/kind", "project/kind"] {
        let mut changed = original.clone();
        *changed
            .pointer_mut(&format!("/outcome/response/result/details/{path}"))
            .unwrap() = serde_json::json!("futureType");
        assert!(serde_json::from_value::<ClientResponseDto>(changed).is_err());
    }
}

#[test]
fn city_economy_requests_require_revision_and_city_and_reject_actor_override() {
    let value =
        serde_json::json!({"type":"cityEconomyDetails","expectedRevision":8,"cityId":"city-1"});
    let query: ClientQueryDto = serde_json::from_value(value.clone()).expect("query");
    assert_eq!(serde_json::to_value(query).expect("round trip"), value);
    for field in ["expectedRevision", "cityId"] {
        let mut missing = value.clone();
        missing.as_object_mut().unwrap().remove(field);
        assert!(serde_json::from_value::<ClientQueryDto>(missing).is_err());
    }
    let mut injected = value;
    injected["actorPlayerId"] = serde_json::json!("opponent");
    assert!(serde_json::from_value::<ClientQueryDto>(injected).is_err());
}

fn object_paths(value: &serde_json::Value, path: &str, paths: &mut Vec<String>) {
    match value {
        serde_json::Value::Object(fields) => {
            paths.push(path.to_owned());
            for (field, value) in fields {
                object_paths(value, &format!("{path}/{field}"), paths);
            }
        }
        serde_json::Value::Array(values) => {
            for (index, value) in values.iter().enumerate() {
                object_paths(value, &format!("{path}/{index}"), paths);
            }
        }
        _ => {}
    }
}

#[test]
fn forecast_preserves_signed_values_and_stability_without_a_treasury_warning() {
    use aonw_contracts::client::EconomyForecastDto;

    for (treasury, net) in [(i64::MAX, i64::MIN), (i64::MIN, i64::MAX), (30, -10)] {
        let mut forecast = super::economy().forecast;
        forecast.treasury = treasury;
        forecast.net_per_turn = net;
        let mut value = serde_json::to_value(&forecast).unwrap();
        assert_eq!(value["treasury"], treasury);
        assert_eq!(value["netPerTurn"], net);
        assert!(value["stability"]["band"].is_string());
        assert!(value.get("treasuryWarning").is_none());
        assert_eq!(
            serde_json::from_value::<EconomyForecastDto>(value.clone()).unwrap(),
            forecast
        );
        value["treasuryWarning"] = serde_json::json!("none");
        assert!(serde_json::from_value::<EconomyForecastDto>(value).is_err());
    }
}
