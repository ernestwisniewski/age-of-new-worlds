part of 'map_supply_disruptions.dart';

typedef _CloseReport = void Function(VoidCallback? action);

final class _SupplyReport extends StatelessWidget {
  const _SupplyReport({required this.data, required this.close});

  final MapSupplyDisruptions data;
  final _CloseReport close;

  ArmySupplyMapView get map => data.map;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440, maxHeight: 540),
          child: AonwModalSurface(
            key: const ValueKey('map-supply-report'),
            child: CustomScrollView(
              shrinkWrap: true,
              slivers: [
                SliverToBoxAdapter(child: _header(context, l10n)),
                ..._sections(l10n),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AonwLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwDialogHeader(
        title: data.title(l10n),
        closeKey: const ValueKey('close-supply-disruptions'),
        closeTooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onClose: () => close(null),
        framed: true,
        compact: true,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          l10n.unitSupplyStatus(data.status.name),
          textAlign: TextAlign.center,
          style: AonwTextStyles.bodyStrong,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: data.symbols,
      ),
    ],
  );

  Iterable<Widget> _sections(AonwLocalizations l10n) sync* {
    final path = map.pathBlockades.toSet();
    final others = map.blockades.where((hex) => !path.contains(hex)).toList();
    if (path.isNotEmpty) {
      yield _heading(
        l10n.supplyPathBlockades,
        path.length,
        hint: l10n.supplyClearHint,
      );
      yield _locations(
        map.pathBlockades,
        Icons.cancel,
        (hex) => map.path.contains(hex)
            ? l10n.supplyMapKey('blockade')
            : l10n.supplyDispatch,
      );
    }
    yield* _actions(l10n);
    yield* _units(l10n);
    if (others.isNotEmpty) {
      yield _heading(
        path.isEmpty
            ? l10n.supplyMapKey('blockade')
            : l10n.supplyOtherBlockades,
        others.length,
      );
      yield _locations(
        others,
        Icons.close,
        (_) => l10n.supplyMapKey('blockade'),
      );
    }
    if (map.threatened.isNotEmpty) {
      yield _heading(
        l10n.supplyThreatenedRoads,
        map.threatened.length,
        hint: l10n.supplyThreatHint,
      );
      yield _locations(
        map.threatened.toList(),
        Icons.priority_high,
        (_) => l10n.supplyMapKey('threat'),
      );
    }
    if (map.disconnectedRoads.isNotEmpty) {
      yield _heading(
        l10n.supplyDisconnectedRoads,
        map.disconnectedRoads.length,
        hint: l10n.supplyDetourHint,
      );
      yield _locations(
        map.disconnectedRoads.toList(),
        Icons.hexagon_outlined,
        (_) => l10n.supplyMapKey('road'),
      );
    }
  }

  Iterable<Widget> _actions(AonwLocalizations l10n) sync* {
    if (data.onRecover case final recovery?) {
      yield SliverToBoxAdapter(
        child: TextButton.icon(
          key: const ValueKey('supply-report-recovery'),
          onPressed: () => close(recovery),
          icon: const Icon(Icons.alt_route),
          label: Text(l10n.supplyRecoveryPreview),
        ),
      );
    }
    if (data.bypass case final callbacks?
        when map.blockades.any(
          (hex) =>
              data.player.roadAt(hex)?.network ==
              RoadNetworkStatusView.blockaded,
        )) {
      yield SliverToBoxAdapter(
        child: _SupplyBypassPicker(callbacks: callbacks, close: close),
      );
    }
  }

  Iterable<Widget> _units(AonwLocalizations l10n) sync* {
    final units = visibleCutUnits(map, data.player).toList();
    if (units.isEmpty) return;
    yield _heading(l10n.supplyCutUnits, units.length);
    yield SliverList.builder(
      itemCount: units.length,
      itemBuilder: (_, index) {
        final unit = units[index];
        return _row(
          Icons.remove_circle_outline,
          unit.coordinate,
          _unitName(unit, l10n),
          unitId: unit.id,
        );
      },
    );
  }

  Widget _heading(String title, int count, {String? hint}) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  '$title · $count',
                  style: AonwTextStyles.bodyStrong,
                ),
              ),
              if (hint != null) Text(hint, style: AonwTextStyles.body),
            ],
          ),
        ),
      );

  Widget _locations(
    List<MapHexCoordinate> tiles,
    IconData icon,
    String Function(MapHexCoordinate) label,
  ) => SliverList.builder(
    itemCount: tiles.length,
    itemBuilder: (_, i) => _row(icon, tiles[i], label(tiles[i])),
  );

  Widget _row(
    IconData icon,
    MapHexCoordinate hex,
    String label, {
    String? unitId,
  }) => InkWell(
    key: unitId == null
        ? ValueKey(('supply-location', icon, hex))
        : ValueKey(('supply-unit', unitId)),
    onTap: () => close(() => data.onLocate(hex, unitId)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AonwSizes.minimumInteractive,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          spacing: 10,
          children: [
            Icon(
              icon,
              size: 20,
              color: icon == Icons.priority_high
                  ? MapPalette.unitWarning
                  : MapPalette.roadBlockade,
            ),
            Expanded(
              child: Text(
                '$label · (${hex.col}, ${hex.row})',
                style: AonwTextStyles.body,
              ),
            ),
            const Icon(Icons.my_location_outlined, size: 18),
          ],
        ),
      ),
    ),
  );
}

String _unitName(VisibleUnitView unit, AonwLocalizations l10n) {
  final name = unit.name.trim();
  final kind = l10n.presentationName(unit.kind.name);
  final defaultName =
      name.isEmpty ||
      name == kind ||
      name.replaceAll(' ', '').toLowerCase() == unit.kind.name.toLowerCase();
  return defaultName ? kind : '$kind · $name';
}
