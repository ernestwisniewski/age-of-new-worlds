part of 'technology_details.dart';

final class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({
    required this.option,
    required this.onClose,
    required this.stacked,
  });

  final ResearchOptionView option;
  final VoidCallback onClose;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
      decoration: BoxDecoration(
        color: AonwColorTokens.chipSurface.withAlpha(225),
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(110)),
        ),
      ),
      child: _layout(context, copy),
    );
  }

  // Build the close button in reading order, before the research action.
  // A nested LayoutBuilder would register its focus node after the footer.
  Widget _layout(BuildContext context, ResearchCopy copy) {
    final close = _close(context);
    final name = _caption(copy);
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _artwork(),
                ),
              ),
              close,
            ],
          ),
          const SizedBox(height: 8),
          name,
        ],
      );
    }
    return Row(
      children: [
        _artwork(),
        const SizedBox(width: 12),
        Expanded(child: name),
        close,
      ],
    );
  }

  Widget _close(BuildContext context) => IconButton(
    key: const ValueKey('close-technology-details'),
    autofocus: true,
    onPressed: onClose,
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
    ),
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.close,
      color: AonwColorTokens.textMuted,
      size: 20,
    ),
  );

  Widget _caption(ResearchCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwModalHeading(
        label: copy.technology(option.technology),
        accent: _accent,
      ),
      const SizedBox(height: 2),
      Text(
        copy.availability(option.availability).toUpperCase(),
        style: AonwTextStyles.toolbarLabel.copyWith(
          color: AonwColorTokens.textMuted,
        ),
      ),
    ],
  );

  Widget _artwork() => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      color: _accent.withAlpha(38),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: _accent.withAlpha(110)),
    ),
    child: Center(
      child: AonwSpriteThumbnail(
        frame: SpriteFrameId('technology.${option.technology.name}'),
        size: 50,
        fit: BoxFit.contain,
        raised: true,
      ),
    ),
  );
}
