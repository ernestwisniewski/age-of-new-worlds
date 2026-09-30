import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_button.dart';
import '../../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../../game/map/map_sprite_catalog.dart';
import '../../../../l10n/l10n.dart';
import '../../../artifacts/presentation/artifact_panel.dart';
import '../../../artifacts/read_model/artifact_view.dart';
import '../../../audio/presentation/game_audio_actions.dart';
import '../../../cities/application/city_state.dart';
import '../../../cities/presentation/city_copy.dart';
import '../../../cities/presentation/city_founding_confirmation.dart';
import '../../../cities/presentation/city_panel.dart';
import '../../../cities/presentation/city_selection_panel.dart';
import '../../../cities/read_model/city_view.dart';
import '../../../combat/application/combat_state.dart';
import '../../../combat/presentation/combat_confirmation.dart';
import '../../../combat/presentation/combat_panel.dart';
import '../../../combat/read_model/combat_view.dart';
import '../../../logistics/read_model/unit_logistics_view.dart';
import '../../../onboarding/presentation/first_turn_guide_targets.dart';
import '../../../production/presentation/production_copy.dart';
import '../../../production/read_model/production_view.dart';
import '../../../unit_actions/presentation/unit_action_deck.dart';
import '../../../unit_actions/read_model/unit_action_view.dart';
import '../../../workers/application/worker_state.dart';
import '../../../workers/presentation/worker_improvement_confirmation.dart';
import '../../../workers/presentation/worker_panel.dart';
import '../../../workers/read_model/worker_view.dart';
import '../../application/map_interaction_state.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../../read_model/pending_action_view.dart';
import '../../read_model/player_map_view.dart';
import '../input/map_gamepad_navigation.dart';
import '../map_presentation_controller.dart';
import 'map_bottom_dock.dart';
import 'map_failure_messages.dart';
import 'map_gamepad_region.dart';
import 'map_selection_action_strip.dart';
import 'map_selection_section.dart';

part 'map_selection_decision_actions.dart';
part 'map_selection_feature_controls.dart';
part 'map_selection_movement_controls.dart';
part 'map_selection_toolbar.dart';
part 'map_selection_unit_details.dart';
part 'map_selection_feedback.dart';

final class MapSelectionOverlay extends StatefulWidget {
  const MapSelectionOverlay({
    required this.scene,
    required this.interaction,
    required this.controller,
    super.key,
  });

  final MapScene scene;
  final MapInteractionState interaction;
  final MapPresentationController controller;

  @override
  State<MapSelectionOverlay> createState() => _MapSelectionOverlayState();
}

final class _MapSelectionOverlayState extends State<MapSelectionOverlay> {
  final _cityPanelController = CityPanelController();
  var _detailRevision = 0;
  late Object _selectionIdentity;

  MapScene get scene => widget.scene;
  MapInteractionState get interaction => widget.interaction;
  MapPresentationController get controller => widget.controller;

  Object _identity(MapSelectionOverlay overlay) => (
    overlay.controller.clientSessionIdentity?.instance ?? overlay.controller,
    overlay.scene.map.mapId,
    overlay.scene.map.contentHash,
    overlay.scene.player.actorPlayerId,
    overlay.interaction.selected,
    overlay.interaction.selectedUnitId,
  );

  @override
  void initState() {
    super.initState();
    _selectionIdentity = _identity(widget);
  }

  @override
  void didUpdateWidget(MapSelectionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final identity = _identity(widget);
    if (_selectionIdentity != identity) {
      _cityPanelController.value = CityPanelView.summary;
      _detailRevision = 0;
    }
    _selectionIdentity = identity;
  }

  @override
  void dispose() {
    _cityPanelController.dispose();
    super.dispose();
  }

  void _openCityDetail(CityPanelView view) => setState(() {
    _cityPanelController.value = view;
    _detailRevision++;
  });

