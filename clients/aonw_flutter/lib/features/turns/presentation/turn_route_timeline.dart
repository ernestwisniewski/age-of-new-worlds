part of 'turn_route_map_overlay.dart';

/// Playback only advances the local forecast. A seek always pauses it.
final class _TimelineControls extends StatefulWidget {
  const _TimelineControls(this.preview, this.onSeek, this.onEvents);

  final MapRouteReview preview;
  final ValueChanged<int?> onSeek;
  final VoidCallback onEvents;

  @override
  State<_TimelineControls> createState() => _TimelineControlsState();
}

final class _TimelineControlsState extends State<_TimelineControls>
    with WidgetsBindingObserver {
  Timer? _timer;
  int get _turn => widget.preview.simulationTurn!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _pause() {
    if (_timer == null) return;
    _timer!.cancel();
    setState(() => _timer = null);
  }

  void _seek(int? turn) {
    if (!mounted) return;
    _pause();
    widget.onSeek(turn);
  }

  void _toggle() {
    if (!mounted) return;
    if (_timer != null) {
      _pause();
      return;
    }
    final plan = widget.preview;
    if (_turn >= plan.lastTurn) widget.onSeek(plan.firstTurn);
    setState(() {
      _timer = Timer.periodic(const Duration(milliseconds: 1250), (_) {
        final next = _turn + 1;
        if (next >= plan.lastTurn) _pause();
        if (next <= plan.lastTurn) widget.onSeek(next);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final plan = widget.preview;
    final single = plan.firstTurn == plan.timelineEndTurn;
    final back = IconButton(
      key: const ValueKey('route-timeline-back'),
      autofocus: true,
      tooltip: l10n.routeTimelineBack,
      onPressed: () => _seek(null),
      icon: const Icon(
        Icons.arrow_back_rounded,
        color: AonwColorTokens.brandLight,
      ),
    );
    final events = IconButton(
      key: const ValueKey('route-timeline-events'),
      tooltip: l10n.routeTimelineEvents,
      onPressed: () {
        if (!mounted) return;
        _pause();
        widget.onEvents();
      },
      icon: const Icon(
        Icons.event_note_rounded,
        color: AonwColorTokens.brandLight,
      ),
    );
    final label = Text(
      l10n.routeTimelineTurn(_turn),
      key: const ValueKey('route-timeline-turn'),
      textAlign: TextAlign.center,
      style: AonwTextStyles.bodyStrong,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaled = MediaQuery.textScalerOf(context).scale(12);
        if (single || constraints.maxWidth < 350 + 14 * scaled) {
          return Column(
            children: [
              Row(
                children: [
                  back,
                  Expanded(child: label),
                  events,
                ],
              ),
              if (!single) _transport(l10n),
            ],
          );
        }
        return Row(
          spacing: AonwSpacing.sm,
          children: [
            back,
            Expanded(child: label),
            events,
            Expanded(flex: 3, child: _transport(l10n)),
          ],
        );
      },
    );
  }

  Widget _transport(AonwLocalizations l10n) {
    final plan = widget.preview;
    final start = _turn == plan.firstTurn;
    final end = _turn == plan.timelineEndTurn;
    final (action, icon) = _timer != null
        ? (l10n.routeTimelinePause, Icons.pause_rounded)
        : _turn >= plan.lastTurn
        ? (l10n.routeTimelineRestart, Icons.replay_rounded)
        : (l10n.routeTimelinePlay, Icons.play_arrow_rounded);
    return Row(
      spacing: AonwSpacing.sm,
      children: [
        if (plan.firstTurn < plan.lastTurn)
          IconButton(
            key: const ValueKey('route-timeline-play'),
            tooltip: action,
            onPressed: _toggle,
            icon: Icon(icon, color: AonwColorTokens.brandLight),
          ),
        IconButton(
          key: const ValueKey('route-timeline-previous'),
          tooltip: l10n.routeTimelinePrevious,
          onPressed: start ? null : () => _seek(_turn - 1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(child: _slider(plan, l10n)),
        IconButton(
          key: const ValueKey('route-timeline-next'),
          tooltip: l10n.routeTimelineNext,
          onPressed: end ? null : () => _seek(_turn + 1),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Widget _slider(MapRouteReview plan, AonwLocalizations l10n) {
    final span = plan.timelineEndTurn - plan.firstTurn;
    return SizedBox(
      height: 48,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Slider(
            key: const ValueKey('route-timeline-slider'),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            min: plan.firstTurn.toDouble(),
            max: plan.timelineEndTurn.toDouble(),
            divisions: span,
            value: _turn.toDouble(),
            activeColor: AonwColorTokens.brandLight,
            inactiveColor: AonwColorTokens.chipSurfaceDim,
            semanticFormatterCallback: (v) => l10n.routeTimelineTurn(v.round()),
            onChangeStart: (_) => _pause(),
            onChanged: (v) => _seek(v.round()),
          ),
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Stack(
                children: [
                  for (final route in [plan, plan.secondary!])
                    for (final turn in _eventsFor(route, l10n).keys)
                      if (turn >= plan.firstTurn)
                        _marker((turn - plan.firstTurn) / span, route == plan),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marker(double fraction, bool primary) => Align(
    alignment: AlignmentDirectional(fraction * 2 - 1, primary ? -.86 : .86),
    child: Icon(
      primary ? Icons.circle : Icons.square_rounded,
      color: primary ? MapPalette.withdrawalTarget : MapPalette.routeSecondary,
      size: 8,
    ),
  );
}
