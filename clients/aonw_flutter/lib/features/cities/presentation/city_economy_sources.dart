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
    return CityEconomySection(
      title: copy.text(CityEconomyText.sources),
      children: [
        for (final entry in [
          (CityEconomyText.gross, economy.grossYield),
          (CityEconomyText.net, economy.netYield),
        ]) ...[
          Text(copy.text(entry.$1), style: AonwTextStyles.body),
          const SizedBox(height: AonwSpacing.xs),
          CityYieldValues(value: entry.$2),
          const SizedBox(height: AonwSpacing.sm),
        ],
        const Divider(),
        for (final source in economy.sources)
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
                CityYieldValues(value: source.value, signed: true),
              ],
            ),
          ),
      ],
    );
  }
}
