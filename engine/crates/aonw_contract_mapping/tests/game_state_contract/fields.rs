use super::{
    CoordinateDto, FieldImprovementDto, FieldImprovementKindDto, contract, decode_game_state,
    encode_game_state,
};

pub(super) fn field_improvements() -> Vec<FieldImprovementDto> {
    vec![FieldImprovementDto {
        coordinate: CoordinateDto { col: 0, row: 1 },
        kind: FieldImprovementKindDto::Farm,
        pillaged: false,
        built_by_city_id: Some("city-1".to_owned()),
    }]
}

#[test]
fn pillage_round_trips_without_changing_the_improvement_or_road() {
    let mut dto = contract();
    dto.field_improvements[0].pillaged = true;
    let state = decode_game_state(dto.clone()).unwrap();
    assert!(state.field_improvements()[0].is_pillaged());
    assert_eq!(encode_game_state(&state), dto);
    dto.field_improvements[0].kind = FieldImprovementKindDto::LumberMill;
    assert!(decode_game_state(dto).is_err());
}
