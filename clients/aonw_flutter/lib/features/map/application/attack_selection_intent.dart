import '../read_model/player_map_view.dart';

/// A transient choice among the current engine-provided attack targets.
final class AttackSelectionIntent {
  const AttackSelectionIntent({required this.unitId, required this.stamp});

  final String unitId;
  final SessionStampView stamp;
}
