part of 'protocol_player_view.dart';

AonwRoadConstructionJobView _repairJob(Map<String, Object?> value) {
  final field = value['type'] == 'improvementRepair';
  requireKeys(value, {
    if (field) 'improvement',
    'type',
    'target',
    'path',
    'remainingTurns',
    'totalTurns',
  }, 'repair job');
  final kind = field
      ? AonwFieldImprovementKind.fromJson(value['improvement'])
      : null;
  if (kind != null && !kind.supportsPillage) {
    throw const FormatException('Unsupported improvement repair.');
  }
  final target = AonwCoordinate.fromJson(value['target']);
  final path = readRepairPath(value['path'], target);
  final remaining = readUnsigned(value['remainingTurns'], 'remaining turns');
  final total = readUnsigned(value['totalTurns'], 'total turns');
  if (remaining != path.length || remaining > total || total >= 1200) {
    throw const FormatException('Inconsistent repair duration.');
  }
  return AonwRoadConstructionJobView(
    repair: true,
    repairedImprovement: kind,
    target: target,
    path: path,
    remainingTurns: remaining,
    totalTurns: total,
  );
}

void _validateRepairWorker(
  AonwOwnedUnitDetails? details,
  AonwUnitKind kind,
  AonwUnitPosture posture,
  AonwCoordinate coordinate,
) {
  final job = details?.workerJob;
  if (job is! AonwRoadConstructionJobView || !job.repair) return;
  if (kind != AonwUnitKind.worker ||
      posture != AonwUnitPosture.active ||
      coordinate.col != job.target.col ||
      coordinate.row != job.target.row ||
      details?.workerAssignment != null ||
      details?.queuedPath != null) {
    throw const FormatException('Inconsistent repair worker.');
  }
}
