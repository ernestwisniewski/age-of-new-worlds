part of 'research_overlay.dart';

final class ResearchPanel extends StatefulWidget {
  const ResearchPanel({
    required this.state,
    required this.onSelect,
    required this.onRetry,
    this.readOnly = false,
    super.key,
  });

  final bool readOnly;
  final ResearchState state;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onRetry;

  @override
  State<ResearchPanel> createState() => _ResearchPanelState();
}

final class _ResearchPanelState extends State<ResearchPanel> {
  ResearchNavigation _navigation = ResearchNavigation();
  (String, String, String)? _scope;

  @override
  void initState() {
    super.initState();
    _synchronizeNavigation();
  }

  @override
  void didUpdateWidget(ResearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchronizeNavigation();
  }

  void _synchronizeNavigation() {
    final options = widget.state.options;
    if (options == null) return;
    final scope = (
      options.playerId,
      options.stamp.mapHash,
      options.stamp.rulesetHash,
    );
    if (_scope != scope) {
      _scope = scope;
      _navigation = ResearchNavigation();
    }
    _navigation.revalidate(options.options);
  }

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    if (widget.state.loading) {
      return Center(
        child: AonwProgressIndicator(
          semanticLabel: copy.text(ResearchText.loading),
        ),
      );
    }
    final options = widget.state.options;
    if (options == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.state.failure case final failure?)
              Text(
                copy.failure(failure),
                key: const ValueKey('research-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            AonwButton(
              key: const ValueKey('retry-research'),
              onPressed: widget.onRetry,
              label: copy.text(ResearchText.retry),
            ),
          ],
        ),
      );
    }
    return _browser(options, _summary(context, copy, options));
  }

  Widget _summary(
    BuildContext context,
    ResearchCopy copy,
    ResearchOptionsView options,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _ResearchSummary(options: options),
      if (widget.state.commandPending)
        AonwProgressIndicator(
          semanticLabel: copy.text(ResearchText.selecting),
          compact: true,
        ),
      if (widget.state.failure case final failure?)
        Text(
          copy.failure(failure),
          key: const ValueKey('research-error'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      const SizedBox(height: AonwSpacing.sm),
    ],
  );

  Widget _browser(ResearchOptionsView options, Widget header) {
    final estimates = <TechnologyIdView, int>{
      for (final recommendation in options.recommendations)
        recommendation.technology: ?recommendation.turnsRemaining,
    };
    return PageStorage(
      bucket: _navigation.storage,
      child: ResearchUnlockInspector(
        key: ObjectKey(_navigation),
        options: options.options,
        navigation: _navigation,
        child: ResearchBrowser(
          header: header,
          key: ObjectKey(_navigation),
          navigation: _navigation,
          options: options.options,
          activeTechnology: options.activeTechnology,
          estimates: estimates,
          enabled: !widget.readOnly && !widget.state.commandPending,
          onSelect: widget.onSelect,
          recommendations: options.recommendations.isEmpty
              ? null
              : _ResearchRecommendations(
                  key: const PageStorageKey('research-recommendations-scroll'),
                  options: options,
                  enabled: !widget.readOnly && !widget.state.commandPending,
                  onSelect: widget.onSelect,
                ),
          catalog: _ResearchCatalog(
            key: const PageStorageKey('research-catalog-scroll'),
            options: options.options,
            estimates: estimates,
            enabled: !widget.readOnly && !widget.state.commandPending,
            onSelect: widget.onSelect,
          ),
          details: (option) => _TechnologyOptionCard(
            option: option,
            turnsRemaining: estimates[option.technology],
            enabled: !widget.readOnly && !widget.state.commandPending,
            onSelect: widget.onSelect,
          ),
        ),
      ),
    );
  }
}
