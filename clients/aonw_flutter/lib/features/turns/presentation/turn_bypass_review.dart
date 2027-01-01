part of 'turn_route_risk_dialog.dart';

extension _TurnBypassReview on _TurnRouteRiskDialogState {
  bool get _onlyBypasses =>
      widget.bypasses.isNotEmpty &&
      widget.risks.isEmpty &&
      widget.stopped.isEmpty;

  bool get _onlyActiveBypasses =>
      _onlyBypasses && widget.bypasses.every((alert) => alert.review != null);

  String _reviewTitle(AonwLocalizations l10n) {
    if (_onlyBypasses) return l10n.turnBypassTitle;
    return widget.risks.isEmpty && widget.bypasses.isEmpty
        ? l10n.supplyReturnStopped
        : l10n.turnRouteRiskTitle;
  }

  String _reviewHelp(AonwLocalizations l10n) {
    if (_onlyBypasses) return l10n.turnBypassHelp;
    return widget.stopped.isEmpty
        ? l10n.turnRouteRiskHelp
        : l10n.supplyReturnStoppedHelp;
  }

  Widget _bypassRow(AonwLocalizations l10n, BypassAlert alert) {
    final id = alert.worker.id;
    final unitName = EmpireUnitRow.displayName(l10n, alert.worker);
    final preview = alert.resumesTarget
        ? l10n.turnBypassResume
        : l10n.turnBypassPreview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.xs,
      children: [
        _workerRow(l10n, alert),
        if (alert.alternative != null)
          AonwButton(
            key: ValueKey(('turn-bypass-preview', id)),
            label: preview,
            semanticLabel: '$preview · $unitName',
            variant: AonwButtonVariant.secondary,
            onPressed: () => widget.onBypass?.call(alert, false),
          ),
        if (alert.review != null)
          TextButton(
            key: ValueKey(('turn-bypass-cancel', id)),
            onPressed: () => _selectStop(alert),
            child: Text(
              l10n.turnBypassStop,
              semanticsLabel: '${l10n.turnBypassStop} · $unitName',
            ),
          ),
      ],
    );
  }

  Widget _workerRow(AonwLocalizations l10n, BypassAlert alert) {
    final id = alert.worker.id;
    final hex = alert.worker.coordinate;
    String summary(String label, int turns, int segments, int units) =>
        '$label · ${l10n.turnCountLabel(turns)} · ${l10n.workerRoadSegments(segments)}\n${l10n.workerBypassRestored(units)}';
    return TurnRiskUnit(
      targetKey: ValueKey(('turn-bypass-worker', id)),
      unit: alert.worker,
      warnings: [
        if (alert.stop case final stop?) ...[
          l10n.workerBypassStoppedAt(stop.endpoint.col, stop.endpoint.row),
          l10n.workerBypassStopReason(stop.reason.name),
          if (alert.alternative == null) _noRoute(l10n, alert),
        ] else ...[
          '${l10n.workerBypassActive} · (${hex.col}, ${hex.row})',
          l10n.workerBypassReason(alert.reason),
        ],
        if (alert.review case final current?)
          summary(
            l10n.workerBypassCurrent,
            current.turns,
            current.segments,
            current.restoredUnits,
          ),
        if (alert.alternative case final next?)
          summary(
            _proposalLabel(l10n, alert),
            next.turns,
            next.buildHexes.length,
            next.restoredUnits,
          ),
      ],
      onTap: () => widget.onUnit(id),
    );
  }

  String _proposalLabel(AonwLocalizations l10n, BypassAlert alert) {
    final plan = alert.alternative!;
    final end = plan.bypass;
    if (alert.stop == null || end == null) return l10n.workerBypassAlternative;
    return l10n.workerBypassTarget(plan.destinationName, end.col, end.row);
  }

  String _noRoute(AonwLocalizations l10n, BypassAlert alert) {
    if (alert.worker.movementUnits == 0) return l10n.turnBypassNoMoves;
    if (alert.checkFailed) return l10n.workerBypassReason('unverified');
    return l10n.turnBypassUnavailable;
  }

  Widget _confirmStop(AonwLocalizations l10n, BypassAlert alert) =>
      TurnRiskDialog(
        surfaceKey: const ValueKey('turn-bypass-stop-confirmation'),
        listKey: const ValueKey('turn-bypass-stop-list'),
        title: l10n.turnBypassStop,
        help: l10n.turnBypassStopConfirm,
        onDismiss: () => _selectStop(null),
        rows: [_workerRow(l10n, alert)],
        actions: [
          AonwButton(
            key: const ValueKey('turn-bypass-back'),
            label: l10n.cancelDialog,
            variant: AonwButtonVariant.secondary,
            autofocus: true,
            onPressed: () => _selectStop(null),
          ),
          AonwButton(
            key: const ValueKey('turn-bypass-confirm-stop'),
            label: l10n.turnBypassStop,
            variant: AonwButtonVariant.destructive,
            onPressed: () => widget.onBypass?.call(alert, true),
          ),
        ],
      );
}
