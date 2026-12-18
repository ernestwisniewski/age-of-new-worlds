//! Strict wire shape for read-only city founding previews.
use aonw_contracts::client::ClientQueryDto;
use serde_json::json;

#[test]
fn restoring_a_draft_is_distinct_from_an_explicit_empty_selection() {
    let initial = json!({
        "type": "cityFoundingOptions", "expectedRevision": 7, "founderUnitId": "settler"
    });
    let mut query = initial.clone();
    let restore: ClientQueryDto = serde_json::from_value(initial.clone()).unwrap();
    assert_eq!(serde_json::to_value(&restore).unwrap(), initial);
    query["draft"] = json!(null);
    assert_eq!(
        serde_json::from_value::<ClientQueryDto>(query.clone()).unwrap(),
        restore
    );

    for toggle in [json!(null), json!({"col": 2, "row": 1})] {
        query["draft"] = json!({"selectedControlledHexes": [], "toggle": toggle});
        let preview: ClientQueryDto = serde_json::from_value(query.clone()).unwrap();
        assert_ne!(preview, restore);
        assert_eq!(serde_json::to_value(preview).unwrap(), query);
    }

    for invalid in [
        json!({"selectedControlledHexes": []}),
        json!({"toggle": null}),
        json!({"selectedControlledHexes": null, "toggle": null}),
        json!({"selectedControlledHexes": [{"col": 1}], "toggle": null}),
        json!({"selectedControlledHexes": [], "toggle": true}),
        json!({"selectedControlledHexes": [], "toggle": null, "canConfirm": true}),
    ] {
        query["draft"] = invalid;
        assert!(
            serde_json::from_value::<ClientQueryDto>(query.clone()).is_err(),
            "{query}"
        );
    }
}
