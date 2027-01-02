part of 'map_selection_overlay.dart';

String _infrastructureLabel(
  AonwLocalizations l10n,
  UnitActionKindView action,
) => switch (action) {
  UnitActionKindView.pillageRoad => l10n.pillageRoad,
  UnitActionKindView.repairRoad => l10n.repairRoad,
  UnitActionKindView.pillageImprovement => l10n.pillageImprovement,
  UnitActionKindView.repairImprovement => l10n.repairImprovement,
  _ => throw ArgumentError.value(action, 'action'),
};

extension _InfrastructureToolbar on _MapSelectionPanel {
  List<Widget> _infrastructureActions(BuildContext context) {
    final options = _unitOptions(unit!, player, interaction);
    return [
      if (options?.roadAction case final action?)
        _infrastructureButton(context.aonwL10n, action),
      if (options?.improvementImpact case final impact?)
        _infrastructureButton(context.aonwL10n, impact.action),
    ];
  }

  AonwToolbarButton _infrastructureButton(
    AonwLocalizations l10n,
    UnitActionKindView action,
  ) {
    final pillage = action.isPillage;
    final label = _infrastructureLabel(l10n, action);
    return AonwToolbarButton(
      key: ValueKey(('unit-action', action.name)),
      label: label,
      tooltip: label,
      icon: action.affectsImprovement
          ? AonwToolbarIconData.improvement
          : AonwToolbarIconData.road,
      iconOverlay: Icon(pillage ? Icons.close : Icons.build, size: 13),
      danger: pillage,
      color: pillage ? AonwColorTokens.danger : AonwColorTokens.successLight,
      onPressed: _commandsEnabled ? () => onUnitAction(action) : null,
    );
  }
}

extension _InfrastructureConfirmation on _MapSelectionOverlayState {
  Future<void> _confirmInfrastructureAction(UnitActionIntent intent) async {
    final owner = controller;
    final unit = _selectedUnit;
    if (_confirmingInfrastructure ||
        unit?.id != intent.unitId ||
        !owner.canExecuteUnitActionIntent(intent)) {
      return;
    }
    _confirmingInfrastructure = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ListenableBuilder(
          listenable: owner,
          builder: (_, _) => _InfrastructureActionDialog(
            intent: intent,
            coordinate: unit!.coordinate,
            current:
                mounted &&
                identical(controller, owner) &&
                owner.canExecuteUnitActionIntent(intent),
          ),
        ),
      );
      // Recheck the captured revision, seat, selection and query at dispatch.
      if (confirmed == true && mounted && identical(owner, controller)) {
        owner.executeUnitActionIntent(intent: intent);
      }
    } finally {
      _confirmingInfrastructure = false;
    }
  }
}

final class _InfrastructureActionDialog extends StatelessWidget {
  const _InfrastructureActionDialog({
    required this.intent,
    required this.coordinate,
    required this.current,
  });

  final UnitActionIntent intent;
  final MapHexCoordinate coordinate;
  final bool current;

  ValueKey<String> _key(String control) {
    final target = intent.action.affectsRoad ? 'road' : 'improvement';
    return ValueKey('$target-action-$control');
  }

  Widget _header(BuildContext context, bool pillage) => AonwDialogHeader(
    title: _infrastructureLabel(context.aonwL10n, intent.action),
    closeKey: _key('close'),
    closeTooltip: context.aonwL10n.cancelDialog,
    onClose: () => Navigator.pop(context, false),
    accent: pillage ? AonwColorTokens.warning : AonwColorTokens.brand,
    subtitle: Text('(${coordinate.col}, ${coordinate.row})'),
  );

