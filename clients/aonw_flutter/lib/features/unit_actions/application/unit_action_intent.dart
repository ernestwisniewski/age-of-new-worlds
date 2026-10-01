import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';

/// A routine toolbar control captured for one unit and authoritative query.
final class UnitActionIntent {
  const UnitActionIntent({
    required this.action,
    required this.unitId,
    required this.actorPlayerId,
    required this.stamp,
    required this.scope,
    required this.queryCorrelationId,
    required this.options,
  });

  final UnitActionKindView action;
  final String unitId;
  final String actorPlayerId;
  final SessionStampView stamp;
  final Object? scope;
  final int queryCorrelationId;
  final UnitActionOptionsView options;
}
