import 'package:flutter/material.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../production/read_model/production_view.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_economy_panel.dart';
import 'city_selection_panel.dart';
import 'city_structures_panel.dart';

enum _CityPanelView { summary, economy, structures }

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
    this.productionOptions,
    this.onInspectStructure,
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
  final ProductionOptionsView? productionOptions;
  final ValueChanged<ProductionTargetView>? onInspectStructure;

  @override
  State<CityPanel> createState() => _CityPanelState();
}

final class _CityPanelState extends State<CityPanel> {
  var _view = _CityPanelView.summary;

  @override
  void didUpdateWidget(CityPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.cityId != oldWidget.state.cityId ||
        widget.state.inspection == null ||
        (_view == _CityPanelView.structures &&
            widget.productionOptions == null)) {
      _view = _CityPanelView.summary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inspection = widget.state.inspection;
    if (_view == _CityPanelView.economy && inspection != null) {
      return CityEconomyPanel(
        economy: inspection.economy,
        cityName: widget.city?.name ?? inspection.economy.cityId,
        coreCityName: widget.coreCityName,
        onClose: _close,
      );
    }
    final options = widget.productionOptions;
    final onInspect = widget.onInspectStructure;
    if (_view == _CityPanelView.structures &&
        options != null &&
        onInspect != null) {
      return CityStructuresPanel(
        cityName: widget.city?.name ?? options.cityId,
        options: options,
        onInspect: onInspect,
        onClose: _close,
      );
    }
    return _summary();
  }

  void _close() => setState(() => _view = _CityPanelView.summary);

  Widget _summary() => CitySelectionPanel(
    state: widget.state,
    city: widget.city,
    owner: widget.owner,
    onToggleFoundingHex: widget.onToggleFoundingHex,
    onConfirmFounding: widget.onConfirmFounding,
    onCancelFounding: widget.onCancelFounding,
    onStartManagement: widget.onStartManagement,
    onCancelManagement: widget.onCancelManagement,
    enabled: widget.enabled,
    onOpenEconomy: () => setState(() => _view = _CityPanelView.economy),
    onOpenStructures:
        widget.productionOptions == null || widget.onInspectStructure == null
        ? null
        : () => setState(() => _view = _CityPanelView.structures),
  );
}
