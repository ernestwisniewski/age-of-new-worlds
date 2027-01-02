part of 'map_hud_panels.dart';

extension _MapHudRepairs on _MapHudPanelsState {
  VoidCallback? _repairAction(bool locked, {required bool fromEmpire}) {
    final owner = widget.controller;
    final expected = owner.state;
    if (locked ||
        expected is! GameSessionReady ||
        !identical(expected.recipient, widget.scene.player) ||
        !owner.canPlanRepairs(expected)) {
      return null;
    }
    return () => unawaited(_planRepairs(owner, expected, fromEmpire));
  }

  bool _currentPlanner(
    MapPresentationController owner,
    GameSessionReady expected,
    bool fromEmpire,
  ) =>
      mounted &&
      identical(widget.controller, owner) &&
      (fromEmpire
          ? _currentEmpire(expected) != null
          : _effectivePanel == null) &&
      owner.canPlanRepairs(expected);

  Future<void> _planRepairs(
    MapPresentationController owner,
    GameSessionReady expected,
    bool fromEmpire,
  ) async {
    bool current() => _currentPlanner(owner, expected, fromEmpire);
    if (!current() || ModalRoute.isCurrentOf(context) == false) return;
    final choice = await showRepairPlanner(context, owner, expected);
    if (choice == null || !current()) return;
    if (fromEmpire) _setEmpireOpen(false);
    await _previewRepair(owner, expected, choice);
  }

  Future<void> _previewRepair(
    MapPresentationController owner,
    GameSessionReady expected,
    WorkerRoadChoice choice,
  ) async {
    final ready = owner.state;
    if (ready is! GameSessionReady ||
        !identical(ready.recipient, expected.recipient)) {
      return;
    }
    final opened = await owner.previewRoadRepair(ready, choice);
    if (!opened && mounted && identical(owner, widget.controller)) {
      _reportChangedRepair(ready, choice);
    }
  }

  void _reportChangedRepair(
    GameSessionReady expected,
    WorkerRoadChoice choice,
  ) {
    final current = widget.controller.state;
    if (current is GameSessionReady &&
        identical(current.recipient, expected.recipient) &&
        current.interaction.selectedUnitId == choice.worker.id &&
        Scaffold.maybeOf(context) != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(context.aonwL10n.workerFailure('staleRevision')),
        ),
      );
    }
  }
}
