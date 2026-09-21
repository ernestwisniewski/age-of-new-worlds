use super::{EmpireCitySummary, EmpireQueryError};
use crate::EconomyQueryError;

#[test]
fn aggregate_population_overflow_is_an_error_not_a_wrapped_total() {
    let cities = [city("first", i64::MAX), city("second", 1)];
    assert_eq!(
        super::query::statistics(&[], &cities),
        Err(EmpireQueryError::Economy(
            EconomyQueryError::ArithmeticOverflow
        ))
    );
}

fn city(id: &str, population: i64) -> EmpireCitySummary {
    EmpireCitySummary {
        city_id: aonw_domain::CityId::new(id).unwrap(),
        population,
        buildings: 0,
        territory_hexes: 1,
        stored_artifacts: 0,
        producing: false,
        food: 0,
        production: 0,
        gold: 0,
        defense: 0,
        science: 0,
    }
}
