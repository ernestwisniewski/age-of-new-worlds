part of 'research_overlay.dart';

final class ResearchPanel extends StatefulWidget {
  const ResearchPanel({
    required this.state,
    required this.onSelect,
    required this.onRetry,
    this.initialTechnology,
    this.readOnly = false,
    this.headerBuilder,
    this.returnButton,
    super.key,
  });

  final bool readOnly;
  final TechnologyIdView? initialTechnology;
  final ResearchState state;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onRetry;
  final Widget Function(Widget? leading)? headerBuilder;
  final Widget? returnButton;

  @override
  State<ResearchPanel> createState() => _ResearchPanelState();
}

final class _ResearchPanelState extends State<ResearchPanel> {
  ResearchNavigation _navigation = ResearchNavigation();
  (String, String, String)? _scope;

  @override
  void initState() {
    super.initState();
    _synchronizeNavigation(initialTechnology: widget.initialTechnology);
  }

  @override
  void didUpdateWidget(ResearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchronizeNavigation();
  }

  void _synchronizeNavigation({TechnologyIdView? initialTechnology}) {
    final state = widget.state;
    final options = state.options;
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
    if (initialTechnology != null &&
        !state.loading &&
        state.failure == null &&
        !state.commandPending) {
      _navigation.selected = initialTechnology;
      _navigation.pathTarget = initialTechnology;
    }
    _navigation.revalidate(options.options);
  }

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final options = widget.state.options;
    if (widget.state.loading || options == null) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?widget.headerBuilder?.call(widget.returnButton),
            Padding(
              padding: const EdgeInsets.all(AonwSpacing.lg),
              child: Center(child: _status(context, copy)),
            ),
          ],
        ),
      );
    }
    return _browser(
      options,
      (leading) => _summary(context, copy, options, leading),
    );
  }

  Widget _status(BuildContext context, ResearchCopy copy) {
    if (widget.state.loading) {
      return AonwProgressIndicator(
        semanticLabel: copy.text(ResearchText.loading),
      );
    }
    return Column(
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
    );
  }

  Widget _summary(
    BuildContext context,
    ResearchCopy copy,
    ResearchOptionsView options,
    Widget? leading,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      widget.headerBuilder?.call(leading) ??
          _ResearchScience(options: options, embedded: true),
      if (options.activeTechnology case final active?)
        _ActiveResearch(options: options, active: active),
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
    ],
  );

  Widget _browser(
    ResearchOptionsView options,
    Widget Function(Widget?) headerBuilder,
  ) {
    return PageStorage(
      bucket: _navigation.storage,
      child: ResearchUnlockInspector(
        key: ObjectKey(_navigation),
        options: options.options,
        navigation: _navigation,
        child: ResearchBrowser(
          embedded: widget.headerBuilder == null,
          headerBuilder: headerBuilder,
          returnButton: widget.returnButton,
          key: ObjectKey(_navigation),
          navigation: _navigation,
          options: options.options,
          activeTechnology: options.activeTechnology,
          enabled: !widget.readOnly && !widget.state.commandPending,
          onSelect: widget.onSelect,
          recommendations: options.recommendations.isEmpty
              ? null
              : (inspect) => _ResearchRecommendations(
                  onInspect: inspect,
                  key: const PageStorageKey('research-recommendations-scroll'),
                  options: options,
                  enabled: !widget.readOnly && !widget.state.commandPending,
                  onSelect: widget.onSelect,
                ),
          catalog: (inspect) => _ResearchCatalog(
            onInspect: inspect,
            key: const PageStorageKey('research-catalog-scroll'),
            options: options.options,
            enabled: !widget.readOnly && !widget.state.commandPending,
            onSelect: widget.onSelect,
          ),
        ),
      ),
    );
  }
}
