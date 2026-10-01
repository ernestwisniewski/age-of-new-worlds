part of 'protocol_query.dart';

final class AonwUnitLogisticsOptionsResult extends AonwQueryResult {
  AonwUnitLogisticsOptionsResult({
    required this.stamp,
    required this.unitId,
    required this.autoExplore,
    required this.movementUnitsPerPoint,
    required this.merchantRouteAvailability,
    required this.merchantTravelAvailability,
    required List<AonwMerchantDestinationOption> merchantRouteDestinations,
    required List<AonwMerchantDestinationOption> merchantTravelDestinations,
    required List<AonwDetachmentOption> detachments,
  }) : merchantRouteDestinations = List.unmodifiable(merchantRouteDestinations),
       merchantTravelDestinations = List.unmodifiable(
         merchantTravelDestinations,
       ),
       detachments = List.unmodifiable(detachments);

  factory AonwUnitLogisticsOptionsResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'unitId',
      'autoExplore',
      'movementUnitsPerPoint',
      'merchantRouteAvailability',
      'merchantTravelAvailability',
      'merchantRouteDestinations',
      'merchantTravelDestinations',
      'detachments',
    }, 'unit logistics options');
    final scale = readUnsigned(
      value['movementUnitsPerPoint'],
      'movement scale',
    );
    if (scale == 0 || scale > 0xffffffff) {
      throw const FormatException(
        'AoNW movement scale must be a positive u32.',
      );
    }
    return AonwUnitLogisticsOptionsResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: readString(value['unitId'], 'logistics unit id'),
      movementUnitsPerPoint: scale,
      merchantRouteAvailability: AonwMerchantActionAvailability.fromJson(
        value['merchantRouteAvailability'],
      ),
      merchantTravelAvailability: AonwMerchantActionAvailability.fromJson(
        value['merchantTravelAvailability'],
      ),
      autoExplore: value['autoExplore'] == null
          ? null
          : AonwAutoExploreOption.fromJson(value['autoExplore']),
      merchantRouteDestinations: readList(
        value['merchantRouteDestinations'],
        'merchant route destinations',
        (item, _) => AonwMerchantDestinationOption.fromJson(item),
      ),
      merchantTravelDestinations: readList(
        value['merchantTravelDestinations'],
        'merchant travel destinations',
        (item, _) => AonwMerchantDestinationOption.fromJson(item),
      ),
      detachments: readList(
        value['detachments'],
        'detachment options',
        (item, _) => AonwDetachmentOption.fromJson(item),
      ),
    );
  }

  final AonwSessionStamp stamp;
  final String unitId;
  final int movementUnitsPerPoint;
  final AonwMerchantActionAvailability merchantRouteAvailability;
  final AonwMerchantActionAvailability merchantTravelAvailability;
  final AonwAutoExploreOption? autoExplore;
  final List<AonwMerchantDestinationOption> merchantRouteDestinations;
  final List<AonwMerchantDestinationOption> merchantTravelDestinations;
  final List<AonwDetachmentOption> detachments;
}

final class AonwAutoExploreOption {
  const AonwAutoExploreOption({
    required this.target,
    required this.totalCostUnits,
    required this.searchMetrics,
  });

  factory AonwAutoExploreOption.fromJson(Object? source) {
    final value = readObject(source, 'auto explore option');
    requireKeys(value, const {
      'target',
      'totalCostUnits',
      'searchMetrics',
    }, 'auto explore option');
    return AonwAutoExploreOption(
      target: AonwCoordinate.fromJson(value['target']),
      totalCostUnits: readUnsigned(
        value['totalCostUnits'],
        'auto explore route cost',
      ),
      searchMetrics: AonwMovementSearchMetrics.fromJson(value['searchMetrics']),
    );
  }

  final AonwCoordinate target;
  final int totalCostUnits;
  final AonwMovementSearchMetrics searchMetrics;
}

final class AonwMovementSearchMetrics {
  const AonwMovementSearchMetrics({
    required this.frontierPops,
    required this.expandedTiles,
    required this.examinedEdges,
    required this.heapPushes,
    required this.routeRecords,
  });

  factory AonwMovementSearchMetrics.fromJson(Object? source) {
    final value = readObject(source, 'movement search metrics');
    requireKeys(value, const {
      'frontierPops',
      'expandedTiles',
      'examinedEdges',
      'heapPushes',
      'routeRecords',
    }, 'movement search metrics');
    return AonwMovementSearchMetrics(
      frontierPops: readUnsigned(value['frontierPops'], 'frontier pops'),
      expandedTiles: readUnsigned(value['expandedTiles'], 'expanded tiles'),
      examinedEdges: readUnsigned(value['examinedEdges'], 'examined edges'),
      heapPushes: readUnsigned(value['heapPushes'], 'heap pushes'),
      routeRecords: readUnsigned(value['routeRecords'], 'route records'),
    );
  }

  final int frontierPops;
  final int expandedTiles;
  final int examinedEdges;
  final int heapPushes;
  final int routeRecords;
}

final class AonwMerchantDestinationOption {
  const AonwMerchantDestinationOption({
    required this.cityId,
    required this.totalCostUnits,
    required this.estimatedTurns,
  });

  factory AonwMerchantDestinationOption.fromJson(Object? source) {
    final value = readObject(source, 'merchant destination');
    requireKeys(value, const {
      'cityId',
      'totalCostUnits',
      'estimatedTurns',
    }, 'merchant destination');
    final turns = readUnsigned(
      value['estimatedTurns'],
      'merchant estimated turns',
    );
    if (turns == 0 || turns > 0xffffffff) {
      throw const FormatException(
        'AoNW merchant estimated turns must be a positive u32.',
      );
    }
    return AonwMerchantDestinationOption(
      estimatedTurns: turns,
      cityId: readString(value['cityId'], 'merchant destination city id'),
      totalCostUnits: readUnsigned(
        value['totalCostUnits'],
        'merchant route cost',
      ),
    );
  }

  final String cityId;
  final int totalCostUnits;
  final int estimatedTurns;
}

final class AonwDetachmentOption {
  const AonwDetachmentOption({
    required this.troopKind,
    required this.destination,
  });

  factory AonwDetachmentOption.fromJson(Object? source) {
    final value = readObject(source, 'detachment option');
    requireKeys(value, const {'troopKind', 'destination'}, 'detachment option');
    return AonwDetachmentOption(
      troopKind: AonwTroopKind.fromJson(value['troopKind']),
      destination: AonwCoordinate.fromJson(value['destination']),
    );
  }

  final AonwTroopKind troopKind;
  final AonwCoordinate destination;
}

enum AonwMerchantActionAvailability {
  available,
  notMerchant,
  matchFinished,
  turnPlayerNotActive,
  stateRevisionOverflow,
  working,
  fortified,
  routeConflict,
  merchantNotInCity,
  noDestination,
  noPath;

  factory AonwMerchantActionAvailability.fromJson(Object? value) {
    final wire = readString(value, 'merchant availability');
    return values.firstWhere(
      (availability) => availability.name == wire,
      orElse: () =>
          throw FormatException('Unknown AoNW merchant availability $wire.'),
    );
  }
}
