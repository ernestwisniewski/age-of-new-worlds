use std::collections::BTreeMap;

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    ArmyTroop, GameMode, GameState, HexCoord, MatchIdentity, MatchLifecycle, MatchRules,
    MovementUnits, PlayerId, PlayerTurnState, StateRevision, TroopKind, TurnLifecycle, TurnMode,
    Unit, UnitId, UnitKind, UnitOccupancyPolicy, UnitPosture,
};
use aonw_engine::{CommandRejectionCode, EngineContext, GameEngine, PlayerCommand, TurnCommand};

use super::{participant, player};

#[test]
fn single_player_recovers_on_each_completed_sequential_or_simultaneous_turn() {
    for turn_mode in [TurnMode::Sequential, TurnMode::Simultaneous] {
        let map = map(1);
        let owner = player("player-1");
        let lifecycle = lifecycle(
            GameMode::HotSeat,
            turn_mode,
            std::slice::from_ref(&owner),
            &[],
            &[],
            &[],
        );
        let initial = state(
            &map,
            lifecycle,
            [warrior("unit-1", &owner, 0, UnitPosture::Fortified)],
        );
        let completed = GameEngine::apply_player_owned(
            initial,
            EngineContext::canonical(&owner, &map, RulesetDefinition::standard()),
            PlayerCommand::EndTurn(TurnCommand::new(7, &owner)),
        )
        .unwrap();
        assert!(completed.is_accepted());
        assert_eq!(completed.state().turn(), 8);
        assert_eq!(completed.state().units()[0].hit_points(), Some(8));
        assert_eq!(
            completed.state().units()[0].posture(),
            UnitPosture::Fortified
        );
        assert_eq!(
            completed.state().units()[0].movement_units(),
            MovementUnits::ZERO
        );
    }
}

#[test]
fn kicked_and_resigned_participants_are_not_recovered_in_either_turn_mode() {
    let players = (1..=4)
        .map(|n| player(&format!("player-{n}")))
        .collect::<Vec<_>>();
    for turn_mode in [TurnMode::Sequential, TurnMode::Simultaneous] {
        let map = map(4);
        let submitted = if turn_mode == TurnMode::Simultaneous {
            vec![players[0].clone()]
        } else {
            Vec::new()
        };
        let lifecycle = lifecycle(
            GameMode::Multiplayer,
            turn_mode,
            &players,
            &submitted,
            &[players[2].clone()],
            &[players[3].clone()],
        );
        let units = players.iter().enumerate().map(|(index, owner)| {
            warrior(
                &format!("unit-{index}"),
                owner,
                i32::try_from(index).unwrap(),
                UnitPosture::Fortified,
            )
        });
        let initial = state(&map, lifecycle, units);
        let actor = &players[usize::from(turn_mode == TurnMode::Simultaneous)];
        let completed = GameEngine::apply_player_owned(
            initial,
            EngineContext::canonical(actor, &map, RulesetDefinition::standard()),
            PlayerCommand::EndTurn(TurnCommand::new(7, actor)),
        )
        .unwrap();
        assert!(completed.is_accepted());
        let expected = if turn_mode == TurnMode::Sequential {
            [7, 8, 7, 7]
        } else {
            [8, 8, 7, 7]
        };
        for (unit, hp) in completed.state().units().iter().zip(expected) {
            assert_eq!(unit.hit_points(), Some(hp));
        }
    }
}

#[test]
fn unavailable_health_maximum_rejects_the_whole_turn_without_partial_resets() {
    let map = map(3);
    let first = player("player-1");
    let second = player("player-2");
    let lifecycle = lifecycle(
        GameMode::Multiplayer,
        TurnMode::Simultaneous,
        &[first.clone(), second.clone()],
        std::slice::from_ref(&first),
        &[],
        &[],
    );
    let invalid = Unit::builder(
        UnitId::new("unit-3").unwrap(),
        second.clone(),
        UnitKind::Commander,
        "Commander",
        HexCoord::new(2, 0),
        MovementUnits::ZERO,
    )
    .with_army([ArmyTroop::new(TroopKind::Warrior, u32::MAX)])
    .with_hit_points(Some(1))
    .with_posture(UnitPosture::Fortified)
    .build()
    .unwrap();
    let initial = state(
        &map,
        lifecycle,
        [
            warrior("unit-1", &first, 0, UnitPosture::Fortified),
            warrior("unit-2", &first, 1, UnitPosture::Active),
            invalid,
        ],
    );
    let before_digest = GameEngine::state_digest(&initial);
    let rejected = GameEngine::apply_player_owned(
        initial.clone(),
        EngineContext::canonical(&second, &map, RulesetDefinition::standard()),
        PlayerCommand::SubmitTurn(TurnCommand::new(7, &second)),
    )
    .unwrap();
    assert_eq!(
        rejected.rejection().unwrap().code(),
        CommandRejectionCode::UnitDefinitionMissing
    );
    assert_eq!(rejected.state(), &initial);
    assert_eq!(GameEngine::state_digest(rejected.state()), before_digest);
    assert!(rejected.events().is_empty());
}

fn warrior(id: &str, owner: &PlayerId, col: i32, posture: UnitPosture) -> Unit {
    Unit::builder(
        UnitId::new(id).unwrap(),
        owner.clone(),
        UnitKind::Warrior,
        id,
        HexCoord::new(col, 0),
        MovementUnits::ZERO,
    )
    .with_hit_points(Some(7))
    .with_posture(posture)
    .build()
    .unwrap()
}

fn lifecycle(
    mode: GameMode,
    turn_mode: TurnMode,
    players: &[PlayerId],
    submitted: &[PlayerId],
    kicked: &[PlayerId],
    resigned: &[PlayerId],
) -> MatchLifecycle {
    let identity = MatchIdentity::try_new_with_turn_mode(
        MatchRules::default(),
        players
            .iter()
            .map(|id| participant(id.clone(), id.as_str())),
        mode,
        turn_mode,
    )
    .unwrap();
    let states = players
        .iter()
        .map(|id| {
            let removed = kicked.contains(id) || resigned.contains(id) || submitted.contains(id);
            (
                id.clone(),
                if removed {
                    PlayerTurnState::Finished
                } else {
                    PlayerTurnState::Active
                },
            )
        })
        .collect();
    let required = players
        .iter()
        .filter(|id| !kicked.contains(id) && !resigned.contains(id))
        .cloned();
    let turn = TurnLifecycle::try_new_with_resigned(
        &identity,
        states,
        required,
        submitted.iter().cloned(),
        BTreeMap::new(),
        [],
        kicked.iter().cloned(),
        resigned.iter().cloned(),
        None,
    )
    .unwrap();
    MatchLifecycle::new(identity, turn)
}

fn state(
    map: &MapDefinition,
    lifecycle: MatchLifecycle,
    units: impl IntoIterator<Item = Unit>,
) -> GameState {
    GameState::builder(
        StateRevision::new(7),
        7,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        units,
    )
    .with_match_lifecycle(lifecycle)
    .try_build()
    .unwrap()
}

fn map(width: u16) -> MapDefinition {
    MapDefinition::try_new(
        "recovery-scope",
        GridLayout::OddQFlatTop,
        width,
        1,
        (0..width)
            .map(|col| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(i32::from(col), 0),
                    vec![TerrainType::Plains],
                    Vec::new(),
                    0,
                )
                .unwrap()
            })
            .collect(),
        Vec::new(),
    )
    .unwrap()
}
