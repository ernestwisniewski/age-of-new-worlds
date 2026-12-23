import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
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
import 'city_summary.dart';

final class CitySelectionPanel extends StatelessWidget {
  const CitySelectionPanel({
    required this.state,
    required this.city,
    required this.owner,
    this.development,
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
    if (inspection == null) return const [];
    return [
      if (onOpenEconomy != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-economy'),
          tooltip: CityEconomyCopy.of(context).text(CityEconomyText.title),
          icon: AonwToolbarIconData.stats,
          onPressed: onOpenEconomy,
        ),
      if (onOpenStructures != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-structures'),
          tooltip: CityCopy.of(context).text(CityText.completedStructures),
          icon: AonwToolbarIconData.city,
          onPressed: onOpenStructures,
        ),
      if (onOpenArtifacts != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-artifacts'),
          tooltip: context.aonwL10n.cityStoredArtifacts,
          icon: AonwToolbarIconData.artifact,
          onPressed: onOpenArtifacts,
        ),
      if (onOpenObjectives != null)
        AonwToolbarButton(
          key: const ValueKey('open-city-objectives'),
          tooltip: context.aonwL10n.objectivesTitle,
          icon: AonwToolbarIconData.flag,
          onPressed: onOpenObjectives,
        ),
      ..._CityManagementControls(
        mode: state.managementMode,
        expansionAvailable: inspection.expansion.candidates.isNotEmpty,
        enabled: enabled && !state.commandPending,
        onStart: onStartManagement,
        onCancel: onCancelManagement,
      ).toolbarActions(context),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      label: copy.text(CityText.title),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AonwSpacing.sm),
              ?_activeManagement(),
              _header(context),
              if (state.loading)
                AonwProgressIndicator(
                  semanticLabel: copy.text(CityText.loading),
                  compact: true,
                ),
              if (state.foundingOptions case final options?)
                _FoundingEditor(
                  state: state,
                  options: options,
                  enabled: enabled && !state.commandPending,
                  onToggle: onToggleFoundingHex,
                  onConfirm: onConfirmFounding,
                  onCancel: onCancelFounding,
                  showActions: showFoundingActions,
                ),
              if (state.inspection case final inspection?)
                _OwnedCityInspection(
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
                ),
              if (showManagementActions) ?development,
              if (state.commandPending)
                AonwProgressIndicator(
                  semanticLabel: copy.text(CityText.executing),
                  compact: true,
                ),
              if (state.failure case final failure?) _failure(context, failure),
            ],
          ),
        ),
      ),
    );
  }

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

final class _FoundingEditor extends StatelessWidget {
  const _FoundingEditor({
    required this.state,
    required this.options,
    required this.enabled,
    required this.onToggle,
    required this.onConfirm,
    required this.onCancel,
    required this.showActions,
  });

  final CityState state;
  final CityFoundingOptionsView options;
  final bool enabled;
  final ValueChanged<MapHexCoordinate> onToggle;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final choices = <MapHexCoordinate>{
      ...state.foundingSelection,
      ...options.availableControlledHexes,
    }.toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${copy.text(CityText.foundingSelection)}: '
          '${state.foundingSelection.length}/'
          '${options.requiredControlledHexes}',
          style: AonwTextStyles.bodyStrong,
        ),
        Wrap(
          spacing: AonwSpacing.xs,
          runSpacing: AonwSpacing.xs,
          children: [for (final coordinate in choices) _tile(coordinate)],
        ),
        if (showActions)
          CityFoundingConfirmation(
            state: state,
            enabled: enabled,
            onConfirm: onConfirm,
            onCancel: onCancel,
          ),
      ],
    );
  }

  Widget _tile(MapHexCoordinate coordinate) {
    final selected = state.foundingSelection.contains(coordinate);
    final accent = selected ? AonwColorTokens.success : AonwColorTokens.brand;
    return FilterChip(
      label: Text('${coordinate.col}, ${coordinate.row}'),
      labelStyle: AonwTextStyles.bodyStrong,
      selected: selected,
      backgroundColor: AonwColorTokens.chipSurface,
      selectedColor: AonwColorTokens.successSubtle,
      checkmarkColor: AonwColorTokens.successLight,
      side: BorderSide(color: accent.withAlpha(selected ? 190 : 95)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      onSelected: enabled && !state.loading
          ? (_) => onToggle(coordinate)
          : null,
    );
  }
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
      return [
        AonwToolbarButton(
          key: const ValueKey('cancel-city-management'),
          tooltip: copy.text(CityText.managementCancel),
          icon: AonwToolbarIconData.close,
          selected: true,
          danger: true,
          showLabel: true,
          onPressed: _cancel,
        ),
      ];
    }
    return [
      AonwToolbarButton(
        key: const ValueKey('start-worked-hex-management'),
        tooltip: copy.text(CityText.workedHexSelect),
        icon: AonwToolbarIconData.workedHexes,
        onPressed: _startWorkedHexes,
      ),
      AonwToolbarButton(
        key: const ValueKey('start-expansion-management'),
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
