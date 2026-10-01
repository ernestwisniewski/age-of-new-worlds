import '../../map/read_model/player_map_view.dart';

enum MerchantSelectionMode { tradeRoute, travelToCity }

/// A local choice among destinations from one authoritative logistics query.
/// Each opening has a distinct identity, even when its unit and stamp repeat.
final class MerchantSelectionIntent {
  const MerchantSelectionIntent({
    required this.mode,
    required this.unitId,
    required this.stamp,
    required this.actorPlayerId,
    required this.scope,
    required this.queryCorrelationId,
  });

  final MerchantSelectionMode mode;
  final String unitId;
  final SessionStampView stamp;
  final String actorPlayerId;
  final Object? scope;
  final int queryCorrelationId;
}
