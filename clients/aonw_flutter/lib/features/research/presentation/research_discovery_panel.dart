part of 'research_discovery_overlay.dart';

final class _DiscoveryPanel extends StatelessWidget {
  const _DiscoveryPanel({
    required this.technology,
    required this.playerName,
    required this.option,
    required this.suppress,
    required this.onSuppress,
    required this.onDismiss,
    required this.onMinimize,
  });

  final TechnologyIdView technology;
  final String playerName;
  final ResearchOptionView? option;
  final bool suppress;
  final ValueChanged<bool> onSuppress;
  final VoidCallback onDismiss;
  final VoidCallback onMinimize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 524, // 520 logical pixels of content and two inset borders.
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Semantics(
          key: const ValueKey('research-discovery-panel'),
          container: true,
          liveRegion: true,
          label: context.aonwL10n.researchDiscoveryTitle,
          child: AonwModalSurface(child: LayoutBuilder(builder: _layout)),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    // At large type sizes or in a short landscape window, let the header
    // and actions scroll too so every control stays reachable.
    final scrollAll =
        bounds.maxHeight < MediaQuery.textScalerOf(context).scale(280) ||
        bounds.maxWidth < 300;
    final body = _description(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DiscoveryHeader(
          technology: technology,
          playerName: playerName,
          onMinimize: onMinimize,
        ),
        if (scrollAll)
          body
        else
          Flexible(child: SingleChildScrollView(child: body)),
        _footer(context),
      ],
    );
    return scrollAll ? SingleChildScrollView(child: content) : content;
  }

  Widget _description(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            copy.description(technology),
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textPrimary,
              height: 1.35,
            ),
          ),
          if (option case final details? when details.unlocks.isNotEmpty) ...[
            const SizedBox(height: AonwSpacing.md),
            Text(
              copy.text(ResearchText.unlocks),
              style: AonwTextStyles.sectionHeader,
            ),
            for (final unlock in details.unlocks)
              Padding(
                padding: const EdgeInsets.only(top: AonwSpacing.sm),
                child: Text(
                  copy.unlock(unlock),
                  style: AonwTextStyles.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.surface.withAlpha(170),
      border: Border(
        top: BorderSide(color: AonwColorTokens.copper.withAlpha(110)),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          _checkbox(context),
          FilledButtonTheme(
            data: const FilledButtonThemeData(),
            child: FilledButton(
              autofocus: true,
              onPressed: onDismiss,
              style: FilledButton.styleFrom(
                backgroundColor: AonwColorTokens.brand,
                foregroundColor: AonwColorTokens.background,
                textStyle: AonwTextStyles.actionLabel,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AonwRadii.panel),
                ),
              ),
              child: Text(context.aonwL10n.researchDiscoveryContinue),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _checkbox(BuildContext context) => MergeSemantics(
    child: InkWell(
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      onTap: () => onSuppress(!suppress),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: suppress,
              onChanged: (value) => onSuppress(value ?? false),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                context.aonwL10n.researchDiscoverySuppress,
                style: AonwTextStyles.bodyStrong,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
