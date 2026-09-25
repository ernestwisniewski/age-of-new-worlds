import 'package:aonw_server/src/game/service/replay_checkpoint_cache.dart';
import 'package:test/test.dart';

void main() {
  test('returns only an earlier checkpoint with the exact archive proof', () {
    final cache = ReplayCheckpointCache()
      ..store('owner-archive', 0, {'state': 0})
      ..store('owner-archive', 128, {'state': 128})
      ..store('other-archive', 64, {'state': 64});
    expect(cache.nearest('owner-archive', 127)!.position, 0);
    expect(cache.nearest('owner-archive', 255)!.position, 128);
    expect(cache.nearest('changed-journal', 255), isNull);
    expect(cache.nearest('other-archive', 63), isNull);
    final result = cache.nearest('owner-archive', 128)!.result;
    result['state'] = 'mutated';
    expect(cache.nearest('owner-archive', 128)!.result, {'state': 128});
  });

  test(
    'evicts by recency, bounds retained bytes, and rejects oversized entries',
    () {
      final cache = ReplayCheckpointCache(capacity: 2, maximumBytes: 1200)
        ..store('a', 0, {'state': 0})
        ..store('a', 1, {'state': 1})
        ..nearest('a', 0)
        ..store('a', 2, {'state': 2});
      expect(cache.length, 2);
      expect(cache.nearest('a', 1)!.position, 0);
      expect(cache.retainedBytes, lessThanOrEqualTo(1200));
      final bytes = cache.retainedBytes;
      cache.store('a', 3, {'state': 'x' * 1000});
      expect(cache.length, 2);
      expect(cache.retainedBytes, bytes);
      for (var index = 0; index < 1000; index++) {
        cache.store('different-$index', index, {'state': index});
        expect(cache.retainedBytes, lessThanOrEqualTo(1200));
      }
      expect(cache.length, lessThanOrEqualTo(2));
    },
  );

  test('staged checkpoints are invisible until successful verification', () {
    final retained = ReplayCheckpointCache();
    final staged = ReplayCheckpointCache()..store('archive', 0, {'state': 0});
    expect(retained.nearest('archive', 0), isNull);
    retained.mergeVerified(staged);
    expect(retained.nearest('archive', 0)!.result, {'state': 0});
    expect(retained.retainedBytes, staged.retainedBytes);
    expect(() => ReplayCheckpointCache(capacity: 0), throwsArgumentError);
    expect(() => ReplayCheckpointCache(maximumBytes: 0), throwsArgumentError);
  });
}
