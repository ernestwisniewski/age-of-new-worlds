import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_browser.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_commitments.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_panel.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';

part 'empire_commitment_panel_cases.dart';

const _me = 'preview-player';
const _center = (col: 2, row: 2);
const _near = (col: 3, row: 2);

void main() {
  _panelCases();
  test(
    'a promise survives its reply window and remains binding from the due turn',
    () {
      for (final turn in [6, 7, 12]) {
        final result = _report(_player(turn: turn));
        expect(result.hasPromises, isTrue);
        expect(result.partners.single.firstDue, 7);
        expect(result.withdrawals.single.due, 7);
      }
      final unseen = _report(_player(cities: []));
      expect(unseen.count, 1);
      expect(unseen.withdrawals, isEmpty);
    },
  );

  test(
    'only live withdrawal promises made by this player to a contact count',
    () {
      final result = _report(
        _player(
          messages: [
            _promise('east', 3, broken: true),
            _promise('east', 4, to: 'west'),
            _promise(_me, 5, to: 'east'),
            _promise('unknown', 6),
            _promise('east', null),
            _promise('east', 7, topic: DiplomaticMessageTopicView.commonEnemy),
            _promise(
              'east',
              8,
              response: DiplomaticMessageResponseView.neutral,
            ),
          ],
        ),
      );
      expect(result.partners, isEmpty);
      expect(result.withdrawals, isEmpty);
    },
  );

  test(
    'overlapping promises keep all city names and each stacked unit once',
    () {
      final result = _report(
        _player(
          messages: [
            _promise('east', 11),
            _promise(
              'west',
              8,
              topic: DiplomaticMessageTopicView.blockedRoutes,
            ),
            _promise(
              'east',
              10,
              topic: DiplomaticMessageTopicView.troopsNearCities,
            ),
          ],
          cities: [_city('east', _center), _city('west', (col: 4, row: 2))],
          units: [
            testVisibleUnit(id: 'later', coordinate: (col: 0, row: 2)),
            testVisibleUnit(
              id: 'worker',
              coordinate: _near,
              kind: VisibleUnitKind.worker,
            ),
            testVisibleUnit(id: 'guard', coordinate: _near),
          ],
        ),
      );
      expect(result.count, 3);
      expect(result.partners.map((p) => p.contact.id), ['west', 'east']);
      expect(result.partners.last.promises.map((m) => m.promiseDueTurn), [
        10,
        11,
      ]);
      expect(result.withdrawals.map((w) => (w.unit.unitId, w.due)), [
        ('worker', 8),
        ('guard', 8),
        ('later', 10),
      ]);
      expect(result.withdrawals.first.cities, ['west', 'east']);
      expect(result.withdrawals.last.cities, ['east']);
    },
  );

  test('the two-hex limit follows odd-q parity and includes the center', () {
    for (final col in [2, 3]) {
      final city = (col: col, row: 2);
      final result = _report(
        _player(
          cities: [_city('east', city)],
          units: [
            testVisibleUnit(id: 'center', coordinate: city),
            testVisibleUnit(id: 'north', coordinate: (col: col + 1, row: 0)),
            testVisibleUnit(id: 'south', coordinate: (col: col + 1, row: 4)),
          ],
        ),
      );
      expect(result.withdrawals.map((w) => w.unit.unitId), [
        'center',
        col.isEven ? 'north' : 'south',
      ]);
    }
  });

  test('both the protected city and the unit must be visible', () {
    final player = _player();
    for (final visible in [
      [_center],
      [_near],
      <MapHexCoordinate>[],
    ]) {
      final result = _report(
        targetFeedbackPlayer(
          player,
          fog: MapFogView(
            enabled: true,
            discoveredHexes: [_center, _near],
            visibleHexes: visible,
          ),
        ),
      );
      expect(result.hasPromises, isTrue);
      expect(result.withdrawals, isEmpty);
    }
    expect(
      _report(_player(cities: [_city('west', _center)])).withdrawals,
      isEmpty,
    );
  });

  test('discards stale snapshots and rejects changed unit owners or kinds', () {
    final player = _player();
    final view = testEmpireOverview(player);
    final stale = targetFeedbackPlayer(
      player,
      stamp: testSessionStamp(revision: 1),
    );
    expect(EmpireCommitments.forPlayer(stale, view).partners, isEmpty);
    for (final changed in [
      testVisibleUnit(coordinate: _near, ownerPlayerId: 'west'),
      testVisibleUnit(coordinate: _near, kind: VisibleUnitKind.worker),
    ]) {
      final updated = _player(units: [changed]);
      expect(EmpireCommitments.forPlayer(updated, view).withdrawals, isEmpty);
    }
  });

  test('reciprocal deliveries form one deal, separate from a timed truce', () {
    for (final turn in [7, 8]) {
      final result = _report(_player(turn: turn, messages: [], treaty: true));
      final contact = result.partners.single.contact;
      expect(result.hasPromises, isFalse);
      expect(contact.hasTruce, turn == 7);
      expect(result.count, turn == 7 ? 2 : 1);
      expect(contact.tradeCount, 1);
      expect(contact.trades.map((t) => t.exporterPlayerId), [_me, 'east']);
      expect(result.withdrawals, isEmpty);
    }
  });
}

