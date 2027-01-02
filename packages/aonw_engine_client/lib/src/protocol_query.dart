import 'dart:convert';

import 'package:aonw_engine_client/src/protocol_activity_timeline.dart';
import 'package:aonw_engine_client/src/protocol_activity_values.dart';
import 'package:aonw_engine_client/src/protocol_city_view.dart';
import 'package:aonw_engine_client/src/protocol_coordinate.dart';
import 'package:aonw_engine_client/src/protocol_evidence.dart';
import 'package:aonw_engine_client/src/protocol_execution.dart';
import 'package:aonw_engine_client/src/protocol_hex_values.dart';
import 'package:aonw_engine_client/src/protocol_json.dart';
import 'package:aonw_engine_client/src/protocol_map.dart';
import 'package:aonw_engine_client/src/protocol_pending_action.dart';
import 'package:aonw_engine_client/src/protocol_player_view.dart';
import 'package:aonw_engine_client/src/protocol_repair_path.dart';
import 'package:aonw_engine_client/src/protocol_research_values.dart';
import 'package:aonw_engine_client/src/protocol_values.dart';

part 'protocol_activity_query.dart';
part 'protocol_city_planning_query.dart';
part 'protocol_diplomacy_history.dart';
part 'protocol_resource_trade_offers.dart';
part 'protocol_diplomacy_history_point.dart';
part 'protocol_empire_query.dart';
part 'protocol_empire_values.dart';
part 'protocol_city_query.dart';
part 'protocol_city_economy_query.dart';
part 'protocol_city_economy_values.dart';
part 'protocol_hex_query.dart';
part 'protocol_turn_actions_query.dart';
part 'protocol_production_query.dart';
part 'protocol_production_details_query.dart';
part 'protocol_production_details_effects.dart';
part 'protocol_production_details_unit.dart';
part 'protocol_production_ranking.dart';
part 'protocol_production_forecast.dart';
part 'protocol_research_query.dart';
part 'protocol_research_definition.dart';
part 'protocol_research_recommendation.dart';
part 'protocol_worker_query.dart';
part 'protocol_road_plan.dart';
part 'protocol_road_repair.dart';
part 'protocol_unit_action_query.dart';
part 'protocol_improvement_impact.dart';
part 'protocol_army_supply.dart';
part 'protocol_army_supply_map.dart';
part 'protocol_unit_order_facts.dart';
part 'protocol_unit_attack_query.dart';
part 'protocol_logistics_query.dart';

sealed class AonwQueryResult {
  const AonwQueryResult();

  factory AonwQueryResult.fromJson(Object? source) {
    final value = readObject(source, 'query result');
    final type = readString(value['type'], 'query result type');
    final parser = _queryResultParsers[type];
    if (parser == null) {
      throw FormatException('Unknown AoNW query result $type.');
    }
    return parser(value);
  }
}

typedef _QueryResultParser =
    AonwQueryResult Function(Map<String, Object?> value);

final Map<String, _QueryResultParser> _queryResultParsers = {
  'activityHistory': AonwActivityHistoryResult.fromJson,
  'activityTimeline': AonwActivityTimelineResult.fromJson,
  'resourceTradeOffers': AonwResourceTradeOffersResult.fromJson,
  'diplomacyHistory': AonwDiplomacyHistoryResult.fromJson,
  'empireOverview': AonwEmpireOverviewResult.fromJson,
  'cityPlanning': AonwCityPlanningResult.fromJson,
  'hexInspection': AonwHexInspectionResult.fromJson,
  'pendingTurnActions': AonwPendingTurnActionsResult.fromJson,
  'reachable': AonwReachableResult.fromJson,
  'routePlan': AonwRoutePlanResult.fromJson,
  'unitLogisticsOptions': AonwUnitLogisticsOptionsResult.fromJson,
  'unitActionOptions': AonwUnitActionOptionsResult.fromJson,
  'combatPreview': AonwCombatPreviewResult.fromJson,
  'cityFoundingOptions': AonwCityFoundingOptionsResult.fromJson,
  'cityWorkedHexOptions': AonwCityWorkedHexOptionsResult.fromJson,
  'cityExpansionOptions': AonwCityExpansionOptionsResult.fromJson,
  'cityYield': AonwCityYieldResult.fromJson,
  'cityEconomyDetails': AonwCityEconomyDetailsResult.fromJson,
  'strategicResourceProjection': AonwStrategicResourceProjectionResult.fromJson,
  'productionOptions': AonwProductionOptionsResult.fromJson,
  'productionDetails': AonwProductionDetailsResult.fromJson,
  'productionBuildingRanks': AonwProductionBuildingRanksResult.fromJson,
  'researchOptions': AonwResearchOptionsResult.fromJson,
  'workerOptions': AonwWorkerOptionsResult.fromJson,
};

