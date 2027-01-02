part of 'protocol_player_view.dart';

AonwRoadConstructionJobView _repairJob(Map<String, Object?> value) {
  requireKeys(value, const {
    'type',
    'target',
    'path',
    'remainingTurns',
    'totalTurns',
  }, 'road repair job');
  final target = AonwCoordinate.fromJson(value['target']);
  final path = readRepairPath(value['path'], target);
  final remaining = readUnsigned(value['remainingTurns'], 'remaining turns');
  final total = readUnsigned(value['totalTurns'], 'total turns');
  if (remaining != path.length || remaining > total || total >= 1200) {
    throw const FormatException('Inconsistent repair duration.');
  }
  return AonwRoadConstructionJobView(
    repair: true,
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
