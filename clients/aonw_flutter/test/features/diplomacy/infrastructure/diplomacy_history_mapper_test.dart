import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/diplomacy/infrastructure/diplomacy_history_view_mapper.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_history_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final player = PlayerMapView.preview(
    actorPlayerId: 'player-1',
    stamp: SessionStampView(
      revision: 11,
      stateDigest: 'a' * 64,
      mapHash: 'b' * 64,
      rulesetHash: 'c' * 64,
    ),
    turn: 7,
    pendingAction: null,
    units: [],
    diplomacy: DiplomacyView(
      relations: const [
        DiplomaticRelationView(
          counterpartPlayerId: 'player-2',
          status: DiplomaticRelationStatusView.neutral,
          relationScore: 19,
          statusExpiresOnTurn: null,
          lastChangedTurn: null,
          lastChangeReason: null,
        ),
      ],
      proposals: [],
      messages: [],
      resourceTradeAgreements: [],
    ),
  );
  DiplomacyHistoryView map(Map<String, dynamic> value, {int? cursor}) =>
      const DiplomacyHistoryViewMapper().fromWire(
        AonwDiplomacyHistoryResult.fromJson(value),
        player: player,
        mapHash: player.stamp.mapHash,
        expectedRevision: 11,
        counterpartPlayerId: 'player-2',
        beforeOrdinal: cursor,
      );
  test('copies ordered engine evidence without deriving current score', () {
    final view = map(_value(), cursor: 130);
    expect(view.currentScore, 19);
    expect(view.points.last.scoreAfter, 5);
    expect(view.earlierCursor, 128);
    expect(() => view.points.clear(), throwsUnsupportedError);
  });
  test(
    'rejects all stale stamp fields, wrong contact, inconsistent score or cursor',
    () {
      for (final mutate in <void Function(Map<String, dynamic>)>[
        (v) => v['stamp']['revision'] = 12,
        (v) => v['stamp']['stateDigest'] = 'd' * 64,
        (v) => v['stamp']['mapHash'] = 'd' * 64,
        (v) => v['stamp']['rulesetHash'] = 'd' * 64,
        (v) => v['counterpartPlayerId'] = 'player-3',
        (v) => v['currentTurn'] = 8,
        (v) => v['currentScore'] = 18,
        (v) => v['earlierCursor'] = 127,
      ]) {
        final value = _value();
        mutate(value);
        expect(() => map(value, cursor: 130), throwsFormatException);
      }
    },
  );
}

Map<String, dynamic> _value() =>
    (jsonDecode(
              File(
                '../../tests/fixtures/client_protocol/diplomacy_history_response.json',
              ).readAsStringSync(),
            )
            as Map)['outcome']['response']['result']
        as Map<String, dynamic>;