final class AonwCombatPreviewResult extends AonwQueryResult {
  const AonwCombatPreviewResult({required this.stamp, required this.preview});

  factory AonwCombatPreviewResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'preview',
    }, 'combat preview result');
    return AonwCombatPreviewResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      preview: AonwCombatPreview.fromJson(value['preview']),
    );
  }

  final AonwSessionStamp stamp;
  final AonwCombatPreview preview;
}

final class AonwReachableResult extends AonwQueryResult {
  const AonwReachableResult({
    required this.stamp,
    required this.unitId,
    required this.availableMovementUnits,
    required this.hasQueuedPath,
    required this.tiles,
  });

  factory AonwReachableResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'unitId',
      'availableMovementUnits',
      'hasQueuedPath',
      'tiles',
    }, 'reachable result');
    return AonwReachableResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: readString(value['unitId'], 'reachable unit id'),
      availableMovementUnits: readUnsigned(
        value['availableMovementUnits'],
        'available movement',
      ),
      hasQueuedPath: readBool(value['hasQueuedPath'], 'queued path'),
      tiles: readList(
        value['tiles'],
        'reachable tiles',
        (item, _) => AonwReachableTile.fromJson(item),
      ),
    );
  }

  final AonwSessionStamp stamp;
  final String unitId;
  final int availableMovementUnits;
  final bool hasQueuedPath;
  final List<AonwReachableTile> tiles;
}

final class AonwRoutePlanResult extends AonwQueryResult {
  const AonwRoutePlanResult({
    required this.stamp,
    required this.unitId,
    required this.target,
    required this.destination,
    required this.totalCostUnits,
    required this.availableMovementUnits,
    required this.remainingMovementUnits,
    required this.estimatedTurns,
    required this.stepTurns,
    required this.roadStepIndices,
    required this.steps,
  });

  factory AonwRoutePlanResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'unitId',
      'target',
      'destination',
      'totalCostUnits',
      'availableMovementUnits',
      'remainingMovementUnits',
      'estimatedTurns',
      'stepTurns',
      'roadStepIndices',
      'steps',
    }, 'route plan result');
    return AonwRoutePlanResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: readString(value['unitId'], 'route unit id'),
      target: AonwCoordinate.fromJson(value['target']),
      destination: AonwCoordinate.fromJson(value['destination']),
      totalCostUnits: readUnsigned(value['totalCostUnits'], 'route total cost'),
      availableMovementUnits: readUnsigned(
        value['availableMovementUnits'],
        'available movement',
      ),
      remainingMovementUnits: readUnsigned(
        value['remainingMovementUnits'],
        'remaining movement',
      ),
      estimatedTurns: readUnsigned(
        value['estimatedTurns'],
        'estimated route turns',
      ),
      roadStepIndices: readList(
        value['roadStepIndices'],
        'road step indices',
        (item, _) => readUnsigned(item, 'road step index'),
      ),
      stepTurns: readList(
        value['stepTurns'],
        'route step turns',
        (item, _) => readUnsigned(item, 'route step turn'),
      ),
      steps: readList(
        value['steps'],
        'route steps',
        (item, _) => AonwMovementStep.fromJson(item),
      ),
    );
  }

  final AonwSessionStamp stamp;
  final String unitId;
  final AonwCoordinate target;
  final AonwCoordinate destination;
  final int totalCostUnits;
  final int availableMovementUnits;
  final int remainingMovementUnits;
  final int estimatedTurns;
  final List<int> stepTurns;
  final List<int> roadStepIndices;
  final List<AonwMovementStep> steps;
}
