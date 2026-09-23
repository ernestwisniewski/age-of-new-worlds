part of 'map_test_fixture.dart';

mixin FakeDiplomacyHistorySession implements DiplomacySessionPort {
  MapScene? get scene;
  Future<ResourceTradeOffersView> Function(int, String)? tradeOffersHandler;
  final tradeOffersRequests = <(int, String)>[];
  @override
  Future<ResourceTradeOffersView> resourceTradeOffers({
    required int expectedRevision,
    required String counterpartPlayerId,
  }) async {
    tradeOffersRequests.add((expectedRevision, counterpartPlayerId));
    final handler = tradeOffersHandler;
    if (handler != null) return handler(expectedRevision, counterpartPlayerId);
    return ResourceTradeOffersView(
      stamp: scene!.player.stamp,
      counterpartPlayerId: counterpartPlayerId,
      blockedByWar: false,
      maximumGoldPerTurn: 0,
      purchases: const [],
      exchanges: const [],
    );
  }

  Future<DiplomacyHistoryView> Function(int, String, int?)? historyHandler;
  final historyRequests = <(int, String, int?)>[];
  @override
  Future<DiplomacyHistoryView> diplomacyHistory({
    required int expectedRevision,
    required String counterpartPlayerId,
    int? beforeOrdinal,
  }) async {
    historyRequests.add((expectedRevision, counterpartPlayerId, beforeOrdinal));
    final handler = historyHandler;
    if (handler != null) {
      return handler(expectedRevision, counterpartPlayerId, beforeOrdinal);
    }
    final player = scene!.player;
    return DiplomacyHistoryView(
      stamp: player.stamp,
      counterpartPlayerId: counterpartPlayerId,
      currentTurn: player.turn,
      currentScore: player.diplomacy
          .relationWith(counterpartPlayerId)!
          .relationScore,
      earlierCursor: null,
      points: const [],
    );
  }
}
