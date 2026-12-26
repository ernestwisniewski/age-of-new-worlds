import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../read_model/city_economy_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_economy_widgets.dart';

/// Compare two values from the same inspection. In particular, food after
/// upkeep and the amount that actually reaches storage can differ.
final class CityEconomyBalance extends StatelessWidget {
  const CityEconomyBalance({required this.economy, super.key});

  final CityEconomyView economy;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final copy = CityEconomyCopy.of(context);
      final labels = CityCopy.of(context);
      final stacked =
          bounds.maxWidth < MediaQuery.textScalerOf(context).scale(12) * 25;
      return CityEconomySection(
        title: copy.text(CityEconomyText.net),
        children: [
          if (!stacked)
            ExcludeSemantics(
              child: _columns(
                Text(
                  labels.text(CityText.cityYield),
                  style: AonwTextStyles.bodySmall,
                ),
                forKey: (key) => Text(
                  copy.text(key),
                  style: AonwTextStyles.bodySmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          for (final kind in CityYieldKind.values) ...[
            if (!stacked || kind != CityYieldKind.values.first)
              const Divider(height: 10),
            _YieldRow(
              kind: kind,
              before: kind.amount(economy.grossYield),
              after: kind.amount(economy.netYield),
              stacked: stacked,
            ),
          ],
        ],
      );
    },
  );
}

Widget _columns(
  Widget label, {
  required Widget Function(CityEconomyText) forKey,
}) => Row(
  spacing: AonwSpacing.sm,
  children: [
    Expanded(flex: 6, child: label),
    Expanded(flex: 3, child: forKey(CityEconomyText.before)),
    Expanded(flex: 4, child: forKey(CityEconomyText.adjustment)),
    Expanded(flex: 3, child: forKey(CityEconomyText.after)),
  ],
);

final class _YieldRow extends StatelessWidget {
  const _YieldRow({
    required this.kind,
    required this.before,
    required this.after,
    required this.stacked,
  });

  final CityYieldKind kind;
  final int before;
  final int after;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final resource = CityCopy.of(context).text(kind.label);
    final iconLabel = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        AonwToolbarIcon(kind.icon, size: 16, color: kind.color),
        Flexible(child: Text(resource, style: AonwTextStyles.bodyStrong)),
      ],
    );
    return Semantics(
      key: ValueKey('city-balance-${kind.name}'),
      container: true,
      excludeSemantics: true,
      label: [
        resource,
        '${copy.text(CityEconomyText.gross)} ${copy.number(before)}',
        '${copy.text(CityEconomyText.adjustment)} ${copy.signed(after - before)}',
        '${copy.text(CityEconomyText.net)} ${copy.number(after)}',
      ].join(', '),
      child: stacked
          ? _stacked(iconLabel, copy)
          : _columns(iconLabel, forKey: (key) => _figure(key, copy)),
    );
  }

  Widget _stacked(Widget label, CityEconomyCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AonwSpacing.xs,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AonwSpacing.sm,
        children: [label, _figure(CityEconomyText.after, copy)],
      ),
      Wrap(
        spacing: AonwSpacing.md,
        runSpacing: AonwSpacing.xs,
        children: [
          _figure(CityEconomyText.before, copy),
          _figure(CityEconomyText.adjustment, copy),
        ],
      ),
    ],
  );

  Widget _figure(CityEconomyText key, CityEconomyCopy copy) {
    final delta = after - before;
    final (amount, style) = switch (key) {
      CityEconomyText.before => (copy.number(before), AonwTextStyles.body),
      CityEconomyText.adjustment => (
        copy.signed(delta),
        AonwTextStyles.bodyStrong.copyWith(
          color: switch (delta) {
            < 0 => AonwMapStyle.dangerText,
            > 0 => AonwColorTokens.successLight,
            _ => AonwColorTokens.textSecondary,
          },
        ),
      ),
      _ => (
        copy.number(after),
        AonwTextStyles.commandLabel.copyWith(color: AonwMapStyle.gold),
      ),
    };
    return Text(
      stacked ? '${copy.text(key)} $amount' : amount,
      textAlign: TextAlign.end,
      style: style,
    );
  }
}