  @override
  Widget build(BuildContext context) {
    final selected = interaction.selected;
    if (selected == null) {
      return MapBottomDockLayout.commandOf(context) ?? const SizedBox.shrink();
    }
    final selectedUnitId = interaction.selectedUnitId;
    return MapGamepadRegion(
      section: MapHudSection.selectionActions,
      child: FirstTurnGuideTarget(
        anchor: FirstTurnGuideAnchor.selection,
        child: _MapSelectionPanel(
          selectionIdentity: _selectionIdentity,
          readOnly: controller.readOnly,
          coordinate: selected,
          interaction: interaction,
          unit: selectedUnitId == null
              ? null
              : scene.player.controlledUnitById(selectedUnitId),
          city: interaction.city?.cityId == null
              ? scene.player.cityAt(selected)
              : scene.player.cityById(interaction.city!.cityId!),
          player: scene.player,
          objectives: scene.map.objectives,
          tile: scene.map.tileAt(selected),
          onInspect: () => controller.inspectMapCoordinate(selected),
          cityPanelController: _cityPanelController,
          detailRequest: _detailRevision == 0 ? null : _detailRevision,
          onOpenCityDetail: _openCityDetail,
          actions: _selectionActions(interaction, controller),
          onToggleMoveTargeting: controller.canToggleMoveTargeting
              ? controller.toggleMoveTargeting
              : null,
          onUnitAction: controller.executeUnitAction,
          onUnitLogistics: controller.executeUnitLogistics,
          onWorkerAction: controller.executeWorkerAction,
          onWorkerOpenChanged: controller.setWorkerActionsOpen,
          onWorkerPreview: (kind) => controller.previewWorkerImprovement(
            interaction.worker!.unitId,
            kind,
          ),
          onConfirmCombat: controller.confirmCombat,
          onCityConquestAction: controller.setCityConquestAction,
          onOpenCityFounding: controller.openCityFounding,
          onToggleCityFoundingHex: controller.toggleCityFoundingHex,
          onConfirmCityFounding: controller.confirmCityFounding,
          onCancelCityFounding: controller.cancelCityFounding,
          onStartCityManagement: controller.startCityManagement,
          onCancelCityManagement: controller.cancelCityManagement,
          onOpenProduction: () {
            context.playGameSound(GameSoundCue.uiPanelOpen);
            controller.setProductionCatalogOpen(true);
          },
          onInspectCityStructure: controller.inspectProduction,
          onArtifactAction: controller.executeArtifactAction,
        ),
      ),
    );
  }
}

final class _MapSelectionPanel extends StatelessWidget {
  const _MapSelectionPanel({
    required this.selectionIdentity,
    required this.coordinate,
    required this.actions,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.city,
    required this.player,
    required this.objectives,
    required this.tile,
    required this.onInspect,
    required this.cityPanelController,
    required this.detailRequest,
    required this.onOpenCityDetail,
    required this.onToggleMoveTargeting,
    required this.onUnitAction,
    required this.onUnitLogistics,
    required this.onWorkerAction,
    required this.onWorkerOpenChanged,
    required this.onWorkerPreview,
    required this.onConfirmCombat,
    required this.onCityConquestAction,
    required this.onOpenCityFounding,
    required this.onToggleCityFoundingHex,
    required this.onConfirmCityFounding,
    required this.onCancelCityFounding,
    required this.onStartCityManagement,
    required this.onCancelCityManagement,
    required this.onOpenProduction,
    required this.onInspectCityStructure,
    required this.onArtifactAction,
  });

  final Object selectionIdentity;
  final MapHexCoordinate coordinate;
  final ({Widget? confirmation, Widget cancel})? actions;
  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final CityView? city;
  final PlayerMapView player;
  final List<MapObjectiveView> objectives;
  final MapTileView? tile;
  final VoidCallback onInspect;
  final CityPanelController cityPanelController;
  final Object? detailRequest;
  final ValueChanged<CityPanelView> onOpenCityDetail;
  final VoidCallback? onToggleMoveTargeting;
  final ValueChanged<UnitActionKindView> onUnitAction;
  final ValueChanged<UnitLogisticsActionView> onUnitLogistics;
  final ValueChanged<WorkerActionView> onWorkerAction;
  final ValueChanged<bool> onWorkerOpenChanged;
  final ValueChanged<FieldImprovementKind> onWorkerPreview;
  final VoidCallback onConfirmCombat;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final VoidCallback onOpenCityFounding;
  final ValueChanged<MapHexCoordinate> onToggleCityFoundingHex;
  final VoidCallback onConfirmCityFounding;
  final VoidCallback onCancelCityFounding;
  final ValueChanged<CityManagementMode> onStartCityManagement;
  final VoidCallback onCancelCityManagement;
  final VoidCallback onOpenProduction;
  final ValueChanged<ProductionTargetView> onInspectCityStructure;
  final ValueChanged<ArtifactActionView> onArtifactAction;

