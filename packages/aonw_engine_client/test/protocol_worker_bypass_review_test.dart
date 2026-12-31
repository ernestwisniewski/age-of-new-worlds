import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

const _start = {'col': 1, 'row': 2};
const _end = {'col': 2, 'row': 2};
const _road = {
  'destination': 'east',
  'path': [_start, _end],
  'buildHexes': [_end],
  'turns': 5,
  'gold': 2,
  'supply': 2,
};
const _bypass = {..._road, 'bypass': _end, 'restoredUnits': 2};
const _review = {
  'reason': 'betterRoute',
  'turns': 6,
  'segments': 2,
  'restoredUnits': 1,
};

AonwWorkerOptionsResult _read(
  Object? review, {
  List<Object?> plans = const [],
}) => AonwWorkerOptionsResult.fromJson({
  'type': 'workerOptions',
  'unitId': 'w1',
  'stamp': {
    'revision': 8,
    'stateDigest': 'b' * 64,
    'mapHash': 'a' * 64,
    'rulesetHash': 'c' * 64,
  },
  'coordinate': _start,
  'improvements': const <Object?>[],
  'blockedImprovements': const <Object?>[],
  'canAssign': false,
  'canBuildRoad': false,
  'roadBuildTurns': null,
  'roadRejectionCode': 'worker_road_unavailable',
  'automation': null,
  if (plans.isNotEmpty) 'roadPlans': plans,
  'bypassReview': review,
});

void main() {
  test('keeps remaining construction separate from the replacement plan', () {
    final options = _read(_review, plans: [_bypass]);
    final review = options.bypassReview!;
    expect(review.reason, AonwBypassReviewReason.betterRoute);
    expect((review.turns, review.segments, review.restoredUnits), (6, 2, 1));
    expect(options.roadPlans.single.turns, 5);
    expect(options.roadPlans.single.restoredUnits, 2);
    for (final reason in ['onTrack', 'unsafe', 'unneeded']) {
      final result = _read({
        ..._review,
        'reason': reason,
        'segments': 0,
        'restoredUnits': 0,
      });
      expect(result.bypassReview?.reason.name, reason);
      expect(result.roadPlans, isEmpty);
    }
    for (final reason in ['unsafe', 'unneeded']) {
      final result = _read(
        {
          ..._review,
          'reason': reason,
          'turns': 0xffffffff,
          'segments': 1200,
          'restoredUnits': 4096,
        },
        plans: [_bypass],
      );
      expect(result.bypassReview?.reason.name, reason);
      expect(result.roadPlans.single.bypass, isNotNull);
    }
  });

  test('rejects invalid review fields or inconsistent alternatives', () {
    for (final review in [
      null,
      ['onTrack', 2, 0, 0],
      {..._review, 'reason': 'arbitrary'},
      {..._review, 'reason': 'onTrack'},
      {..._review, 'turns': 0},
      {..._review, 'turns': 0x100000000},
      {..._review, 'segments': -1},
      {..._review, 'segments': 1201},
      {..._review, 'restoredUnits': 4097},
      {..._review, 'hidden': true},
      {..._review}..remove('segments'),
    ]) {
      expect(() => _read(review, plans: [_bypass]), throwsFormatException);
    }
    expect(() => _read(_review, plans: [_road]), throwsFormatException);
    expect(() => _read(_review), throwsFormatException);
  });
}
