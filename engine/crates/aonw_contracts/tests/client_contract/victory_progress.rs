use aonw_contracts::client::PlayerVictoryViewDto;
use serde_json::{Value, json};

#[test]
fn victory_carries_measurements_without_hud_choices() {
    let dto = super::victory();
    let value = serde_json::to_value(&dto).unwrap();
    assert_eq!(value["domination"][0]["missingControlHexes"], 3);
    assert_eq!(value["domination"][0]["targetProgressPercent"], 50);
    assert_eq!(value["mapObjectives"][0]["status"], "holding");
    assert_eq!(
        serde_json::from_value::<PlayerVictoryViewDto>(value.clone()).unwrap(),
        dto
    );
    for obsolete in ["guidance", "status"] {
        assert!(value.get(obsolete).is_none());
        let mut extra = value.clone();
        extra[obsolete] = json!({});
        assert!(serde_json::from_value::<PlayerVictoryViewDto>(extra).is_err());
    }
}

#[test]
fn domination_counts_are_required_unsigned_integers() {
    let value = serde_json::to_value(super::victory()).unwrap();
    let mut excessive = value.clone();
    excessive["domination"][0]["targetProgressPercent"] = json!(101);
    assert!(serde_json::from_value::<PlayerVictoryViewDto>(excessive).is_err());
    for field in ["missingControlHexes", "targetProgressPercent"] {
        let mut missing = value.clone();
        missing["domination"][0]
            .as_object_mut()
            .unwrap()
            .remove(field);
        assert!(serde_json::from_value::<PlayerVictoryViewDto>(missing).is_err());
        for invalid in [Value::Null, json!(-1), json!(1.5), json!(true)] {
            let mut changed = value.clone();
            changed["domination"][0][field] = invalid;
            assert!(serde_json::from_value::<PlayerVictoryViewDto>(changed).is_err());
        }
    }
}
