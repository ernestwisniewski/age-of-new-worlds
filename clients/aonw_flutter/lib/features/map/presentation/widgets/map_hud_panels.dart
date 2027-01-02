import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_hud_hints.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../activity/application/activity_state.dart';
import '../../../activity/presentation/activity_notification_host.dart';
import '../../../activity/presentation/activity_overlay.dart';
import '../../../activity/presentation/activity_timeline_chart.dart';
import '../../../activity/read_model/activity_history_view.dart';
import '../../../audio/presentation/game_audio_actions.dart';
import '../../../diplomacy/application/diplomacy_state.dart';
import '../../../diplomacy/presentation/diplomacy_overlay.dart';
import '../../../diplomacy/read_model/diplomacy_view.dart';
import '../../../empire/presentation/empire_browser.dart';
import '../../../empire/presentation/empire_overview_overlay.dart';
import '../../../empire/presentation/empire_stability_links.dart';
import '../../../objectives/presentation/objective_overlay.dart';
import '../../../onboarding/presentation/first_turn_guide_overlay.dart';
import '../../../players/presentation/player_overlay.dart';
import '../../../players/presentation/player_rail.dart';
import '../../../research/application/research_state.dart';
import '../../../research/presentation/research_discovery_overlay.dart';
import '../../../research/presentation/research_overlay.dart';
import '../../../research/read_model/research_view.dart';
import '../../../resources/presentation/resource_overlay.dart';
import '../../../resources/presentation/resource_strip.dart';
import '../../../resources/presentation/strategic_resource_upkeep.dart';
import '../../../turns/read_model/pending_turn_actions_view.dart';
import '../../../turns/read_model/recipient_turn_view.dart';
import '../../../workers/read_model/worker_view.dart';
import '../../application/game_session_state.dart';
import '../../application/map_coordinator.dart' show WorkerRoadChoice;
import '../../application/network_game_session_port.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../../read_model/pending_action_view.dart';
import '../../read_model/player_map_view.dart';
import '../map_presentation_controller.dart';
import 'map_repair_dialog.dart';

part 'map_hud_activity.dart';
part 'map_hud_content.dart';
part 'map_hud_empire.dart';
part 'map_hud_empire_return.dart';
part 'map_hud_fuel.dart';
part 'map_hud_stability.dart';
part 'map_hud_repairs.dart';

// Keep the callback positional across dart2js and optimized dart2wasm.
typedef MapOptionsBuilder =
    Widget Function(VoidCallback onClose, VoidCallback onDiplomacy);

enum _MapHudPanel {
  options,
  players,
  objectives,
  research,
  diplomacy,
  empire,
  activity,
  gold,
  science,
  stability,
  resources,
  turn,
  victory,
}

final class MapHudPanels extends StatefulWidget {
  const MapHudPanels({
    required this.scene,
    required this.research,
    required this.diplomacy,
    required this.controller,
    required this.onFocus,
    this.onFocusUnit,
    this.onSelectTurnAction,
    this.empireNavigation,
    this.optionsBuilder,
    this.menu,
    this.blocked = false,
    this.turnCommand,
    super.key,
  });

  final MapScene scene;
  final ResearchState research;
  final DiplomacyState diplomacy;
  final MapPresentationController controller;
  final MapEmpireNavigation? empireNavigation;
  final ValueChanged<MapHexCoordinate> onFocus;
  final ValueChanged<VisibleUnitView>? onFocusUnit;
  final Future<void> Function(PendingTurnActionView)? onSelectTurnAction;
  final MapOptionsBuilder? optionsBuilder;
  final Widget Function(VoidCallback? onOpen)? menu;
  final bool blocked;
  final Widget? turnCommand;

  @override
  State<MapHudPanels> createState() => _MapHudPanelsState();
}

final class _MapHudPanelsState extends State<MapHudPanels> {
  late final _empireNavigation =
      widget.empireNavigation ?? MapEmpireNavigation();
  _MapHudPanel? _openPanel;
  ActivityCategoryView? _activityCategory;
  String? _selectedPlayerId;
  String? _diplomacyTargetId;
  var _diplomacyTrade = false;
  MapResource? _initialPurchase;
  var _diplomacyTruce = false;
  TechnologyIdView? _initialTechnology;
  var _workerActionsWereOpen = false;
  var _productionWasOpen = false;
  var _researchWasFocused = false;

  bool get _researchFocused => switch (widget.controller.state) {
    GameSessionReady(:final interaction) =>
      !widget.controller.readOnly && interaction.researchFocused,
    _ => _researchSelectionRequired,
  };

  bool get _productionOpen => switch (widget.controller.state) {
    GameSessionReady(:final interaction) =>
      interaction.production?.overlayOpen ?? false,
    _ => false,
  };

  bool get _workerActionsOpen => switch (widget.controller.state) {
    GameSessionReady(:final interaction) =>
      interaction.worker?.actionsOpen ?? false,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _productionWasOpen = _productionOpen;
    _workerActionsWereOpen = _workerActionsOpen;
    _researchWasFocused = _researchFocused;
    widget.controller.addListener(_observeWorkerActions);
  }

