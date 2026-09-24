part of 'protocol.dart';

/// Bounded reads of engine-owned recipient history.
abstract final class AonwActivityRequest {
  static AonwClientRequest history({
    required int expectedRevision,
    int? beforeSequence,
    AonwActivityCategory? category,
  }) => AonwClientRequest._({
    'type': 'query',
    'query': {
      'type': 'activityHistory',
      'expectedRevision': expectedRevision,
      'beforeSequence': beforeSequence,
      'category': category?.name,
    },
  });

  static AonwClientRequest timeline({required int expectedRevision}) =>
      AonwClientRequest._({
        'type': 'query',
        'query': {
          'type': 'activityTimeline',
          'expectedRevision': expectedRevision,
        },
      });
}
