use aonw_contracts::client::PlayerFogViewDto;
use aonw_contracts::{InitialResourcePlacementDto, ResourceTypeDto};
use serde_json::json;

#[test]
fn snapshots_and_patches_share_the_optional_resource_list_without_the_seed() {
    let mut snapshot = super::player_snapshot();
    let mut command = super::command_result();
    let patch = command.view_patch.fog.as_mut().expect("fog patch");
    for fog in [&mut snapshot.fog, patch] {
        let legacy = serde_json::to_value(&fog).expect("fog");
        assert!(legacy.get("discoveredResources").is_none());
        assert_eq!(
            serde_json::from_value::<PlayerFogViewDto>(legacy).expect("legacy fog"),
            *fog
        );
        fog.discovered_resources.push(InitialResourcePlacementDto {
            col: 2,
            row: 4,
            resource: ResourceTypeDto::Oil,
        });
        let encoded = serde_json::to_value(&fog).expect("discovered resources");
        assert_eq!(
            encoded,
            json!({
                "enabled": true,
                "discoveredHexes": [{"col": 2, "row": 4}, {"col": 3, "row": 4}],
                "visibleHexes": [{"col": 3, "row": 4}],
                "discoveredResources": [{"col": 2, "row": 4, "resource": "oil"}]
            })
        );
        assert_eq!(
            serde_json::from_value::<PlayerFogViewDto>(encoded).expect("new fog"),
            *fog
        );
    }
}
