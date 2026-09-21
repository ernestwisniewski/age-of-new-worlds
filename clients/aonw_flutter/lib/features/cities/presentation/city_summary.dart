import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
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
    super.key,
  });

  final CityView city;
  final MatchParticipantView? owner;
  final CityEconomyView? economy;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final numbers = CityEconomyCopy.of(context);
    final details = city.ownedDetails;
    final disclosedOwner = owner?.id == city.ownerPlayerId ? owner : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Identity(city: city, owner: disclosedOwner),
        const SizedBox(height: AonwSpacing.sm),
        Wrap(
          spacing: AonwSpacing.lg,
          runSpacing: AonwSpacing.xs,
          children: [
            if (city.hitPoints case final hp?)
              _Fact(
                label: copy.text(CityText.health),
                value: numbers.number(hp),
              ),
            if (details != null) ...[
              _Fact(
                label: copy.text(CityText.population),
                value: numbers.number(details.population),
              ),
              _Fact(
                label: copy.text(CityText.territory),
                value:
                    '${numbers.number(city.visibleControlledHexes.length)}'
                    '${economy == null ? '' : '/${numbers.number(economy!.maxControlledHexes)}'}',
              ),
              _Fact(
                label: numbers.text(CityEconomyText.storedFood),
                value:
                    '${numbers.number(details.storedFood)}'
                    '${economy == null ? '' : '/${numbers.number(economy!.growth.growthCost)}'}',
              ),
              _Fact(
                label: numbers.text(CityEconomyText.buildings),
                value: numbers.number(details.buildings.length),
              ),
              _Fact(
                label: numbers.text(CityEconomyText.wonders),
                value: numbers.number(details.wonders.length),
              ),
              if (details.specialization case final specialization?)
                _Fact(
                  label: numbers.text(CityEconomyText.specialization),
                  value: numbers.l10n.cityContentName(specialization),
                ),
            ],
          ],
        ),
        const SizedBox(height: AonwSpacing.sm),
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
    final frame = MapSpriteCatalog.cityFrame(
      visualLevel: MapSpriteCatalog.cityVisualLevel(
        city.ownedDetails?.population ?? 1,
      ),
    );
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
              Text(city.name, style: AonwTextStyles.cardTitle),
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

final class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      Text('$label: $value', style: AonwTextStyles.bodyStrong);
}
