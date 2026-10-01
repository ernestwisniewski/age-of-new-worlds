import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_logistics_view.dart';
import 'merchant_selection_intent.dart';

/// An idle toolbar entry captured for one merchant and authoritative query.
final class MerchantSelectionStartIntent {
  const MerchantSelectionStartIntent({
    required this.mode,
    required this.unitId,
    required this.options,
    required this.stamp,
    required this.actorPlayerId,
    required this.scope,
    required this.queryCorrelationId,
  });

  final MerchantSelectionMode mode;
  final String unitId;
  final UnitLogisticsOptionsView options;
  final SessionStampView stamp;
  final String actorPlayerId;
  final Object? scope;
  final int queryCorrelationId;
}
