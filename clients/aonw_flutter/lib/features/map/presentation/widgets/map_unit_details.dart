part of 'map_selection_overlay.dart';

/// Read-only details for the selected unit, including during route planning.
final class MapUnitDetails extends StatelessWidget {
  const MapUnitDetails({
    required this.scene,
    required this.interaction,
    required this.unit,
    required this.onClose,
    super.key,
  });

  final MapScene scene;
  final MapInteractionState interaction;
  final VisibleUnitView unit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: MapGamepadRegion(
      section: MapHudSection.selectionActions,
      priority: MapGamepadPriority.modal,
      onCancel: onClose,
      scrollBeforeFocus: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: Stack(
          children: [
            ModalBarrier(
              color: Colors.black54,
              semanticsLabel: MaterialLocalizations.of(
                context,
              ).modalBarrierDismissLabel,
              onDismiss: onClose,
            ),
            SafeArea(
              minimum: const EdgeInsets.all(12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                    maxHeight: 540,
                  ),
                  child: AonwModalSurface(
                    key: const ValueKey('map-unit-details'),
                    child: LayoutBuilder(builder: _panel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _panel(BuildContext context, BoxConstraints bounds) {
    final text = MediaQuery.textScalerOf(context);
    final l10n = context.aonwL10n;
    final kind = l10n.presentationName(unit.kind.name);
    final tile = scene.knownTileAt(unit.coordinate);
    final header = AonwDetailsHeader(
      title: kind,
      subtitle: tile == null
          ? l10n.unexploredTile
          : l10n.hexInspectionTerrain(tile.displayTerrain.name),
      artwork: AonwUnitPortrait(
        sequence: MapSpriteCatalog.idleUnitSequence(unit.kind),
        size: 46,
      ),
      stacked: bounds.maxWidth < text.scale(320),
      closeKey: const ValueKey('close-hex-inspection'),
      onClose: onClose,
    );
    final body = _body(context, l10n, kind);
    if (bounds.maxHeight < text.scale(155)) {
      return SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [header, body]),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        Flexible(child: SingleChildScrollView(child: body)),
      ],
    );
  }

  List<Widget> _stopNotices() => [
    if (scene.player.visibleRepairStop(unit) case final stop?)
      _UnitBypassStop(stop: stop, repair: true),
    if (scene.player.visibleImprovementRepairStop(unit) case final stop?)
      _UnitBypassStop(stop: stop, repair: true, field: true),
    if (scene.player.visibleBypassStop(unit) case final stop?)
      _UnitBypassStop(stop: stop),
    if (visibleSupplyReturnStop(scene.player, unit) case final stop?)
      _UnitReturnStop(reason: stop),
  ];

  Widget _body(BuildContext context, AonwLocalizations l10n, String kind) {
    final options = _unitOptions(unit, scene.player, interaction);
    final facts = _facts(l10n);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_customUnitName(unit, kind) case final name?)
            Text(name, style: AonwTextStyles.cardTitle),
          Text(
            l10n.productionUnitDescription(unit.kind.name),
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textPrimary,
              height: 1.35,
            ),
          ),
          ..._stats(l10n, options),
          ..._stopNotices(),
          if (options?.supply case final supply?) ...[
            _UnitSupply(supply: supply),
            if (MapSupplyControls.maybeOf(context) case final controls?) ...[
              if (unit.queuedRoute?.supplyRecovery == true)
                Text(
                  l10n.supplyRecoveryHint,
                  key: const ValueKey('monitored-supply-order'),
                )
              else if (supply.source == null)
                _UnitSupplyRecovery(
                  controls: controls,
                  options: options!,
                  onClose: onClose,
                ),
              TextButton.icon(
                key: const ValueKey('unit-details-supply-map'),
                icon: const Icon(Icons.route_outlined),
                label: Text(controls.tooltip(context)),
                onPressed: () {
                  controls.onToggle?.call();
                  onClose();
                },
              ),
            ],
          ],
          if (facts.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: facts),
          if (_artifact case final artifact?)
            ArtifactDetails(artifact: artifact, player: scene.player),
          if (ArmyDetailPanel.supportsInspection(unit))
            ArmyDetailPanel(
              unit: unit,
              player: scene.player,
              compactRows: true,
            ),
        ],
      ),
    );
  }

  List<Widget> _stats(AonwLocalizations l10n, UnitActionOptionsView? options) {
    final (hp, maxHp) = _unitHealth(unit, options);
    final job = unit.workerJob;
    return [
      if (hp != null)
        _UnitStat(
          icon: AonwToolbarIconData.heartPlus,
          color: AonwColorTokens.success,
          label: l10n.cityText('health'),
          value: maxHp == null ? '$hp' : '$hp/$maxHp',
          current: hp,
          maximum: maxHp,
        ),
      if (options != null)
        _UnitStat(
          icon: AonwToolbarIconData.move,
          color: AonwColorTokens.info,
          label: l10n.unitDetailsMovement,
          value: _movementLabel(l10n, options),
          current: options.movementUnits,
          maximum: options.maximumMovementUnits,
        ),
      if (job != null)
        _UnitStat(
          icon: AonwToolbarIconData.production,
          color: AonwColorTokens.brand,
          label: switch (job) {
            FieldImprovementJobView(:final improvement) =>
              l10n.presentationName(improvement.name),
            RoadConstructionJobView(repairedImprovement: final kind?) =>
              '${l10n.roadRepairActive} · ${l10n.presentationName(kind.name)}',
            RoadConstructionJobView(repair: true) => l10n.roadRepairActive,
            RoadConstructionJobView(bypass: != null) => l10n.workerBypassActive,
            RoadConstructionJobView() => l10n.activityText('road'),
          },
          value: '${job.totalTurns - job.remainingTurns}/${job.totalTurns}',
          current: job.totalTurns - job.remainingTurns,
          maximum: job.totalTurns,
        ),
    ];
  }

  WorldArtifactView? get _artifact {
    final id = unit.carriedArtifactId ?? unit.excavatingArtifactId;
    if (id == null) return null;
    final artifact = scene.player.artifactById(id);
    return switch (artifact?.location) {
      CarriedArtifactLocationView(:final unitId)
          when unitId == unit.id && unit.carriedArtifactId == id =>
        artifact,
      ExcavationArtifactLocationView(:final unitId, :final coordinate)
          when unitId == unit.id &&
              unit.excavatingArtifactId == id &&
              coordinate == unit.coordinate =>
        artifact,
      _ => null,
    };
  }

  List<Widget> _facts(AonwLocalizations l10n) => [
    if (unit.kind == VisibleUnitKind.worker)
      AonwStatChip(
        label: l10n.workerText('buildCharges'),
        value: '${unit.workerBuildCharges}',
      ),
    if (unit.workerAssignment case final target?)
      AonwStatChip(
        label: l10n.workerText('assigned'),
        value: locationDirection(l10n, unit.coordinate, target),
      ),
    if (unit.queuedTarget case final target?)
      AonwStatChip(
        icon: Icons.route_outlined,
        label: l10n.unitDetailsMovement,
        value: '→ ${locationDirection(l10n, unit.coordinate, target)}',
      ),
    if (unit.merchantRouteDestinationCityId case final cityId?)
      if (scene.player.cityById(cityId) case final city?)
        AonwStatChip(label: l10n.merchantText('routeTitle'), value: city.name),
    if (unit.cityFoundingRemainingTurns case final turns?)
      AonwStatChip(label: l10n.resourceText('remainingTurns'), value: '$turns'),
  ];
}

