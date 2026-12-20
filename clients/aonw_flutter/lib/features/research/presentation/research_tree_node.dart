part of 'research_tree.dart';

final class _ResearchTreeNode extends StatelessWidget {
  const _ResearchTreeNode({
    required this.option,
    required this.onInspect,
    required this.onSelect,
    required this.enabled,
    required this.selected,
    required this.related,
  });

  final ResearchOptionView option;
  final ValueChanged<TechnologyIdView> onInspect;
  final ValueChanged<TechnologyIdView> onSelect;
  final bool enabled;
  final bool selected;
  final bool related;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final colors = _TreeColors.forState(option.availability);
    final corners = BorderRadius.circular(7);
    return Material(
      key: ValueKey(('research-tree-card', option.technology.name)),
      color: colors.background,
      borderRadius: corners,
      child: Ink(
        decoration: _decoration(colors, corners),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                selected: selected,
                button: true,
                child: InkWell(
                  key: ValueKey(('research-tree-node', option.technology.name)),
                  onTap: () => onInspect(option.technology),
                  borderRadius: corners,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                    child: Column(
                      children: [
                        _header(copy, colors),
                        const SizedBox(height: 4),
                        _progress(copy, colors),
                        const SizedBox(height: 5),
                        _TreeUnlocks(option: option),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _footer(copy, colors),
          ],
        ),
      ),
    );
  }

  BoxDecoration _decoration(_TreeColors colors, BorderRadius corners) {
    final active = option.availability == TechnologyAvailabilityView.active;
    final (border, width) = switch ((selected, related)) {
      (true, _) => (AonwColorTokens.scienceAccent, 2.2),
      (_, true) => (AonwColorTokens.brand, 1.7),
      _ => (colors.border, 1.2),
    };
    return BoxDecoration(
      borderRadius: corners,
      border: Border.all(color: border.withAlpha(220), width: width),
      color: AonwColorTokens.surface.withAlpha(210),
      boxShadow: [
        if (selected || related || active)
          BoxShadow(
            color: border.withAlpha(selected ? 102 : 51),
            blurRadius: selected ? 14 : 11,
            spreadRadius: 1,
          ),
      ],
    );
  }

  Widget _header(ResearchCopy copy, _TreeColors colors) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: AonwSpriteThumbnail(
          frame: SpriteFrameId('technology.${option.technology.name}'),
          size: 36,
          fit: BoxFit.contain,
          raised: true,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          copy.technology(option.technology),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AonwTextStyles.bodyStrong.copyWith(color: colors.title),
        ),
      ),
      if (option.boostDiscountBasisPoints > 0)
        Tooltip(
          message:
              '${copy.text(ResearchText.boost)} · ${copy.discount(option.boostDiscountBasisPoints)}',
          child: const Icon(Icons.bolt, size: 16, color: AonwColorTokens.brand),
        ),
      const SizedBox(width: 3),
      Tooltip(message: copy.details, child: const ResearchInfoBadge()),
    ],
  );

  Widget _progress(ResearchCopy copy, _TreeColors colors) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              copy.era(option.era).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AonwTextStyles.toolbarLabel.copyWith(
                color: colors.subtitle,
                fontSize: 8.5,
              ),
            ),
          ),
          Text(
            '${option.progress}/${option.effectiveCost}',
            style: AonwTextStyles.bodySmall.copyWith(
              color: colors.subtitle,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 7),
      ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: option.effectiveCost <= 0
              ? 0
              : (option.progress / option.effectiveCost).clamp(0, 1),
          semanticsLabel: copy.progress,
          minHeight: 4,
          color: colors.progress,
          backgroundColor: AonwColorTokens.background.withAlpha(180),
        ),
      ),
    ],
  );

  Widget _footer(ResearchCopy copy, _TreeColors colors) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            copy.stateLabel(option),
            key: ValueKey(('research-tree-status', option.technology.name)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AonwTextStyles.bodySmall.copyWith(
              color: colors.subtitle,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 6),
        _action(copy),
      ],
    ),
  );

  Widget _action(ResearchCopy copy) {
    final available =
        option.availability == TechnologyAvailabilityView.available;
    final label = copy.researchAction(option);
    final button = TextButton(
      key: ValueKey(('research-tree-select', option.technology.name)),
      onPressed: enabled && available
          ? () => onSelect(option.technology)
          : null,
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 26),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        backgroundColor: AonwColorTokens.info,
        disabledBackgroundColor: Colors.white.withAlpha(12),
        foregroundColor: Colors.white,
        disabledForegroundColor: AonwColorTokens.textTertiary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: AonwTextStyles.actionLabel.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Text(
        label,
        semanticsLabel: '$label: ${copy.technology(option.technology)}',
      ),
    );
    return available
        ? button
        : Tooltip(
            message: copy.availability(option.availability),
            child: button,
          );
  }
}

final class _TreeUnlocks extends StatelessWidget {
  const _TreeUnlocks({required this.option});

  final ResearchOptionView option;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final unlocks = option.unlocks;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            unlocks.isEmpty
                ? copy.unlockEffect
                : unlocks.map(copy.unlockName).join(', '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.textPrimary,
              fontSize: 10,
            ),
          ),
        ),
        for (final unlock in unlocks.where(_hasDetails).take(5))
          _button(context, copy, unlock),
      ],
    );
  }

  bool _hasDetails(TechnologyUnlockView unlock) => switch (unlock.kind) {
    TechnologyUnlockKindView.unit ||
    TechnologyUnlockKindView.building ||
    TechnologyUnlockKindView.wonder => true,
    _ => false,
  };

  Widget _button(
    BuildContext context,
    ResearchCopy copy,
    TechnologyUnlockView unlock,
  ) {
    final scope = ResearchUnlockScope.of(context);
    final location = (
      technology: option.technology,
      kind: unlock.kind,
      target: unlock.target,
      fromDetails: false,
    );
    return Tooltip(
      message: '${copy.details} • ${copy.unlock(unlock)}',
      child: InkResponse(
        key: ValueKey((
          'research-tree-unlock',
          option.technology,
          unlock.kind,
          unlock.target,
        )),
        focusNode: scope.focusNodeFor(location),
        onTap: () => scope.onInspect(location),
        radius: 14,
        child: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: const ResearchInfoBadge(size: 20),
        ),
      ),
    );
  }
}

final class _TreeColors {
  const _TreeColors(
    this.background,
    this.border,
    this.title,
    this.subtitle,
    this.progress,
  );

  final Color background;
  final Color border;
  final Color title;
  final Color subtitle;
  final Color progress;

  static _TreeColors forState(TechnologyAvailabilityView state) =>
      switch (state) {
        TechnologyAvailabilityView.unlocked => const _TreeColors(
          AonwColorTokens.successSubtle,
          AonwColorTokens.success,
          AonwColorTokens.success,
          AonwColorTokens.success,
          AonwColorTokens.success,
        ),
        TechnologyAvailabilityView.active => const _TreeColors(
          Color(0xFF142B31),
          AonwColorTokens.scienceAccent,
          Color(0xFFAEE6DF),
          AonwColorTokens.scienceAccent,
          AonwColorTokens.scienceAccent,
        ),
        TechnologyAvailabilityView.available => const _TreeColors(
          Color(0xFF1D2630),
          Color(0xFF788EA7),
          Color(0xFFEEF5FF),
          Color(0xFFAAB9CA),
          AonwColorTokens.info,
        ),
        _ => const _TreeColors(
          Color(0xFF1A1D22),
          Color(0xFF3B424C),
          Color(0xFF87909B),
          Color(0xFF7B838D),
          Color(0xFF4D5662),
        ),
      };
}
