import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/city_economy_view.dart';
import 'city_economy_copy.dart';
import 'city_economy_widgets.dart';

final class CityEconomySources extends StatelessWidget {
  const CityEconomySources({required this.economy, super.key});
  final CityEconomyView economy;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final visible = economy.sources.where(
      (source) => source.count > 0 || _hasYield(source),
    );
    return CityEconomySection(
      title: copy.text(CityEconomyText.sources),
      children: [
        if (visible.isEmpty)
          Text(
            copy.l10n.buildingDetailsNoYieldChange,
            style: AonwTextStyles.body,
          ),
        for (final source in visible)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${copy.source(source.kind)}'
                  '${source.count > 0 ? ' ×${copy.number(source.count)}' : ''}',
                  style: AonwTextStyles.body,
                ),
                const SizedBox(height: AonwSpacing.xs),
                if (_hasYield(source))
                  CityYieldValues(
                    value: source.value,
                    signed: true,
                    omitZero: true,
                  )
                else
                  Text(
                    copy.l10n.buildingDetailsNoYieldChange,
                    style: AonwTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  bool _hasYield(CityEconomySourceView source) =>
      CityYieldKind.values.any((kind) => kind.amount(source.value) != 0);
}
