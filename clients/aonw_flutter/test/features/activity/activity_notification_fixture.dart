import 'package:aonw_flutter/features/activity/read_model/activity_fact_view.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';

import '../../support/map_test_fixture.dart';

PlayerMapView notificationPlayer(
  int revision, {
  String actor = 'player-1',
  bool revealed = true,
}) {
  final player = PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: testSessionStamp(revision: revision),
    turn: 8,
    pendingAction: null,
    units: const [],
  );
  return PlayerMapView(
    actorPlayerId: actor,
    stamp: player.stamp,
    turnMode: player.turnMode,
    participants: player.participants,
    fog: revealed
        ? MapFogView.disabled()
        : MapFogView(
            enabled: true,
            discoveredHexes: const [],
            visibleHexes: const [],
          ),
    economy: player.economy,
    research: player.research,
    victory: player.victory,
    turnView: player.turnView,
    units: player.units,
    cities: player.cities,
    diplomacy: player.diplomacy,
    artifacts: player.artifacts,
    fieldImprovements: player.fieldImprovements,
    roads: player.roads,
    cityFoundingDraft: player.cityFoundingDraft,
  );
}

ActivityEntryView notificationEntry(
  int sequence, {
  int revision = 11,
  TurnActivityKindView kind = TurnActivityKindView.cityBuiltBuilding,
}) => ActivityEntryView(
  sequence: sequence,
  revision: revision,
  turn: 8,
  category: ActivityCategoryView.city,
  kind: kind,
  subjects: const [
    ActivitySubjectView(
      id: 'city-private-id',
      ownerPlayerId: 'player-1',
      name: 'Nova Cracovia',
      coordinate: (col: 1, row: 0),
    ),
  ],
  facts: const [ActivityContentFact(ActivityContentKind.building, 'granary')],
);

ActivityHistoryView notificationHistory(
  PlayerMapView player,
  List<ActivityEntryView> entries, {
  bool truncated = false,
  int? nextBeforeSequence,
}) => ActivityHistoryView(
  stamp: player.stamp,
  recipientPlayerId: player.actorPlayerId,
  currentTurn: player.turn,
  startedAtRevision: 0,
  truncated: truncated,
  category: null,
  nextBeforeSequence: nextBeforeSequence,
  entries: entries,
);
