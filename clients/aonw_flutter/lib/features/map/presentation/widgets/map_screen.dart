import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_panel.dart';
import '../../../../game/aonw_flame_game.dart';
import '../../../../game/map/flame_map_camera.dart';
import '../../../../game/map/map_display_options.dart';
import '../../../../l10n/l10n.dart';
import '../../../audio/presentation/game_audio_actions.dart';
import '../../../combat/application/combat_preview_identity.dart';
import '../../../diplomacy/application/diplomacy_state.dart';
import '../../../diplomacy/presentation/diplomacy_notice_host.dart';
import '../../../local_game/application/local_ai_turn_state.dart';
import '../../../local_game/application/local_handoff_state.dart';
import '../../../local_game/presentation/local_handoff_overlay.dart';
import '../../../logistics/application/unit_logistics_state.dart';
import '../../../objectives/presentation/match_outcome_overlay.dart';
import '../../../onboarding/presentation/first_turn_guide_targets.dart';
import '../../../production/presentation/production_overlay.dart';
import '../../../production/presentation/production_requirement_inspector.dart';
import '../../../research/application/research_state.dart';
import '../../../save_game/application/local_save_state.dart';
import '../../../settings/application/client_gamepad_settings.dart';
import '../../../settings/presentation/client_settings_scope.dart';
import '../../../turns/application/automatic_turn_flow.dart';
import '../../../turns/application/pending_turn_action_cursor.dart';
import '../../../turns/application/turn_action_state.dart';
import '../../../turns/application/turn_presentation_queue.dart';
import '../../../turns/presentation/end_turn_risk_dialog.dart';
import '../../../turns/presentation/supply_bypass_monitor.dart';
import '../../../turns/presentation/supply_return_monitor.dart';
import '../../../turns/presentation/turn_banner.dart';
import '../../../turns/presentation/turn_hud.dart';
import '../../../turns/presentation/turn_route_alternative.dart';
import '../../../turns/presentation/turn_route_monitor.dart';
import '../../../turns/presentation/turn_route_risk_dialog.dart';
import '../../../turns/read_model/end_turn_risks.dart';
import '../../../turns/read_model/pending_turn_actions_view.dart';
import '../../../workers/read_model/worker_view.dart';
import '../../application/game_session_state.dart';
import '../../application/hex_inspection_state.dart';
import '../../application/map_coordinator.dart' show SupplyBypassChoice;
import '../../application/map_interaction_state.dart';
import '../../application/network_game_session_port.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../../read_model/player_map_view.dart';
import '../city_planning_presentation.dart';
import '../geometry/odd_q_flat_top_geometry.dart';
import '../input/map_action_palette_intent.dart';
import '../input/map_gamepad_cursor.dart';
import '../input/map_gamepad_input.dart';
import '../input/map_gamepad_navigation.dart';
import '../input/map_hex_selection_palette_intent.dart';
import '../input/map_input.dart';
import '../input/map_keyboard_shortcuts.dart';
import '../input/map_viewport_intent.dart';
import '../map_action_palette_view.dart';
import '../map_audio.dart';
import '../map_feedback_labels.dart';
import '../map_hex_selection_palette_view.dart';
import '../map_presentation_controller.dart';
import '../map_render_snapshot.dart';
import '../map_road_plan.dart';
import '../map_route_review.dart';
import '../map_supply.dart';
import '../map_target_feedback.dart';
import 'flame_map_viewport.dart';
import 'hex_inspection_overlay.dart';
import 'map_bottom_dock.dart';
import 'map_gamepad_region.dart';
import 'map_hud_panels.dart';
import 'map_options_glyph.dart';
import 'map_quick_options.dart';
import 'map_selection_overlay.dart';
import 'map_selection_section.dart';
import 'map_status.dart';
import 'map_supply_controls.dart';
import 'map_supply_notice.dart';
import 'network_game_status_overlay.dart';

part 'map_screen_action_palette.dart';
part 'map_screen_automation.dart';
part 'map_screen_binding.dart';
part 'map_screen_bypass_review.dart';
part 'map_screen_bottom_dock.dart';
part 'map_screen_city_planning.dart';
part 'map_screen_combat.dart';
part 'map_screen_cursor.dart';
part 'map_screen_gamepad.dart';
part 'map_screen_hex_selection_palette.dart';
part 'map_screen_keyboard.dart';
part 'map_screen_lifecycle.dart';
part 'map_screen_menu.dart';
part 'map_screen_options.dart';
part 'map_screen_ready.dart';
part 'map_screen_route_change.dart';
part 'map_screen_route_map.dart';
part 'map_screen_save.dart';
part 'map_screen_scene.dart';
part 'map_screen_supply.dart';
part 'map_screen_turn_review.dart';

