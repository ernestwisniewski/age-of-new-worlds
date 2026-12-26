import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../design_system/aonw_tokens.dart';
import '../../features/cities/application/city_state.dart';
import '../../features/cities/read_model/city_view.dart';
import '../../features/map/application/map_interaction_state.dart';
import '../../features/map/presentation/map_target_feedback.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/player_map_view.dart';
import 'map_canvas_clip.dart';
import 'map_interaction_geometry.dart';
import 'static_map_layers.dart';

part 'city_management_overlay_rendering.dart';

enum MapCityManagementHexKind {
  growthCandidate,
  growthRecommended,
  workedManual,
  workedAuto,
  workedIdle,
  workedLocked,
}

final class MapCityManagementOverlayLayerComponent extends Component
    with HasVisibility {
  MapCityManagementOverlayLayerComponent() : super(priority: 55) {
    isVisible = false;
  }

  List<_CityManagementHexGeometry> _hexes = const [];
  bool _dimmed = false;
  String? _signature;
  var _geometryBuildCount = 0;
  var _renderedHexCount = 0;
  var _disposedPictureCount = 0;

  @visibleForTesting
  int get debugRenderedHexCount => _renderedHexCount;

  @visibleForTesting
  int get debugDisposedPictureCount => _disposedPictureCount;

  @visibleForTesting
  int get debugHexCount => _hexes.length;

  @visibleForTesting
  int get debugGeometryBuildCount => _geometryBuildCount;

  @visibleForTesting
  bool get debugDimmed => _dimmed;

  @visibleForTesting
  List<MapCityManagementHexKind> get debugKinds =>
      List.unmodifiable(_hexes.map((value) => value.kind));

  @visibleForTesting
  List<MapHexCoordinate> get debugCoordinates =>
      List.unmodifiable(_hexes.map((value) => value.coordinate));

  @visibleForTesting
  List<YieldValueView?> get debugTileYields =>
      List.unmodifiable(_hexes.map((value) => value.tileYield));

  void applyManagement(
    MapStaticRenderCache cache,
    MapInteractionState interaction,
    PlayerMapView player,
  ) {
    final city = currentManagedCity(interaction, player);
    final input = _cityManagementInput(cache, city, player.fog);
    if (input == null || input.hexes.isEmpty) {
      clearLayer();
      return;
    }
    final signature = _cityManagementSignature(cache, input);
    if (_signature == signature) return;
    _signature = signature;
    _dimmed = input.dimmed;
    _disposePictures();
    _hexes = List.unmodifiable([
      for (final hex in input.hexes)
        _CityManagementHexGeometry(
          coordinate: hex.coordinate,
          path: mapProjectedTopFacePath(cache, hex.coordinate),
          center: mapProjectedTopFaceCenter(cache, hex.coordinate),
          kind: hex.kind,
          tileYield: hex.tileYield,
        ),
    ]);
    for (final hex in _hexes) {
      final recorder = ui.PictureRecorder();
      _paintManagementHex(ui.Canvas(recorder), hex);
      hex.picture = recorder.endRecording();
    }
    _geometryBuildCount += 1;
    isVisible = true;
  }

  void clearLayer() {
    _disposePictures();
    _renderedHexCount = 0;
    _hexes = const [];
    _dimmed = false;
    _signature = null;
    isVisible = false;
  }

  void _disposePictures() {
    for (final hex in _hexes) {
      hex.picture.dispose();
      _disposedPictureCount += 1;
    }
  }

  @override
  void onRemove() {
    clearLayer();
    super.onRemove();
  }

  @override
  void render(ui.Canvas canvas) {
    _renderedHexCount = 0;
    if (!isVisible) return;
    _renderCityManagement(canvas);
  }
}

final class _CityManagementInput {
  const _CityManagementInput({required this.hexes, required this.dimmed});

  final List<_CityManagementHexInput> hexes;
  final bool dimmed;
}

final class _CityManagementHexInput {
  const _CityManagementHexInput({
    required this.coordinate,
    required this.kind,
    required this.tileYield,
  });

  final MapHexCoordinate coordinate;
  final MapCityManagementHexKind kind;
  final YieldValueView? tileYield;
}

