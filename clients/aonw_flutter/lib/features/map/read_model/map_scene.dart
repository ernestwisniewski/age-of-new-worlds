import 'map_reference_bundle.dart';
import 'map_view.dart';
import 'player_map_view.dart';

final class MapScene {
  const MapScene({
    required this.map,
    required this.reference,
    required this.player,
  });

  final MapView map;
  final MapReferenceBundle reference;
  final PlayerMapView player;

  /// A route can end beyond explored territory even with a unit selected.
  MapTileView? knownTileAt(MapHexCoordinate coordinate) =>
      player.fog.visibilityAt(coordinate) == MapFogVisibilityView.hidden
      ? null
      : map.tileAt(coordinate);

  MapScene withPlayer(PlayerMapView value) =>
      MapScene(map: map, reference: reference, player: value);
}
