//! Follow the original owner's third foundation through the next ten turns.
use serde_json::{Value, json};

use super::DuelEvents;

#[derive(Default)]
pub(super) struct City {
    id: String,
    founded: u64,
    attacked: Option<u64>,
    captured: Option<u64>,
    destroyed: Option<u64>,
    claims: u32,
    other_attack: Option<(u64, String)>,
    other_loss: Option<(u64, String)>,
}

impl DuelEvents {
    pub(super) fn track_third_city(&mut self, owner: &str, city: &str, turn: u64) {
        self.consolidation
            .entry(owner.to_owned())
            .or_insert_with(|| City {
                id: city.to_owned(),
                founded: turn,
                ..City::default()
            });
    }

    pub(super) fn observe_city(&mut self, event: &Value, turn: u64) {
        let Some(kind) = event["type"].as_str() else {
            return;
        };
        let target = match kind {
            "cityClaimedHex" => &event["cityId"],
            "cityAttacked" | "cityCaptured" | "cityDestroyed" => &event["target"]["cityId"],
            _ => return,
        };
        // Ownership must come from the roster before applying the event.
        let target = target.as_str().expect("city");
        let Some(city) = self
            .roster
            .city_owner(target)
            .and_then(|owner| self.consolidation.get_mut(owner))
        else {
            return;
        };
        if !(city.founded..=city.founded + 10).contains(&turn) {
            return;
        }
        // Keep watching the rest of the empire throughout the ten turns.
        if target != city.id {
            let slot = match kind {
                "cityAttacked" => &mut city.other_attack,
                "cityCaptured" | "cityDestroyed" => &mut city.other_loss,
                _ => return,
            };
            slot.get_or_insert_with(|| (turn, target.to_owned()));
            return;
        }
        // A recapture or a new city with the same id cannot reopen the window.
        if city.captured.is_some() || city.destroyed.is_some() {
            return;
        }
        match kind {
            "cityClaimedHex" => city.claims += 1,
            "cityAttacked" => {
                city.attacked.get_or_insert(turn);
            }
            "cityCaptured" => city.captured = Some(turn),
            "cityDestroyed" => city.destroyed = Some(turn),
            _ => unreachable!("third city event"),
        }
    }

    pub(in super::super) fn consolidation(&self, owner: &str) -> Value {
        self.consolidation.get(owner).map_or(Value::Null, |city| {
            json!({
                "city": city.id, "founded": city.founded, "claims": city.claims,
                "firstAttack": city.attacked, "firstCapture": city.captured,
                "destroyed": city.destroyed,
                "firstOtherAttack": city.other_attack.as_ref().map(|(turn,_)|turn),
                "otherAttackCity": city.other_attack.as_ref().map(|(_,id)|id),
                "firstOtherLoss": city.other_loss.as_ref().map(|(turn,_)|turn),
                "otherLossCity": city.other_loss.as_ref().map(|(_,id)|id),
            })
        })
    }
}

#[cfg(test)]
mod tests {
    use super::super::{first_round, produce, settle, window};
    use super::*;

    fn found(city: &str) -> Value {
        json!({"type":"cityFounded","cityId":city,"ownerPlayerId":"a"})
    }

    fn claim(city: &str, col: i32) -> Value {
        json!({"type":"cityClaimedHex","cityId":city,"col":col,"row":1})
    }

    fn combat(kind: &str, city: &str, attacker: &str) -> Value {
        json!({"type":kind,"target":{"type":"city","cityId":city},"attackerUnitId":attacker})
    }

    fn opening() -> DuelEvents {
        let mut game = DuelEvents::default();
        game.record(&window(
            42,
            &[],
            &json!([
                first_round(),
                settle(&json!([found("a2"), {"type":"allPlayersSubmitted"}])),
                settle(&json!([{"type":"allPlayersSubmitted"}, found("a3"), claim("a3",2)]))
            ]),
        ));
        assert!(game.consolidation("b").is_null());
        game
    }

