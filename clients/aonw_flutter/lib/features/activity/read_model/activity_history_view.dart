import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/turn_activity_view.dart';
import 'activity_fact_view.dart';

enum ActivityCategoryView { combat, city, diplomacy, technology, other }

final class ActivitySubjectView {
  const ActivitySubjectView({
    required this.id,
    required this.ownerPlayerId,
    required this.name,
    required this.coordinate,
    this.unitKind,
  });
  final String id;
  final String ownerPlayerId;
  final String name;
  final MapHexCoordinate coordinate;
  final VisibleUnitKind? unitKind;
}

final class ActivityEntryView {
  ActivityEntryView({
    required this.sequence,
    required this.revision,
    required this.turn,
    required this.category,
    required this.kind,
    required List<ActivitySubjectView> subjects,
    List<ActivityFactView> facts = const [],
    this.coordinate,
  }) : subjects = List.unmodifiable(subjects),
       facts = List.unmodifiable(facts);
  final int sequence;
  final int revision;
  final int turn;
  final ActivityCategoryView category;
  final TurnActivityKindView kind;
  final List<ActivitySubjectView> subjects;
  final List<ActivityFactView> facts;
  final MapHexCoordinate? coordinate;
}

final class ActivityHistoryView {
  ActivityHistoryView({
    required this.stamp,
    required this.recipientPlayerId,
    required this.currentTurn,
    required this.startedAtRevision,
    required this.truncated,
    required this.category,
    required this.nextBeforeSequence,
    required List<ActivityEntryView> entries,
  }) : entries = List.unmodifiable(entries);
  final SessionStampView stamp;
  final String recipientPlayerId;
  final int currentTurn;
  final int startedAtRevision;
  final bool truncated;
  final ActivityCategoryView? category;
  final int? nextBeforeSequence;
  final List<ActivityEntryView> entries;
}
