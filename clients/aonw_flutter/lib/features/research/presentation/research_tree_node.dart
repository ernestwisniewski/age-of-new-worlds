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
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _header(copy, colors),
                        _progress(copy, colors),
                        _summary(copy, colors),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
              child: _action(copy),
            ),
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
    children: [
      ExcludeSemantics(
        child: AonwSpriteThumbnail(
          frame: SpriteFrameId('technology.${option.technology.name}'),
          size: 32,
          fit: BoxFit.contain,
          raised: true,
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          copy.technology(option.technology),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AonwTextStyles.commandLabel.copyWith(
            color: colors.title,
            height: 1.2,
          ),
        ),
      ),
      const SizedBox(width: 3),
      Tooltip(message: copy.details, child: const ResearchInfoBadge()),
    ],
  );

  bool get _locked => switch (option.availability) {
    TechnologyAvailabilityView.lockedByTechnology ||
    TechnologyAvailabilityView.lockedByPrerequisites => true,
    _ => false,
  };

  Widget _progress(ResearchCopy copy, _TreeColors colors) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _locked
                ? Text(
                    copy.era(option.era),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AonwTextStyles.bodySmall.copyWith(
                      color: colors.subtitle,
                    ),
                  )
                : _status(copy, colors),
          ),
          const SizedBox(width: 4),
          if (option.boostDiscountBasisPoints > 0)
            Tooltip(
              message:
                  '${copy.text(ResearchText.boost)} · ${copy.discount(option.boostDiscountBasisPoints)}',
              child: const Icon(
                Icons.bolt,
                size: 16,
                color: AonwColorTokens.brand,
              ),
            ),
          Text(
            '${option.progress}/${option.effectiveCost}',
            style: AonwTextStyles.bodyStrong.copyWith(color: colors.subtitle),
          ),
        ],
      ),
      const SizedBox(height: 4),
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

  Widget _status(ResearchCopy copy, _TreeColors colors) => Text(
    option.availability == TechnologyAvailabilityView.unlocked
        ? copy.era(option.era)
        : copy.stateLabel(option),
    key: ValueKey(('research-tree-status', option.technology.name)),
    maxLines: _locked ? 2 : 1,
    overflow: TextOverflow.ellipsis,
    style: AonwTextStyles.bodyStrong.copyWith(color: colors.subtitle),
  );

  // The entire upper card opens details with all unlocks. A blocked
  // technology uses this space for the requirement instead.
  Widget _summary(ResearchCopy copy, _TreeColors colors) {
    if (_locked) return _status(copy, colors);
    return Text(
      _benefit(copy),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AonwTextStyles.bodySmall.copyWith(
        color: AonwColorTokens.textPrimary,
      ),
    );
  }

  String _benefit(ResearchCopy copy) {
    if (option.unlocks.isNotEmpty) {
      return option.unlocks.map(copy.unlockName).join(', ');
    }
    return option.effects.isEmpty
        ? copy.noUnlocks
        : copy.effectLines(option).first;
  }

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
        minimumSize: const Size(0, 38),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        backgroundColor: AonwColorTokens.info,
        disabledBackgroundColor: Colors.transparent,
        foregroundColor: AonwColorTokens.background,
        disabledForegroundColor: AonwColorTokens.textSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: AonwTextStyles.commandLabel,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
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
          Color(0xFFBBC4D0),
          AonwColorTokens.textSecondary,
          Color(0xFF4D5662),
        ),
      };
}
