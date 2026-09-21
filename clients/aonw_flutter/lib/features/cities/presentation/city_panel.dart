import 'package:flutter/material.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_economy_panel.dart';
import 'city_selection_panel.dart';

final class CityPanel extends StatefulWidget {
  const CityPanel({
    required this.state,
    required this.city,
    required this.onToggleFoundingHex,
    required this.onConfirmFounding,
    required this.onCancelFounding,
    required this.onStartManagement,
    required this.onCancelManagement,
    this.coreCityName,
    this.owner,
    this.enabled = true,
    super.key,
  });

  final CityState state;
  final CityView? city;
  final ValueChanged<MapHexCoordinate> onToggleFoundingHex;
  final VoidCallback onConfirmFounding;
  final VoidCallback onCancelFounding;
  final ValueChanged<CityManagementMode> onStartManagement;
  final VoidCallback onCancelManagement;
  final bool enabled;
  final String? coreCityName;
  final MatchParticipantView? owner;

  @override
  State<CityPanel> createState() => _CityPanelState();
}

final class _CityPanelState extends State<CityPanel> {
  var _economyOpen = false;

  @override
  void didUpdateWidget(CityPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.cityId != oldWidget.state.cityId ||
        widget.state.inspection == null) {
      _economyOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inspection = widget.state.inspection;
    if (_economyOpen && inspection != null) {
      return CityEconomyPanel(
        economy: inspection.economy,
        cityName: widget.city?.name ?? inspection.economy.cityId,
        coreCityName: widget.coreCityName,
        onClose: () => setState(() => _economyOpen = false),
      );
    }
    return CitySelectionPanel(
      state: widget.state,
      city: widget.city,
      owner: widget.owner,
      onToggleFoundingHex: widget.onToggleFoundingHex,
      onConfirmFounding: widget.onConfirmFounding,
      onCancelFounding: widget.onCancelFounding,
      onStartManagement: widget.onStartManagement,
      onCancelManagement: widget.onCancelManagement,
      enabled: widget.enabled,
      onOpenEconomy: () => setState(() => _economyOpen = true),
    );
  }
}