  List<Widget> _effects(AonwLocalizations l10n, bool pillage) => [
    if (intent.action.affectsImprovement) ...[
      Text(
        pillage ? l10n.pillageImprovementEffect : l10n.repairImprovementEffect,
      ),
      _ImprovementImpact(impact: intent.options.improvementImpact!),
    ] else ...[
      Text(pillage ? l10n.pillageRoadEffect : l10n.repairRoadEffect),
      _RoadImpact(pillage: pillage, impact: intent.options.roadImpact!),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final pillage = intent.action.isPillage;
    final label = _infrastructureLabel(l10n, intent.action);
    final points = _movementFormatter(l10n, intent.options);
    final moves = points(intent.options.movementUnits);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AonwSpacing.md),
      constraints: const BoxConstraints(maxWidth: 384),
      child: AonwModalSurface(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AonwSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AonwSpacing.sm,
            children: [
              _header(context, pillage),
              if (current) ...[
                ..._effects(l10n, pillage),
                Text(
                  '${l10n.unitDetailsMovement} · $moves → 0',
                  style: AonwTextStyles.commandLabel,
                ),
                AonwButton(
                  key: _key('confirm'),
                  label: label,
                  variant: pillage
                      ? AonwButtonVariant.destructive
                      : AonwButtonVariant.primary,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ] else
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.unitActionFailure('stale')),
                ),
              AonwButton(
                key: _key('cancel'),
                label: l10n.cancelDialog,
                autofocus: true,
                variant: AonwButtonVariant.quiet,
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ImprovementImpact extends StatelessWidget {
  const _ImprovementImpact({required this.impact});

  final ImprovementImpactView impact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final change = impact.yields;
    final pillage = impact.action.isPillage;
    final color = pillage
        ? AonwColorTokens.warning
        : AonwColorTokens.successLight;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final metrics = [
      for (final (label, amount) in [
        ('food', change.food),
        ('production', change.production),
        ('gold', change.gold),
        ('defense', change.defense),
      ])
        if (amount > 0) (l10n.cityText(label), amount),
      if (impact.resource case final resource?)
        (
          l10n.improvementPerTurn(l10n.presentationName(resource.name)),
          impact.amountPerTurn,
        ),
    ];
    return _ImpactPanel(
      title: l10n.presentationName(impact.improvement.name),
      accent: color,
      children: [
        if (metrics.isEmpty)
          Text(l10n.workerText('noChange'), style: AonwTextStyles.bodySmall),
        for (final (label, amount) in metrics)
          _impactMetric(label, amount, number, color, pillage),
      ],
    );
  }
}

final class _RoadImpact extends StatelessWidget {
  const _RoadImpact({required this.pillage, required this.impact});

  final bool pillage;
  final ({int cities, int units}) impact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final accent = pillage
        ? AonwColorTokens.warning
        : AonwColorTokens.successLight;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final unknown = pillage && impact.cities == 0 && impact.units == 0;
    return _ImpactPanel(
      title: pillage ? l10n.roadPillageImpact : l10n.roadRepairImpact,
      accent: accent,
      children: [
        if (unknown)
          Text(l10n.roadImpactUnknown, style: AonwTextStyles.bodySmall)
        else ...[
          _impactMetric(
            l10n.roadImpactCities,
            impact.cities,
            number,
            accent,
            pillage,
          ),
          _impactMetric(
            l10n.roadImpactUnits,
            impact.units,
            number,
            accent,
            pillage,
          ),
          if (pillage)
            Text(l10n.roadImpactEstimate, style: AonwTextStyles.bodySmall),
        ],
      ],
    );
  }
}

final class _ImpactPanel extends StatelessWidget {
  const _ImpactPanel({
    required this.title,
    required this.accent,
    required this.children,
  });
  final String title;
  final Color accent;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AonwSpacing.sm),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      color: accent.withAlpha(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.xs,
      children: [
        Text(title, style: AonwTextStyles.commandLabel.copyWith(color: accent)),
        ...children,
      ],
    ),
  );
}

Widget _impactMetric(
  String label,
  int count,
  NumberFormat number,
  Color accent,
  bool pillage,
) {
  final sign = count == 0 ? '' : (pillage ? '−' : '+');
  return MergeSemantics(
    child: Row(
      children: [
        Expanded(child: Text(label, style: AonwTextStyles.bodySmall)),
        const SizedBox(width: AonwSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 105),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$sign${number.format(count)}',
              style: AonwTextStyles.bodyStrong.copyWith(color: accent),
            ),
          ),
        ),
      ],
    ),
  );
}
