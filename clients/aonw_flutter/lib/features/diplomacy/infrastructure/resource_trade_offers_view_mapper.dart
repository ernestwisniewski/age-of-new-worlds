import 'package:aonw_engine_client/aonw_engine_client.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/resource_trade_offers_view.dart';

final class ResourceTradeOffersViewMapper {
  const ResourceTradeOffersViewMapper();
  ResourceTradeOffersView fromWire(
    AonwResourceTradeOffersResult wire, {
    required PlayerMapView player,
    required String mapHash,
    required int expectedRevision,
    required String counterpartPlayerId,
  }) {
    final stamp = wire.stamp;
    final current = player.stamp;
    if (expectedRevision != current.revision ||
        stamp.revision != expectedRevision ||
        (stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
            (current.stateDigest, current.mapHash, current.rulesetHash) ||
        stamp.mapHash != mapHash ||
        wire.counterpartPlayerId != counterpartPlayerId ||
        player.diplomacy.relationWith(counterpartPlayerId) == null) {
      throw const FormatException(
        'Resource trade offers identity is incompatible.',
      );
    }
    return ResourceTradeOffersView(
      stamp: player.stamp,
      counterpartPlayerId: counterpartPlayerId,
      blockedByWar: wire.blockedByWar,
      maximumGoldPerTurn: wire.maximumGoldPerTurn,
      purchases: [
        for (final resource in wire.purchases)
          MapResource.values.byName(resource.name),
      ],
      exchanges: [
        for (final pair in wire.exchanges)
          ResourceExchangeOfferView(
            offeredResource: MapResource.values.byName(
              pair.offeredResource.name,
            ),
            requestedResource: MapResource.values.byName(
              pair.requestedResource.name,
            ),
          ),
      ],
    );
  }
}
