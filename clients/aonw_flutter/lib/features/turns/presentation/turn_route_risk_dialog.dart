import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../empire/presentation/empire_entity_rows.dart';
import '../../map/presentation/map_route_review.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/player_map_view.dart';
import 'supply_bypass_monitor.dart';
import 'turn_risk_dialog.dart';
import 'turn_route_alternative.dart';
import 'turn_route_comparison.dart';
import 'turn_route_map_overlay.dart';
import 'turn_route_map_projection.dart';
import 'turn_route_monitor.dart';

part 'turn_bypass_review.dart';
part 'turn_route_map_controls.dart';

/// The confirmation callback captures the exact engine response being shown.
typedef TurnRouteOffer = ({
  List<TurnRouteAlternative> alternatives,
  int unitsPerPoint,
  ValueChanged<TurnRouteAlternative> confirm,
});

typedef TurnRouteSearch =
    Future<TurnRouteOffer?> Function(
      TurnRouteRisk risk,
      bool Function() active,
    );

final class TurnRouteRiskDialog extends StatefulWidget {
  const TurnRouteRiskDialog({
    required this.scene,
    required this.risks,
    this.stopped = const [],
    this.bypasses = const [],
    this.onBypass,
    required this.onUnit,
    required this.onFind,
    required this.onClose,
    required this.mapPreview,
    required this.onPreview,
    required this.onFrame,
    super.key,
  });

  final MapScene scene;
  final MapRouteReview? mapPreview;
  final ValueChanged<MapRouteReview?> onPreview;
  final RouteMapFrame onFrame;
  final List<TurnRouteRisk> risks;
  final List<VisibleUnitView> stopped;
  final List<BypassAlert> bypasses;
  final void Function(BypassAlert alert, bool cancel)? onBypass;
  final ValueChanged<String> onUnit;
  final TurnRouteSearch onFind;
  final VoidCallback onClose;

  @override
  State<TurnRouteRiskDialog> createState() => _TurnRouteRiskDialogState();
}

enum _SearchState { searching, failed, unavailable, ready }

final class _TurnRouteRiskDialogState extends State<TurnRouteRiskDialog> {
  BypassAlert? _stopping;
  TurnRouteRisk? _selected;
  TurnRouteOffer? _offer;
  TurnRoutePriority _priority = TurnRoutePriority.safety;
  List<TurnRouteAlternative> _ranked = const [];
  TurnRouteAlternative? _choice;
  TurnRouteAlternative? _secondary;
  _SearchState _status = _SearchState.searching;
  Object? _request;
  final _optionsScroll = ScrollController();

  @override
  void dispose() {
    _optionsScroll.dispose();
    super.dispose();
  }

  void _selectStop(BypassAlert? alert) => setState(() => _stopping = alert);

  Future<void> _search(TurnRouteRisk risk) async {
    if (_request != null) return;
    final request = Object();
    setState(() {
      _request = request;
      _selected = risk;
      _status = _SearchState.searching;
    });
    bool active() => mounted && identical(request, _request);
    final result = await widget.onFind(risk, active);
    if (!active()) return;
    setState(() {
      _request = null;
      _offer = result;
      _priority = TurnRoutePriority.safety;
      _ranked = result?.alternatives ?? const [];
      _choice = _ranked.firstOrNull;
      _secondary = null;
      _status = result == null
          ? _SearchState.failed
          : _choice == null
          ? _SearchState.unavailable
          : _SearchState.ready;
    });
  }

  void _back() => setState(() {
    _request = null;
    _selected = null;
    _offer = null;
    _ranked = const [];
    _choice = null;
    _secondary = null;
  });

  void _prioritize(TurnRoutePriority priority) {
    final offer = _offer;
    if (offer == null || offer.alternatives.isEmpty) return;
    if (_optionsScroll.hasClients) _optionsScroll.jumpTo(0);
    setState(() {
      _priority = priority;
      _ranked = rankTurnRoutes(offer.alternatives, priority);
      _choice = _ranked.first;
      _secondary = null;
    });
  }