final class MapScreen extends StatefulWidget {
  const MapScreen({
    required this.controller,
    this.inputSource,
    this.onOpenSettings,
    this.onReturnToMenu,
    this.flameGameFactory = AonwFlameGame.new,
    this.routeObserver,
    this.autoLoad = true,
    this.interactionEnabled = true,
    super.key,
  });

  final MapPresentationController controller;
  final MapInputSource? inputSource;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onReturnToMenu;
  final AonwFlameGame Function() flameGameFactory;
  final RouteObserver<ModalRoute<void>>? routeObserver;
  final bool autoLoad;
  final bool interactionEnabled;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

final class _MapScreenState extends State<MapScreen>
    with WidgetsBindingObserver, RouteAware, SingleTickerProviderStateMixin {
  late AonwFlameGame _flameGame;
  GlobalKey _turnCommandActionKey = GlobalKey(debugLabel: 'AoNW turn command');
  Object? _turnCommandScope;
  Object? _attackPreviewFocusKey;
  final _selectionDockKey = GlobalKey(debugLabel: 'AoNW map selection');
  final _supplyLegendKey = GlobalKey(debugLabel: 'AoNW supply legend');
  ({Object scope, Object plan, MapReviewCamera? camera})? _planFrame;
  final _guideTargets = FirstTurnGuideTargets();
  final _empireNavigation = MapEmpireNavigation();
  late final _cityPlanning = CityPlanningPresentation(
    onChanged: (value) => _flameGame.setCityPlanning(value),
  );
  bool _planningEnabled = false;
  final _withdrawalFocus = FocusNode(debugLabel: 'AoNW withdrawal preview');
  late FocusNode _flameFocusNode;
  late AppLifecycleState _lifecycleState;
  late Ticker _gamepadTicker;
  late final MapGamepadNavigation _gamepadNavigation;
  ModalRoute<void>? _subscribedRoute;
  var _routeVisible = true;
  var _gamepadAvailable = true;
  var _flameGeneration = 0;
  var _sceneEpoch = 0;
  var _gamepadOwnerGeneration = 0;
  var _keyboardInputGeneration = 0;
  var _turnFocusGeneration = 0;
  StreamSubscription<MapInputCommand>? _inputSubscription;
  StreamSubscription<MapGamepadInput>? _continuousInputSubscription;
  final _gamepadCursor = MapGamepadCursor();
  ClientGamepadSettings _gamepadSettings = const ClientGamepadSettings();
  MapGamepadInput _gamepadInput = MapGamepadInput.idle;
  MapGamepadFrameController _gamepadFrames = MapGamepadFrameController();
  Duration? _lastGamepadElapsed;
  AonwLocalizations? _localizations;
  final _routeMonitor = TurnRouteMonitor();
  final _supplyMonitor = SupplyReturnMonitor();
  final _bypassMonitor = SupplyBypassMonitor();
  _StoppedReturn? _stoppedReturn;
  Object? _routeReviewPause;
  ({
    Object scope,
    Set<String> units,
    Set<String> bypasses,
    Map<String, MapHexCoordinate> stopped,
  })?
  _remainingRouteReview;
  ({_RouteReview review, String id})? _pendingBypass;
  _TurnReview? _turnReview;
  Object? _supplySelection;
  Object? _supplyRequest;
  Object? _reviewedTurn;
  final _automaticFlow = AutomaticTurnFlow();
  Object? _automaticObserved;
  var _automaticGeneration = 0;
  var _automaticQueued = false;
  Object? _automaticOperation;
  var _automaticDirty = false;
  var _automaticDisposed = false;
  var _automaticSettingsReady = false;

  void _updateSupply(VoidCallback update) => setState(update);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycleState =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    _gamepadTicker = createTicker(_tickGamepad);
    _flameFocusNode = FocusNode(debugLabel: 'AoNW Flame viewport')
      ..addListener(_invalidateKeyboardInput);
    _gamepadNavigation = MapGamepadNavigation(
      onOwnerChanged: () {
        _gamepadOwnerGeneration += 1;
        _interruptAutomaticTurn();
        _flameGame.setKeyboardPanDirection(x: 0, y: 0);
        _gamepadFrames.prime(_gamepadInput);
      },
      returnToMap: _flameFocusNode.requestFocus,
    );
    _flameGame = widget.flameGameFactory();
    _flameGame.setSoundSink(context.playMapSound);
    _flameGame.setHexIntentSink(_handleHexIntent);
    _flameGame.setActionPaletteIntentSink(_handleActionPaletteIntent);
    _flameGame.setHexSelectionPaletteIntentSink(
      _handleHexSelectionPaletteIntent,
    );
    widget.controller.addListener(_synchronizeFlameScene);
    widget.controller.bindCommandEffects(_flameGame.waitForCommandEffects);
    widget.controller.bindInteractionSounds(_playInteractionSound);
    widget.controller.cursor.addListener(_synchronizeFlameCursor);
    _listenToInput(widget.inputSource);
    if (widget.autoLoad) widget.controller.load();
    _synchronizeFlameScene();
    _synchronizeFlameCursor();
    _synchronizeFlameLifecycle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _localizations = context.aonwL10n;
    _subscribeToRoute();
    _synchronizeFlameScene();
  }

