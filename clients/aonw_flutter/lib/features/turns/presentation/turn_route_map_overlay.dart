import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/map_palette.dart';
import '../../map/presentation/map_route_review.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import 'turn_route_alternative.dart';

part 'turn_route_map_header.dart';
part 'turn_route_map_pair.dart';
part 'turn_route_map_stop.dart';
part 'turn_route_timeline.dart';
part 'turn_route_timeline_events.dart';
part 'turn_route_timeline_summary.dart';

typedef RouteMapComparison = ({
  TurnRouteAlternative plan,
  int number,
  VoidCallback swap,
  VoidCallback remove,
});

typedef RouteMapFrame =
    void Function(MapRouteReview preview, double top, double bottom);

/// Keep the central area open for the real viewport's pan and zoom gestures.
/// Gameplay remains blocked by the same turn review as the comparison dialog.
final class TurnRouteMapOverlay extends StatefulWidget {
  const TurnRouteMapOverlay({
    required this.preview,
    required this.plan,
    required this.unitName,
    required this.number,
    required this.unitsPerPoint,
    required this.confirm,
    required this.onCompare,
    required this.onFrame,
    required this.onCycle,
    required this.onFocus,
    required this.onSimulate,
    required this.onAdd,
    required this.comparison,
    super.key,
  });

  final MapRouteReview preview;
  final TurnRouteAlternative plan;
  final String unitName;
  final int number;
  final int unitsPerPoint;
  final Widget confirm;
  final VoidCallback onCompare;
  final RouteMapFrame onFrame;
  final ValueChanged<int>? onCycle;
  final void Function(int? turn, bool secondary) onFocus;
  final ValueChanged<int?> onSimulate;
  final VoidCallback? onAdd;
  final RouteMapComparison? comparison;

  @override
  State<TurnRouteMapOverlay> createState() => _RouteMapOverlayState();
}

final class _RouteMapOverlayState extends State<TurnRouteMapOverlay> {
  final _headerKey = GlobalKey();
  final _footerKey = GlobalKey();
  bool _eventsOpen = false;
  (MapRouteReview, Size, double, double)? _framed;

  // Measure the actual translated panels after layout. A HUD rebuild must
  // not undo manual pan or zoom while the same stop is under inspection.
  void _measure(Duration _) {
    if (!mounted) return;
    final viewport = context.findRenderObject() as RenderBox;
    final header = _headerKey.currentContext?.findRenderObject() as RenderBox?;
    final footer = _footerKey.currentContext?.findRenderObject() as RenderBox?;
    if (header == null || footer == null) return;
    final top = header
        .localToGlobal(Offset(0, header.size.height), ancestor: viewport)
        .dy;
    final bottom =
        viewport.size.height -
        footer.localToGlobal(Offset.zero, ancestor: viewport).dy;
    // Keep the user's pan and zoom as the cursor advances within one pair.
    final preview = widget.preview;
    final framing = preview.simulationTurn == null
        ? preview
        : preview.secondary!;
    final next = (framing, viewport.size, top, bottom);
    if (_framed == next) return;
    _framed = next;
    widget.onFrame(widget.preview, top, bottom);
  }

