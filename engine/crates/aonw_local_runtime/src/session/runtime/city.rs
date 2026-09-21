use super::LocalRuntime;
use crate::command_dispatch::{
    dispatch_found_city, dispatch_production, dispatch_select_city_expansion_hex,
    dispatch_toggle_worked_hex,
};
use crate::{
    CommandResult, FoundCityRequest, ProductionCommandRequest, RuntimeError,
    SelectCityExpansionHexRequest, ToggleWorkedHexRequest,
};

impl LocalRuntime {
    /// Schedules a validated city-founding job.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn found_city(
        &mut self,
        command: &FoundCityRequest,
    ) -> Result<CommandResult, RuntimeError> {
        let result = {
            let session = self.session_mut()?;
            dispatch_found_city(session, command)
        };
        self.complete_dispatch(result)
    }

    /// Toggles one manually worked city coordinate.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn toggle_worked_hex(
        &mut self,
        command: &ToggleWorkedHexRequest,
    ) -> Result<CommandResult, RuntimeError> {
        let result = {
            let session = self.session_mut()?;
            dispatch_toggle_worked_hex(session, command)
        };
        self.complete_dispatch(result)
    }

    /// Selects one current territory-expansion candidate.
    ///
    /// # Errors
    ///
    /// Returns an internal transition or session error.
    pub fn select_city_expansion_hex(
        &mut self,
        command: &SelectCityExpansionHexRequest,
    ) -> Result<CommandResult, RuntimeError> {
        let result = {
            let session = self.session_mut()?;
            dispatch_select_city_expansion_hex(session, command)
        };
        self.complete_dispatch(result)
    }

    /// Executes one current city-production or specialization command.
    ///
    /// # Errors
    ///
    /// Returns a session or internal error; see [`Self`] for command acceptance semantics.
    pub fn production(
        &mut self,
        command: &ProductionCommandRequest,
    ) -> Result<CommandResult, RuntimeError> {
        let result = {
            let session = self.session_mut()?;
            dispatch_production(session, command)
        };
        self.complete_dispatch(result)
    }
}
