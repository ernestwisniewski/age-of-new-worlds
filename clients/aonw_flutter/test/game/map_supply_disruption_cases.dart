part of 'map_supply_layer_test.dart';

const _gate = (col: 0, row: 1);
const _rear = (col: 5, row: 1);

void _disruptions() {
  for (final (mode, width, zoom) in [
    (MapViewMode.graphic, 320, .5),
    (MapViewMode.tile, 1024, 1.0),
  ]) {
    test(
      'cut, threatened and blocked roads have distinct ink in $mode',
      () async {
        final selected = _disrupted().copyWith(viewMode: mode);
        final snapshot = _snapshot(selected, player: _army);
        final cache = MapStaticRenderCache.build(snapshot.map);
        final layer = MapSupplyLayer()..applySnapshot(cache, snapshot);
        final pixels = await _render(layer, width, zoom);
        ui.Offset center(MapHexCoordinate hex) =>
            mapProjectedTopFaceCenter(cache, hex);

        // Only a blockade on the selected delivery has a filled red badge.
        final selectedBadge = pixels(center(_link) + const ui.Offset(36, -16));
        final otherBadge = pixels(center(_gate) + const ui.Offset(36, -16));
        expect(selectedBadge.red, greaterThan(200));
        expect(otherBadge.red, lessThan(80));
        final cut = pixels(center(_delivery));
        expect(cut.red, greaterThan(cut.green));
        final outline = mapProjectedTopFaceCorners(
          cache,
          _delivery,
          scale: .82,
        );
        final edge = pixels((outline[4] + outline[5]) / 2);
        expect(edge.alpha, greaterThan(185));
        expect(edge.red, greaterThan(edge.green * 1.5));

        final warning = mapProjectedTopFaceCorners(cache, _road, scale: .82);
        final amber = pixels(ui.Offset.lerp(warning[4], warning[5], .25)!);
        final gap = pixels((warning[4] + warning[5]) / 2);
        expect(amber.red, greaterThan(amber.green));
        expect(amber.green, greaterThan(amber.blue));
        expect(gap.alpha, lessThan(amber.alpha));
        final minus = pixels(center(_unit) + const ui.Offset(-30, -18));
        expect(minus.red, greaterThan(minus.green * 1.5));
      },
    );
  }

  test('an off-path dispatch blockade stays marked during a move preview', () {
    final selected = _disrupted(pathBlockades: const [_gate, _link]);
    final cache = MapStaticRenderCache.build(_scene.map);
    final layer = MapSupplyLayer();
    for (final state in [selected, _move(selected, _delivery)]) {
      layer.applySnapshot(cache, _snapshot(state, player: _army));
      expect(
        layer.debugSymbols.where((s) => s == 'pathBlockade'),
        hasLength(2),
      );
      expect(layer.debugSymbols, isNot(contains('blockade')));
      expect(layer.debugGeometryBuildCount, 1);
    }
    expect(layer.debugDestination, SupplyCoverage.none);
  });

  test(
    'cut badges are per visible own stack and clear with outdated reports',
    () {
      final selected = _disrupted(
        affected: const {_id, 'stack', 'rear', 'supplied', 'enemy', 'removed'},
      );
      final cache = MapStaticRenderCache.build(_scene.map);
      final layer = MapSupplyLayer();
      Iterable<String> cutUnits() =>
          layer.debugSymbols.where((s) => s == 'cutUnit');
      final snapshot = _snapshot(selected, player: _army);
      layer.applySnapshot(cache, snapshot);
      expect(cutUnits(), hasLength(2));
      final fogged = targetFeedbackPlayer(
        _army,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [_city, _unit],
          discoveredHexes: const [_rear, _link],
        ),
      );
      layer.applySnapshot(cache, _snapshot(selected, player: fogged));
      expect(layer.debugSymbols, ['cutUnit']);
      expect(layer.debugPathCount, 0);
      for (final changed in [
        targetFeedbackPlayer(_army, actorPlayerId: 'other'),
        targetFeedbackPlayer(
          _army,
          stamp: testSessionStamp(stateDigest: 'a' * 64),
        ),
      ]) {
        layer.applySnapshot(cache, snapshot);
        layer.applySnapshot(cache, _snapshot(selected, player: changed));
        expect(layer.isVisible, isFalse);
        expect(layer.debugPathCount, 0);
        expect(layer.debugSymbols, isEmpty);
      }
    },
  );
}

MapInteractionState _disrupted({
  List<MapHexCoordinate> pathBlockades = const [_link],
  Set<String> affected = const {_id},
}) => _selection(
  cut: true,
  supplyMap: ArmySupplyMapView(
    city: const {},
    road: const {},
    path: _path,
    blockades: const {_gate, _link},
    threatened: const {_road},
    cutUnitIds: affected,
    disconnectedRoads: const {_gate, _link, _delivery},
    pathBlockades: pathBlockades,
  ),
);

final _army = testMapScene(
  cols: 25,
  rows: 4,
  cities: [testCityView(center: _city)],
  units: [
    for (final (id, hex) in [
      (_id, _unit),
      ('stack', _unit),
      ('rear', _rear),
      ('supplied', _direct),
      ('enemy', _gate),
    ])
      VisibleUnitView(
        id: id,
        name: id,
        ownerPlayerId: id == 'enemy' ? 'other' : 'preview-player',
        kind: VisibleUnitKind.warrior,
        posture: VisibleUnitPosture.active,
        coordinate: hex,
        movementUnits: 6,
        needsArmySupply: id != 'supplied',
        hasArmySupply: id == 'supplied',
      ),
  ],
).player;