EmpireCommitments _report(PlayerMapView player) =>
    EmpireCommitments.forPlayer(player, testEmpireOverview(player));

CityView _city(String owner, MapHexCoordinate center) => testCityView(
  id: 'city-$owner',
  name: owner,
  ownerPlayerId: owner,
  center: center,
  owned: false,
);

PlayerMapView _player({
  int turn = 7,
  bool treaty = false,
  List<DiplomaticMessageView>? messages,
  List<CityView>? cities,
  List<VisibleUnitView>? units,
}) => PlayerMapView.preview(
  actorPlayerId: _me,
  stamp: testSessionStamp(),
  turn: turn,
  pendingAction: null,
  units: units ?? [testVisibleUnit(coordinate: _near)],
  cities: cities ?? [_city('east', _center)],
  diplomacy: DiplomacyView(
    relations: [
      for (final id in ['east', 'west'])
        DiplomaticRelationView(
          counterpartPlayerId: id,
          status: treaty && id == 'east'
              ? DiplomaticRelationStatusView.truce
              : DiplomaticRelationStatusView.neutral,
          relationScore: 0,
          statusExpiresOnTurn: treaty && id == 'east' ? 8 : null,
          lastChangedTurn: null,
          lastChangeReason: null,
        ),
    ],
    proposals: [],
    messages: messages ?? [_promise('east', 7)],
    resourceTradeAgreements: [
      if (treaty)
        for (final (from, to, turns) in [
          (_me, 'east', 2),
          ('east', _me, 2),
          (_me, 'west', 0),
        ])
          ResourceTradeAgreementView(
            id: '$from-$to',
            exporterPlayerId: from,
            importerPlayerId: to,
            resource: from == _me ? MapResource.iron : MapResource.marble,
            amountPerTurn: 1,
            goldPerTurn: 0,
            remainingTurns: turns,
            exchangeGroupId: 'exchange',
          ),
    ],
  ),
);

DiplomaticMessageView _promise(
  String from,
  int? due, {
  String to = _me,
  bool broken = false,
  DiplomaticMessageTopicView topic = DiplomaticMessageTopicView.withdrawScouts,
  DiplomaticMessageResponseView response =
      DiplomaticMessageResponseView.conciliatory,
}) => DiplomaticMessageView(
  id: '$from-$to-$due',
  fromPlayerId: from,
  toPlayerId: to,
  topic: topic,
  category: DiplomaticMessageCategoryView.request,
  createdTurn: 1,
  expiresOnTurn: 4,
  response: response,
  awaitingResponse: false,
  respondedTurn: 2,
  relationScoreDelta: 12,
  relationScoreAfter: 12,
  promiseDueTurn: due,
  promiseBroken: broken,
);