final class _UnitSupply extends StatelessWidget {
  const _UnitSupply({required this.supply});

  final ArmySupplyView supply;

  String? _sourceLabel(AonwLocalizations l10n) => switch (supply) {
    ArmySupplyView(
      status: ArmySupplyStatusView.city || ArmySupplyStatusView.road,
      source: final source?,
      distance: final distance?,
      range: final range?,
    ) =>
      l10n.unitSupplyRange(source.col, source.row, distance, range),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final (icon, color) = switch (supply.status) {
      ArmySupplyStatusView.city => (
        Icons.location_city_outlined,
        AonwColorTokens.success,
      ),
      ArmySupplyStatusView.road => (
        Icons.route_outlined,
        AonwColorTokens.success,
      ),
      ArmySupplyStatusView.cut => (
        Icons.link_off_rounded,
        AonwColorTokens.warning,
      ),
      ArmySupplyStatusView.noRoad => (Icons.add_road, AonwColorTokens.warning),
      ArmySupplyStatusView.outOfRange => (
        Icons.location_off_outlined,
        AonwColorTokens.warning,
      ),
    };
    return MergeSemantics(
      key: const ValueKey('map-unit-supply'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  l10n.unitSupplyStatus(supply.status.name),
                  style: AonwTextStyles.bodyStrong.copyWith(color: color),
                ),
                if (_sourceLabel(l10n) case final source?)
                  Text(source, style: AonwTextStyles.body),
                Text(
                  l10n.unitFortifiedRecovery(supply.recoveryPerTurn),
                  style: AonwTextStyles.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _UnitStat extends StatelessWidget {
  const _UnitStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.current,
    required this.maximum,
  });

  final AonwToolbarIconData icon;
  final Color color;
  final String label;
  final String value;
  final int current;
  final int? maximum;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: value,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          children: [
            AonwToolbarIcon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text(label, style: AonwTextStyles.bodyStrong),
                  Text(
                    value,
                    style: AonwTextStyles.bodyStrong.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (maximum case final limit? when limit > 0)
          LinearProgressIndicator(
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
            color: color,
            backgroundColor: AonwColorTokens.chipSurfaceDim,
            value: (current / limit).clamp(0, 1),
          ),
      ],
    ),
  );
}