final class _CityManagementHexGeometry {
  _CityManagementHexGeometry({
    required this.coordinate,
    required this.path,
    required this.center,
    required this.kind,
    required this.tileYield,
  });

  final MapHexCoordinate coordinate;
  final ui.Path path;
  final ui.Offset center;
  late final ui.Picture picture;
  // Expanded while recording labels and badges, including long yield values.
  late ui.Rect bounds = path.getBounds().inflate(4);
  final MapCityManagementHexKind kind;
  final YieldValueView? tileYield;
}

_CityManagementInput? _cityManagementInput(
  MapStaticRenderCache cache,
  CityState? city,
  MapFogView fog,
) {
  final mode = city?.managementMode;
  final inspection = city?.inspection;
  if (city == null || mode == null || inspection == null) return null;
  bool visible(MapHexCoordinate coordinate) =>
      cache.tilePaths.containsKey(coordinate) &&
      fog.visibilityAt(coordinate) == MapFogVisibilityView.visible;
  final hexes = switch (mode) {
    CityManagementMode.workedHexes => _workedHexInputs(inspection, visible),
    CityManagementMode.expansion => _expansionHexInputs(inspection, visible),
  };
  return _CityManagementInput(hexes: hexes, dimmed: city.commandPending);
}

List<_CityManagementHexInput> _workedHexInputs(
  CityInspectionView inspection,
  bool Function(MapHexCoordinate) visible,
) {
  final worked = inspection.workedHexes;
  final yields = <MapHexCoordinate, YieldValueView>{};
  for (final entry in inspection.tileContributions) {
    yields.update(
      entry.coordinate,
      (prior) => YieldValueView(
        food: prior.food + entry.value.food,
        production: prior.production + entry.value.production,
        gold: prior.gold + entry.value.gold,
        defense: prior.defense + entry.value.defense,
      ),
      ifAbsent: () => entry.value,
    );
  }
  return [
    for (final coordinate in worked.controlledHexes)
      if (visible(coordinate))
        _CityManagementHexInput(
          coordinate: coordinate,
          kind: _workedKind(worked, coordinate),
          tileYield: yields[coordinate],
        ),
  ];
}

MapCityManagementHexKind _workedKind(
  CityWorkedHexOptionsView worked,
  MapHexCoordinate coordinate,
) {
  // The engine offers removal of existing pins even at the manual limit.
  if (!worked.availableHexes.contains(coordinate)) {
    return MapCityManagementHexKind.workedLocked;
  }
  if (worked.selectedHexes.contains(coordinate)) {
    return MapCityManagementHexKind.workedManual;
  }
  return worked.effectiveHexes.contains(coordinate)
      ? MapCityManagementHexKind.workedAuto
      : MapCityManagementHexKind.workedIdle;
}

List<_CityManagementHexInput> _expansionHexInputs(
  CityInspectionView inspection,
  bool Function(MapHexCoordinate) visible,
) {
  final expansion = inspection.expansion;
  final recommended =
      expansion.preferredHex ??
      (expansion.candidates.isEmpty
          ? null
          : expansion.candidates.first.coordinate);
  return List.unmodifiable([
    for (final candidate in expansion.candidates)
      if (visible(candidate.coordinate))
        _CityManagementHexInput(
          coordinate: candidate.coordinate,
          kind: candidate.coordinate == recommended
              ? MapCityManagementHexKind.growthRecommended
              : MapCityManagementHexKind.growthCandidate,
          tileYield: candidate.tileYield,
        ),
  ]);
}

String _cityManagementSignature(
  MapStaticRenderCache cache,
  _CityManagementInput input,
) {
  final buffer = StringBuffer()
    ..write(identityHashCode(cache))
    ..write('|')
    ..write(input.dimmed);
  for (final hex in input.hexes) {
    final value = hex.tileYield;
    buffer
      ..write('|')
      ..write(hex.coordinate.col)
      ..write(',')
      ..write(hex.coordinate.row)
      ..write(':')
      ..write(hex.kind.index)
      ..write(':')
      ..write(value?.food)
      ..write(',')
      ..write(value?.production)
      ..write(',')
      ..write(value?.gold)
      ..write(',')
      ..write(value?.defense);
  }
  return buffer.toString();
}
