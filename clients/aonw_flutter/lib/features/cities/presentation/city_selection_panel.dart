import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_economy_widgets.dart';
import 'city_founding_confirmation.dart';
import 'city_founding_editor.dart';
import 'city_summary.dart';
import 'city_worked_tiles.dart';

final class CitySelectionPanel extends StatelessWidget {
  const CitySelectionPanel({
    required this.state,
    required this.city,
    required this.owner,
    this.development,
    this.foundingTerrainAt,
    required this.onToggleFoundingHex,
    required this.onConfirmFounding,
    required this.onCancelFounding,
    required this.onStartManagement,
    required this.onCancelManagement,
    required this.onOpenEconomy,
    this.onOpenStructures,
    this.onOpenObjectives,
    this.onOpenArtifacts,
    this.enabled = true,
    this.showFoundingActions = true,
    this.showManagementActions = true,
    this.showInspectionActions = true,
    super.key,
  });

  final CityState state;
  final CityView? city;
  final MatchParticipantView? owner;
  final Widget? development;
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
  final VoidCallback onOpenEconomy;
  final VoidCallback? onOpenStructures;
  final VoidCallback? onOpenObjectives;
  final VoidCallback? onOpenArtifacts;

  static List<Widget> toolbarActions(
    BuildContext context, {
    required CityState state,
    required bool enabled,
    required ValueChanged<CityManagementMode> onStartManagement,
    required VoidCallback onCancelManagement,
    VoidCallback? onOpenEconomy,
    VoidCallback? onOpenStructures,
    VoidCallback? onOpenArtifacts,
    VoidCallback? onOpenObjectives,
  }) {
    final inspection = state.inspection;
    if (inspection == null && state.managementMode == null) return const [];
    final management = _CityManagementControls(
      mode: state.managementMode,
      expansionAvailable: inspection?.expansion.candidates.isNotEmpty ?? false,
      enabled: enabled && !state.commandPending && !state.loading,
      onStart: onStartManagement,
      onCancel: onCancelManagement,
    ).toolbarActions(context);
    if (state.managementMode != null && AonwHudFrame.reservesMenu(context)) {
      return management;
    }
    return [
      ..._inspectionActions(
        context,
        onOpenEconomy,
        onOpenStructures,
        onOpenArtifacts,
        onOpenObjectives,
      ),
      ...management,
    ];
  }

  static List<Widget> _inspectionActions(
    BuildContext context,
    VoidCallback? onOpenEconomy,
    VoidCallback? onOpenStructures,
    VoidCallback? onOpenArtifacts,
    VoidCallback? onOpenObjectives,
  ) {
    final l10n = context.aonwL10n;
    return [
      if (onOpenEconomy != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-economy'),
          label: l10n.selectionAction('economy'),
          tooltip: CityEconomyCopy.of(context).text(CityEconomyText.title),
          icon: AonwToolbarIconData.stats,
          onPressed: onOpenEconomy,
        ),
      if (onOpenStructures != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-structures'),
          label: l10n.selectionAction('buildings'),
          tooltip: CityCopy.of(context).text(CityText.completedStructures),
          icon: AonwToolbarIconData.city,
          onPressed: onOpenStructures,
        ),
      if (onOpenArtifacts != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-artifacts'),
          label: l10n.selectionAction('artifacts'),
          tooltip: context.aonwL10n.cityStoredArtifacts,
          icon: AonwToolbarIconData.artifact,
          onPressed: onOpenArtifacts,
        ),
      if (onOpenObjectives != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-objectives'),
          label: l10n.selectionAction('objectives'),
          tooltip: context.aonwL10n.objectivesTitle,
          icon: AonwToolbarIconData.flag,
          onPressed: onOpenObjectives,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final options = _currentFoundingOptions;
    final editingTiles = _editingTiles(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (options == null && !editingTiles) ...[
          const SizedBox(height: AonwSpacing.sm),
          ?_activeManagement(),
          _header(context),
        ],
        if (state.loading)
          AonwProgressIndicator(
            semanticLabel: copy.text(CityText.loading),
            compact: true,
          ),
        ..._foundingControls(options),
        if (state.inspection case final inspection?)
          _inspection(inspection, editingTiles),
        if (showManagementActions) ?development,
        if (state.commandPending)
          AonwProgressIndicator(
            semanticLabel: copy.text(CityText.executing),
            compact: true,
          ),
        if (state.failure case final failure?) _failure(context, failure),
      ],
    );
    return _panel(copy, content, editingTiles);
  }

  Widget _panel(CityCopy copy, Widget content, bool editingTiles) {
    // Founding and tile assignment already scroll above pinned actions.
    final inOrderCard = !showFoundingActions && state.founderUnitId != null;
    return Semantics(
      container: true,
      liveRegion: true,
      label: copy.text(CityText.title),
      child: inOrderCard || editingTiles
          ? content
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: SingleChildScrollView(child: content),
            ),
    );
  }

