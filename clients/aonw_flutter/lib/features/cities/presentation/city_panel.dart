import 'package:flutter/material.dart';

import '../../artifacts/read_model/artifact_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../production/read_model/production_view.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_artifacts_panel.dart';
import 'city_development.dart';
import 'city_economy_panel.dart';
import 'city_objectives_panel.dart';
import 'city_panel_controller.dart';
import 'city_selection_panel.dart';
import 'city_structures_panel.dart';

export 'city_panel_controller.dart';

final class CityPanel extends StatefulWidget {
  const CityPanel({
    required this.state,
    required this.city,
    this.foundingTerrainAt,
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
    this.showManagementActions = true,
    this.showInspectionActions = true,
    this.controller,
    super.key,
  });

  final List<WorldArtifactView> artifacts;
  final List<MapObjectiveView> objectives;
  final List<MapObjectiveProgressView> objectiveProgress;
  final Map<String, String> playerNames;
  final CityState state;
  final CityView? city;
  final MapTerrain? Function(MapHexCoordinate)? foundingTerrainAt;
  final ValueChanged<MapHexCoordinate> onToggleFoundingHex;
  final VoidCallback onConfirmFounding;
  final VoidCallback onCancelFounding;
  final ValueChanged<CityManagementMode> onStartManagement;
  final VoidCallback onCancelManagement;
  final bool enabled;
  final bool showFoundingActions;
  final bool showManagementActions;
  final bool showInspectionActions;
  final CityPanelController? controller;
  final String? coreCityName;
  final MatchParticipantView? owner;
  final ProductionOptionsView? productionOptions;
  final ValueChanged<ProductionTargetView>? onInspectStructure;

  static List<WorldArtifactView> storedArtifactsFor({
    required CityView? city,
    required List<WorldArtifactView> artifacts,
  }) {
    if (city?.ownedDetails == null) return const [];
    return artifacts
        .where(
          (artifact) => switch (artifact.location) {
            StoredArtifactLocationView(:final cityId) => cityId == city!.id,
            _ => false,
          },
        )
        .toList(growable: false);
  }

  static List<MapObjectiveView> objectivesFor({
    required CityView? city,
    required List<MapObjectiveView> objectives,
  }) {
    if (city?.ownedDetails == null) return const [];
    final coordinates = {city!.center, ...city.visibleControlledHexes};
    return objectives
        .where((objective) => coordinates.contains(objective.coordinate))
        .toList(growable: false);
  }

  @override
  State<CityPanel> createState() => _CityPanelState();
}

final class _CityPanelState extends State<CityPanel> {
  var _view = CityPanelView.summary;

  CityPanelView get _selectedView => widget.state.managementMode != null
      ? CityPanelView.summary
      : widget.controller?.value ?? _view;

  // A response for the last selection can outlive a change of city or owner.
  CityState get _selection {
    final state = widget.state;
    final city = widget.city;
    final inspection = state.inspection;
    if (inspection == null) return state;
    if (city == null ||
        city.ownedDetails == null ||
        city.id != state.cityId ||
        city.id != inspection.economy.cityId) {
      return state.copyWith(clearInspection: true);
    }
    return state;
  }

  ProductionOptionsView? get _options {
    final city = widget.city;
    final options = widget.productionOptions;
    return city != null &&
            city.ownedDetails != null &&
            options?.cityId == city.id
        ? options
        : null;
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onViewChanged);
  }

  void _onViewChanged() => setState(() {});

  @override
  void dispose() {
    widget.controller?.removeListener(_onViewChanged);
    super.dispose();
  }

  @override
  void didUpdateWidget(CityPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onViewChanged);
      widget.controller?.addListener(_onViewChanged);
    }
    if (widget.controller == null &&
        (widget.state.cityId != oldWidget.state.cityId ||
            _selection.inspection == null ||
            (_view == CityPanelView.artifacts && _storedArtifacts.isEmpty) ||
            (_view == CityPanelView.structures && _options == null))) {
      _view = CityPanelView.summary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inspection = _selection.inspection;
    final view = _selectedView;
    if (view == CityPanelView.artifacts) {
      return _artifactInspection() ?? _summary();
    }
    if (view == CityPanelView.economy && inspection != null) {
      return CityEconomyPanel(
        economy: inspection.economy,
        cityName: widget.city?.name ?? inspection.economy.cityId,
        coreCityName: widget.coreCityName,
        onClose: _close,
      );
    }
    if (view == CityPanelView.objectives && widget.city?.ownedDetails != null) {
      return CityObjectivesPanel(
        cityName: widget.city!.name,
        objectives: _cityObjectives,
        progress: widget.objectiveProgress,
        playerNames: widget.playerNames,
        onClose: _close,
      );
    }
    final options = _options;
    final onInspect = widget.onInspectStructure;
    if (view == CityPanelView.structures &&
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
    final inspection = _selection.inspection;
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

  void _open(CityPanelView view) {
    final controller = widget.controller;
    if (controller != null) {
      controller.open(view);
    } else {
      setState(() => _view = view);
    }
  }

  void _close() => _open(CityPanelView.summary);

  List<WorldArtifactView> get _storedArtifacts => CityPanel.storedArtifactsFor(
    city: widget.city,
    artifacts: widget.artifacts,
  );

  List<MapObjectiveView> get _cityObjectives =>
      CityPanel.objectivesFor(city: widget.city, objectives: widget.objectives);

  Widget? _development(CityState selection) {
    final economy = selection.inspection?.economy;
    if (economy == null || selection.managementMode != null) return null;
    return CityDevelopment(
      key: ValueKey(economy.cityId),
      economy: economy,
      options: _options,
    );
  }

  Widget _summary() {
    final selection = _selection;
    return CitySelectionPanel(
      state: selection,
      city: widget.city,
      owner: widget.owner,
      development: _development(selection),
      foundingTerrainAt: widget.foundingTerrainAt,
      onToggleFoundingHex: widget.onToggleFoundingHex,
      onConfirmFounding: widget.onConfirmFounding,
      onCancelFounding: widget.onCancelFounding,
      onStartManagement: widget.onStartManagement,
      onCancelManagement: widget.onCancelManagement,
      enabled: widget.enabled,
      showFoundingActions: widget.showFoundingActions,
      showManagementActions: widget.showManagementActions,
      showInspectionActions: widget.showInspectionActions,
      onOpenEconomy: () => _open(CityPanelView.economy),
      onOpenArtifacts: _storedArtifacts.isEmpty
          ? null
          : () => _open(CityPanelView.artifacts),
      onOpenObjectives: _cityObjectives.isEmpty
          ? null
          : () => _open(CityPanelView.objectives),
      onOpenStructures: _options == null || widget.onInspectStructure == null
          ? null
          : () => _open(CityPanelView.structures),
    );
  }
}
