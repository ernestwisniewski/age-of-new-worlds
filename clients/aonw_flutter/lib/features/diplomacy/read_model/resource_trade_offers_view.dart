import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';

final class ResourceTradeOffersView {
  ResourceTradeOffersView({
    required this.stamp,
    required this.counterpartPlayerId,
    required this.blockedByWar,
    required this.maximumGoldPerTurn,
    required List<MapResource> purchases,
    required List<ResourceExchangeOfferView> exchanges,
  }) : purchases = List.unmodifiable(purchases),
       exchanges = List.unmodifiable(exchanges);
  final SessionStampView stamp;
  final String counterpartPlayerId;
  final bool blockedByWar;
  final int? maximumGoldPerTurn;
  final List<MapResource> purchases;
  final List<ResourceExchangeOfferView> exchanges;
}

final class ResourceExchangeOfferView {
  const ResourceExchangeOfferView({
    required this.offeredResource,
    required this.requestedResource,
  });
  final MapResource offeredResource;
  final MapResource requestedResource;
}
