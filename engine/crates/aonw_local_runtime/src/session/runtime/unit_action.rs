use crate::command_dispatch::{RuntimeUnitActionKind, dispatch_unit_action};
use crate::{CommandResult, RuntimeError, UnitActionRequest};

use super::LocalRuntime;

impl LocalRuntime {
    /// Clears cancellable orders owned by one controlled unit.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn cancel_unit_action(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::Cancel)
    }

    /// Consumes one controlled unit's movement for the current turn.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn skip_unit_turn(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::Skip)
    }

    /// Fortifies one idle controlled unit.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn fortify_unit(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::Fortify)
    }

    /// Pillages the hostile road beneath one controlled combat unit.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn pillage_road(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::PillageRoad)
    }

    /// Restores the owned road beneath one controlled worker.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn repair_road(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::RepairRoad)
    }

    /// Pillages the hostile improvement beneath one controlled combat unit.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn pillage_improvement(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::PillageImprovement)
    }

    /// Restores the owned improvement beneath one controlled worker.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn repair_improvement(
        &mut self,
        command: &UnitActionRequest,
    ) -> Result<CommandResult, RuntimeError> {
        self.dispatch_unit_action(command, RuntimeUnitActionKind::RepairImprovement)
    }

    fn dispatch_unit_action(
        &mut self,
        command: &UnitActionRequest,
        kind: RuntimeUnitActionKind,
    ) -> Result<CommandResult, RuntimeError> {
        let result = {
            let session = self.session_mut()?;
            dispatch_unit_action(session, command, kind)
        };
        self.complete_dispatch(result)
    }
}
