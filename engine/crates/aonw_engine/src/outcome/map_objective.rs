use aonw_domain::{FogVisibility, GameState, HexCoord, PlayerId, Unit};

use crate::EngineContext;

/// Current control and settlement progress disclosed for an authored objective.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MapObjectiveStatus {
    /// Current control is hidden by fog, including whether the site is contested.
    Unknown,
    /// No city or unit currently controls the site.
    Neutral,
    /// More than one participant occupies or controls the site.
    Contested,
    /// One participant controls the site but has not secured its reward.
    Holding,
    /// The current controller has satisfied the consecutive settlement threshold.
    Completed,
}

pub(crate) enum ObjectiveControl<'a> {
    Neutral,
    Contested,
    Controlled(&'a PlayerId),
}

/// Shared with settlement, including units after their turn-phase updates.
pub(crate) fn objective_control<'a>(
    state: &'a GameState,
    units: &'a [Unit],
    coordinate: HexCoord,
) -> ObjectiveControl<'a> {
    let cities = state
        .cities()
        .iter()
        .filter(|city| city.controls(coordinate))
        .map(aonw_domain::City::owner_player_id);
    let units = units
        .iter()
        .filter(|unit| unit.position() == coordinate)
        .map(Unit::owner_player_id);
    let mut participants = cities.chain(units);
    let Some(first) = participants.next() else {
        return ObjectiveControl::Neutral;
    };
    if participants.any(|participant| participant != first) {
        ObjectiveControl::Contested
    } else {
        ObjectiveControl::Controlled(first)
    }
}

/// Recipient-safe current controller and settled hold count for one objective.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct MapObjectiveProgress {
    objective_id: Box<str>,
    status: MapObjectiveStatus,
    controller_player_id: Option<PlayerId>,
    hold_turns: u32,
}

impl MapObjectiveProgress {
    /// Returns the immutable authored objective identifier.
    #[must_use]
    pub const fn objective_id(&self) -> &str {
        &self.objective_id
    }

    /// Returns current control and completion without exposing hidden occupancy.
    #[must_use]
    pub const fn status(&self) -> MapObjectiveStatus {
        self.status
    }

    /// Returns the current sole controller only when the site is visible.
    #[must_use]
    pub const fn controller_player_id(&self) -> Option<&PlayerId> {
        self.controller_player_id.as_ref()
    }

    /// Returns settled consecutive holds for the current controller, or zero.
    #[must_use]
    pub const fn hold_turns(&self) -> u32 {
        self.hold_turns
    }
}

pub(super) fn map_objective_progress(
    state: &GameState,
    context: EngineContext<'_>,
) -> Box<[MapObjectiveProgress]> {
    context
        .map()
        .objectives()
        .iter()
        .map(|objective| {
            let mut result = MapObjectiveProgress {
                objective_id: objective.id().into(),
                status: MapObjectiveStatus::Unknown,
                controller_player_id: None,
                hold_turns: 0,
            };
            if state
                .fog_of_war()
                .visibility(context.actor_player_id(), objective.coordinate())
                != FogVisibility::Visible
            {
                return result;
            }
            result.status = match objective_control(state, state.units(), objective.coordinate()) {
                ObjectiveControl::Neutral => MapObjectiveStatus::Neutral,
                ObjectiveControl::Contested => MapObjectiveStatus::Contested,
                ObjectiveControl::Controlled(controller) => {
                    result.controller_player_id = Some(controller.clone());
                    result.hold_turns = state
                        .objectives()
                        .map_objective_hold_states()
                        .iter()
                        .find(|hold| {
                            hold.objective_id() == objective.id() && hold.player_id() == controller
                        })
                        .map_or(0, aonw_domain::MapObjectiveHoldState::hold_turns);
                    if result.hold_turns >= objective.required_hold_turns() {
                        MapObjectiveStatus::Completed
                    } else {
                        MapObjectiveStatus::Holding
                    }
                }
            };
            result
        })
        .collect::<Vec<_>>()
        .into_boxed_slice()
}
