//! Decode the same exclusive road selectors in local, replay and server hosts.

use aonw_contracts::CoordinateDto;
use aonw_domain::{CityId, HexCoord, UnitId};
use aonw_engine::BuildRoadCommand;

/// A multi-hex road order. Absence means construction on the current tile.
#[derive(Clone, Debug)]
pub enum RoadDestination {
    /// Build a corridor toward this city.
    City(CityId),
    /// Restore the supply line of a city via a new segment.
    Bypass {
        /// Supplying city.
        city: CityId,
        /// Last approved construction site.
        site: HexCoord,
        /// Whether interruptions are reported for this order.
        report_stop: bool,
    },
    /// Reach and repair an owned damaged segment.
    Repair(HexCoord),
}

impl RoadDestination {
    /// Validate selectors even when a host passes a typed DTO directly.
    ///
    /// # Errors
    ///
    /// Rejects inconsistent selectors and negative coordinates.
    pub fn decode(
        city: Option<CityId>,
        bypass: Option<CoordinateDto>,
        report_stop: bool,
        repair: Option<CoordinateDto>,
    ) -> Result<Option<Self>, &'static str> {
        fn coordinate(site: CoordinateDto) -> Result<HexCoord, &'static str> {
            if site.col < 0 || site.row < 0 {
                return Err("negative road coordinate");
            }
            Ok(HexCoord::new(site.col, site.row))
        }
        match (city, bypass, report_stop, repair) {
            (None, None, false, None) => Ok(None),
            (Some(city), None, false, None) => Ok(Some(Self::City(city))),
            (Some(city), Some(site), _, None) => Ok(Some(Self::Bypass {
                city,
                site: coordinate(site)?,
                report_stop,
            })),
            (None, None, false, Some(site)) => Ok(Some(Self::Repair(coordinate(site)?))),
            _ => Err("invalid road order selectors"),
        }
    }

    /// Construct the authoritative order from an optional selector.
    #[must_use]
    pub fn command<'a>(
        destination: Option<&'a Self>,
        revision: u64,
        unit: &'a UnitId,
    ) -> BuildRoadCommand<'a> {
        match destination {
            Some(Self::City(city)) => BuildRoadCommand::to_city(revision, unit, city),
            Some(Self::Bypass {
                city,
                site,
                report_stop,
            }) => {
                let order = BuildRoadCommand::bypass(revision, unit, city, *site);
                if *report_stop {
                    order.with_stop_report()
                } else {
                    order
                }
            }
            Some(Self::Repair(site)) => BuildRoadCommand::repair(revision, unit, *site),
            None => BuildRoadCommand::new(revision, unit),
        }
    }
}
