import 'package:flutter/material.dart';

import '../../artifacts/read_model/artifact_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../production/read_model/production_view.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_artifacts_panel.dart';
import 'city_economy_panel.dart';
import 'city_objectives_panel.dart';
import 'city_selection_panel.dart';
import 'city_structures_panel.dart';

enum _CityPanelView { summary, economy, structures, objectives, artifacts }

final class CityPanel extends StatefulWidget {
  const CityPanel({
    required this.state,
    required this.city,
    required this.onToggleFoundingHex,
    required this.onConfirmFounding,
    required this.onCancelFounding,
    required this.onStartManagement,
    required this.onCancelManagement,
    this.artifacts = const [],
    this.objectives = const [],
    this.objectiveProgress = const [],
    this.playerNames = const {},
    this.coreCityName,
    this.owner,
    this.productionOptions,
    this.onInspectStructure,
    this.enabled = true,
    this.showFoundingActions = true,
    super.key,
  });

  final List<WorldArtifactView> artifacts;
  final List<MapObjectiveView> objectives;
  final List<MapObjectiveProgressView> objectiveProgress;
  final Map<String, String> playerNames;
  final CityState state;
  final CityView? city;
  final ValueChanged<MapHexCoordinate> onToggleFoundingHex;
  final VoidCallback onConfirmFounding;
  final VoidCallback onCancelFounding;
  final ValueChanged<CityManagementMode> onStartManagement;
  final VoidCallback onCancelManagement;
  final bool enabled;
  final bool showFoundingActions;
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
        (_view == _CityPanelView.artifacts && _storedArtifacts.isEmpty) ||
        (_view == _CityPanelView.structures &&
            widget.productionOptions == null)) {
      _view = _CityPanelView.summary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inspection = widget.state.inspection;
    if (_view == _CityPanelView.artifacts) {
      return _artifactInspection() ?? _summary();
    }
    if (_view == _CityPanelView.economy && inspection != null) {
      return CityEconomyPanel(
        economy: inspection.economy,
        cityName: widget.city?.name ?? inspection.economy.cityId,
        coreCityName: widget.coreCityName,
        onClose: _close,
      );
    }
    if (_view == _CityPanelView.objectives &&
        widget.city?.ownedDetails != null) {
      return CityObjectivesPanel(
        cityName: widget.city!.name,
        objectives: _cityObjectives,
        progress: widget.objectiveProgress,
        playerNames: widget.playerNames,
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

  Widget? _artifactInspection() {
    final inspection = widget.state.inspection;
    final city = widget.city;
    final artifacts = _storedArtifacts;
    if (inspection == null || city?.ownedDetails == null || artifacts.isEmpty) {
      return null;
    }
    return CityArtifactsPanel(
      cityName: city!.name,
      artifacts: artifacts,
      economy: inspection.economy,
      onClose: _close,
    );
  }

  void _close() => setState(() => _view = _CityPanelView.summary);

  List<WorldArtifactView> get _storedArtifacts {
    if (widget.city?.ownedDetails == null) return const [];
    return widget.artifacts
        .where(
          (artifact) => switch (artifact.location) {
            StoredArtifactLocationView(:final cityId) =>
              cityId == widget.city!.id,
            _ => false,
          },
        )
        .toList(growable: false);
  }

  List<MapObjectiveView> get _cityObjectives {
    final city = widget.city;
    if (city?.ownedDetails == null) return const [];
    final coordinates = {city!.center, ...city.visibleControlledHexes};
    return widget.objectives
        .where((objective) => coordinates.contains(objective.coordinate))
        .toList(growable: false);
  }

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
    showFoundingActions: widget.showFoundingActions,
    onOpenEconomy: () => setState(() => _view = _CityPanelView.economy),
    onOpenArtifacts: _storedArtifacts.isEmpty
        ? null
        : () => setState(() => _view = _CityPanelView.artifacts),
    onOpenObjectives: _cityObjectives.isEmpty
        ? null
        : () => setState(() => _view = _CityPanelView.objectives),
    onOpenStructures:
        widget.productionOptions == null || widget.onInspectStructure == null
        ? null
        : () => setState(() => _view = _CityPanelView.structures),
  );
}