  @override
  void didUpdateWidget(MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateInspectionBinding(oldWidget);
    if (oldWidget.inputSource != widget.inputSource) {
      _listenToInput(widget.inputSource);
    }
    if (oldWidget.flameGameFactory != widget.flameGameFactory) {
      _installFreshFlameGame();
    }
    if (oldWidget.routeObserver != widget.routeObserver) {
      oldWidget.routeObserver?.unsubscribe(this);
      _subscribedRoute = null;
      _subscribeToRoute();
    }
    if (widget.autoLoad &&
        (oldWidget.controller != widget.controller || !oldWidget.autoLoad)) {
      widget.controller.load();
    }
    _synchronizeFlameScene();
    _synchronizeFlameCursor();
    _synchronizeFlameLifecycle();
  }

  @override
  void dispose() {
    _cityPlanning.dispose();
    _automaticDisposed = true;
    _automaticGeneration += 1;
    widget.controller.bindInteractionSounds(null);
    widget.controller.bindCommandEffects(null);
    _flameGame.skipEffects();
    _flameGame.setViewportActive(false);
    WidgetsBinding.instance.removeObserver(this);
    widget.routeObserver?.unsubscribe(this);
    widget.controller.removeListener(_synchronizeFlameScene);
    widget.controller.cursor.removeListener(_synchronizeFlameCursor);
    unawaited(_inputSubscription?.cancel());
    unawaited(_continuousInputSubscription?.cancel());
    _gamepadTicker.dispose();
    _gamepadNavigation.dispose();
    _flameGame.setHexIntentSink(null);
    _flameGame.setSoundSink(null);
    _flameGame.setActionPaletteIntentSink(null);
    _flameGame.setHexSelectionPaletteIntentSink(null);
    _withdrawalFocus.dispose();
    _flameFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _invalidateKeyboardInput();
    _turnFocusGeneration += 1;
    _lifecycleState = state;
    _synchronizeFlameLifecycle();
  }

  @override
  void didPush() => _setRouteVisible(true);

  @override
  void didPopNext() => _setRouteVisible(true);

  @override
  void didPushNext() => _setRouteVisible(false);

  @override
  void didPop() => _setRouteVisible(false);