  @override
  void dispose() {
    _empireNavigation._reset();
    widget.controller.removeListener(_observeWorkerActions);
    super.dispose();
  }

  bool get _researchSelectionRequired =>
      !widget.controller.readOnly &&
      widget.scene.player.pendingAction is PendingResearchSelectionView;

  bool get _panelsLocked =>
      widget.blocked || _terminal || widget.research.commandPending;

  bool get _terminal =>
      !widget.controller.readOnly &&
      widget.scene.player.turnView.outcome.isTerminal;

  bool _sceneChanged(MapScene previous) =>
      previous.map.mapId != widget.scene.map.mapId ||
      previous.map.contentHash != widget.scene.map.contentHash ||
      previous.player.actorPlayerId != widget.scene.player.actorPlayerId;

  @override
  void didUpdateWidget(covariant MapHudPanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchronizeController(oldWidget.controller);
    _empireNavigation._synchronize(widget);
    final sceneChanged = _sceneChanged(oldWidget.scene);
    _refreshEmpireAfter(oldWidget, sceneChanged);
    _refreshActivityAfter(oldWidget, sceneChanged);
    final selectionBecameRequired =
        oldWidget.scene.player.pendingAction is! PendingResearchSelectionView &&
        _researchSelectionRequired;
    final matchBecameTerminal =
        !oldWidget.scene.player.turnView.outcome.isTerminal && _terminal;
    if (widget.blocked ||
        sceneChanged ||
        selectionBecameRequired ||
        matchBecameTerminal ||
        (_openPanel == _MapHudPanel.empire &&
            _empireNavigation._memory == null)) {
      _clearHiddenEmpire();
      _clearHiddenActivity();
      _openPanel = null;
    }
  }

  void _synchronizeController(MapPresentationController previous) {
    if (identical(previous, widget.controller)) return;
    previous.removeListener(_observeWorkerActions);
    widget.controller.addListener(_observeWorkerActions);
    _productionWasOpen = _productionOpen;
    _workerActionsWereOpen = _workerActionsOpen;
    _researchWasFocused = _researchFocused;
    _openPanel = null;
  }

  void _observeWorkerActions() {
    _observeResearchFocus();
    final becameOpen =
        (!_workerActionsWereOpen && _workerActionsOpen) ||
        (!_productionWasOpen && _productionOpen);
    _productionWasOpen = _productionOpen;
    _workerActionsWereOpen = _workerActionsOpen;
    if (!becameOpen || _openPanel == null) return;
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    setState(() => _openPanel = null);
    context.playGameSound(GameSoundCue.uiPanelClose);
  }

