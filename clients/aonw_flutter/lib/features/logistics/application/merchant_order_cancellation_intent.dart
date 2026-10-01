import '../../map/read_model/player_map_view.dart';
import '../../unit_actions/application/unit_action_intent.dart';
import '../read_model/unit_logistics_view.dart';
import 'merchant_selection_intent.dart';

/// A saved-order control captured for one selected merchant and query scope.
final class MerchantOrderCancellationIntent {
  const MerchantOrderCancellationIntent({
    required this.mode,
    required this.options,
    required this.stamp,
    required this.actorPlayerId,
    required this.scope,
    required this.queryCorrelationId,
    required this.unitAction,
  });

  final MerchantSelectionMode mode;
  final UnitLogisticsOptionsView options;
  final SessionStampView stamp;
  final String actorPlayerId;
  final Object? scope;
  final int queryCorrelationId;
  final UnitActionIntent unitAction;
}
