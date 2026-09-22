import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

abstract interface class EmpireOverviewSessionPort {
  Future<EmpireOverviewView> empireOverview({required int expectedRevision});
}

final class EmpireOverviewSessionException implements Exception {
  const EmpireOverviewSessionException({
    required this.code,
    required this.message,
    this.diagnosticCause,
    this.diagnosticStackTrace,
    this.resyncedPlayer,
  });
  final String code;
  final String message;
  final Object? diagnosticCause;
  final StackTrace? diagnosticStackTrace;
  final PlayerMapView? resyncedPlayer;
}
