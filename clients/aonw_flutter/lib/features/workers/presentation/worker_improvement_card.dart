part of 'worker_panel.dart';

/// One actionable option from the worker query. Selecting it only previews
/// the result; the separate confirmation issues the construction command.
final class _WorkerImprovementCard extends StatelessWidget {
  const _WorkerImprovementCard({
    required this.option,
    required this.selected,
    required this.onPressed,
  });

  final WorkerImprovementOptionView option;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final copy = WorkerCopy.of(context);
    final border = selected
        ? AonwColorTokens.brand
        : option.recommended
        ? AonwColorTokens.successDim
        : AonwColorTokens.chipSurfaceDim;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        key: ValueKey(('worker-improvement', option.improvement)),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(AonwSpacing.sm),
          backgroundColor: selected
              ? AonwColorTokens.cardAccent
              : AonwColorTokens.card,
          side: BorderSide(color: border, width: selected ? 1.5 : 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AonwRadii.panel),
          ),
        ),
        child: Row(
          children: [
            AonwSpriteThumbnail(
              frame: MapSpriteCatalog.improvementFrame(option.improvement),
              size: 38,
              cropToContent: true,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AonwSpacing.xs,
                children: [_title(copy), _benefits(copy)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(WorkerCopy copy) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        copy.improvement(option.improvement.name),
        style: AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
      ),
      if (selected)
        _ImprovementTag(
          icon: AonwToolbarIconData.checkCircle,
          label: copy.text(WorkerText.selected),
          color: AonwColorTokens.brandLight,
        ),
      if (option.recommended)
        _ImprovementTag(
          label: copy.text(WorkerText.recommended),
          color: AonwColorTokens.successLight,
        ),
    ],
  );

  Widget _benefits(WorkerCopy copy) => Wrap(
    spacing: AonwSpacing.xs,
    runSpacing: AonwSpacing.xs,
    children: [
      if (option.yieldDelta case final delta?)
        for (final benefit in copy.benefits(delta))
          _ImprovementTag(label: benefit, color: AonwColorTokens.textPrimary),
      _ImprovementTag(
        icon: AonwToolbarIconData.hourglass,
        label: copy.buildTime(option.buildTurns),
        color: AonwColorTokens.brandLight,
      ),
    ],
  );
}

final class _ImprovementTag extends StatelessWidget {
  const _ImprovementTag({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final AonwToolbarIconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AonwSpacing.xs,
        children: [
          if (icon case final glyph?)
            AonwToolbarIcon(glyph, color: color, size: 14),
          Flexible(
            child: Text(
              label,
              style: AonwTextStyles.bodySmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    ),
  );
}