  Widget _inspection(CityInspectionView inspection, bool editingTiles) {
    if (editingTiles) return CityWorkedTiles(inspection: inspection);
    return _OwnedCityInspection(
      state: state,
      inspection: inspection,
      enabled: enabled && !state.commandPending,
      onStartManagement: onStartManagement,
      onCancelManagement: onCancelManagement,
      onOpenEconomy: onOpenEconomy,
      onOpenStructures: onOpenStructures,
      onOpenObjectives: onOpenObjectives,
      onOpenArtifacts: onOpenArtifacts,
      showManagementActions: showManagementActions,
      showInspectionActions: showInspectionActions,
    );
  }

  bool _editingTiles(BuildContext context) =>
      !showManagementActions &&
      state.managementMode == CityManagementMode.workedHexes &&
      AonwHudFrame.reservesMenu(context);

  CityFoundingOptionsView? get _currentFoundingOptions {
    final options = state.foundingOptions;
    return options?.founderUnitId == state.founderUnitId ? options : null;
  }

  List<Widget> _foundingControls(CityFoundingOptionsView? options) => [
    if (options != null)
      CityFoundingEditor(
        key: ValueKey(options.founderUnitId),
        options: options,
        terrainAt: foundingTerrainAt,
        onToggle: enabled && !state.commandPending && !state.loading
            ? onToggleFoundingHex
            : null,
      ),
    if (showFoundingActions && state.founderUnitId != null)
      CityFoundingConfirmation(
        state: state,
        enabled: enabled,
        onConfirm: onConfirmFounding,
        onCancel: onCancelFounding,
      ),
  ];

  Widget? _activeManagement() {
    if (state.managementMode == null || state.inspection == null) return null;
    return _CityManagementControls(
      mode: state.managementMode,
      expansionAvailable: false,
      enabled: enabled && !state.commandPending,
      onStart: onStartManagement,
      onCancel: onCancelManagement,
      showActions: showManagementActions,
    );
  }

  Widget _header(BuildContext context) => switch (city) {
    final city? => CitySummary(
      city: city,
      owner: owner,
      economy: state.inspection?.economy,
      // Keep local actions above the fold if no separate HUD toolbar exists.
      development: showManagementActions ? null : development,
    ),
    null => Row(
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.flag,
          size: 20,
          color: AonwColorTokens.success,
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: AonwModalHeading(
            label: CityCopy.of(context).text(CityText.foundingTitle),
            accent: AonwColorTokens.brand,
            wrap: true,
          ),
        ),
      ],
    ),
  };

  Widget _failure(BuildContext context, CityFailureView failure) => Text(
    CityCopy.of(context).failure(failure),
    key: const ValueKey('city-error'),
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}

final class _OwnedCityInspection extends StatelessWidget {
  const _OwnedCityInspection({
    required this.state,
    required this.inspection,
    required this.enabled,
    required this.onStartManagement,
    required this.onCancelManagement,
    required this.onOpenEconomy,
    required this.onOpenStructures,
    required this.onOpenObjectives,
    required this.onOpenArtifacts,
    required this.showManagementActions,
    required this.showInspectionActions,
  });

