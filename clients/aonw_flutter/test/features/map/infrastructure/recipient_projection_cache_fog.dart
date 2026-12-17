part of 'recipient_projection_cache_test.dart';

void _fogTests() {
  test('replaces fog atomically and rejects invalid visibility', () {
    final initial = _snapshot();
    final cache = _cache(initial);
    const fog = AonwPlayerFogView(
      enabled: true,
      discoveredHexes: [
        AonwCoordinate(col: 0, row: 0),
        AonwCoordinate(col: 1, row: 0),
      ],
      visibleHexes: [AonwCoordinate(col: 1, row: 0)],
      discoveredResources: [
        AonwDiscoveredResource(
          coordinate: AonwCoordinate(col: 0, row: 0),
          resource: AonwMapResource.wheat,
        ),
      ],
    );

    final after = cache.apply(
      _command(
        stamp: _stamp(revision: 1, stateDigest: 'd' * 64),
        patch: _patch(fromRevision: 0, toRevision: 1, turn: 1, fog: fog),
      ),
    );

    expect(after.fog, same(fog));
    final known = fog.discoveredResources.single;
    for (final deposits in [
      [known, known],
      const [
        AonwDiscoveredResource(
          coordinate: AonwCoordinate(col: 0, row: 1),
          resource: AonwMapResource.oil,
        ),
      ],
    ]) {
      expect(
        () => cache.replaceAfterResync(
          _snapshot(
            revision: 2,
            fog: AonwPlayerFogView(
              enabled: true,
              discoveredHexes: fog.discoveredHexes,
              visibleHexes: fog.visibleHexes,
              discoveredResources: deposits,
            ),
          ),
        ),
        throwsFormatException,
      );
      expect(cache.snapshot, same(after));
    }
    expect(
      () => cache.replaceAfterResync(
        _snapshot(
          revision: 2,
          fog: const AonwPlayerFogView(
            enabled: true,
            discoveredHexes: [AonwCoordinate(col: 0, row: 0)],
            visibleHexes: [AonwCoordinate(col: 1, row: 0)],
          ),
        ),
      ),
      throwsFormatException,
    );
    expect(cache.snapshot, same(after));
  });
}
