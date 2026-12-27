import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../empire/presentation/empire_entity_rows.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/player_map_view.dart';
import 'turn_risk_dialog.dart';
import 'turn_route_alternative.dart';
import 'turn_route_comparison.dart';
import 'turn_route_monitor.dart';

/// The confirmation callback captures the exact engine response being shown.
typedef TurnRouteOffer = ({
  TurnRouteAlternative alternative,
  int unitsPerPoint,
  VoidCallback confirm,
});

typedef TurnRouteSearch =
    Future<({TurnRouteOffer? offer})?> Function(
      TurnRouteRisk risk,
      bool Function() active,
    );

final class TurnRouteRiskDialog extends StatefulWidget {
  const TurnRouteRiskDialog({
    required this.scene,
    required this.risks,
    required this.onUnit,
    required this.onFind,
    required this.onClose,
    super.key,
  });

  final MapScene scene;
  final List<TurnRouteRisk> risks;
  final ValueChanged<String> onUnit;
  final TurnRouteSearch onFind;
  final VoidCallback onClose;

  @override
  State<TurnRouteRiskDialog> createState() => _TurnRouteRiskDialogState();
}

enum _SearchState { searching, failed, unavailable, ready }

final class _TurnRouteRiskDialogState extends State<TurnRouteRiskDialog> {
  TurnRouteRisk? _selected;
  TurnRouteOffer? _offer;
  _SearchState _status = _SearchState.searching;
  Object? _request;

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
      _offer = result?.offer;
      _status = switch (result) {
        null => _SearchState.failed,
        (offer: null) => _SearchState.unavailable,
        _ => _SearchState.ready,
      };
    });
  }

  void _back() => setState(() {
    _request = null;
    _selected = null;
    _offer = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    if (_selected case final risk?) return _comparison(l10n, risk);
    return TurnRiskDialog(
      key: const ValueKey('route-list'),
      surfaceKey: const ValueKey('turn-route-risks'),
      listKey: const ValueKey('turn-route-risk-list'),
      title: l10n.turnRouteRiskTitle,
      help: l10n.turnRouteRiskHelp,
      onDismiss: widget.onClose,
      rows: [for (final risk in widget.risks) _riskRow(l10n, risk)],
      actions: [
        AonwButton(
          key: const ValueKey('turn-route-close'),
          label: MaterialLocalizations.of(context).closeButtonTooltip,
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
    final name = EmpireUnitRow.displayName(l10n, unit);
    final compact = offer != null && MediaQuery.sizeOf(context).height < 580;
    return TurnRiskDialog(
      key: const ValueKey('route-change'),
      surfaceKey: const ValueKey('turn-route-comparison'),
      listKey: const ValueKey('turn-route-comparison-scroll'),
      title: compact ? '${l10n.saferRouteTitle} · $name' : l10n.saferRouteTitle,
      scrollBeforeFocus: true,
      icon: AonwToolbarIconData.route,
      help: compact
          ? null
          : offer == null
          ? name
          : '$name · ${l10n.saferRouteInfo}',
      onDismiss: _back,
      rows: [
        if (offer != null)
          TurnRouteComparison(
            compact: compact,
            scene: widget.scene,
            risk: risk,
            warnings: _warnings(l10n, risk),
            alternative: offer.alternative,
            unitsPerPoint: offer.unitsPerPoint,
          )
        else
          _message(l10n, unit),
      ],
      actions: [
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
        if (offer != null)
          AonwButton(
            key: const ValueKey('turn-route-confirm'),
            label: offer.alternative.changedTarget
                ? l10n.saferRouteChangeTarget
                : l10n.saferRouteConfirm,
            onPressed: () {
              if (identical(_offer, offer)) offer.confirm();
            },
          ),
      ],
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
