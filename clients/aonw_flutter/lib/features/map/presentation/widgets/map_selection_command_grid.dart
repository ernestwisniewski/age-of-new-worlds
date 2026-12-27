part of 'map_selection_action_strip.dart';

/// Use the same gap to fit commands and to snap a drag to a complete page.
const _commandGap = 4.0;

/// Balance commands across at most two rows and page when space runs out.
final class _SelectionCommandGrid extends StatelessWidget {
  const _SelectionCommandGrid({required this.actions, required this.secondary});

  final List<Widget> actions;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final card = MapBottomDockLayout.of(context)?.card == true;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final compact = !card || secondary;
    final viewport = MediaQuery.sizeOf(context).height;
    // Five city orders fit a 390px phone. Four enlarged orders still fit
    // the desktop card, keeping the worker's seven actions on two rows.
    final orderHeight = scale > 1.5 ? 64.0 : 52.0;
    final (width, height, rows) = switch (viewport) {
      _ when compact => (100.0, 48.0, 1),
      < 640 when scale <= 1.25 => (60.0, orderHeight, 1),
      < 720 when scale > 1.25 => (66.0, orderHeight, 1),
      _ => (66.0, orderHeight, 2),
    };
    final minWidth = width * scale.clamp(1.0, 1.5);
    return AonwToolbarCaptions(
      compact: compact,
      child: LayoutBuilder(
        key: const ValueKey('map-selection-action-scroll'),
        builder: (_, bounds) =>
            _layout(bounds.maxWidth, minWidth, height, rows),
      ),
    );
  }

  Widget _layout(double width, double minWidth, double height, int rows) {
    final capacity = _capacity(width, minWidth);
    if (actions.length <= capacity) return _row(actions, height);
    if (actions.length <= rows * capacity) {
      final split = (actions.length + 1) ~/ 2;
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _commandGap,
        children: [
          _row(actions.take(split), height),
          _row(actions.skip(split), height),
        ],
      );
    }
    return _OverflowCommands(
      actions: actions,
      height: height,
      minWidth: minWidth,
    );
  }

  Widget _row(Iterable<Widget> items, double height) => SizedBox(
    height: height,
    child: Row(
      spacing: _commandGap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final item in items) Expanded(child: item)],
    ),
  );
}

int _capacity(double width, double minWidth) =>
    math.max(1, (width + _commandGap) ~/ (minWidth + _commandGap));

final class _OverflowCommands extends StatefulWidget {
  const _OverflowCommands({
    required this.actions,
    required this.height,
    required this.minWidth,
  });

  final List<Widget> actions;
  final double height;
  final double minWidth;

  @override
  State<_OverflowCommands> createState() => _OverflowCommandsState();
}

final class _OverflowCommandsState extends State<_OverflowCommands> {
  final _controller = ScrollController(keepScrollOffset: false);
  bool _previous = false;
  bool _next = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _update(ScrollMetrics metrics) {
    final previous = metrics.extentBefore > .5;
    final next = metrics.extentAfter > .5;
    if (_previous != previous || _next != next) {
      setState(() {
        _previous = previous;
        _next = next;
      });
    }
    return false;
  }

  void _page(int direction) {
    final position = _controller.position;
    // A drag can stop partway through a command. Start the new page
    // with the first command which was not entirely visible.
    final stride = _stride(position.viewportDimension);
    final first = position.pixels / stride;
    final index = direction > 0
        ? (first + .001).floor()
        : (first - .001).ceil();
    final offset =
        (index * stride +
                (position.viewportDimension + _commandGap) * direction)
            .clamp(0.0, position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(offset);
    } else {
      unawaited(
        _controller.animateTo(
          offset,
          duration: AonwMotion.snap,
          curve: AonwMotion.enter,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return SizedBox(
      height: widget.height,
      child: Row(
        spacing: 4,
        children: [
          _arrow(-1, labels.previousPageTooltip, _previous),
          Expanded(
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (event) => _update(event.metrics),
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: (event) => _update(event.metrics),
                child: LayoutBuilder(
                  builder: (_, bounds) => _scroll(bounds.maxWidth),
                ),
              ),
            ),
          ),
          _arrow(1, labels.nextPageTooltip, _next),
        ],
      ),
    );
  }

  Widget _arrow(int direction, String label, bool enabled) => IconButton(
    key: ValueKey(('selection-page', direction)),
    tooltip: label,
    onPressed: enabled ? () => _page(direction) : null,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AonwSizes.minimumInteractive),
      foregroundColor: AonwMapStyle.gold,
      disabledForegroundColor: AonwMapStyle.line,
      backgroundColor: AonwMapStyle.surface,
      disabledBackgroundColor: AonwMapStyle.surface,
      side: BorderSide(color: enabled ? AonwMapStyle.line : Colors.transparent),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    icon: Icon(direction > 0 ? Icons.chevron_right : Icons.chevron_left),
  );

  double _stride(double width) {
    return (width + _commandGap) / _capacity(width, widget.minWidth);
  }

  Widget _scroll(double width) {
    final cellWidth = _stride(width) - _commandGap;
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: _commandGap,
        children: [
          for (final action in widget.actions)
            SizedBox(
              width: cellWidth,
              height: widget.height,
              child: _focusableAction(action),
            ),
        ],
      ),
    );
  }
}
