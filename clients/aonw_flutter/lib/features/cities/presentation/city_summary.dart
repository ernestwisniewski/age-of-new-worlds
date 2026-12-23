import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/city_economy_view.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';

final class CitySummary extends StatelessWidget {
  const CitySummary({
    required this.city,
    required this.owner,
    required this.economy,
    this.development,
    super.key,
  });

  final CityView city;
  final MatchParticipantView? owner;
  final CityEconomyView? economy;
  final Widget? development;

  @override
  Widget build(BuildContext context) {
    final disclosedOwner = owner?.id == city.ownerPlayerId ? owner : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Identity(city: city, owner: disclosedOwner),
        const SizedBox(height: AonwSpacing.sm),
        ?development,
        _facts(context),
        const SizedBox(height: AonwSpacing.sm),
      ],
    );
  }

  Widget _facts(BuildContext context) {
    final copy = CityCopy.of(context);
    final numbers = CityEconomyCopy.of(context);
    final details = city.ownedDetails;
    return _FactGrid(
      children: [
        if (city.hitPoints case final hp?)
          _Fact(
            icon: AonwToolbarIconData.heartPlus,
            color: AonwColorTokens.success,
            label: copy.text(CityText.health),
            value: numbers.number(hp),
          ),
        if (details != null) ...[
          _Fact(
            icon: AonwToolbarIconData.population,
            label: copy.text(CityText.population),
            value: numbers.number(details.population),
          ),
          _Fact(
            icon: AonwToolbarIconData.workedHexes,
            label: copy.text(CityText.territory),
            value:
                '${numbers.number(city.visibleControlledHexes.length)}'
                '${economy == null ? '' : '/${numbers.number(economy!.maxControlledHexes)}'}',
          ),
          if (development == null)
            _Fact(
              icon: AonwToolbarIconData.growth,
              color: AonwColorTokens.success,
              label: numbers.text(CityEconomyText.storedFood),
              value:
                  '${numbers.number(details.storedFood)}'
                  '${economy == null ? '' : '/${numbers.number(economy!.growth.growthCost)}'}',
            ),
          _Fact(
            icon: AonwToolbarIconData.city,
            color: AonwColorTokens.info,
            label: numbers.text(CityEconomyText.buildings),
            value: numbers.number(details.buildings.length),
          ),
          _Fact(
            icon: AonwToolbarIconData.cityFilled,
            label: numbers.text(CityEconomyText.wonders),
            value: numbers.number(details.wonders.length),
          ),
          if (details.specialization case final specialization?)
            _Fact(
              icon: AonwToolbarIconData.flag,
              label: numbers.text(CityEconomyText.specialization),
              value: numbers.l10n.cityContentName(specialization),
            ),
        ],
      ],
    );
  }
}

final class _Identity extends StatelessWidget {
  const _Identity({required this.city, required this.owner});
  final CityView city;
  final MatchParticipantView? owner;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final frame = MapSpriteCatalog.city(city);
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            decoration: BoxDecoration(
              color: AonwColorTokens.surfaceDeep,
              borderRadius: BorderRadius.circular(AonwRadii.panel),
              border: Border.all(
                color: owner == null
                    ? AonwColorTokens.brand
                    : Color(owner!.colorValue),
                width: 2,
              ),
            ),
            child: AonwSpriteThumbnail(
              key: ValueKey(frame),
              frame: frame,
              size: 64,
            ),
          ),
        ),
        const SizedBox(width: AonwSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AonwModalHeading(
                label: city.name,
                accent: AonwColorTokens.brand,
                wrap: true,
              ),
              const SizedBox(height: AonwSpacing.xs),
              Text(
                '${copy.text(CityText.owner)}: '
                '${owner?.name ?? copy.text(CityText.unknownOwner)}',
                style: AonwTextStyles.body,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _FactGrid extends StatelessWidget {
  const _FactGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 6.0;
      final minimum = MediaQuery.textScalerOf(context).scale(12) * 11.5;
      final width = constraints.maxWidth;
      final columns = ((width + gap) ~/ (minimum + gap)).clamp(1, 4);
      final tileWidth = (width - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final item in children) SizedBox(width: tileWidth, child: item),
        ],
      );
    },
  );
}

final class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    required this.icon,
    this.color = AonwColorTokens.brand,
  });
  final String label;
  final String value;
  final AonwToolbarIconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurface,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(60)),
    ),
    child: Row(
      children: [
        AonwToolbarIcon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text('$label: $value', style: AonwTextStyles.bodyStrong),
        ),
      ],
    ),
  );
}
