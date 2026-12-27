import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../cities/presentation/city_turn_overview.dart' show CityQueueLabel;
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../research/read_model/research_view.dart';

/// Navigation only. The destination panel owns the player's final decision.
final class EmpireStabilityActions {
  const EmpireStabilityActions({
    required this.technologies,
    required this.onTechnology,
    required this.onBuildings,
    required this.onTruce,
  });

  final List<ResearchOptionView> technologies;
  final ValueChanged<TechnologyIdView> onTechnology;
  final ValueChanged<String> onBuildings;
  final ValueChanged<String> onTruce;

  static bool canDiscussTruce(PlayerMapView player, String id) =>
      id != player.actorPlayerId &&
      player.diplomacy.relationWith(id)?.status ==
          DiplomaticRelationStatusView.war &&
      player.participants.any(
        (other) => other.id == id && other.name.trim().isNotEmpty,
      );
}

typedef _Target = ({
  String id,
  String label,
  String? detail,
  VoidCallback open,
});

final class EmpireStabilityLinks extends StatelessWidget {
  const EmpireStabilityLinks({
    required this.player,
    required this.actions,
    super.key,
  });

  final PlayerMapView player;
  final EmpireStabilityActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final wars = [
      for (final other in player.participants)
        if (EmpireStabilityActions.canDiscussTruce(player, other.id))
          (
            id: other.id,
            label: other.name,
            detail: null,
            open: () => actions.onTruce(other.id),
          ),
    ];
    final cities = _cities(l10n);
    final research = [
      for (final option in actions.technologies)
        (
          id: option.technology.name,
          label: l10n.technologyName(option.technology.name),
          detail: l10n.researchAvailability(option.availability.name),
          open: () => actions.onTechnology(option.technology),
        ),
    ];
    final groups = [
      if (wars.isNotEmpty)
        _Links(
          group: 'truce',
          icon: AonwToolbarIconData.diplomacy,
          title: l10n.empireStabilityTruce,
          targets: wars,
        ),
      if (cities.isNotEmpty)
        _Links(
          group: 'buildings',
          icon: AonwToolbarIconData.city,
          title: l10n.productionStabilityBuildings,
          subtitle: l10n.empireStabilityCityChoice,
          targets: cities,
        ),
      if (research.isNotEmpty)
        _Links(
          group: 'research',
          icon: AonwToolbarIconData.science,
          title: l10n.empireStabilityResearch,
          targets: research,
        ),
    ];
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(spacing: AonwSpacing.sm, children: groups);
  }

  List<_Target> _cities(AonwLocalizations l10n) {
    final idle = <_Target>[];
    final busy = <_Target>[];
    for (final city in player.cities) {
      final details = player.controlledCityById(city.id)?.ownedDetails;
      if (details == null || city.name.trim().isEmpty) continue;
      final order = details.productionQueue;
      (order == null ? idle : busy).add((
        id: city.id,
        label: city.name,
        detail: order?.localizedName(l10n) ?? l10n.empireText('idle'),
        open: () => actions.onBuildings(city.id),
      ));
    }
    return [...idle, ...busy];
  }
}

final class _Links extends StatelessWidget {
  const _Links({
    required this.group,
    required this.icon,
    required this.title,
    required this.targets,
    this.subtitle,
  });

  final String group;
  final AonwToolbarIconData icon;
  final String title;
  final String? subtitle;
  final List<_Target> targets;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final count = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(targets.length);
    final leading = AonwToolbarIcon(
      icon,
      size: 20,
      color: AonwColorTokens.brand,
    );
    final key = ValueKey(('empire-stability-links', group));
    return Material(
      key: PageStorageKey(('empire-links', group)),
      color: AonwColorTokens.card,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
        side: BorderSide(color: AonwMapStyle.line),
      ),
      child: targets.length == 1
          ? _target(targets.single, heading: title, leading: leading)
          : ExpansionTile(
              key: key,
              leading: leading,
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(
                horizontal: AonwSpacing.md,
              ),
              iconColor: AonwColorTokens.brand,
              collapsedIconColor: AonwColorTokens.brand,
              title: Text(
                // The building picker lists cities. Their count would be
                // misleading next to a heading about available buildings.
                group == 'buildings' ? title : '$title · $count',
                style: AonwTextStyles.commandLabel,
              ),
              subtitle: subtitle == null
                  ? null
                  : Text(subtitle!, style: AonwTextStyles.bodySmall),
              children: [
                for (final target in targets) ...[
                  const Divider(
                    height: 1,
                    color: AonwMapStyle.line,
                    indent: AonwSpacing.md,
                    endIndent: AonwSpacing.md,
                  ),
                  _target(target),
                ],
              ],
            ),
    );
  }

  Widget _target(_Target target, {String? heading, Widget? leading}) {
    final detail = heading == null
        ? target.detail
        : [target.label, ?target.detail].join(' · ');
    return ListTile(
      key: ValueKey(('empire-stability-$group', target.id)),
      minTileHeight: AonwSizes.minimumInteractive,
      contentPadding: const EdgeInsets.symmetric(horizontal: AonwSpacing.md),
      leading: leading,
      title: Text(heading ?? target.label, style: AonwTextStyles.commandLabel),
      subtitle: detail == null
          ? null
          : Text(detail, style: AonwTextStyles.bodySmall),
      trailing: const AonwToolbarIcon(
        AonwToolbarIconData.arrowRight,
        color: AonwColorTokens.brand,
        size: 18,
      ),
      onTap: target.open,
    );
  }
}