    #[test]
    fn growth_and_attacks_include_the_tenth_turn_across_saves() {
        let mut game = opening();
        let cities = [("a3", "a"), ("a2", "a")];
        game.record(&window(
            45,
            &cities,
            &json!([
                settle(&json!([found("a4"),claim("a2",1),combat("cityAttacked","a4","warrior")])),
                {"result":{"accepted":false,"events":[combat("cityAttacked","a3","warrior")]}}
            ]),
        ));
        game.record(&window(54, &cities, &json!([
            settle(&json!([combat("cityAttacked","a3","warrior"),claim("a3",3),{"type":"allPlayersSubmitted"}])),
            settle(&json!([claim("a3",4),combat("cityDestroyed","a3","warrior")]))
        ])));
        assert_eq!(
            game.consolidation("a"),
            json!({
                "city":"a3","founded":44,"firstAttack":54,"firstCapture":null,"destroyed":null,"claims":2,
                "firstOtherAttack":45,"otherAttackCity":"a4","firstOtherLoss":null,"otherLossCity":null
            })
        );
    }

    #[test]
    fn recapture_does_not_restore_the_founders_window() {
        let mut game = opening();
        game.record(&window(45, &[("a3","a"),("b1","b")], &json!([
            settle(&json!([produce("b1","warrior"),produce("a3","archer"),
                combat("cityAttacked","a3","warrior"),{"type":"allPlayersSubmitted"}])),
            settle(&json!([combat("cityAttacked","a3","warrior"),
                combat("cityCaptured","a3","warrior"),claim("a3",3),{"type":"allPlayersSubmitted"}])),
            settle(&json!([combat("cityCaptured","a3","archer"),claim("a3",4),
                combat("cityDestroyed","a3","warrior")]))
        ])));
        assert_eq!(
            game.consolidation("a"),
            json!({
                "city":"a3","founded":44,"firstAttack":45,"firstCapture":46,"destroyed":null,"claims":1,
                "firstOtherAttack":null,"otherAttackCity":null,"firstOtherLoss":null,"otherLossCity":null
            })
        );
    }

    #[test]
    fn destruction_ends_the_original_trace_even_if_the_id_is_reused() {
        let mut game = opening();
        game.record(&window(
            45,
            &[("a3", "a")],
            &json!([
                settle(
                    &json!([combat("cityDestroyed","a3","warrior"),{"type":"allPlayersSubmitted"}])
                ),
                settle(&json!([
                    found("a3"),
                    claim("a3", 3),
                    combat("cityAttacked", "a3", "warrior")
                ]))
            ]),
        ));
        assert_eq!(
            game.consolidation("a"),
            json!({
                "city":"a3","founded":44,"firstAttack":null,"firstCapture":null,"destroyed":45,"claims":1,
                "firstOtherAttack":null,"otherAttackCity":null,"firstOtherLoss":null,"otherLossCity":null
            })
        );
    }

    #[test]
    fn other_losses_use_pre_capture_ownership_even_after_the_third_city_falls() {
        let mut game = opening();
        game.record(&window(45, &[("a1","a"),("a2","a"),("a3","a"),("b1","b")], &json!([
            settle(&json!([produce("b1","warrior"),produce("a2","archer"),
                combat("cityAttacked","b1","archer"),combat("cityDestroyed","a3","warrior"),
                {"type":"allPlayersSubmitted"}])),
            settle(&json!([combat("cityAttacked","a1","warrior"),{"type":"allPlayersSubmitted"}])),
            settle(&json!([combat("cityCaptured","a2","warrior"),combat("cityDestroyed","a1","warrior"),
                {"type":"allPlayersSubmitted"}])),
            settle(&json!([combat("cityAttacked","a2","archer")]))
        ])));
        let report = game.consolidation("a");
        assert_eq!(report["destroyed"], 45);
        assert_eq!(report["firstOtherAttack"], 46);
        assert_eq!(report["otherAttackCity"], "a1");
        assert_eq!(report["firstOtherLoss"], 47);
        assert_eq!(report["otherLossCity"], "a2");
    }
}
