use std::collections::BTreeMap;

use serde_json::Value;

// Every replay segment starts with a complete roster. A simultaneous turn
// can resolve another player's capture or recruitment on the last submission.
pub(super) struct Roster<'a> {
    cities: BTreeMap<&'a str, &'a str>,
    units: BTreeMap<&'a str, (&'a str, bool)>,
}

impl<'a> Roster<'a> {
    pub(super) fn new(initial: &'a Value) -> Self {
        let cities = initial["cities"]
            .as_array()
            .expect("cities")
            .iter()
            .map(|city| {
                (
                    city["id"].as_str().expect("city"),
                    city["ownerPlayerId"].as_str().expect("owner"),
                )
            })
            .collect();
        let units = initial["units"]
            .as_array()
            .expect("units")
            .iter()
            .map(|unit| {
                let owner = unit["ownerPlayerId"].as_str().expect("owner");
                (
                    unit["id"].as_str().expect("unit"),
                    (owner, unit["kind"] == "settler"),
                )
            })
            .collect();
        Self { cities, units }
    }

    pub(super) fn update(&mut self, event: &'a Value) {
        match event["type"].as_str() {
            Some("cityFounded") => {
                let city = event["cityId"].as_str().expect("city");
                let owner = event["ownerPlayerId"].as_str().expect("owner");
                self.cities.insert(city, owner);
            }
            Some("cityCaptured") => {
                let city = event["target"]["cityId"].as_str().expect("city");
                let attacker = event["attackerUnitId"].as_str().expect("attacker");
                self.cities.insert(city, self.units[attacker].0);
            }
            Some("cityDestroyed") => {
                self.cities
                    .remove(event["target"]["cityId"].as_str().expect("city"));
            }
            Some("cityProducedUnit") => {
                let city = event["cityId"].as_str().expect("city");
                let id = event["producedUnitId"].as_str().expect("recruit");
                self.units
                    .insert(id, (self.cities[city], event["unitType"] == "settler"));
            }
            Some("troopDetached") => {
                let source = event["sourceUnitId"].as_str().expect("source");
                let id = event["detachedUnitId"].as_str().expect("detachment");
                self.units
                    .insert(id, (self.units[source].0, event["troopKind"] == "settler"));
            }
            _ => {}
        }
    }

    pub(super) fn owns_settler(&self, player: &str, unit: &str) -> bool {
        self.units.get(unit) == Some(&(player, true))
    }

    pub(super) fn killed_settler(&mut self, victim: &str) -> Option<&'a str> {
        let (owner, settler) = self.units.remove(victim)?;
        settler.then_some(owner)
    }
}
