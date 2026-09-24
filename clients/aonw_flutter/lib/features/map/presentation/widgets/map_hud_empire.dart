part of 'map_hud_panels.dart';

extension _MapHudEmpire on _MapHudPanelsState {
  Widget _empire(_MapHudPanel? effectivePanel, bool locked) =>
      EmpireOverviewOverlay(
        open: effectivePanel == _MapHudPanel.empire,
        state: switch (widget.controller.state) {
          GameSessionReady(:final empireOverview) => empireOverview,
          _ => null,
        },
        player: widget.scene.player,
        onOpenChanged: locked ? null : _setEmpireOpen,
        onRetry: widget.controller.inspectEmpire,
        onUnit: (id) {
          _setEmpireOpen(false);
          widget.controller.selectUnit(id);
        },
        onCity: (id) {
          _setEmpireOpen(false);
          widget.controller.selectCity(id);
        },
      );

  void _setEmpireOpen(bool open) {
    if (_panelsLocked) return;
    _leaveActivity();
    _changeOpenPanel(open ? _MapHudPanel.empire : null);
    if (open) {
      widget.controller.inspectEmpire();
    } else {
      widget.controller.closeEmpireOverview();
    }
    context.playGameSound(
      open ? GameSoundCue.uiPanelOpen : GameSoundCue.uiPanelClose,
    );
  }

  void _leaveEmpire() {
    if (_openPanel == _MapHudPanel.empire) {
      widget.controller.closeEmpireOverview();
    }
  }

  void _clearHiddenEmpire() {
    if (_openPanel != _MapHudPanel.empire) return;
    final controller = widget.controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(controller, widget.controller) &&
          _openPanel != _MapHudPanel.empire) {
        controller.closeEmpireOverview();
      }
    });
  }

  void _refreshEmpireAfter(MapHudPanels oldWidget, bool sceneChanged) {
    if (_openPanel == _MapHudPanel.empire &&
        !sceneChanged &&
        !widget.blocked &&
        _stamp(oldWidget.scene.player.stamp) !=
            _stamp(widget.scene.player.stamp)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _effectivePanel == _MapHudPanel.empire) {
          widget.controller.inspectEmpire();
        }
      });
    }
  }
}

(int, String, String, String) _stamp(SessionStampView value) =>
    (value.revision, value.stateDigest, value.mapHash, value.rulesetHash);
