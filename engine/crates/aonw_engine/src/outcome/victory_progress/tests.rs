use super::{required_control_hexes, target_progress_percent};
use aonw_domain::RuleNumber;

#[test]
fn territory_uses_exact_rule_decimals_and_never_rounds_up() {
    for (percent, controlled, total, missing, reached) in [
        ("60", 0, 0, 0, 0),
        ("60", 0, 4, 3, 0),
        ("60", 2, 4, 1, 83),
        ("60", 3, 4, 0, 100),
        ("60", 54, 100, 6, 90),
        ("60", 57, 100, 3, 95),
        ("60.00000000000000001", 54, 100, 7, 89),
        ("60.00000000000000001", 57, 100, 4, 94),
        ("60.00000000000000001", 60, 100, 1, 99),
        ("60.00000000000000001", 61, 100, 0, 100),
        ("100", u32::MAX - 1, u32::MAX, 1, 99),
        ("100", u32::MAX, u32::MAX, 0, 100),
    ] {
        let threshold = RuleNumber::new(percent).unwrap();
        let required = required_control_hexes(&threshold, total);
        assert_eq!(required.saturating_sub(controlled), missing, "{percent}");
        assert_eq!(
            target_progress_percent(&threshold, controlled, total),
            reached,
            "{percent}"
        );
    }
}

#[test]
fn each_whole_progress_value_is_the_highest_fraction_met_at_settlement() {
    for rule in ["33.333333333333333333", "50", "75.25", "9.875e1"] {
        let threshold = RuleNumber::new(rule).unwrap();
        for total in [1, 7, 100, 131] {
            let required = required_control_hexes(&threshold, total);
            for controlled in 0..=total {
                let progress = target_progress_percent(&threshold, controlled, total);
                assert_eq!(
                    controlled >= required,
                    threshold.percent_requirement_met(controlled, total)
                );
                assert_eq!(progress == 100, controlled >= required);
                assert!(
                    progress == 0
                        || threshold.percent_requirement_fraction_met(controlled, total, progress)
                );
                assert!(
                    progress == 100
                        || !threshold.percent_requirement_fraction_met(
                            controlled,
                            total,
                            progress + 1
                        )
                );
            }
        }
    }
}
