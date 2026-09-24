part of 'engine_game_session_gateway.dart';

/// Shared capability composition for local, online and replay transports.
extension EngineGameSessionCapabilities on EngineGameSessionGateway {
  GameSessionCapabilities get capabilities => GameSessionCapabilities(
    map: this,
    hexInspection: hexInspectionSession,
    empire: empireSession,
    activity: activitySession,
    cityPlanning: cityPlanningSession,
    movement: this,
    combat: this,
    cities: citySession,
    logistics: this,
    workers: workerSession,
    production: productionSession,
    artifacts: artifactSession,
    research: this,
    diplomacy: diplomacySession,
    unitActions: this,
    turns: turnSession,
    localGame: this,
    save: saveSession,
  );
}
