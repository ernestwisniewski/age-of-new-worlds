part of 'empire_browser.dart';

/// The overview must never query individual routes or infer a blockade
/// from missing supply. Only a private stop report identifies its cause.
typedef _SupplyIssue = ({
  EmpireUnitSummaryView row,
  VisibleUnitView unit,
  BypassStopView? bypass,
  SupplyReturnStopView? haltedReturn,
});

List<_SupplyIssue> _supplyIssues(
  EmpireOverviewView view,
  PlayerMapView player,
) {
  if (!view.stamp.matches(player.stamp)) return const [];
  final stopped = <_SupplyIssue>[];
  final unsupplied = <_SupplyIssue>[];
  for (final row in view.units) {
    final unit = player.controlledUnitById(row.unitId);
    if (unit == null ||
        unit.kind != row.kind ||
        player.fog.visibilityAt(unit.coordinate) !=
            MapFogVisibilityView.visible) {
      continue;
    }
    final issue = (
      row: row,
      unit: unit,
      bypass: player.visibleBypassStop(unit),
      haltedReturn: visibleSupplyReturnStop(player, unit),
    );
    if (issue.bypass != null || issue.haltedReturn != null) {
      stopped.add(issue);
    } else if (unit.needsArmySupply && !unit.hasArmySupply) {
      unsupplied.add(issue);
    }
  }
  return [...stopped, ...unsupplied];
}

extension _SupplyPriority on _Priorities {
  Widget _supplyPriority(AonwLocalizations l10n, NumberFormat number) {
    final names = [
      for (final issue in supply.take(2))
        EmpireUnitRow.displayName(l10n, issue.unit),
    ];
    return _PriorityCard(
      id: 'supply',
      icon: AonwToolbarIconData.road,
      accent: AonwColorTokens.warning,
      title: '${l10n.supplyDisruptions} · ${number.format(supply.length)}',
      detail: _preview(names, supply.length),
      onTap: () => onSelect(_Filter.supply),
    );
  }
}

extension _SupplyRows on _EmpireBrowserState {
  List<Widget> _supplyRows(BuildContext context) => [
    for (final issue in _supply)
      EmpireUnitRow(
        key: ValueKey(('empire-supply', issue.row.unitId)),
        player: widget.player,
        summary: issue.row,
        onUnit: widget.onUnit,
        showSprite: true,
        movementUnitsPerPoint: widget.view.movementUnitsPerPoint,
        warning: _supplyWarning(context.aonwL10n, issue),
      ),
  ];

  String _supplyWarning(AonwLocalizations l10n, _SupplyIssue issue) {
    if (issue.bypass case final stop?) {
      final hex = stop.endpoint;
      return '${l10n.workerBypassStoppedAt(hex.col, hex.row)}\n${l10n.workerBypassStopReason(stop.reason.name)}';
    }
    if (issue.haltedReturn case final reason?) {
      return '${l10n.supplyReturnStopped}\n${l10n.supplyReturnReason(reason.name)}';
    }
    return l10n.supplyMapDestination('none');
  }
}