  void _observeResearchFocus() {
    if (_researchWasFocused != _researchFocused) {
      _researchWasFocused = _researchFocused;
      if (_researchFocused ||
          (!_researchSelectionRequired &&
              _openPanel == _MapHudPanel.research)) {
        _leaveDiplomacyInspections();
        _leaveEmpire();
        _leaveActivity();
        setState(() => _openPanel = null);
      }
      if (_researchFocused) context.playGameSound(GameSoundCue.technology);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _panelsLocked;
    final effectivePanel = _effectivePanel;
    final optionsOpen = effectivePanel == _MapHudPanel.options;
    final resources = _resources(effectivePanel, locked);
    final panels = {
      _MapHudPanel.research: _researchPanel(context, effectivePanel, locked),
      _MapHudPanel.diplomacy: _diplomacy(effectivePanel, locked),
      _MapHudPanel.objectives: _objectives(effectivePanel, locked),
      _MapHudPanel.players: ?_players(effectivePanel, locked),
      _MapHudPanel.resources: resources,
      _MapHudPanel.empire: _empire(effectivePanel, locked),
      _MapHudPanel.activity: _activity(effectivePanel, locked),
    };
    // The full HUD can put the rail directly over an open panel. Paint that
    // panel last so only unobscured shortcuts can receive a tap.
    final foreground = resources.open != null
        ? _MapHudPanel.resources
        : widget.menu != null || effectivePanel == _MapHudPanel.players
        ? effectivePanel
        : null;
    final active = panels.remove(foreground);
    return Stack(
      children: [
        AonwHudSideRail(
          includeHints:
              !locked &&
              effectivePanel == null &&
              !_workerActionsOpen &&
              !_productionOpen,
        ),
        ?_dismissLayer(effectivePanel),
        _notifications(effectivePanel, locked),
        ...panels.values,
        ?active,
        if (optionsOpen)
          ?widget.optionsBuilder?.call(
            () => _setOpen(_MapHudPanel.options, false),
            () => _setGeneralDiplomacy(true),
          ),
        _discoveries(effectivePanel, locked),
      ],
    );
  }

  // Consume taps on the board but keep direct HUD switches available.
  Widget? _dismissLayer(_MapHudPanel? panel) {
    final dismiss = switch (panel) {
      _MapHudPanel.activity => () => _setActivityOpen(false),
      _MapHudPanel.diplomacy => () => _setGeneralDiplomacy(false),
      _ => null,
    };
    if (dismiss == null) return null;
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: dismiss,
      ),
    );
  }

  _MapHudPanel? get _effectivePanel {
    if (widget.blocked || _terminal) return null;
    if (_openPanel == _MapHudPanel.players ||
        _openPanel == _MapHudPanel.empire ||
        _openPanel == _MapHudPanel.activity) {
      return _openPanel;
    }
    if (ResourcePopup.values.any((kind) => kind.name == _openPanel?.name)) {
      return _openPanel;
    }
    return _researchFocused ? _MapHudPanel.research : _openPanel;
  }

  void _changeOpenPanel(_MapHudPanel? value) =>
      setState(() => _openPanel = value);

  void _leaveDiplomacyInspections() {
    if (_openPanel == _MapHudPanel.diplomacy) {
      widget.controller.closeDiplomacyHistory();
      widget.controller.closeResourceTradeOffers();
    }
  }

  void _setGeneralDiplomacy(bool open) {
    _diplomacyTargetId = null;
    _diplomacyTrade = false;
    _initialPurchase = null;
    _diplomacyTruce = false;
    _setOpen(_MapHudPanel.diplomacy, open);
  }

  void _openPlayerDiplomacy(
    String id, {
    bool trade = false,
    MapResource? purchase,
    bool truce = false,
  }) {
    _diplomacyTrade = trade;
    _initialPurchase = purchase;
    _diplomacyTruce = truce;
    _diplomacyTargetId = id;
    _setOpen(_MapHudPanel.diplomacy, true);
  }

  void _setPlayer(String? id) {
    if (_panelsLocked) return;
    _empireNavigation._reset();
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    final next = _openPanel == _MapHudPanel.players && _selectedPlayerId == id
        ? null
        : id;
    setState(() {
      _selectedPlayerId = next;
      _openPanel = next == null ? null : _MapHudPanel.players;
    });
    context.playGameSound(
      next == null ? GameSoundCue.uiPanelClose : GameSoundCue.uiPanelOpen,
    );
  }

  void _setResource(ResourcePopup? value) {
    if (_panelsLocked) return;
    if (value != null) _empireNavigation._reset();
    final next = value == null ? null : _MapHudPanel.values.byName(value.name);
    if (next == _openPanel) return;
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    setState(() => _openPanel = next);
    if (value == ResourcePopup.turn) {
      _activityCategory = null;
      widget.controller.inspectActivity();
    }
    context.playGameSound(
      value == null ? GameSoundCue.uiPanelClose : GameSoundCue.uiPanelOpen,
    );
  }

  ResourceOverlay _resources(_MapHudPanel? effectivePanel, bool locked) {
    final open = ResourcePopup.values
        .where((kind) => kind.name == effectivePanel?.name)
        .firstOrNull;
    return ResourceOverlay(
      key: const ValueKey('map-resources'),
      menu: widget.menu?.call(
        locked ? null : () => _setOpen(_MapHudPanel.options, true),
      ),
      player: widget.scene.player,
      open: open,
      onOpen: locked
          ? null
          : (kind) => _setResource(open == kind ? null : kind),
      onClose: () => _setResource(null),
      turnTimeline: open == ResourcePopup.turn ? _turnTimeline() : null,
      onCity: locked
          ? null
          : (id) {
              _setResource(null);
              widget.controller.selectCity(id);
            },
      fuelActions: open == ResourcePopup.resources && !locked
          ? _fuelActions(widget.scene.player)
          : null,
      onTradePartner: locked
          ? null
          : (id) => _openPlayerDiplomacy(id, trade: true),
    );
  }

  void _setOpen(_MapHudPanel panel, bool open) {
    if (_panelsLocked) return;
    if (open && _openPanel != _MapHudPanel.empire) _empireNavigation._reset();
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    if (_handleTurnResearch(panel, open)) return;
    final next = open ? panel : (_openPanel == panel ? null : _openPanel);
    if (next == _openPanel) return;
    final cue = next == _MapHudPanel.research
        ? GameSoundCue.technology
        : _openPanel == null
        ? GameSoundCue.uiPanelOpen
        : GameSoundCue.uiPanelClose;
    setState(() => _openPanel = next);
    context.playGameSound(cue);
  }

  // The pending choice stays in the player's snapshot. Only the local focus
  // determines whether research owns the turn controls.
  bool _handleTurnResearch(_MapHudPanel panel, bool open) {
    if (_researchSelectionRequired && panel == _MapHudPanel.research && open) {
      if (_researchFocused) {
        _changeOpenPanel(null);
      } else {
        widget.controller.reopenTurnResearch();
      }
      return true;
    }
    if (_researchFocused) {
      widget.controller.closeTurnResearch();
      if (!open) {
        context.playGameSound(GameSoundCue.uiPanelClose);
        return true;
      }
    }
    return false;
  }
}
