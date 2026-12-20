import '../../local_game/application/local_game_session_port.dart';
import '../../map/application/map_session_port.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/player_map_view.dart';

/// A validated save can be listed or transferred without loading its artwork.
final class InspectedGameSaveView {
  const InspectedGameSaveView({
    required this.mapId,
    required this.player,
    required this.controlPlan,
  });

  final String mapId;
  final PlayerMapView player;
  final LocalMatchControlPlanView controlPlan;
}

final class OpenedGameSaveView implements InspectedGameSaveView {
  const OpenedGameSaveView({required this.scene, required this.controlPlan});

  final MapScene scene;
  @override
  final LocalMatchControlPlanView controlPlan;

  @override
  String get mapId => scene.map.mapId;

  @override
  PlayerMapView get player => scene.player;
}

abstract interface class GameSaveSessionPort {
  Future<String> exportSaveDocument();

  Future<InspectedGameSaveView> inspectSaveDocument({
    required MapAssetPaths assets,
    required String document,
  });

  Future<OpenedGameSaveView> openSaveDocument({
    required MapAssetPaths assets,
    required String document,
  });
}

final class GameSaveSessionException implements Exception {
  const GameSaveSessionException({
    required this.code,
    required this.message,
    this.diagnosticCause,
    this.diagnosticStackTrace,
  });

  final String code;
  final String message;
  final Object? diagnosticCause;
  final StackTrace? diagnosticStackTrace;

  @override
  String toString() => 'GameSaveSessionException($code): $message';
}
