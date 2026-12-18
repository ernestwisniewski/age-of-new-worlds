//! Verify the complete public city health table shipped with the Dart SDK.

use aonw_content::RulesetDefinition;

const SDK_CITY_HEALTH: &str =
    include_str!("../../../../packages/aonw_engine_client/lib/src/protocol_city_health.dart");

#[test]
fn sdk_city_base_hit_points_match_the_public_ruleset() {
    // Use only authored combat balance. Stored artifacts are private game state.
    let ruleset = RulesetDefinition::standard();
    let hash = ruleset.content_hash().expect("standard ruleset hash");
    let base = ruleset.combat().city().hit_points();
    assert!(base > 0);

    // Check the entire table so stale or unverified hashes cannot survive an update.
    let (entries, _) = SDK_CITY_HEALTH
        .split_once("const _cityBaseHitPoints = <String, int>{")
        .and_then(|(_, table)| table.split_once("};"))
        .expect("SDK city base hit points table");
    assert_eq!(entries.trim(), format!("'{hash}': {base},"));
}
