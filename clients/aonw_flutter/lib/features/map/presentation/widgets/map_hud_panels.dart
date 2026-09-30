import 'package:flutter/material.dart';

import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../activity/presentation/activity_notification_host.dart';
import '../../../activity/presentation/activity_overlay.dart';
import '../../../activity/read_model/activity_history_view.dart';
import '../../../audio/presentation/game_audio_actions.dart';
import '../../../diplomacy/application/diplomacy_state.dart';
import '../../../diplomacy/presentation/diplomacy_overlay.dart';
import '../../../empire/presentation/empire_overview_overlay.dart';
import '../../../objectives/presentation/objective_overlay.dart';
import '../../../onboarding/presentation/first_turn_guide_overlay.dart';
import '../../../players/presentation/player_overlay.dart';
import '../../../players/presentation/player_rail.dart';
import '../../../research/application/research_state.dart';
import '../../../research/presentation/research_discovery_overlay.dart';
import '../../../research/presentation/research_overlay.dart';
import '../../../resources/presentation/resource_overlay.dart';
import '../../../resources/presentation/resource_strip.dart';
import '../../application/game_session_state.dart';
import '../../application/network_game_session_port.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../../read_model/pending_action_view.dart';
import '../../read_model/player_map_view.dart';
import '../map_presentation_controller.dart';

part 'map_hud_activity.dart';
part 'map_hud_content.dart';
part 'map_hud_empire.dart';

enum _MapHudPanel {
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
    this.blocked = false,
    this.turnCommand,
    super.key,
  });

  final MapScene scene;
  final ResearchState research;
  final DiplomacyState diplomacy;
  final MapPresentationController controller;
  final ValueChanged<MapHexCoordinate> onFocus;
  final bool blocked;
  final Widget? turnCommand;

  @override
  State<MapHudPanels> createState() => _MapHudPanelsState();
}

final class _MapHudPanelsState extends State<MapHudPanels> {
  _MapHudPanel? _openPanel;
  ActivityCategoryView? _activityCategory;
  String? _selectedPlayerId;
  String? _diplomacyTargetId;
  var _diplomacyTrade = false;
  var _workerActionsWereOpen = false;
  var _productionWasOpen = false;
  var _researchWasFocused = false;

  bool get _researchFocused => switch (widget.controller.state) {
    GameSessionReady(:final interaction) => interaction.researchFocused,
    _ => false,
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

  @override
  void didUpdateWidget(covariant MapHudPanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchronizeController(oldWidget.controller);
    final sceneChanged =
        oldWidget.scene.map.mapId != widget.scene.map.mapId ||
        oldWidget.scene.map.contentHash != widget.scene.map.contentHash ||
        oldWidget.scene.player.actorPlayerId !=
            widget.scene.player.actorPlayerId;
    _refreshEmpireAfter(oldWidget, sceneChanged);
    _refreshActivityAfter(oldWidget, sceneChanged);
    final selectionBecameRequired =
        oldWidget.scene.player.pendingAction is! PendingResearchSelectionView &&
        _researchSelectionRequired;
    final matchBecameTerminal =
        !oldWidget.scene.player.turnView.outcome.isTerminal && _terminal;
    if (_completedResearchCancellation(oldWidget, sceneChanged)) {
      context.playGameSound(GameSoundCue.uiPanelClose);
    }
    if (widget.blocked ||
        sceneChanged ||
        selectionBecameRequired ||
        matchBecameTerminal) {
      _clearHiddenEmpire();
      _clearHiddenActivity();
      _openPanel = null;
    }
  }

  bool _completedResearchCancellation(
    MapHudPanels previous,
    bool sceneChanged,
  ) =>
      !sceneChanged &&
      !_terminal &&
      previous.research.cancellingSelection &&
      !widget.research.commandPending &&
      !_researchSelectionRequired;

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
    return Stack(
      children: [
        _notifications(effectivePanel, locked),
        ResearchOverlay(
          key: ObjectKey(widget.controller),
          readOnly: widget.controller.readOnly,
          state: widget.research,
          trailingReserve:
              playerRailWidth(
                MediaQuery.sizeOf(context),
                online:
                    widget.controller.networkConnection.phase !=
                    NetworkGameConnectionPhase.inactive,
              ) +
              12,
          selectionRequired: _researchSelectionRequired,
          open: effectivePanel == _MapHudPanel.research,
          onOpenChanged: locked
              ? null
              : (open) => _setOpen(_MapHudPanel.research, open),
          onSelect: widget.controller.selectTechnology,
          onRetry: widget.controller.refreshResearch,
          turnCommand: widget.turnCommand,
        ),
        _diplomacy(effectivePanel, locked),
        _objectives(effectivePanel, locked),
        if (!ResourcePopup.values.any(
          (kind) => kind.name == effectivePanel?.name,
        ))
          PlayerOverlay(
            online:
                widget.controller.networkConnection.phase !=
                NetworkGameConnectionPhase.inactive,
            player: widget.scene.player,
            selectedId: effectivePanel == _MapHudPanel.players
                ? _selectedPlayerId
                : null,
            onSelect: locked ? null : _setPlayer,
            onClose: () => _setPlayer(null),
            onDiplomacy: locked ? null : _openPlayerDiplomacy,
          ),
        _resources(effectivePanel, locked),
        _empire(effectivePanel, locked),
        _activity(effectivePanel, locked),
        FirstTurnGuideOverlay(
          controller: widget.controller,
          blocked:
              locked ||
              effectivePanel != null ||
              _workerActionsOpen ||
              _productionOpen,
        ),
        _discoveries(),
      ],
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
    return _researchSelectionRequired || _researchFocused
        ? _MapHudPanel.research
        : _openPanel;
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
    _setOpen(_MapHudPanel.diplomacy, open);
  }

  void _openPlayerDiplomacy(String id, {bool trade = false}) {
    _diplomacyTrade = trade;
    _diplomacyTargetId = id;
    _setOpen(_MapHudPanel.diplomacy, true);
  }

  void _setPlayer(String? id) {
    if (_panelsLocked) return;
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
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    final next = value == null ? null : _MapHudPanel.values.byName(value.name);
    if (next == _openPanel) return;
    setState(() => _openPanel = next);
    context.playGameSound(
      value == null ? GameSoundCue.uiPanelClose : GameSoundCue.uiPanelOpen,
    );
  }

  Widget _resources(_MapHudPanel? effectivePanel, bool locked) {
    final open = ResourcePopup.values
        .where((kind) => kind.name == effectivePanel?.name)
        .firstOrNull;
    return ResourceOverlay(
      player: widget.scene.player,
      open: open,
      onOpen: locked
          ? null
          : (kind) => _setResource(open == kind ? null : kind),
      onClose: () => _setResource(null),
      onCity: locked
          ? null
          : (id) {
              _setResource(null);
              widget.controller.selectCity(id);
            },
      onTradePartner: locked
          ? null
          : (id) => _openPlayerDiplomacy(id, trade: true),
    );
  }

  void _cancelResearchFor(_MapHudPanel panel, bool open) {
    setState(() => _openPanel = open ? panel : null);
    widget.controller.cancelResearchSelection();
  }

  void _setOpen(_MapHudPanel panel, bool open) {
    if (_panelsLocked) return;
    _leaveDiplomacyInspections();
    _leaveEmpire();
    _leaveActivity();
    if (_researchSelectionRequired) {
      _cancelResearchFor(panel, open);
      return;
    }
    if (_researchFocused) {
      widget.controller.closeTurnResearch();
      if (!open) {
        context.playGameSound(GameSoundCue.uiPanelClose);
        return;
      }
    }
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
}
