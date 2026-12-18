use aonw_domain::{PlayerResearchState, TechnologyId};

use super::*;

fn option(availability: TechnologyAvailability, cost: u32, progress: i64) -> ResearchOption {
    ResearchOption::new(
        aonw_content::RulesetDefinition::standard()
            .technologies()
            .iter()
            .find(|def| def.id() == TechnologyId::Mining)
            .expect("mining"),
        availability,
        cost,
        progress,
        0,
    )
}

#[test]
fn forecast_matches_selection_and_positive_tick_completion() {
    for availability in [
        TechnologyAvailability::Available,
        TechnologyAvailability::Active,
    ] {
        for (cost, progress, science, stored) in [
            (10, 0, 3, 0),
            (10, 5, 3, 0),
            (10, 5, 3, 2),
            (10, 0, 3, 100),
            (9, 0, 2, 100),
            (10, 10, 3, 0),
            (10, 20, 3, 100),
            (1, 0, 1, 100),
        ] {
            let option = option(availability, cost, progress);
            let forecast = turns_remaining(&option, science, stored).expect("positive science");
            let active =
                (availability == TechnologyAvailability::Active).then_some(TechnologyId::Mining);
            let mut state = PlayerResearchState::try_new(
                [],
                active,
                (progress > 0).then_some((TechnologyId::Mining, progress)),
                stored,
            )
            .expect("research");
            if availability == TechnologyAvailability::Available {
                state = state
                    .try_after_selecting(TechnologyId::Mining, i64::from(cost / 2))
                    .expect("selection");
            }
            for tick in 1..=forecast.get() {
                let (next, completed) = state.try_after_science(science, cost).expect("tick");
                assert_eq!(
                    completed.is_some(),
                    tick == forecast.get(),
                    "{option:?}, stored={stored}"
                );
                state = next;
            }
        }
    }
}

#[test]
fn active_does_not_apply_stored_science_again() {
    let available = option(TechnologyAvailability::Available, 20, 2);
    let active = option(TechnologyAvailability::Active, 20, 2);
    assert_eq!(
        turns_remaining(&available, 3, 100).map(NonZeroU32::get),
        Some(3)
    );
    assert_eq!(
        turns_remaining(&active, 3, 100).map(NonZeroU32::get),
        Some(6)
    );
}

#[test]
fn zero_science_or_unselectable_options_have_no_forecast() {
    for availability in [
        TechnologyAvailability::Unlocked,
        TechnologyAvailability::LockedByPrerequisites,
        TechnologyAvailability::LockedByTechnology,
    ] {
        assert_eq!(turns_remaining(&option(availability, 10, 0), 3, 100), None);
    }
    for availability in [
        TechnologyAvailability::Available,
        TechnologyAvailability::Active,
    ] {
        for progress in [0, 10, 20] {
            assert_eq!(
                turns_remaining(&option(availability, 10, progress), 0, 100),
                None
            );
        }
    }
}

#[test]
fn estimates_stay_positive_and_within_u32_at_extreme_inputs() {
    let available = TechnologyAvailability::Available;
    for (cost, progress, science, stored, expected) in [
        (u32::MAX, i64::MIN, 1, 0, Some(u32::MAX)),
        (10, i64::MAX, 1, i64::MAX, Some(1)),
        (10, 0, i64::MAX, 0, Some(1)),
        (10, 0, i64::MIN, 0, None),
        (10, 0, 3, i64::MIN, Some(4)),
        (0, 0, 1, 0, None),
    ] {
        assert_eq!(
            turns_remaining(&option(available, cost, progress), science, stored)
                .map(NonZeroU32::get),
            expected
        );
    }
}