  @override
  Widget build(BuildContext context) => FirstTurnGuideTargetScope(
    targets: _guideTargets,
    child: MapGamepadNavigationScope(
      navigation: _gamepadNavigation,
      child: ExcludeFocus(
        excluding: !widget.interactionEnabled,
        child: AbsorbPointer(
          absorbing: !widget.interactionEnabled,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: _buildState,
          ),
        ),
      ),
    ),
  );

  Widget _buildState(BuildContext context, Widget? child) {
    final state = widget.controller.state;
    _applyClientSettings(context);
    _synchronizeTurnCommandIdentity();
    return switch (state) {
      GameSessionLoading() => const LoadingMap(),
      GameSessionFailure(:final code) => MapFailure(
        code: code,
        retry: widget.controller.load,
      ),
      GameSessionReady() => _hudFrame(
        context,
        _ReadyMap(
          turnReview: _reviewDialog(),
          empireNavigation: _empireNavigation,
          scene: state.scene,
          interaction: state.interaction,
          turnPresentations: state.turnPresentations,
          turnAction: state.turnAction,
          research: state.research,
          diplomacy: state.diplomacy,
          localAiTurn: state.localAiTurn,
          localHandoff: state.localHandoff,
          localSave: state.localSave,
          inspection: state.inspection,
          controller: widget.controller,
          interactionEnabled: widget.interactionEnabled,
          onInput: _handleInput,
          onTurnShortcut: _handleKeyboardTurnShortcut,
          onPrimaryTurnAction: _handleHudPrimaryTurnAction,
          onNavigateTurn: _handleHudTurnNavigation,
          onSelectTurnAction: _handleHudSelectTurnAction,
          commandActionKey: _turnCommandActionKey,
          canPanKeyboard: () => _keyboardMapInputAvailable,
          onOpenSettings: widget.onOpenSettings,
          onReturnToMenu: widget.onReturnToMenu,
          flameGame: _flameGame,
          flameGeneration: _flameGeneration,
          flameFocusNode: _flameFocusNode,
          selectionDockKey: _selectionDockKey,
          supplyLegendKey: _supplyLegendKey,
          withdrawalFocus: _withdrawalFocus,
          onFocusWithdrawal: _focusWithdrawal,
          gamepadNavigation: _gamepadNavigation,
          onRetryFlame: _retryFlame,
          onSelectHexPaletteIntent: _hexPaletteHandlerFor(state),
        ),
      ),
    };
  }

  void _showTurnReview(_TurnReview? review) {
    setState(() => _turnReview = review);
  }

  void _installFreshFlameGame() {
    _turnFocusGeneration += 1;
    _gamepadCursor.reset();
    widget.controller.silencePendingInteractionSounds();
    _flameGame.setSoundSink(null);
    _flameGame.skipEffects();
    _flameGame.setViewportActive(false);
    _flameGame.setHexIntentSink(null);
    _flameGame.setActionPaletteIntentSink(null);
    _flameGame.setHexSelectionPaletteIntentSink(null);
    _flameGame = widget.flameGameFactory();
    _flameGame.setSoundSink(context.playMapSound);
    widget.controller.bindCommandEffects(_flameGame.waitForCommandEffects);
    _flameGame.setHexIntentSink(_handleHexIntent);
    _flameGame.setActionPaletteIntentSink(_handleActionPaletteIntent);
    _flameGame.setHexSelectionPaletteIntentSink(
      _handleHexSelectionPaletteIntent,
    );
    _flameGeneration += 1;
    _synchronizeFlameCursor();
  }

  void _retryFlame() {
    setState(_installFreshFlameGame);
    _synchronizeFlameScene();
    _synchronizeFlameCursor();
    _synchronizeFlameLifecycle();
  }

  void _handleInput(MapInputCommand command) {
    final state = _mapInputReady(command);
    if (state == null) return;
    if (_gamepadNavigation.handlePanelKeyboardCommand(command)) return;
    if (command == MapInputCommand.inspectHex) {
      widget.controller.inspectMapCoordinate(
        widget.controller.cursor.value ??
            state.interaction.selected ??
            _viewportCenterHex ??
            MapInputCursor.initial(state.scene.map),
      );
      return;
    }
    _handleReadyInput(state, command);
  }

  void _handleReadyInput(GameSessionReady state, MapInputCommand command) {
    switch (command) {
      case MapInputCommand.activate:
        widget.controller.select(
          widget.controller.cursor.value ??
              state.interaction.selected ??
              MapInputCursor.initial(state.scene.map),
        );
      case MapInputCommand.cancel:
        widget.controller.cancelInteraction();
      case MapInputCommand.inspectHex:
        _inspectCursor(state);
      case MapInputCommand.toggleMoveTargeting:
        widget.controller.toggleMoveTargeting();
      case MapInputCommand.toggleMapViewMode:
        widget.controller.toggleMapViewMode();
      case MapInputCommand.cursorUp:
      case MapInputCommand.cursorDown:
      case MapInputCommand.cursorLeft:
      case MapInputCommand.cursorRight:
        final current =
            widget.controller.cursor.value ??
            state.interaction.selected ??
            MapInputCursor.initial(state.scene.map);
        widget.controller.moveMapCursor(
          MapInputCursor.move(state.scene.map, current, command),
        );
    }
  }

  void _handleHexIntent(MapHexIntent intent) {
    if (!widget.interactionEnabled) return;
    if (!_routeVisible || _lifecycleState != AppLifecycleState.resumed) return;
    if (widget.controller.networkConnection.blocksGameplay) return;
    if (_sessionOverlayBlocksInput) {
      _handleReviewTap(intent);
      return;
    }
    switch (intent) {
      case MapHexHoverIntent(:final coordinate):
        widget.controller.hover(coordinate);
      case MapHexSelectIntent(:final coordinate, :final preferredCityId):
        widget.controller.select(coordinate, preferredCityId: preferredCityId);
      case MapHexLongPressIntent(:final coordinate, :final screenPosition):
        _openHexSelectionPalette(coordinate, screenPosition);
    }
  }
}
