use aonw_domain::{CityId, HexCoord, UnitId};

/// Build one segment here, or follow the approved corridor to a city.
#[derive(Clone, Copy, Debug)]
pub struct BuildRoadCommand<'command> {
    expected_revision: u64,
    unit_id: &'command UnitId,
    destination: Option<&'command CityId>,
    bypass: Option<HexCoord>,
    pub(crate) report_stop: bool,
    repair: Option<HexCoord>,
}

impl<'command> BuildRoadCommand<'command> {
    /// Build only at the worker's current position.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'command UnitId) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: None,
            bypass: None,
            report_stop: false,
            repair: None,
        }
    }

    /// Build along the worker option for this city at the given revision.
    #[must_use]
    pub const fn to_city(
        expected_revision: u64,
        unit_id: &'command UnitId,
        destination: &'command CityId,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: Some(destination),
            bypass: None,
            report_stop: false,
            repair: None,
        }
    }

    /// Confirm a proposed supply bypass by dispatch city and last build site.
    #[must_use]
    pub const fn bypass(
        expected_revision: u64,
        unit_id: &'command UnitId,
        destination: &'command CityId,
        bypass: HexCoord,
    ) -> Self {
        Self {
            expected_revision,
            unit_id,
            destination: Some(destination),
            bypass: Some(bypass),
            report_stop: false,
            repair: None,
        }
    }

    /// Confirm the safe repair route offered for the damaged segment.
    #[must_use]
    pub const fn repair(
        expected_revision: u64,
        unit_id: &'command UnitId,
        endpoint: HexCoord,
    ) -> Self {
        Self {
            repair: Some(endpoint),
            ..Self::new(expected_revision, unit_id)
        }
    }

    /// The damaged segment of an approved repair order.
    #[must_use]
    pub const fn repair_target(self) -> Option<HexCoord> {
        self.repair
    }

    /// Request a private notice if the approved bypass is interrupted.
    #[must_use]
    pub const fn with_stop_report(mut self) -> Self {
        self.report_stop = true;
        self
    }

    /// The terminal build site for an explicit bypass only.
    #[must_use]
    pub const fn bypass_target(self) -> Option<HexCoord> {
        self.bypass
    }

    /// Return the target city, if planning multiple segments.
    #[must_use]
    pub const fn destination(self) -> Option<&'command CityId> {
        self.destination
    }

    pub(crate) const fn expected_revision(self) -> u64 {
        self.expected_revision
    }
    pub(crate) const fn unit_id(self) -> &'command UnitId {
        self.unit_id
    }
}

/// Approves one site from the worker's revision-bound repair options.
#[derive(Clone, Copy, Debug)]
pub struct PlanImprovementRepairCommand<'command> {
    pub(crate) expected_revision: u64,
    pub(crate) unit_id: &'command UnitId,
    pub(crate) target: HexCoord,
}

impl<'command> PlanImprovementRepairCommand<'command> {
    /// Confirm only the endpoint. The engine reconstructs the approved route.
    #[must_use]
    pub const fn new(expected_revision: u64, unit_id: &'command UnitId, target: HexCoord) -> Self {
        Self {
            expected_revision,
            unit_id,
            target,
        }
    }
}
