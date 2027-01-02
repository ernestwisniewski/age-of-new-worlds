part of 'map_hud_panels.dart';

extension _MapHudActivity on _MapHudPanelsState {
  Widget _notifications(_MapHudPanel? panel, bool locked) => LayoutBuilder(
    // The menu moves behind open panels. Keep the inbox when the stack shifts.
    key: const ValueKey('map-activity-notifications'),
    builder: (context, constraints) {
      final size = constraints.biggest;
      final short = size.height < 520 && size.width > size.height;
      return SafeArea(
        top: false,
        left: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AonwHudSideMenuLayout.panelLeft(context),
            MediaQuery.paddingOf(context).top + (short ? 128 : 70),
            playerRailWidth(
                  size,
                  online:
                      widget.controller.networkConnection.phase !=
                      NetworkGameConnectionPhase.inactive,
                ) +
                12,
            0,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 440,
                maxHeight: size.height * .3,
              ),
              child: ActivityNotificationHost(
                roadDamageInbox: widget.controller.roadDamageInbox,
                onPlanRepairs: _repairAction(locked, fromEmpire: false),
                session:
                    widget.controller.clientSessionIdentity?.instance ??
                    widget.controller,
                player: widget.scene.player,
                enabled: !widget.controller.readOnly,
                blocked: locked || panel != null || _notificationBlocked(short),
                deferDisplay:
                    AonwHudHints.hasOpenModal(context) ||
                    switch (widget.controller.state) {
                      GameSessionReady(
                        :final turnPresentations,
                        :final interaction,
                      ) =>
                        turnPresentations.active != null ||
                            interaction.city?.founderUnitId != null,
                      _ => false,
                    },
                readLatest: widget.controller.latestActivityForNotifications,
                onHistory: () {
                  _activityCategory = null;
                  _setActivityOpen(true);
                },
                onFocus: widget.onFocus,
              ),
            ),
          ),
        ),
      );
    },
  );

  bool _notificationBlocked(bool short) {
    final state = widget.controller.state;
    if (state is! GameSessionReady) return true;
    return _notificationSessionBlocked(state) ||
        _productionOpen ||
        _workerActionsOpen ||
        (short && state.interaction.selected != null);
  }

  bool _notificationSessionBlocked(GameSessionReady state) =>
      state.localHandoff.blocksGameplay ||
      state.localAiTurn.blocksGameplay ||
      state.localSave.inFlight ||
      state.turnAction.inFlight ||
      widget.controller.networkConnection.blocksGameplay;

  bool get _showsActivity =>
      _openPanel == _MapHudPanel.activity || _openPanel == _MapHudPanel.turn;

  ActivityState? get _activityState => switch (widget.controller.state) {
    GameSessionReady(:final activity) => activity,
    _ => null,
  };

  Widget _turnTimeline() => TurnTimelinePreview(
    player: widget.scene.player,
    state: _activityState,
    onRetry: widget.controller.inspectActivity,
    onHistory: () => _setActivityOpen(true),
  );

  Widget _activity(_MapHudPanel? panel, bool locked) => ActivityOverlay(
    open: panel == _MapHudPanel.activity,
    state: _activityState,
    playerNames: {
      for (final player in widget.scene.player.participants)
        player.id: player.name,
    },
    onOpenChanged: locked ? null : _setActivityOpen,
    onCategory: (category) {
      _activityCategory = category;
      widget.controller.inspectActivity(category: category);
    },
    onEarlier: () => widget.controller.inspectActivity(
      category: _activityCategory,
      earlier: true,
    ),
    onRetry: () {
      final state = widget.controller.state;
      widget.controller.inspectActivity(
        category: _activityCategory,
        earlier: state is GameSessionReady && state.activity?.history != null,
      );
    },
    onFocus: (coordinate) {
      _setActivityOpen(false);
      widget.onFocus(coordinate);
    },
  );

  void _setActivityOpen(bool open) {
    if (_panelsLocked) return;
    if (open) _empireNavigation._reset();
    _leaveEmpire();
    _leaveDiplomacyInspections();
    final fromTimeline =
        _openPanel == _MapHudPanel.turn && _activityState != null;
    _changeOpenPanel(open ? _MapHudPanel.activity : null);
    if (open && !fromTimeline) {
      widget.controller.inspectActivity(category: _activityCategory);
    } else if (!open) {
      widget.controller.closeActivity();
    }
    context.playGameSound(
      open ? GameSoundCue.uiPanelOpen : GameSoundCue.uiPanelClose,
    );
  }

  void _leaveActivity() {
    if (_showsActivity) widget.controller.closeActivity();
  }

  void _clearHiddenActivity() {
    if (!_showsActivity) return;
    final controller = widget.controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(controller, widget.controller) &&
          !_showsActivity) {
        controller.closeActivity();
      }
    });
  }

  void _refreshActivityAfter(MapHudPanels oldWidget, bool sceneChanged) {
    if (sceneChanged) _activityCategory = null;
    if (!_showsActivity || sceneChanged || widget.blocked) return;
    final changed =
        _stamp(oldWidget.scene.player.stamp) !=
        _stamp(widget.scene.player.stamp);
    // A save or an AI turn can temporarily block the initial inspection.
    if (!changed && _activityState != null) return;
    final controller = widget.controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_showsActivity ||
          !identical(controller, widget.controller)) {
        return;
      }
      if (changed || _activityState == null) {
        controller.inspectActivity(category: _activityCategory);
      }
    });
  }
}
