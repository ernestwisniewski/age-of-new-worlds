//! Strict inventory fields shared by snapshots and patches.

use aonw_contracts::client::{PlayerEconomyViewDto, StrategicResourceInventoryDto};

fn inventory() -> serde_json::Value {
    let fixture: serde_json::Value = serde_json::from_str(include_str!(
        "../../../fixtures/client_protocol/command_result_response.json"
    ))
    .unwrap();
    fixture["outcome"]["response"]["result"]["viewPatch"]["economy"]["strategicResourceInventory"]
        .clone()
}

#[test]
fn inventory_requires_seven_rows_and_every_summary_field() {
    let valid = inventory();
    let parsed: StrategicResourceInventoryDto = serde_json::from_value(valid.clone()).unwrap();
    assert_eq!(parsed.balances.len(), 7);
    assert_eq!(parsed.available_type_count, 1);
    assert_eq!(serde_json::to_value(parsed).unwrap(), valid);
    for key in valid.as_object().unwrap().keys() {
        let mut invalid = valid.clone();
        invalid.as_object_mut().unwrap().remove(key);
        assert!(
            serde_json::from_value::<StrategicResourceInventoryDto>(invalid).is_err(),
            "missing {key}"
        );
    }
    let mut short = valid.clone();
    short["balances"].as_array_mut().unwrap().pop();
    assert!(serde_json::from_value::<StrategicResourceInventoryDto>(short).is_err());
    let mut unknown = valid;
    unknown["extra"] = true.into();
    assert!(serde_json::from_value::<StrategicResourceInventoryDto>(unknown).is_err());
}

#[test]
fn inventory_requires_balance_fields_and_explicit_nullable_source_fields() {
    let valid = inventory();
    for (list, index) in [("balances", 0), ("deposits", 0)] {
        for key in valid[list][index].as_object().unwrap().keys() {
            let mut invalid = valid.clone();
            invalid[list][index].as_object_mut().unwrap().remove(key);
            assert!(
                serde_json::from_value::<StrategicResourceInventoryDto>(invalid).is_err(),
                "missing {key}"
            );
        }
    }
    let mut unimproved = valid;
    unimproved["deposits"][0]["improvement"] = serde_json::Value::Null;
    unimproved["deposits"][0]["amountPerTurn"] = serde_json::Value::Null;
    let result: StrategicResourceInventoryDto = serde_json::from_value(unimproved).unwrap();
    assert!(result.deposits[0].improvement.is_none());
    assert!(result.deposits[0].amount_per_turn.is_none());
}

#[test]
fn economy_rejects_the_previous_shape_without_inventory() {
    let fixture: serde_json::Value = serde_json::from_str(include_str!(
        "../../../fixtures/client_protocol/command_result_response.json"
    ))
    .unwrap();
    let mut economy = fixture["outcome"]["response"]["result"]["viewPatch"]["economy"].clone();
    assert!(serde_json::from_value::<PlayerEconomyViewDto>(economy.clone()).is_ok());
    economy
        .as_object_mut()
        .unwrap()
        .remove("strategicResourceInventory");
    assert!(serde_json::from_value::<PlayerEconomyViewDto>(economy).is_err());
}

#[test]
fn deployed_unit_upkeep_requires_a_complete_forecast_when_present() {
    type Balance = aonw_contracts::client::StrategicResourceBalanceDto;
    let mut row = inventory()["balances"]
        .as_array()
        .unwrap()
        .iter()
        .find(|row| row["resource"] == "oil")
        .unwrap()
        .clone();
    assert!(row.get("unitUpkeep").is_none());
    let forecast = serde_json::json!({"perTurn": 1, "shortfall": 0, "turnsCovered": null});
    row["unitUpkeep"] = forecast.clone();
    row["netPerTurn"] = serde_json::json!(0);
    let parsed = serde_json::from_value::<Balance>(row.clone()).unwrap();
    assert_eq!(serde_json::to_value(parsed).unwrap(), row);
    for field in ["perTurn", "shortfall", "turnsCovered"] {
        let mut invalid = row.clone();
        invalid["unitUpkeep"].as_object_mut().unwrap().remove(field);
        assert!(serde_json::from_value::<Balance>(invalid).is_err());
    }
    row["unitUpkeep"]["owner"] = serde_json::json!("rival");
    assert!(serde_json::from_value::<Balance>(row.clone()).is_err());
    row["unitUpkeep"] = serde_json::Value::Null;
    assert!(serde_json::from_value::<Balance>(row).is_err());
}

#[test]
fn current_movement_penalty_is_optional_and_independent_of_the_forecast() {
    use aonw_contracts::client::StrategicResourceUpkeepDto;

    let pending = serde_json::json!({"perTurn": 1, "shortfall": 1, "turnsCovered": 0});
    let clear: StrategicResourceUpkeepDto = serde_json::from_value(pending.clone()).unwrap();
    assert_eq!(clear.movement_penalty_units, None);
    assert_eq!(serde_json::to_value(clear).unwrap(), pending);

    let mut current = serde_json::json!({
        "perTurn": 1, "shortfall": 0, "turnsCovered": null, "movementPenaltyUnits": 2
    });
    let restricted: StrategicResourceUpkeepDto = serde_json::from_value(current.clone()).unwrap();
    assert_eq!(restricted.movement_penalty_units, Some(2));
    assert_eq!(serde_json::to_value(restricted).unwrap(), current);
    for invalid in [
        serde_json::json!(null),
        serde_json::json!(0),
        serde_json::json!(1),
        serde_json::json!(3),
        serde_json::json!(-1),
        serde_json::json!("2"),
        serde_json::json!(2.5),
    ] {
        current["movementPenaltyUnits"] = invalid;
        assert!(serde_json::from_value::<StrategicResourceUpkeepDto>(current.clone()).is_err());
    }
}
