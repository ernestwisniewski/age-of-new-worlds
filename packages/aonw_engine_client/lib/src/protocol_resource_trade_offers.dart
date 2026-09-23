part of 'protocol_query.dart';

final class AonwResourceTradeOffersResult extends AonwQueryResult {
  AonwResourceTradeOffersResult({
    required this.stamp,
    required this.counterpartPlayerId,
    required this.blockedByWar,
    required this.maximumGoldPerTurn,
    required List<AonwResourceType> purchases,
    required List<AonwResourceExchangeOffer> exchanges,
  }) : purchases = List.unmodifiable(purchases),
       exchanges = List.unmodifiable(exchanges);

  factory AonwResourceTradeOffersResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'counterpartPlayerId',
      'blockedByWar',
      'maximumGoldPerTurn',
      'purchases',
      'exchanges',
    }, 'resource trade offers');
    final counterpart = readString(
      value['counterpartPlayerId'],
      'trade counterpart',
    );
    final war = readBool(value['blockedByWar'], 'trade war restriction');
    final gold = value['maximumGoldPerTurn'] == null
        ? null
        : readUnsigned(value['maximumGoldPerTurn'], 'maximum trade payment');
    final purchases = readList(
      value['purchases'],
      'trade purchases',
      (item, _) => _tradeResource(item),
    );
    final exchanges = readList(
      value['exchanges'],
      'trade exchanges',
      (item, _) => AonwResourceExchangeOffer.fromJson(item),
    );
    if (counterpart.isEmpty ||
        war != (gold == null) ||
        war && (purchases.isNotEmpty || exchanges.isNotEmpty) ||
        purchases.length > 7 ||
        exchanges.length > 42) {
      throw const FormatException('Inconsistent resource trade offers.');
    }
    _orderedOffers(purchases.map((value) => value.index));
    _orderedOffers(
      exchanges.map(
        (value) =>
            value.offeredResource.index * AonwResourceType.values.length +
            value.requestedResource.index,
      ),
    );
    if (exchanges.any(
      (value) => !purchases.contains(value.requestedResource),
    )) {
      throw const FormatException('Exchange refers to an unavailable import.');
    }
    return AonwResourceTradeOffersResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      counterpartPlayerId: counterpart,
      blockedByWar: war,
      maximumGoldPerTurn: gold,
      purchases: purchases,
      exchanges: exchanges,
    );
  }

  final AonwSessionStamp stamp;
  final String counterpartPlayerId;
  final bool blockedByWar;
  final int? maximumGoldPerTurn;
  final List<AonwResourceType> purchases;
  final List<AonwResourceExchangeOffer> exchanges;
}

final class AonwResourceExchangeOffer {
  const AonwResourceExchangeOffer({
    required this.offeredResource,
    required this.requestedResource,
  });
  factory AonwResourceExchangeOffer.fromJson(Object? source) {
    final value = readObject(source, 'resource exchange offer');
    requireKeys(value, const {
      'offeredResource',
      'requestedResource',
    }, 'resource exchange offer');
    final offered = _tradeResource(value['offeredResource']);
    final requested = _tradeResource(value['requestedResource']);
    if (offered == requested)
      throw const FormatException('Exchange resources must differ.');
    return AonwResourceExchangeOffer(
      offeredResource: offered,
      requestedResource: requested,
    );
  }
  final AonwResourceType offeredResource;
  final AonwResourceType requestedResource;
}

AonwResourceType _tradeResource(Object? source) {
  final value = AonwResourceType.fromJson(source);
  if (!const {
    AonwResourceType.iron,
    AonwResourceType.coal,
    AonwResourceType.oil,
    AonwResourceType.aluminium,
    AonwResourceType.uranium,
    AonwResourceType.horses,
    AonwResourceType.marble,
  }.contains(value)) {
    throw const FormatException('Invalid trade resource kind.');
  }
  return value;
}

void _orderedOffers(Iterable<int> values) {
  var previous = -1;
  for (final value in values) {
    if (value <= previous)
      throw const FormatException('Trade offers are not unique and ordered.');
    previous = value;
  }
}
