import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../workers/presentation/improvement_damage_locations.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_entity_rows.dart';
import 'empire_gold_balance.dart';
import 'empire_gold_sources.dart';
import 'empire_road_network.dart';

/// Keep each city as a separate child of the browser's lazy scroll view.
List<Widget> empireEconomyItems(
  BuildContext context, {
  required PlayerMapView player,
  required List<EmpireCitySummaryView> cities,
  required ValueChanged<String> onCity,
  required ValueChanged<String>? onProduction,
  required ValueChanged<MapHexCoordinate>? onRoad,
  VoidCallback? onPlanRepairs,
  ValueChanged<String>? onUnit,
}) {
  final l10n = context.aonwL10n;
  final review = _citiesToReview(cities);
  return [
    EmpireGoldBalance(player: player),
    const SizedBox(height: AonwSpacing.sm),
    EmpireGoldSources(player: player, onCity: onCity),
    if (player.damagedImprovements.isNotEmpty) ...[
      const SizedBox(height: AonwSpacing.sm),
      ImprovementDamageLocations(
        key: ValueKey(('empire-damaged-improvements', player.actorPlayerId)),
        player: player,
        sites: player.damagedImprovements.keys.toList(),
        onFocus: onRoad,
        onPlan: onPlanRepairs,
        onUnit: onUnit,
      ),
    ],
    if (_hasRoads(player)) ...[
      const SizedBox(height: AonwSpacing.sm),
      EmpireRoadNetwork(
        player: player,
        onCity: onCity,
        onRoad: onRoad,
        onPlanRepairs: player.damagedImprovements.isEmpty
            ? onPlanRepairs
            : null,
        onUnit: onUnit,
      ),
    ],
    const SizedBox(height: AonwSpacing.lg),
    _reviewTitle(l10n, review.length),
    const SizedBox(height: AonwSpacing.sm),
    if (review.isEmpty)
      Text(
        cities.isEmpty ? l10n.empireCitiesEmptyBody : l10n.empireNoCityIssues,
        style: AonwTextStyles.body,
      ),
    for (final city in review)
      EmpireCityRow(
        key: ValueKey(('empire-review', city.cityId)),
        player: player,
        summary: city,
        onCity: onCity,
        onProduction: onProduction,
        shortcut: true,
      ),
  ];
}

Widget _reviewTitle(AonwLocalizations l10n, int length) {
  final count = NumberFormat.decimalPattern(l10n.localeName).format(length);
  return Row(
    children: [
      const AonwToolbarIcon(
        AonwToolbarIconData.cityFilled,
        color: AonwColorTokens.brand,
        size: 18,
      ),
      const SizedBox(width: AonwSpacing.sm),
      Expanded(
        child: Text(
          '${l10n.empireReviewCities}\u00a0·\u00a0$count',
          key: const ValueKey('empire-review-count'),
          style: AonwTextStyles.cardTitle,
        ),
      ),
    ],
  );
}

bool _hasRoads(PlayerMapView player) =>
    player.damagedRoads.isNotEmpty ||
    player.roads.any((road) => road.network != null) ||
    player.cities.any((city) => city.ownedDetails?.roadConnection != null);

// Each city has a single place in the list, but its card shows every reason.
List<EmpireCitySummaryView> _citiesToReview(
  List<EmpireCitySummaryView> cities,
) {
  final idle = <EmpireCitySummaryView>[];
  final orders = <EmpireCitySummaryView>[];
  final food = <EmpireCitySummaryView>[];
  for (final city in cities) {
    if (!city.producing) {
      idle.add(city);
    } else if (city.orderWithoutOutput) {
      orders.add(city);
    } else if (city.noFoodDeposit) {
      food.add(city);
    }
  }
  return [...idle, ...orders, ...food];
}
