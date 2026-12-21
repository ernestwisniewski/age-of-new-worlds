use aonw_domain::WorldArtifactType;
use aonw_local_runtime::{PlayerArtifactLocationView as Location, PlayerViewSnapshot};

pub(crate) fn seeking(snapshot: &PlayerViewSnapshot) -> bool {
    let victory = snapshot.victory();
    victory.cultural_enabled()
        && victory.own_cultural().unique_stored_artifacts() < victory.cultural_required_artifacts()
}

fn claimed(snapshot: &PlayerViewSnapshot, location: &Location) -> bool {
    match location {
        Location::Stored(id) => snapshot.cities().iter().any(|city| {
            city.id() == id && city.owner_player_id() == snapshot.recipient_player_id()
        }),
        Location::Carried(id) | Location::Excavation { unit_id: id, .. } => snapshot
            .units()
            .iter()
            .any(|unit| unit.id() == id && unit.owned_details().is_some()),
        Location::Map(_) => false,
    }
}

// Another civilization's collection never counts toward our own objective.
pub(crate) fn useful(snapshot: &PlayerViewSnapshot, kind: WorldArtifactType) -> bool {
    !seeking(snapshot)
        || !snapshot.artifacts().iter().any(|artifact| {
            artifact.artifact_type() == kind && claimed(snapshot, artifact.location())
        })
}

// Each city has one slot. Expand one city at a time for a known shortage,
// without racing to the victory threshold on an unexplored map.
pub(super) fn needs_store(snapshot: &PlayerViewSnapshot, cities: u32) -> bool {
    if !seeking(snapshot) || cities == 0 {
        return false;
    }
    let committed = super::count(
        snapshot
            .artifacts()
            .iter()
            .filter(|artifact| claimed(snapshot, artifact.location())),
    );
    committed > cities
        || (committed == cities
            && snapshot.artifacts().iter().any(|artifact| {
                matches!(artifact.location(), Location::Map(_))
                    && useful(snapshot, artifact.artifact_type())
            }))
}