  void _choose(TurnRouteAlternative plan, {TurnRouteAlternative? secondary}) {
    if (!_ranked.contains(plan)) return;
    if (secondary != null &&
        (secondary == plan || !_ranked.contains(secondary))) {
      return;
    }
    setState(() {
      _choice = plan;
      _secondary = secondary;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    if (_stopping case final alert?) return _confirmStop(l10n, alert);
    if (_selected case final risk?) {
      if (widget.mapPreview case final preview?) {
        return _mapOverlay(l10n, risk, preview);
      }
      return _comparison(l10n, risk);
    }
    return _alertList(l10n);
  }

  Widget _alertList(AonwLocalizations l10n) {
    return TurnRiskDialog(
      key: const ValueKey('route-list'),
      surfaceKey: const ValueKey('turn-route-risks'),
      listKey: const ValueKey('turn-route-risk-list'),
      title: _reviewTitle(l10n),
      help: _reviewHelp(l10n),
      onDismiss: widget.onClose,
      rows: [
        for (final alert in widget.bypasses) _bypassRow(l10n, alert),
        for (final unit in widget.stopped)
          TurnRiskUnit(
            targetKey: ValueKey(('stopped-supply-return', unit.id)),
            unit: unit,
            warnings: [
              if (widget.risks.isNotEmpty || widget.bypasses.isNotEmpty)
                l10n.supplyReturnStopped,
              if (unit.supplyReturnStop case final stop?)
                l10n.supplyReturnReason(stop.name),
              l10n.supplyReturnFind,
            ],
            onTap: () => widget.onUnit(unit.id),
          ),
        for (final risk in widget.risks) _riskRow(l10n, risk),
      ],
      actions: [
        AonwButton(
          key: const ValueKey('turn-route-close'),
          label: _onlyActiveBypasses
              ? l10n.turnBypassKeep
              : MaterialLocalizations.of(context).closeButtonTooltip,
          autofocus: true,
          onPressed: widget.onClose,
        ),
      ],
    );
  }

  Widget _riskRow(AonwLocalizations l10n, TurnRouteRisk risk) {
    final unit = risk.unit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.xs,
      children: [
        TurnRiskUnit(
          targetKey: ValueKey(('turn-route-unit', unit.id)),
          unit: unit,
          warnings: _warnings(l10n, risk),
          onTap: () => widget.onUnit(unit.id),
        ),
        AonwButton(
          key: ValueKey(('turn-route-find', unit.id)),
          label: l10n.saferRouteFind,
          semanticLabel:
              '${l10n.saferRouteFind} · ${EmpireUnitRow.displayName(l10n, unit)}',
          variant: AonwButtonVariant.secondary,
          icon: const AonwToolbarIcon(
            AonwToolbarIconData.route,
            color: AonwColorTokens.brandLight,
            size: 20,
          ),
          onPressed: () => _search(risk),
        ),
      ],
    );
  }

  Widget _comparison(AonwLocalizations l10n, TurnRouteRisk risk) {
    final unit = risk.unit;
    final offer = _offer;
    final choice = _choice;
    final name = EmpireUnitRow.displayName(l10n, unit);
    final multiple = _ranked.length > 1;
    final compact = choice != null && MediaQuery.sizeOf(context).height < 580;
    final brief = multiple || compact;
    return TurnRiskDialog(
      // Register the priority controls ahead of the footer when a search
      // finishes asynchronously while the gamepad owns the modal.
      key: ValueKey(('route-change', multiple)),
      surfaceKey: const ValueKey('turn-route-comparison'),
      listKey: const ValueKey('turn-route-comparison-scroll'),
      expanded: multiple,
      title: brief ? '${l10n.saferRouteTitle} · $name' : l10n.saferRouteTitle,
      scrollBeforeFocus: !multiple,
      icon: AonwToolbarIconData.route,
      help: brief
          ? null
          : choice == null
          ? name
          : '$name · ${l10n.saferRouteInfo}',
      onDismiss: _back,
      rows: [
        if (offer != null && choice != null)
          _preview(offer, choice, risk, compact)
        else
          _message(l10n, unit),
      ],
      actions: _actions(l10n, offer, choice, risk),
    );
  }

  List<Widget> _actions(
    AonwLocalizations l10n,
    TurnRouteOffer? offer,
    TurnRouteAlternative? choice,
    TurnRouteRisk risk,
  ) => [
    AonwButton(
      key: const ValueKey('turn-route-back'),
      label: l10n.saferRouteBack,
      variant: AonwButtonVariant.secondary,
      autofocus: true,
      onPressed: _back,
    ),
    if (_status == _SearchState.failed)
      AonwButton(
        key: const ValueKey('turn-route-retry'),
        label: l10n.retry,
        onPressed: () => _search(risk),
      ),
    if (offer != null && choice != null) ...[
      _mapButton(l10n, risk, choice),
      _confirmButton(l10n, offer, choice),
    ],
  ];

  Widget _confirmButton(
    AonwLocalizations l10n,
    TurnRouteOffer offer,
    TurnRouteAlternative choice,
  ) {
    final preview = widget.mapPreview;
    final secondary = _secondary;
    final label = choice.changedTarget
        ? l10n.saferRouteChangeTarget
        : l10n.saferRouteConfirm;
    final number = offer.alternatives.indexOf(choice) + 1;
    final multiple = offer.alternatives.length > 1;
    return AonwButton(
      key: const ValueKey('turn-route-confirm'),
      label: label,
      semanticLabel: multiple ? '$label · ${l10n.routeSelected(number)}' : null,
      // Keep the destination number in view when the list scrolls.
      icon: multiple
          ? DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AonwColorTokens.background,
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$number', style: AonwTextStyles.bodyStrong),
                ),
              ),
            )
          : null,
      onPressed: () {
        if (mounted &&
            identical(_choice, choice) &&
            identical(_secondary, secondary) &&
            identical(widget.mapPreview, preview)) {
          offer.confirm(choice);
        }
      },
    );
  }

  Widget _preview(
    TurnRouteOffer offer,
    TurnRouteAlternative choice,
    TurnRouteRisk risk,
    bool compact,
  ) {
    final preview = TurnRouteComparison(
      compact: compact,
      scene: widget.scene,
      risk: risk,
      warnings: _warnings(context.aonwL10n, risk),
      alternative: choice,
      unitsPerPoint: offer.unitsPerPoint,
    );
    if (_ranked.length == 1) return preview;
    return TurnRouteChoices(
      preview: preview,
      alternatives: offer.alternatives,
      ranked: _ranked,
      priority: _priority,
      onPrioritize: _prioritize,
      optionsScroll: _optionsScroll,
      onChoose: _choose,
    );
  }

  Widget _message(AonwLocalizations l10n, VisibleUnitView unit) {
    final message = switch (_status) {
      _SearchState.searching => l10n.withdrawalFindingRoute,
      _SearchState.failed => l10n.withdrawalRouteFailed,
      _ =>
        unit.merchantRoute != null || unit.kind == VisibleUnitKind.merchant
            ? l10n.saferRouteMerchantNone
            : l10n.saferRouteNone,
    };
    return Semantics(
      liveRegion: true,
      child: Text(message, style: AonwTextStyles.bodyStrong),
    );
  }

  List<String> _warnings(AonwLocalizations l10n, TurnRouteRisk risk) => [
    if (risk.promise case final promise?)
      promise.destination
          ? l10n.turnRouteRiskDestination(
              promise.city,
              promise.turn,
              promise.due,
            )
          : l10n.turnRouteRiskStop(promise.city, promise.turn, promise.due),
    if (risk.threatTurn case final turn?) l10n.withdrawalPlanThreat(turn),
  ];
}