  @override
  Widget build(BuildContext context) {
    if (_eventsOpen && widget.preview.simulationTurn != null) {
      return _TimelineEvents(widget, (int? turn) {
        if (!mounted || !_eventsOpen) return;
        setState(() => _eventsOpen = false);
        if (turn != null) widget.onSimulate(turn);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback(_measure);
    final size = MediaQuery.sizeOf(context);
    final scaledWidth =
        size.width * 12 / MediaQuery.textScalerOf(context).scale(12);
    final simulating = widget.preview.simulationTurn != null;
    final cancel = simulating
        ? () => widget.onSimulate(null)
        : widget.onCompare;
    return MapGamepadRegion(
      priority: MapGamepadPriority.modal,
      section: MapHudSection.globalActions,
      onCancel: cancel,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): cancel},
        child: SafeArea(
          minimum: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _plate(
                _headerKey,
                simulating ? _TimelineSummary(widget) : _RouteMapHeader(widget),
                size.height *
                    (simulating
                        ? .38
                        : widget.comparison == null
                        ? .28
                        : .34),
              ),
              _plate(
                _footerKey,
                simulating
                    ? _TimelineControls(
                        widget.preview,
                        widget.onSimulate,
                        () => setState(() => _eventsOpen = true),
                      )
                    : _footer(context.aonwL10n, scaledWidth),
                size.height * (simulating ? .36 : .42),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _plate(Key key, Widget child, double height) => ConstrainedBox(
    key: key,
    constraints: BoxConstraints(maxWidth: 690, maxHeight: height),
    child: AonwModalSurface(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: child,
      ),
    ),
  );

  Widget _footer(AonwLocalizations l10n, double width) {
    final singleRow = width >= 528;
    final pair = widget.comparison != null;
    final compare = pair || width < 360 || (singleRow && width < 630)
        ? IconButton(
            key: const ValueKey('turn-route-map-compare'),
            tooltip: l10n.routeMapBack,
            autofocus: true,
            onPressed: widget.onCompare,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AonwColorTokens.brandLight,
            ),
          )
        : AonwButton(
            key: const ValueKey('turn-route-map-compare'),
            label: l10n.routeMapBack,
            autofocus: true,
            variant: AonwButtonVariant.secondary,
            onPressed: widget.onCompare,
          );
    if (singleRow) {
      return Row(
        spacing: AonwSpacing.sm,
        children: [
          compare,
          if (pair) _timelineButton(l10n, width),
          Expanded(child: _stops(l10n)),
          widget.confirm,
        ],
      );
    }
    return Column(
      spacing: AonwSpacing.xs,
      children: [
        _stops(l10n),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            compare,
            if (pair) _timelineButton(l10n, width),
            Flexible(child: widget.confirm),
          ],
        ),
      ],
    );
  }

  Widget _timelineButton(AonwLocalizations l10n, double width) {
    const key = ValueKey('turn-route-map-timeline');
    final preview = widget.preview;
    void open() => widget.onSimulate(preview.focusedTurn ?? preview.firstTurn);
    if (width < 640 && (width < 410 || width >= 528)) {
      return IconButton(
        key: key,
        tooltip: l10n.routeTimeline,
        icon: const Icon(
          Icons.timeline_rounded,
          color: AonwColorTokens.brandLight,
        ),
        onPressed: open,
      );
    }
    return AonwButton(
      key: key,
      label: l10n.routeTimeline,
      icon: const Icon(Icons.timeline_rounded, size: 18),
      variant: AonwButtonVariant.secondary,
      onPressed: open,
    );
  }

  Widget _stops(AonwLocalizations l10n) {
    final preview = widget.preview;
    final timeline = _timeline(preview);
    final index = timeline.indexWhere(
      (s) =>
          s.turn == preview.focusedTurn &&
          s.secondary == preview.secondaryFocused,
    );
    void step(int delta) {
      _framed = null;
      final cursor = index < 0 && delta < 0 ? 0 : index;
      final next = timeline[(cursor + delta) % timeline.length];
      widget.onFocus(next.turn, next.secondary);
    }

    final all = widget.comparison == null
        ? l10n.routeMapAll
        : l10n.routeMapBoth;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _arrow('previous', l10n.routeMapPrevious, -1, step),
        Expanded(
          child: Tooltip(
            message: all,
            child: TextButton(
              key: const ValueKey('turn-route-map-all'),
              onPressed: () {
                _framed = null;
                widget.onFocus(null, false);
              },
              child: Semantics(
                liveRegion: true,
                child: index < 0
                    ? _overview(l10n, all)
                    : _StopDetail(widget, timeline[index]),
              ),
            ),
          ),
        ),
        _arrow('next', l10n.routeMapNext, 1, step),
      ],
    );
  }

  Widget _overview(AonwLocalizations l10n, String label) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AonwSpacing.sm,
    children: [
      const Icon(
        Icons.fit_screen_rounded,
        size: 18,
        color: AonwColorTokens.brandLight,
      ),
      Text(label, style: AonwTextStyles.bodyStrong),
      Text(
        l10n.activityTurn(widget.preview.stops.last.turn),
        style: AonwTextStyles.bodyStrong.copyWith(
          color: MapPalette.withdrawalTarget,
        ),
      ),
      if (widget.preview.secondary case final other?)
        Text(
          l10n.activityTurn(other.stops.last.turn),
          style: AonwTextStyles.bodyStrong.copyWith(
            color: MapPalette.routeSecondary,
          ),
        ),
    ],
  );
}

Widget _arrow(String key, String tooltip, int step, ValueChanged<int> onStep) =>
    IconButton(
      key: ValueKey('turn-route-map-$key'),
      tooltip: tooltip,
      onPressed: () => onStep(step),
      icon: Icon(
        step < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        color: AonwColorTokens.brandLight,
      ),
    );
