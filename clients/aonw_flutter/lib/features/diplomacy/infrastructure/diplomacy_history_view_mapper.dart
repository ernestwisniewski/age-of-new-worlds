import 'package:aonw_engine_client/aonw_engine_client.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_history_view.dart';

final class DiplomacyHistoryViewMapper {
  const DiplomacyHistoryViewMapper();
  DiplomacyHistoryView fromWire(
    AonwDiplomacyHistoryResult wire, {
    required PlayerMapView player,
    required String mapHash,
    required int expectedRevision,
    required String counterpartPlayerId,
    required int? beforeOrdinal,
  }) {
    _validateIdentity(
      wire,
      player,
      mapHash,
      expectedRevision,
      counterpartPlayerId,
    );
    if (beforeOrdinal != null &&
        (wire.earlierCursor ?? 0) + wire.points.length != beforeOrdinal) {
      throw const FormatException('Diplomacy history cursor is discontinuous.');
    }
    return DiplomacyHistoryView(
      stamp: player.stamp,
      counterpartPlayerId: counterpartPlayerId,
      currentTurn: wire.currentTurn,
      currentScore: wire.currentScore,
      earlierCursor: wire.earlierCursor,
      points: [
        for (final point in wire.points)
          DiplomacyHistoryPointView(
            turn: point.turn,
            delta: point.delta,
            scoreAfter: point.scoreAfter,
            reason: DiplomaticScoreChangeReasonView.values.byName(
              point.reason.name,
            ),
          ),
      ],
    );
  }
}

void _validateIdentity(
  AonwDiplomacyHistoryResult wire,
  PlayerMapView player,
  String mapHash,
  int expectedRevision,
  String counterpartPlayerId,
) {
  final stamp = wire.stamp;
  final current = player.stamp;
  final relation = player.diplomacy.relationWith(counterpartPlayerId);
  if (expectedRevision != current.revision ||
      stamp.revision != expectedRevision ||
      (stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
          (current.stateDigest, current.mapHash, current.rulesetHash) ||
      stamp.mapHash != mapHash ||
      (wire.counterpartPlayerId, wire.currentTurn, wire.currentScore) !=
          (counterpartPlayerId, player.turn, relation?.relationScore)) {
    throw const FormatException(
      'Diplomacy history recipient or state is incompatible.',
    );
  }
}
