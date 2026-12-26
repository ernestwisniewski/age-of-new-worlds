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
    final count = l10n.replayProgress(selected, required);
    final screen = MediaQuery.sizeOf(context);
    final short = screen.height < 520 && screen.width > screen.height;
    final instruction = options.canConfirm
        ? l10n.foundingReady
        : selected < required
        ? l10n.foundingChooseTiles
        : CityCopy.of(context).text(CityText.foundingIncomplete);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (short)
          Row(
            children: [
              Expanded(child: _listToggle(l10n.foundingTileList)),
              const SizedBox(width: 8),
              Tooltip(message: instruction, child: _progress(count)),
            ],
          )
        else ...[
          _heading(count),
          const SizedBox(height: 10),
          Text(
            instruction,
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textBright,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          _listToggle(l10n.foundingTileList),
        ],
        if (_expanded)
          for (final entry in _labels(l10n).entries)
            _tile(entry.key, entry.value),
      ],
    );
  }

  Widget _listToggle(String label) => Semantics(
    expanded: _expanded,
    child: TextButton(
      key: const ValueKey('toggle-founding-tiles'),
      style: TextButton.styleFrom(
        foregroundColor: AonwMapStyle.muted,
        textStyle: AonwTextStyles.bodyStrong.copyWith(fontSize: 15),
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
      ),
      onPressed: () => setState(() => _expanded = !_expanded),
      child: Row(
        children: [
          const Icon(Icons.format_list_bulleted_rounded, size: 20),
          const SizedBox(width: AonwSpacing.sm),
          Flexible(child: Text(label)),
          const SizedBox(width: AonwSpacing.xs),
          AonwToolbarIcon(
            _expanded
                ? AonwToolbarIconData.chevronUp
                : AonwToolbarIconData.chevronDown,
            size: 18,
            color: AonwMapStyle.muted,
          ),
        ],
      ),
    ),
  );

  Widget _heading(String count) => Semantics(
    header: true,
    child: Row(
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.flag,
          color: AonwMapStyle.gold,
          size: 20,
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(child: LayoutBuilder(builder: _title)),
        const SizedBox(width: AonwSpacing.sm),
        _progress(count),
      ],
    ),
  );

  Widget _progress(String count) => Text(
    count,
    style: AonwTextStyles.bodyStrong.copyWith(
      fontSize: 16,
      color: AonwColorTokens.textBright,
    ),
  );

  Widget _title(BuildContext context, BoxConstraints size) {
    final title = CityCopy.of(context).text(CityText.foundingSelection);
    const style = AonwMapStyle.title;
    // Let words wrap naturally, keeping the longest one intact next to the count.
    final painter = TextPainter(
      text: TextSpan(text: title, style: style),
      textDirection: Directionality.of(context),
    )..layout();
    final maxScale = size.maxWidth / (painter.minIntrinsicWidth.ceil() + 1);
    painter.dispose();
    return Text(
      title,
      style: style,
      textScaler: MediaQuery.textScalerOf(
        context,
      ).clamp(maxScaleFactor: maxScale),
    );
  }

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
