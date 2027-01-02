import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';

/// Show only the crew for this layer, even when a road crosses a damaged field.
Widget? repairWorkerLink(
  AonwLocalizations l10n,
  PlayerMapView player,
  MapHexCoordinate hex, {
  required bool field,
  required ValueChanged<String>? onUnit,
}) {
  final unit = _crew(player, hex, field);
  if (unit == null) return null;
  final site = unit.coordinate;
  final job = unit.workerJob;
  final stop = field ? unit.improvementRepairStop : unit.repairStop;
  final status = job == null ? l10n.roadRepairStopped : l10n.roadRepairActive;
  final detail = job == null
      ? l10n.workerBypassStopReason(stop!.reason.name)
      : l10n.turnCountLabel(job.remainingTurns);
  final color = job == null
      ? AonwColorTokens.warning
      : AonwColorTokens.brandLight;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextButton(
        key: ValueKey((
          field ? 'improvement-repair-worker' : 'empire-repair-worker',
          hex,
        )),
        onPressed: onUnit == null ? null : () => onUnit(unit.id),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$status · (${site.col}, ${site.row})',
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            ),
            if (onUnit != null) const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
      Text(detail, style: AonwTextStyles.body),
    ],
  );
}

VisibleUnitView? _crew(PlayerMapView player, MapHexCoordinate hex, bool field) {
  final stopped = field
      ? player.stoppedImprovementRepairWorkers
      : player.stoppedRepairWorkers;
  return player.assignedToLayer(hex, field: field)
      ? player.repairWorkers[hex]
      : stopped[hex];
}
