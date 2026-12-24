import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/read_model/map_view.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';

/// The map and the optional list edit the same engine preview.
final class CityFoundingEditor extends StatefulWidget {
  const CityFoundingEditor({
    required this.options,
    required this.terrainAt,
    required this.onToggle,
    super.key,
  });

  final CityFoundingOptionsView options;
  final MapTerrain? Function(MapHexCoordinate)? terrainAt;
  final ValueChanged<MapHexCoordinate>? onToggle;

  @override
  State<CityFoundingEditor> createState() => _CityFoundingEditorState();
}

final class _CityFoundingEditorState extends State<CityFoundingEditor> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    final l10n = context.aonwL10n;
    final selected = options.selectedControlledHexes.length;
    final required = options.requiredControlledHexes;
    final instruction = options.canConfirm
        ? l10n.foundingReady
        : selected < required
        ? l10n.foundingChooseTiles
        : CityCopy.of(context).text(CityText.foundingIncomplete);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, '$selected/$required'),
        const SizedBox(height: AonwSpacing.xs),
        Text(instruction, style: AonwTextStyles.body.copyWith(fontSize: 14)),
        Semantics(
          expanded: _expanded,
          child: TextButton.icon(
            key: const ValueKey('toggle-founding-tiles'),
            style: TextButton.styleFrom(
              foregroundColor: AonwColorTokens.textSecondary,
              textStyle: AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: AonwSpacing.xs),
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(l10n.foundingTileList),
          ),
        ),
        if (_expanded)
          for (final entry in _labels(l10n).entries)
            _tile(entry.key, entry.value),
      ],
    );
  }

  Widget _heading(BuildContext context, String count) => Semantics(
    header: true,
    child: Row(
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.flag,
          color: AonwColorTokens.brand,
          size: 20,
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: Text(
            CityCopy.of(context).text(CityText.foundingSelection),
            style: AonwTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
        ),
        const SizedBox(width: AonwSpacing.sm),
        Text(count, style: AonwTextStyles.bodyStrong.copyWith(fontSize: 16)),
      ],
    ),
  );

  Map<MapHexCoordinate, String> _labels(AonwLocalizations l10n) {
    final options = widget.options;
    // Keep focus and duplicate numbers stable as tiles move between sets.
    final tiles =
        {
          ...options.selectedControlledHexes,
          ...options.availableControlledHexes,
        }.toList()..sort(
          (a, b) =>
              a.row != b.row ? a.row.compareTo(b.row) : a.col.compareTo(b.col),
        );
    final labels = <MapHexCoordinate, String>{};
    final counts = <String, int>{};
    for (final tile in tiles) {
      final direction = locationDirection(l10n, options.center, tile);
      final terrain = widget.terrainAt?.call(tile);
      final label = terrain == null
          ? direction
          : '${l10n.hexInspectionTerrain(terrain.name)} · $direction';
      labels[tile] = label;
      counts[label] = (counts[label] ?? 0) + 1;
    }
    final numbers = <String, int>{};
    labels.updateAll((tile, label) {
      if (counts[label] == 1) return label;
      final number = numbers[label] = (numbers[label] ?? 0) + 1;
      return '$label ($number)';
    });
    return labels;
  }

  Widget _tile(MapHexCoordinate coordinate, String label) {
    final toggle = widget.onToggle;
    final selected = widget.options.selectedControlledHexes.contains(
      coordinate,
    );
    return CheckboxListTile(
      key: ValueKey(('founding-tile', coordinate)),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: AonwColorTokens.success,
      value: selected,
      title: Text(
        label,
        style: AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
      ),
      onChanged: toggle == null ? null : (_) => toggle(coordinate),
    );
  }
}
