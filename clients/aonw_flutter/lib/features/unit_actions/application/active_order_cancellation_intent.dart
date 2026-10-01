import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_action_options_view.dart';

/// Captured native order and the exact query that disclosed its cancellation.
final class ActiveOrderCancellationIntent {
  const ActiveOrderCancellationIntent({
    required this.unitId,
    required this.actorPlayerId,
    required this.stamp,
    required this.scope,
    required this.queryCorrelationId,
    required this.options,
    required this.order,
  });

  final String unitId;
  final String actorPlayerId;
  final SessionStampView stamp;
  final Object? scope;
  final int queryCorrelationId;
  final UnitActionOptionsView options;
  final ActiveUnitOrderView order;
}
