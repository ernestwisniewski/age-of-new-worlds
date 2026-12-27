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
  final ValueChanged<int?> onFocus;

  @override
  State<TurnRouteMapOverlay> createState() => _RouteMapOverlayState();
}

final class _RouteMapOverlayState extends State<TurnRouteMapOverlay> {
  final _headerKey = GlobalKey();
  final _footerKey = GlobalKey();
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
    final next = (widget.preview, viewport.size, top, bottom);
    if (_framed == next) return;
    _framed = next;
    widget.onFrame(widget.preview, top, bottom);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measure);
    final size = MediaQuery.sizeOf(context);
    final scaledWidth =
        size.width * 12 / MediaQuery.textScalerOf(context).scale(12);
    return MapGamepadRegion(
      priority: MapGamepadPriority.modal,
      section: MapHudSection.globalActions,
      onCancel: widget.onCompare,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): widget.onCompare,
        },
        child: SafeArea(
          minimum: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _plate(_headerKey, _RouteMapHeader(widget), size.height * .28),
              _plate(
                _footerKey,
                _footer(context.aonwL10n, scaledWidth),
                size.height * .42,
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
    final compare = width < 360 || (singleRow && width < 630)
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
            Flexible(child: widget.confirm),
          ],
        ),
      ],
    );
  }

  Widget _stops(AonwLocalizations l10n) {
    final stops = widget.preview.stops;
    final index = stops.indexWhere((s) => s.turn == widget.preview.focusedTurn);
    void step(int delta) {
      _framed = null;
      final cursor = index < 0 && delta < 0 ? 0 : index;
      widget.onFocus(stops[(cursor + delta) % stops.length].turn);
    }

    final label = index < 0
        ? l10n.routeMapAll
        : index == stops.length - 1
        ? l10n.routeMapDestination
        : l10n.routeMapStop(index + 1, stops.length);
    final turn = index < 0 ? stops.last.turn : stops[index].turn;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _arrow('previous', l10n.routeMapPrevious, -1, step),
        Expanded(
          child: _overview(label, l10n.activityTurn(turn), l10n.routeMapAll),
        ),
        _arrow('next', l10n.routeMapNext, 1, step),
      ],
    );
  }

  Widget _overview(String label, String turn, String tooltip) => Tooltip(
    message: tooltip,
    child: TextButton(
      key: const ValueKey('turn-route-map-all'),
      onPressed: () {
        _framed = null;
        widget.onFocus(null);
      },
      child: Semantics(
        liveRegion: true,
        child: Wrap(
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
              turn,
              style: AonwTextStyles.bodyStrong.copyWith(
                color: MapPalette.withdrawalTarget,
              ),
            ),
          ],
        ),
      ),
    ),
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
