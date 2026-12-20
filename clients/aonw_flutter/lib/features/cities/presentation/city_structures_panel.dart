import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../production/presentation/production_copy.dart';
import '../../production/presentation/production_target_artwork.dart';
import '../../production/read_model/production_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_inspection_panel.dart';

final class CityStructuresPanel extends StatelessWidget {
  const CityStructuresPanel({
    required this.cityName,
    required this.options,
    required this.onInspect,
    required this.onClose,
    super.key,
  });

  final String cityName;
  final ProductionOptionsView options;
  final ValueChanged<ProductionTargetView> onInspect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final completed = [...options.buildings, ...options.wonders]
        .where((option) => option.availability.completedInCity)
        .toList(growable: false);
    return CityInspectionPanel(
      title: '${copy.text(CityText.completedStructures)} · $cityName',
      onClose: onClose,
      closeKey: const ValueKey('close-city-structures'),
      scrollBeforeFocus: false,
      slivers: [
        if (completed.isEmpty)
          SliverToBoxAdapter(
            child: Text(
              copy.text(CityText.noCompletedStructures),
              style: AonwTextStyles.bodyStrong,
            ),
          )
        else
          SliverList.builder(
            itemCount: completed.length,
            itemBuilder: (context, index) {
              final option = completed[index];
              return _StructureTile(
                key: ValueKey(('city-structure', option.target)),
                option: option,
                onInspect: () => onInspect(option.target),
              );
            },
          ),
      ],
    );
  }
}

final class _StructureTile extends StatelessWidget {
  const _StructureTile({
    required this.option,
    required this.onInspect,
    super.key,
  });

  final ProductionOptionView option;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final compact = MediaQuery.sizeOf(context).width < 380;
    final gap = compact ? 8.0 : 10.0;
    final radius = BorderRadius.circular(7);
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 6 : 8),
      child: Material(
        color: AonwColorTokens.background.withAlpha(150),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AonwColorTokens.brand.withAlpha(95)),
        ),
        child: InkWell(
          onTap: onInspect,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.all(gap),
            child: Row(
              children: [
                _frame(
                  size: compact ? 42 : 52,
                  child: ProductionTargetArtwork(
                    target: option.target,
                    size: compact ? 38 : 46,
                  ),
                ),
                SizedBox(width: compact ? 9 : 12),
                Expanded(child: _content(context, copy)),
                SizedBox(width: gap),
                Tooltip(
                  message: copy.text(ProductionText.details),
                  child: _frame(
                    size: compact ? 30 : 34,
                    child: const AonwToolbarIcon(
                      AonwToolbarIconData.help,
                      size: 16,
                      color: AonwColorTokens.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame({required double size, required Widget child}) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurface,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(80)),
    ),
    child: child,
  );

  Widget _content(BuildContext context, ProductionCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        copy.target(option.target),
        style: AonwTextStyles.bodyStrong.copyWith(fontSize: 13),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 5,
        children: [
          _badge(copy.text(ProductionText.completed), completed: true),
          if (option.cost > 0)
            _badge(
              '${copy.text(ProductionText.cost)} '
              '${CityEconomyCopy.of(context).number(option.cost)}',
            ),
        ],
      ),
    ],
  );

  Widget _badge(String label, {bool completed = false}) {
    final color = completed ? AonwColorTokens.brand : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(completed ? 28 : 10),
        border: Border.all(color: color.withAlpha(completed ? 100 : 28)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AonwTextStyles.bodySmall.copyWith(
          color: completed
              ? AonwColorTokens.brandLight
              : AonwColorTokens.textMuted,
        ),
      ),
    );
  }
}
