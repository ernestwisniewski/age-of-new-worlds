part of 'map_test_fixture.dart';

GameSessionCapabilities testGameSessionCapabilities(
  FakeGameSession session, {
  MapSessionPort? map,
  CityPlanningSessionPort? cityPlanning,
  HexInspectionSessionPort? hexInspection,
  EmpireOverviewSessionPort? empire,
  ActivitySessionPort? activity,
  CitySessionPort? cities,
  MovementSessionPort? movement,
  CombatSessionPort? combat,
  UnitActionSessionPort? unitActions,
  WorkerSessionPort? workers,
  UnitLogisticsSessionPort? logistics,
  GameSaveSessionPort? save,
}) => GameSessionCapabilities(
  map: map ?? session,
  activity:
      activity ??
      FakeActivitySession(player: (session.scene ?? testMapScene()).player),
  empire:
      empire ??
      FakeEmpireOverviewSession(
        player: (session.scene ?? testMapScene()).player,
      ),
  cityPlanning: cityPlanning ?? FakeCityPlanningSession(),
  hexInspection:
      hexInspection ??
      FakeHexInspectionSession(scene: session.scene ?? testMapScene()),
  movement: movement ?? session,
  combat: combat ?? session,
  cities: cities ?? session,
  logistics: logistics ?? session,
  workers: workers ?? session,
  production: session,
  artifacts: session,
  research: session,
  diplomacy: session,
  unitActions: unitActions ?? session,
  turns: session,
  localGame: session,
  save: save,
);

SessionStampView testSessionStamp({int revision = 0, String? stateDigest}) =>
    SessionStampView(
      revision: revision,
      stateDigest: stateDigest ?? 'b' * 64,
      mapHash: 'a' * 64,
      rulesetHash: 'c' * 64,
    );
