import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../input/map_hex_selection_palette_intent.dart';
import '../map_hex_selection_palette_view.dart';

/// Uses the current recipient rather than retaining objects from an open fan.
final class HexStackSelectionContent extends StatelessWidget {
  const HexStackSelectionContent({
    required this.coordinate,
    required this.scene,
    required this.onSelected,
    super.key,
  });

  final MapHexCoordinate coordinate;
  final MapScene scene;
  final ValueChanged<MapHexSelectionPaletteIntent>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final view = buildMapHexSelectionPaletteView(
      coordinate: coordinate,
      map: scene.map,
      player: scene.player,
      l10n: l10n,
    );
    if (view == null) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('hex-stack-selection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.hexLabel(coordinate.col, coordinate.row)),
        const SizedBox(height: 8),
        for (var index = 0; index < view.targets.length; index += 1)
          _TargetButton(
            target: view.targets[index],
            autofocus: index == 1,
            onSelected: onSelected,
          ),
      ],
    );
  }
}

final class _TargetButton extends StatelessWidget {
  const _TargetButton({
    required this.target,
    required this.autofocus,
    required this.onSelected,
  });

  final MapHexSelectionTargetView target;
  final bool autofocus;
  final ValueChanged<MapHexSelectionPaletteIntent>? onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: TextButton(
      key: ValueKey('hex-stack-target-${target.key}'),
      autofocus: autofocus,
      onPressed: onSelected == null
          ? null
          : () => onSelected!(mapHexSelectionIntentFor(target)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_targetIcon(target)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(target.label),
                if (target case final UnitHexSelectionTargetView unit)
                  Text(
                    _unitDetails(context.aonwL10n, unit),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

String _unitDetails(AonwLocalizations l10n, UnitHexSelectionTargetView unit) {
  final owner = unit.ownerName ?? l10n.cityText('unknownOwner');
  final health = unit.hitPoints;
  if (health == null) return owner;
  final maximum = unit.maximumHitPoints;
  final value = maximum == null ? '$health' : '$health/$maximum';
  return '$owner · ${l10n.cityText('health')}: $value';
}

IconData _targetIcon(MapHexSelectionTargetView target) => switch (target) {
  TerrainHexSelectionTargetView() => Icons.landscape_outlined,
  UnitHexSelectionTargetView() => Icons.shield_outlined,
  CityHexSelectionTargetView() => Icons.location_city_outlined,
  FieldImprovementHexSelectionTargetView() => Icons.construction_outlined,
  ArtifactHexSelectionTargetView() => Icons.diamond_outlined,
  ObjectiveHexSelectionTargetView() => Icons.flag_outlined,
};