  final CityState state;
  final CityInspectionView inspection;
  final bool enabled;
  final ValueChanged<CityManagementMode> onStartManagement;
  final VoidCallback onCancelManagement;
  final VoidCallback onOpenEconomy;
  final VoidCallback? onOpenStructures;
  final VoidCallback? onOpenObjectives;
  final VoidCallback? onOpenArtifacts;
  final bool showManagementActions;
  final bool showInspectionActions;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final worked = inspection.workedHexes;
    final cityYield = inspection.economy.netYield;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AonwSpacing.sm,
          runSpacing: AonwSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              copy.text(CityText.cityYield),
              style: AonwTextStyles.sectionHeader,
            ),
            CityYieldValues(value: cityYield),
          ],
        ),
        const SizedBox(height: AonwSpacing.xs),
        Text(
          '${copy.text(CityText.workedHexes)}: '
          '${worked.effectiveHexes.length}/${worked.limit}',
          style: AonwTextStyles.body,
        ),
        if (state.managementMode == null)
          _CityManagementControls(
            mode: state.managementMode,
            expansionAvailable: inspection.expansion.candidates.isNotEmpty,
            enabled: enabled,
            onStart: onStartManagement,
            onCancel: onCancelManagement,
            showActions: showManagementActions,
          ),
        if (showInspectionActions) _inspectionActions(context),
      ],
    );
  }

  Widget _inspectionActions(BuildContext context) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    children: [
      OutlinedButton.icon(
        key: const ValueKey('open-city-economy'),
        onPressed: onOpenEconomy,
        icon: const Icon(Icons.analytics_outlined),
        label: Text(CityEconomyCopy.of(context).text(CityEconomyText.title)),
      ),
      if (onOpenArtifacts != null)
        OutlinedButton.icon(
          key: const ValueKey('open-city-artifacts'),
          onPressed: onOpenArtifacts,
          icon: const Icon(Icons.diamond_outlined),
          label: Text(context.aonwL10n.cityStoredArtifacts),
        ),
      if (onOpenObjectives != null)
        OutlinedButton.icon(
          key: const ValueKey('open-city-objectives'),
          onPressed: onOpenObjectives,
          icon: const Icon(Icons.flag_outlined),
          label: Text(context.aonwL10n.objectivesTitle),
        ),
      if (onOpenStructures != null)
        OutlinedButton.icon(
          key: const ValueKey('open-city-structures'),
          onPressed: onOpenStructures,
          icon: const Icon(Icons.account_balance),
          label: Text(CityCopy.of(context).text(CityText.completedStructures)),
        ),
    ],
  );
}

final class _CityManagementControls extends StatelessWidget {
  const _CityManagementControls({
    required this.mode,
    required this.expansionAvailable,
    required this.enabled,
    required this.onStart,
    required this.onCancel,
    this.showActions = true,
  });

  final CityManagementMode? mode;
  final bool expansionAvailable;
  final bool enabled;
  final ValueChanged<CityManagementMode> onStart;
  final VoidCallback onCancel;
  final bool showActions;

  VoidCallback? get _startWorkedHexes =>
      enabled ? () => onStart(CityManagementMode.workedHexes) : null;

  VoidCallback? get _startExpansion => enabled && expansionAvailable
      ? () => onStart(CityManagementMode.expansion)
      : null;

  VoidCallback? get _cancel => enabled ? onCancel : null;

  List<Widget> toolbarActions(BuildContext context) {
    final copy = CityCopy.of(context);
    if (mode != null) {
      final live = AonwHudFrame.reservesMenu(context);
      return [
        AonwToolbarButton(
          key: const ValueKey('cancel-city-management'),
          label: live ? copy.text(CityText.finish) : null,
          tooltip: copy.text(CityText.managementCancel),
          icon: live
              ? AonwToolbarIconData.checkCircle
              : AonwToolbarIconData.close,
          prominent: live,
          selected: !live,
          danger: !live,
          showLabel: true,
          onPressed: _cancel,
        ),
      ];
    }
    return [
      AonwToolbarButton(
        key: const ValueKey('start-worked-hex-management'),
        label: context.aonwL10n.selectionAction('tiles'),
        tooltip: copy.text(CityText.workedHexSelect),
        icon: AonwToolbarIconData.workedHexes,
        onPressed: _startWorkedHexes,
      ),
      AonwToolbarButton(
        key: const ValueKey('start-expansion-management'),
        label: context.aonwL10n.selectionAction('expand'),
        tooltip: copy.text(CityText.expansionSelect),
        icon: AonwToolbarIconData.growth,
        onPressed: _startExpansion,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final activeMode = mode;
    if (activeMode != null) {
      final hint = activeMode == CityManagementMode.workedHexes
          ? CityText.workedHexHint
          : CityText.expansionHint;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.text(hint),
            style: AonwTextStyles.bodyStrong.copyWith(
              color: AonwColorTokens.brandLight,
            ),
          ),
          if (showActions)
            OutlinedButton.icon(
              key: const ValueKey('cancel-city-management'),
              onPressed: _cancel,
              icon: const Icon(Icons.close),
              label: Text(copy.text(CityText.managementCancel)),
            ),
        ],
      );
    }
    if (!showActions) return const SizedBox.shrink();
    return Wrap(
      spacing: AonwSpacing.xs,
      runSpacing: AonwSpacing.xs,
      children: [
        FilledButton.icon(
          key: const ValueKey('start-worked-hex-management'),
          onPressed: _startWorkedHexes,
          icon: const Icon(Icons.grid_view),
          label: Text(copy.text(CityText.workedHexSelect)),
        ),
        OutlinedButton.icon(
          key: const ValueKey('start-expansion-management'),
          onPressed: _startExpansion,
          icon: const Icon(Icons.open_in_full),
          label: Text(copy.text(CityText.expansionSelect)),
        ),
      ],
    );
  }
}