  @override
  Widget build(BuildContext context) => MapSelectionSection(
    title: _title(context.aonwL10n),
    leading: _thumbnail(context),
    subtitle: _subtitle(context.aonwL10n),
    contextLabels: _contextLabels(context.aonwL10n),
    onInspectContext: onInspect,
    toolbar: _toolbar(context),
    detailRequest: detailRequest,
    actions: actions?.confirmation,
    headerAction: _decisionOwnsToolbar ? actions?.cancel : null,
    identity: selectionIdentity,
    decisionOpen:
        interaction.route != null ||
        interaction.combat != null ||
        interaction.city?.founderUnitId != null ||
        interaction.city?.managementMode != null ||
        interaction.worker?.actionsOpen == true ||
        _feedbackOpen,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (interaction.selectedUnitId != null) _unitControls(),
        _SelectionFeatureControls(
          readOnly: readOnly,
          coordinate: coordinate,
          interaction: interaction,
          unit: unit,
          city: city,
          player: player,
          objectives: objectives,
          onConfirmCombat: onConfirmCombat,
          onCityConquestAction: onCityConquestAction,
          onToggleCityFoundingHex: onToggleCityFoundingHex,
          onConfirmCityFounding: onConfirmCityFounding,
          onCancelCityFounding: onCancelCityFounding,
          onStartCityManagement: onStartCityManagement,
          onCancelCityManagement: onCancelCityManagement,
          onInspectCityStructure: onInspectCityStructure,
          onArtifactAction: onArtifactAction,
          cityPanelController: cityPanelController,
        ),
      ],
    ),
  );

  String _title(AonwLocalizations l10n) {
    if (unit case final value?) {
      final kind = l10n.presentationName(value.kind.name);
      return value.name.isEmpty || value.name == kind
          ? kind
          : '${value.name} · $kind';
    }
    return city?.name ?? l10n.hexLabel(coordinate.col, coordinate.row);
  }

  List<String> _contextLabels(AonwLocalizations l10n) =>
      city != null && unit == null
      ? const []
      : [
          l10n.hexInspectionText('description'),
          if (tile != null) l10n.hexInspectionText('terrain'),
          if (unit == null && tile != null) ...[
            l10n.hexInspectionText('resources'),
            l10n.selectionContextImprovements,
          ],
        ];

  Widget? _thumbnail(BuildContext context) {
    final frame = unit != null
        ? MapSpriteCatalog.idleUnitSequence(unit!.kind).frame(0)
        : city != null
        ? MapSpriteCatalog.city(city!)
        : tile != null
        ? MapSpriteCatalog.terrainFrame(tile!.displayTerrain)
        : null;
    return frame == null
        ? null
        : ExcludeSemantics(
            child: AonwSpriteThumbnail(
              frame: frame,
              size:
                  42 +
                  ((MediaQuery.textScalerOf(context).scale(1) - 1) * 18).clamp(
                    0.0,
                    14.0,
                  ),
              fit: city != null && unit == null ? BoxFit.cover : BoxFit.contain,
            ),
          );
  }

  String _subtitle(AonwLocalizations l10n) {
    if (unit case final value?) {
      return '${l10n.unitDetailsMovement}: ${_movementLabel(l10n)}'
          '${value.hitPoints == null ? '' : ' · ${l10n.cityText('health')}: ${value.hitPoints}/${value.maximumHitPoints ?? value.hitPoints}'}';
    }
    if (city?.ownedDetails case final details?) {
      return '${l10n.cityText('population')}: ${details.population} · '
          '${l10n.hexLabel(coordinate.col, coordinate.row)}';
    }
    return tile == null
        ? ''
        : l10n.hexInspectionTerrain(tile!.displayTerrain.name);
  }

  String _movementLabel(AonwLocalizations l10n) {
    final state = interaction.actionDeck;
    final options = state?.loading == true ? null : state?.options;
    if (options == null) return '—';
    final format = NumberFormat('0.#', l10n.localeName);
    String points(int units) =>
        format.format(units / options.movementUnitsPerPoint);
    final current = points(options.movementUnits);
    final maximum = options.maximumMovementUnits;
    return maximum == null ? current : '$current/${points(maximum)}';
  }

  Widget _unitControls() => _SelectedUnitControls(
    readOnly: readOnly,
    interaction: interaction,
    unit: unit,
    cityNames: {for (final city in player.cities) city.id: city.name},
    onUnitAction: onUnitAction,
    onUnitLogistics: onUnitLogistics,
    onWorkerAction: onWorkerAction,
    onWorkerOpenChanged: onWorkerOpenChanged,
    onWorkerPreview: onWorkerPreview,
  );
}
