//! A reserve can open an exit during the same planning turn.

use super::*;
use core::num::NonZeroU32;

#[test]
fn the_settler_rechecks_the_exit_after_the_reserve_moves() {
    #[derive(Debug)]
    enum Patrol {
        Visible,
        Hidden,
        LostAfterMove,
    }
    let at = |col| HexCoord::new(col, 0);
    // The settler can only reach the outpost's western tile. A reserve
    // starting there must act first, and a spent reserve blocks the exit.
    for (guard, mobile, patrol, expected) in [
        (1, false, Patrol::Visible, 2),
        (2, false, Patrol::Visible, 3),
        (2, true, Patrol::Visible, 2),
        (2, true, Patrol::LostAfterMove, 3),
        (1, false, Patrol::Hidden, 3),
    ] {
        let world = World::new("ai-policy-guarded-exit", 7, 1);
        let home = producing_city("home", &world.actor, at(0));
        let outpost = City::builder(
            CityId::new("outpost").expect("city id"),
            world.actor.clone(),
            "outpost",
            at(3),
        )
        .with_controlled_hexes([at(2)])
        .with_production(home.production_queue().cloned(), 0)
        .build()
        .expect("outpost");
        let units = [
            unit("settler", &world.actor, UnitKind::Settler, at(3))
                .after_turn_movement_reset(MovementUnits::new(MovementUnits::PER_POINT)),
            unit("reserve", &world.actor, UnitKind::Warrior, at(guard)).after_turn_movement_reset(
                if mobile {
                    MovementUnits::new(MovementUnits::PER_POINT)
                } else {
                    MovementUnits::ZERO
                },
            ),
            unit("patrol", &world.foreign, UnitKind::Warrior, at(6)),
        ];
        // Moving the reserve refreshes sight. Keep the patrol in view.
        let spotter = (mobile && matches!(patrol, Patrol::Visible)).then(|| {
            unit("spotter", &world.actor, UnitKind::Scout, at(5))
                .after_turn_movement_reset(MovementUnits::ZERO)
        });
        let visible_hexes = (0..7)
            .filter(|&x| x != 6 || !matches!(patrol, Patrol::Hidden))
            .map(at);
        let rival = producing_city("rival", &world.foreign, at(6));
        let state = world
            .state(units.into_iter().chain(spotter), [home, outpost, rival])
            .with_fog_of_war(actor_fog(&world, (0..7).map(at), visible_hexes))
            .try_build()
            .expect("state");
        let mut runtime = LocalRuntime::default();
        runtime
            .open(OpenSession::from_state(
                world.map,
                world.rules,
                state,
                world.actor,
            ))
            .expect("open");
        let report = StrategicPlanner
            .play_turn(&mut runtime, NonZeroU32::new(3).expect("budget"))
            .expect("move and submit");
        assert!(report.completed_turn());
        let view = runtime.snapshot().expect("after submission");
        let position = |name| {
            let unit = view
                .units()
                .iter()
                .find(|u| u.id().as_str() == name)
                .expect("unit");
            HexCoord::new(unit.col(), unit.row())
        };
        assert_eq!(position("reserve"), at(if mobile { 1 } else { guard }));
        assert_eq!(
            position("settler"),
            at(expected),
            "guard={guard} mobile={mobile} patrol={patrol:?}"
        );
    }
}
