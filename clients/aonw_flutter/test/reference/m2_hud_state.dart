part of 'm2_hud_capture.dart';

Map<String, int> _hex(MapHexCoordinate point) => {
  'col': point.col,
  'row': point.row,
};

Map<String, Object?> _snapshot(
  NativeTurnAutomationProbe probe,
  AonwFlameGame game,
  String map,
  Size size,
) {
  final state = probe.ready;
  final view = state.recipient;
  final actor = view.participants.singleWhere(
    (p) => p.id == view.actorPlayerId,
  );
  final center = game.mapCamera.worldAtScreen((
    x: size.width / 2,
    y: size.height / 2,
  ))!;
  return {
    'map': map,
    'width': size.width.toInt(),
    'height': size.height.toInt(),
    'turn': view.turn,
    'digest': view.stamp.stateDigest,
    'revision': view.stamp.revision,
    ..._empire(state),
    'player': actor.id,
    'playerName': actor.name,
    'color': actor.colorValue,
    'gold': view.economy.gold,
    'goldPerTurn': view.economy.forecast.netPerTurn,
    'stability': view.economy.forecast.stability.effectiveNet,
    'availableResources':
        view.economy.strategicResourceInventory.availableTypeCount,
    'totalResources': view.economy.strategicResourceInventory.balances.length,
    'storedArtifacts': view.victory.ownCultural.uniqueStoredArtifacts,
    'requiredArtifacts': view.victory.culturalRequiredArtifacts,
    'controlThreshold': view.victory.dominationRequiredControlPercent,
    'holdTurns': view.victory.dominationRequiredHoldTurns,
    'turnLimit': view.victory.turnLimit,
    'victoryLabel': victoryStatusLabel(
      view.victory.status,
      view.victory,
      probe.tester.element(find.byType(FlameMapViewport)).aonwL10n,
      compact: true,
    ),
    'participants': [
      for (final p in view.participants)
        {
          'id': p.id,
          'name': p.name,
          'color': p.colorValue,
          'country': p.country.name,
          'kind': p.kind.name,
        },
    ],
    'science': view.research.sciencePerTurn,
    'selected': state.interaction.selectedUnitId,
    'moveTargeting': state.interaction.moveTargeting,
    'zoom': game.mapCamera.zoom,
    'cameraX': center.x,
    'cameraY': center.y,
    ..._world(state),
  };
}

Map<String, Object?> _empire(GameSessionReady state) {
  final view = state.recipient;
  return {
    'warWeariness': view.economy.warWeariness,
    'stockpile': {
      for (final balance in view.economy.strategicResourceInventory.balances)
        if (balance.stockpiled) balance.resource.name: balance.available,
    },
    'relations': [
      for (final relation in view.diplomacy.relations)
        {
          'other': relation.counterpartPlayerId,
          'status': relation.status.name,
          'score': relation.relationScore,
          'expires': relation.statusExpiresOnTurn,
        },
    ],
    'activeTech': view.research.activeTechnologyId,
    'scienceOverflow': view.research.scienceOverflow,
    'unlocked': [
      for (final option in state.research.options!.options)
        if (option.availability == TechnologyAvailabilityView.unlocked)
          option.technology.name,
    ],
    'progress': {
      for (final option in state.research.options!.options)
        if (option.progress > 0) option.technology.name: option.progress,
    },
    'cities': [
      for (final city in view.cities) {'id': city.id},
    ],
    'domination': [
      for (final entry in view.victory.domination)
        {
          'player': entry.playerId,
          'controlled': entry.controlledPassableHexes,
          'total': entry.totalPassableHexes,
        },
    ],
  };
}

Map<String, Object?> _world(GameSessionReady state) {
  final view = state.recipient;
  final options = state.interaction.actionDeck!.options!;
  return {
    'visible': view.fog.visibleHexes.map(_hex).toList(),
    'explored': view.fog.discoveredHexes.map(_hex).toList(),
    'deposits': [
      for (final entry in view.fog.discoveredResources.entries)
        {..._hex(entry.key), 'resource': entry.value.name},
    ],
    'units': [
      for (final unit in view.units)
        {
          'id': unit.id,
          'owner': unit.ownerPlayerId,
          'type': unit.kind.name,
          'name': unit.name,
          ..._hex(unit.coordinate),
          'movement': unit.movementUnits,
          'posture': unit.posture.name,
          'charges': unit.workerBuildCharges,
          'carried': unit.carriedArtifactId,
          'excavating': unit.excavatingArtifactId,
          'hp': unit.id == options.unitId ? options.hitPoints : unit.hitPoints,
          'maxHp': unit.id == options.unitId
              ? options.maximumHitPoints
              : unit.maximumHitPoints,
        },
    ],
    'objectives': [
      for (final site in view.victory.mapObjectives)
        if (site.controllerPlayerId case final controller?)
          {
            'objectiveId': site.objectiveId,
            'playerId': controller,
            'holdTurns': site.holdTurns,
          },
    ],
    'artifacts': [
      for (final item in view.artifacts)
        if (item.location case MapArtifactLocationView(:final coordinate))
          {'id': item.id, 'type': item.kind.name, ..._hex(coordinate)},
    ],
  };
}
