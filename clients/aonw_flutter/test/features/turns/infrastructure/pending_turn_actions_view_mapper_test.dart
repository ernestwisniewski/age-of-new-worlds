import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/infrastructure/pending_turn_actions_view_mapper.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../map/presentation/widgets/map_withdrawal_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [testVisibleUnit()],
    cities: [testCityView()],
  );
  const mapper = PendingTurnActionsViewMapper();
  PendingTurnActionsView map({
    AonwSessionStamp? stamp,
    List<AonwPendingTurnAction> actions = _actions,
    bool canActivate = true,
    int revision = 0,
  }) => mapper.fromWire(
    AonwPendingTurnActionsResult(
      stamp: stamp ?? _stamp(),
      canActivate: canActivate,
      actions: actions,
    ),
    map: scene.map,
    player: scene.player,
    expectedRevision: revision,
  );

  test(
    'focuses units before cities and research and keeps immutable targets',
    () {
      final result = map();
      expect(result.actorPlayerId, scene.player.actorPlayerId);
      expect(result.stamp.stateDigest, scene.player.stamp.stateDigest);
      expect(result.actions.last, isA<PendingResearchTurnActionView>());
      final city = result.actions[1] as PendingCityProductionTurnActionView;
      final unit = result.actions.first as PendingUnitTurnActionView;
      expect(
        (city.cityId, city.coordinate),
        ('preview-city', (col: 1, row: 1)),
      );
      expect(
        (unit.unitId, unit.coordinate),
        ('preview-commander', (col: 0, row: 0)),
      );
      expect(result.canActivate, isTrue);
      expect(() => result.actions.clear(), throwsUnsupportedError);
      final source = [...result.actions];
      final copy = PendingTurnActionsView(
        stamp: result.stamp,
        actorPlayerId: result.actorPlayerId,
        canActivate: false,
        actions: source,
      );
      source.clear();
      expect(copy.actions.length, 3);
      expect(copy.canActivate, isFalse);
      expect(map(canActivate: false).actions.length, 3);
      expect(map(actions: []).canActivate, isTrue);
    },
  );

  test('uses the archived category, sight and original-index priorities', () {
    const units = [
      ('merchant', VisibleUnitKind.merchant, false, true),
      ('worker', VisibleUnitKind.worker, false, false),
      ('far', VisibleUnitKind.warrior, true, false),
      ('z-near', VisibleUnitKind.warrior, true, true),
      ('settler', VisibleUnitKind.settler, false, true),
      ('a-near', VisibleUnitKind.commander, true, true),
      ('unarmed', VisibleUnitKind.commander, false, false),
    ];
    final mixed = testMapScene(
      cols: units.length,
      units: [
        for (final (col, (id, kind, _, _)) in units.indexed)
          testVisibleUnit(id: id, kind: kind, coordinate: (col: col, row: 0)),
      ],
      cities: [
        testCityView(id: 'z-city'),
        testCityView(id: 'a-city', center: (col: 2, row: 1)),
      ],
    );
    final result = mapper.fromWire(
      AonwPendingTurnActionsResult(
        stamp: _stamp(),
        canActivate: true,
        actions: [
          const AonwPendingResearchTurnAction(),
          const AonwPendingCityProductionTurnAction(
            cityId: 'z-city',
            coordinate: AonwCoordinate(col: 1, row: 1),
          ),
          for (final (col, (id, _, attack, sight)) in units.indexed)
            AonwPendingUnitTurnAction(
              unitId: id,
              coordinate: AonwCoordinate(col: col, row: 0),
              hasBaseAttack: attack,
              seesForeignUnit: sight,
            ),
          const AonwPendingCityProductionTurnAction(
            cityId: 'a-city',
            coordinate: AonwCoordinate(col: 2, row: 1),
          ),
        ],
      ),
      map: mixed.map,
      player: mixed.player,
      expectedRevision: 0,
    );
    expect(
      [
        for (final action in result.actions)
          switch (action) {
            PendingUnitTurnActionView(:final unitId) => unitId,
            PendingCityProductionTurnActionView(:final cityId) => cityId,
            PendingResearchTurnActionView() => 'research',
          },
      ],
      [
        'z-near',
        'a-near',
        'far',
        'settler',
        'worker',
        'merchant',
        'unarmed',
        'z-city',
        'a-city',
        'research',
      ],
    );
  });

  test(
    'urgent withdrawals come first, without adding spent units or leaking fog',
    () {
      final scene = testMapScene(
        cols: 11,
        rows: 4,
        units: [
          testVisibleUnit(id: 'fighter', kind: VisibleUnitKind.warrior),
          testVisibleUnit(
            id: 'later',
            coordinate: (col: 1, row: 0),
            kind: VisibleUnitKind.worker,
          ),
          testVisibleUnit(
            id: 'now',
            coordinate: (col: 8, row: 1),
            kind: VisibleUnitKind.settler,
          ),
          testVisibleUnit(
            id: 'spent',
            coordinate: (col: 8, row: 2),
            movementUnits: 0,
          ),
        ],
      );
      final player = promisedWithdrawal(
        promisedWithdrawal(scene.player),
        partner: 'third',
        center: (col: 9, row: 1),
        due: 8,
      );
      final wire = AonwPendingTurnActionsResult(
        stamp: _stamp(),
        canActivate: true,
        actions: [
          for (final unit in scene.player.units.take(3))
            AonwPendingUnitTurnAction(
              unitId: unit.id,
              coordinate: AonwCoordinate(
                col: unit.coordinate.col,
                row: unit.coordinate.row,
              ),
              hasBaseAttack: unit.id == 'fighter',
              seesForeignUnit: unit.id == 'fighter',
            ),
        ],
      );
      List<PendingUnitTurnActionView> order(PlayerMapView view) => mapper
          .fromWire(wire, map: scene.map, player: view, expectedRevision: 0)
          .actions
          .cast<PendingUnitTurnActionView>();
      final items = order(player);
      expect(items.map((a) => (a.unitId, a.withdrawalDue)), [
        ('now', 8),
        ('later', 9),
        ('fighter', null),
      ]);
      expect(items.last.seesForeignUnit, isTrue);
      final visible = player.units.map((unit) => unit.coordinate).toList();
      final hidden = targetFeedbackPlayer(
        player,
        fog: MapFogView(
          enabled: true,
          visibleHexes: visible,
          discoveredHexes: [
            ...visible,
            ...player.cities.map((city) => city.center),
          ],
        ),
      );
      final ordinary = order(hidden);
      expect(ordinary.map((a) => a.unitId), ['fighter', 'later', 'now']);
      expect(ordinary.every((a) => a.withdrawalDue == null), isTrue);
    },
  );

  test('rejects every mismatched stamp field and expected revision', () {
    for (final stamp in [
      _stamp(revision: 1),
      _stamp(digest: 'd' * 64),
      _stamp(map: 'd' * 64),
      _stamp(rules: 'd' * 64),
    ]) {
      expect(() => map(stamp: stamp), throwsFormatException);
    }
    expect(() => map(revision: 1), throwsFormatException);
    final wrongMap = testMapScene(contentHash: 'd' * 64).map;
    expect(
      () => mapper.fromWire(
        AonwPendingTurnActionsResult(
          stamp: _stamp(),
          canActivate: true,
          actions: [],
        ),
        map: wrongMap,
        player: scene.player,
        expectedRevision: 0,
      ),
      throwsFormatException,
    );
  });

  test('rejects absent identities and mismatched coordinates', () {
    for (final action in [
      const AonwPendingUnitTurnAction(
        hasBaseAttack: true,
        seesForeignUnit: false,
        unitId: 'absent',
        coordinate: AonwCoordinate(col: 0, row: 0),
      ),
      const AonwPendingCityProductionTurnAction(
        cityId: 'absent',
        coordinate: AonwCoordinate(col: 1, row: 1),
      ),
      const AonwPendingUnitTurnAction(
        hasBaseAttack: true,
        seesForeignUnit: false,
        unitId: 'preview-commander',
        coordinate: AonwCoordinate(col: 1, row: 0),
      ),
      const AonwPendingCityProductionTurnAction(
        cityId: 'preview-city',
        coordinate: AonwCoordinate(col: 99, row: 99),
      ),
    ]) {
      expect(() => map(actions: [action]), throwsFormatException);
    }
  });

  test('rejects foreign entities and duplicate targets without filtering', () {
    final foreign = testMapScene(
      units: [testVisibleUnit(ownerPlayerId: 'other')],
      cities: [testCityView(ownerPlayerId: 'other', owned: false)],
    );
    for (final action in _actions.skip(1)) {
      expect(
        () => mapper.fromWire(
          AonwPendingTurnActionsResult(
            stamp: _stamp(),
            canActivate: true,
            actions: [action],
          ),
          map: foreign.map,
          player: foreign.player,
          expectedRevision: 0,
        ),
        throwsFormatException,
      );
    }
    for (final action in _actions) {
      expect(() => map(actions: [action, action]), throwsFormatException);
    }
  });
}

const _actions = <AonwPendingTurnAction>[
  AonwPendingResearchTurnAction(),
  AonwPendingCityProductionTurnAction(
    cityId: 'preview-city',
    coordinate: AonwCoordinate(col: 1, row: 1),
  ),
  AonwPendingUnitTurnAction(
    hasBaseAttack: true,
    seesForeignUnit: false,
    unitId: 'preview-commander',
    coordinate: AonwCoordinate(col: 0, row: 0),
  ),
];
AonwSessionStamp _stamp({
  int revision = 0,
  String? digest,
  String? map,
  String? rules,
}) => AonwSessionStamp(
  revision: revision,
  stateDigest: digest ?? 'b' * 64,
  mapHash: map ?? 'a' * 64,
  rulesetHash: rules ?? 'c' * 64,
);
