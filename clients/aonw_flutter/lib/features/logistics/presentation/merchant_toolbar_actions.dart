import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../l10n/l10n.dart';
import '../application/unit_logistics_state.dart';
import '../read_model/unit_logistics_view.dart';

abstract final class MerchantToolbarActions {
  static bool supports(UnitLogisticsOptionsView? options) =>
      options != null &&
      options.merchantRouteAvailability !=
          MerchantActionAvailabilityView.notMerchant;

  static List<Widget> buttons(
    BuildContext context, {
    required UnitLogisticsOptionsView options,
    required bool enabled,
    required bool canCancelOrder,
    required bool routeActive,
    required bool travelActive,
    required bool canStartRoute,
    required bool canStartTravel,
    required ValueChanged<MerchantSelectionMode> onStart,
    required VoidCallback onCancelOrder,
    required FocusNode routeFocusNode,
    required FocusNode travelFocusNode,
    String? routeDestination,
    String? travelEta,
  }) => [
    _button(
      context,
      mode: MerchantSelectionMode.tradeRoute,
      availability: options.merchantRouteAvailability,
      enabled: enabled,
      active: routeActive,
      routeDestination: routeDestination,
      canCancelOrder: canCancelOrder,
      canStart: canStartRoute,
      focusNode: routeFocusNode,
      onStart: onStart,
      onCancelOrder: onCancelOrder,
    ),
    if (!routeActive &&
        options.merchantTravelAvailability !=
            MerchantActionAvailabilityView.routeConflict)
      _button(
        context,
        mode: MerchantSelectionMode.travelToCity,
        availability: options.merchantTravelAvailability,
        enabled: enabled,
        active: travelActive,
        canCancelOrder: canCancelOrder,
        canStart: canStartTravel,
        focusNode: travelFocusNode,
        onStart: onStart,
        onCancelOrder: onCancelOrder,
        badge: travelEta,
      ),
  ];

  static Widget _button(
    BuildContext context, {
    required MerchantSelectionMode mode,
    required MerchantActionAvailabilityView availability,
    required bool enabled,
    required bool active,
    required bool canCancelOrder,
    required bool canStart,
    required FocusNode focusNode,
    required ValueChanged<MerchantSelectionMode> onStart,
    required VoidCallback onCancelOrder,
    String? routeDestination,
    String? badge,
  }) {
    final l10n = context.aonwL10n;
    final label = _label(l10n, mode, active);
    final tooltip = active && routeDestination != null
        ? '$label · $routeDestination'
        : _tooltip(l10n, label, availability, active);
    return AonwToolbarButton(
      key: ValueKey(('merchant-mode', mode.name)),
      label: active
          ? l10n.selectionAction('stop')
          : l10n.selectionAction(
              mode == MerchantSelectionMode.tradeRoute ? 'trade' : 'travel',
            ),
      tooltip: tooltip,
      icon: mode == MerchantSelectionMode.tradeRoute
          ? AonwToolbarIconData.commerce
          : AonwToolbarIconData.city,
      color: AonwColorTokens.brand,
      selected: active,
      danger: active,
      prominent: !active && enabled && canStart,
      focusNode: focusNode,
      badgeLabel: badge,
      onPressed: _callback(
        mode: mode,
        active: active,
        enabled: enabled,
        available: active ? canCancelOrder : canStart && availability.canStart,
        onStart: onStart,
        onCancelOrder: onCancelOrder,
      ),
    );
  }

  static String _label(
    AonwLocalizations l10n,
    MerchantSelectionMode mode,
    bool active,
  ) {
    if (active) {
      return l10n.merchantText(
        mode == MerchantSelectionMode.tradeRoute
            ? 'cancelRouteOrder'
            : 'cancelTravelOrder',
      );
    }
    return l10n.unitActionLabel(
      mode == MerchantSelectionMode.tradeRoute
          ? 'merchantRoute'
          : 'merchantTravel',
    );
  }

  static String _tooltip(
    AonwLocalizations l10n,
    String label,
    MerchantActionAvailabilityView availability,
    bool active,
  ) {
    if (active || availability.canStart) return label;
    return '$label · ${l10n.merchantAvailabilityReason(availability.name)}';
  }

  static VoidCallback? _callback({
    required MerchantSelectionMode mode,
    required bool active,
    required bool enabled,
    required bool available,
    required ValueChanged<MerchantSelectionMode> onStart,
    required VoidCallback onCancelOrder,
  }) {
    if (!enabled || !available) return null;
    return active ? onCancelOrder : () => onStart(mode);
  }
}
