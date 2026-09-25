import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/audio/application/game_audio_port.dart';
import '../../features/audio/infrastructure/audioplayers_device.dart';
import '../../features/audio/infrastructure/game_audio_runtime.dart';
import '../../features/map/application/game_session_capabilities.dart';
import '../../features/map/infrastructure/engine_game_session_gateway.dart';
import '../../features/map/infrastructure/gamepad_map_input_source.dart';
import '../../features/map/presentation/input/map_input.dart';
import '../../features/map/presentation/map_presentation_controller.dart';
import '../../features/multiplayer/application/multiplayer_coordinator.dart';
import '../../features/multiplayer/infrastructure/auth_token_store.dart';
import '../../features/multiplayer/infrastructure/multiplayer_match_document_source.dart';
import '../../features/multiplayer/infrastructure/server_connection_config.dart';
import '../../features/multiplayer/infrastructure/serverpod_game_session_gateway.dart';
import '../../features/multiplayer/infrastructure/serverpod_multiplayer_access.dart';
import '../../features/multiplayer/infrastructure/serverpod_multiplayer_session.dart';
import '../../features/multiplayer/infrastructure/serverpod_replay_session_gateway.dart';
import '../../features/multiplayer/presentation/multiplayer_access_controller.dart';
import '../../features/multiplayer/presentation/multiplayer_controller.dart';
import '../../features/onboarding/application/first_turn_guide_progress.dart';
import '../../features/onboarding/infrastructure/shared_preferences_first_turn_guide_store.dart';
import '../../features/replay/infrastructure/atomic_local_replay_store.dart';
import '../../features/replay/presentation/replay_presentation_controller.dart';
import '../../features/save_game/application/local_save_store.dart';
import '../../features/save_game/application/local_save_transfer.dart';
import '../../features/save_game/infrastructure/atomic_local_save_store.dart';
import '../../features/save_game/infrastructure/platform_local_save_transfer.dart';
import '../../features/settings/application/client_settings_store.dart';
import '../../features/settings/application/window_settings_coordinator.dart';
import '../../features/settings/infrastructure/platform_game_window.dart';
import '../../features/settings/infrastructure/shared_preferences_client_settings_store.dart';
import '../../features/settings/infrastructure/shared_preferences_window_settings_store.dart';
import '../../features/settings/presentation/client_settings_controller.dart';
import '../../features/settings/presentation/window_settings_controller.dart';
import '../../game/aonw_flame_game.dart';
import '../navigation/aonw_app.dart';
import '../navigation/aonw_router.dart';
import '../platform/app_platform_actions.dart';
import '../telemetry/client_telemetry.dart';

final class AppComposition {
  AppComposition({
    required GameSessionCapabilities capabilities,
    LocalSaveStore? saveStore,
    LocalSaveTransferPort? saveTransfer,
    ReplayPresentationController? replayController,
    MapInputSource? mapInputSource,
    ClientSettingsStore? settingsStore,
    FirstTurnGuideStore? guideStore,
    WindowSettingsController? windowSettingsController,
    GameAudioPort? audio,
    AonwFlameGame Function() flameGameFactory = AonwFlameGame.new,
    ClientTelemetry telemetry = const NoOpClientTelemetry(),
    MultiplayerAccessController? multiplayerAccessController,
    MultiplayerController? multiplayerController,
    AppExitRequest? onExit,
    ExternalUriOpen? openExternalUri,
    AonwRoute initialRoute = AonwRoute.menu,
  }) : root = AonwApp(
         mapController: MapPresentationController(
           capabilities: capabilities,
           saveStore: saveStore,
           saveTransfer: saveTransfer,
           onlineArchive: multiplayerController,
           replayCapture: replayController,
           guideStore: guideStore,
         ),
         mapInputSource: mapInputSource,
         audio: audio,
         windowSettingsController: windowSettingsController,
         flameGameFactory: flameGameFactory,
         telemetry: telemetry,
         multiplayerAccessController: multiplayerAccessController,
         multiplayerController: multiplayerController,
         onExit: onExit,
         openExternalUri: openExternalUri,
         replayController: replayController,
         initialRoute: initialRoute,
         settingsController: settingsStore == null
             ? ClientSettingsController.ephemeral()
             : ClientSettingsController(store: settingsStore),
       );

  factory AppComposition.production({
    ClientTelemetry telemetry = const DebugClientTelemetry(),
  }) {
    final gateway = EngineGameSessionGateway(assets: rootBundle);
    final serverConfig = ServerConnectionConfig.production();
    final multiplayerSession = ServerpodMultiplayerSession(
      config: serverConfig,
      tokenStore: const SecureAuthTokenStore(),
    );
    final replayController = ReplayPresentationController(
      session: gateway.replaySession,
      viewerCapabilities: gateway.capabilities,
      networkSession: ServerpodReplaySessionGateway(
        gameplay: gateway,
        multiplayer: multiplayerSession,
      ),
      store: AtomicLocalReplayStore.production(),
    );
    final multiplayerAccessController = MultiplayerAccessController(
      access: ServerpodMultiplayerAccess(config: serverConfig),
      timeout: serverConfig.requestTimeout,
    );
    final multiplayerController = MultiplayerController(
      MultiplayerCoordinator(
        session: multiplayerSession,
        documents: AssetMultiplayerMatchDocumentSource(assets: rootBundle),
      ),
    );
    final networkGame = ServerpodGameSessionGateway(
      gameplay: gateway,
      multiplayer: multiplayerSession,
    );
    return AppComposition(
      capabilities: gateway.capabilities.withNetworkGame(networkGame),
      saveStore: AtomicLocalSaveStore.production(),
      saveTransfer: const PlatformLocalSaveTransfer(),
      replayController: replayController,
      mapInputSource: GamepadMapInputSource(),
      settingsStore: SharedPreferencesClientSettingsStore(),
      guideStore: SharedPreferencesFirstTurnGuideStore(),
      windowSettingsController: WindowSettingsController(
        WindowSettingsCoordinator(
          window: PlatformGameWindow(),
          store: SharedPreferencesWindowSettingsStore(),
        ),
      ),
      audio: GameAudioRuntime(device: AudioplayersDevice()),
      multiplayerAccessController: multiplayerAccessController,
      multiplayerController: multiplayerController,
      onExit: SystemNavigator.pop,
      openExternalUri: _openExternalUri,
      telemetry: telemetry,
    );
  }

  final AonwApp root;
}

Future<bool> _openExternalUri(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
