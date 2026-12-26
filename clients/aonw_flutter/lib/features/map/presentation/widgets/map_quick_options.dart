import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../diplomacy/presentation/diplomacy_copy.dart';
import '../../../settings/application/client_settings.dart';
import '../../../settings/presentation/client_settings_controller.dart';
import '../../../settings/presentation/client_settings_scope.dart';
import '../input/map_gamepad_navigation.dart';
import 'map_gamepad_region.dart';

part 'map_quick_options_rows.dart';

/// Live map controls share the settings store with the full settings screen.
/// The view selector only changes the current session.
final class MapQuickOptions extends StatefulWidget {
  const MapQuickOptions({
    required this.viewMode,
    required this.saveAction,
    required this.onClose,
    required this.onDiplomacy,
    required this.onOpenSettings,
    required this.onExit,
    super.key,
  });

  final Widget viewMode;
  final Widget? saveAction;
  final VoidCallback onClose;
  final VoidCallback onDiplomacy;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onExit;

  @override
  State<MapQuickOptions> createState() => _MapQuickOptionsState();
}

final class _MapQuickOptionsState extends State<MapQuickOptions> {
  var _layersOpen = false;

  @override
  Widget build(BuildContext context) {
    final bounds = _bounds(context);
    return Positioned(
      left: bounds.left,
      top: bounds.top,
      width: bounds.width,
      child: MapGamepadRegion(
        section: MapHudSection.menu,
        priority: MapGamepadPriority.popup,
        onCancel: widget.onClose,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) widget.onClose();
          },
          child: ConstrainedBox(
            key: const ValueKey('map-options-panel'),
            constraints: BoxConstraints(maxHeight: bounds.height),
            child: _panel(context),
          ),
        ),
      ),
    );
  }

  Rect _bounds(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final width = size.width - padding.horizontal;
    final height = size.height - padding.vertical;
    const inset = AonwMapStyle.inset;
    const top = inset + 50 + 14;
    final landscape = height < 520 && width > height;
    final reserve = landscape ? 92.0 : 132.0;
    final available = math.max(0.0, height - top - inset);
    return Rect.fromLTWH(
      padding.left + inset,
      padding.top + top,
      (width - 2 * inset).clamp(0, 400).toDouble(),
      math.min(
        available,
        (height - top - reserve).clamp(144.0, 640.0).toDouble(),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final l10n = context.aonwL10n;
    return Material(
      color: AonwMapStyle.surface,
      elevation: 4,
      shadowColor: const Color(0x55000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AonwMapStyle.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(19, 9, 19, 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _menuHeading(context, widget.onClose),
            if (widget.saveAction case final save?) ...[_divider, save],
            _divider,
            mapMenuRow(
              key: const ValueKey('open-diplomacy'),
              label: DiplomacyCopy.of(context).title,
              icon: Icons.handshake_outlined,
              onPressed: widget.onDiplomacy,
            ),
            _divider,
            ..._layers(context, l10n),
            if (widget.onOpenSettings case final open?) ...[
              _divider,
              mapMenuRow(
                key: const ValueKey('open-all-settings'),
                label: l10n.settingsTitle,
                icon: Icons.settings_outlined,
                onPressed: open,
              ),
            ],
            _divider,
            mapMenuRow(
              key: const ValueKey('map-menu'),
              label: l10n.backToMenu,
              icon: Icons.logout_rounded,
              onPressed: widget.onExit,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _layers(BuildContext context, AonwLocalizations l10n) {
    final controller = ClientSettingsScope.maybeControllerOf(context);
    return [
      Semantics(
        expanded: _layersOpen,
        child: mapMenuRow(
          key: const ValueKey('map-layers'),
          label: l10n.mapLayersTitle,
          icon: Icons.layers_outlined,
          expanded: _layersOpen,
          onPressed: () => setState(() => _layersOpen = !_layersOpen),
        ),
      ),
      // A stable focus group keeps dynamically inserted controls directly
      // after the layers button in the gamepad traversal order.
      FocusTraversalGroup(
        child: _layersOpen
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  widget.viewMode,
                  if (controller != null)
                    ..._QuickSettings(controller, l10n).controls(context),
                  const SizedBox(height: 8),
                ],
              )
            : const SizedBox.shrink(),
      ),
    ];
  }
}

Widget _section(IconData icon, String label) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Row(
    children: [
      Icon(icon, size: 14, color: AonwColorTokens.brand),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label.toUpperCase(),
          style: AonwTextStyles.labelSmall.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
      ),
    ],
  ),
);

typedef _Change = ClientSettings Function(ClientSettings current);

final class _QuickSettings {
  const _QuickSettings(this.controller, this.l10n);
  final ClientSettingsController controller;
  final AonwLocalizations l10n;

  ClientSettings get settings => controller.settings;

  VoidCallback? _apply(_Change change) => controller.isLoaded
      ? () => unawaited(controller.update(change(settings)))
      : null;

  List<Widget> controls(BuildContext context) {
    final roomy =
        MediaQuery.accessibleNavigationOf(context) ||
        MediaQuery.textScalerOf(context).scale(12) > 12;
    return [
      const SizedBox(height: 6),
      _overlays(),
      const SizedBox(height: 8),
      ..._visibility(roomy),
      ..._group(Icons.center_focus_strong, l10n.cameraSettings),
      ..._camera(),
      ..._group(Icons.movie_outlined, l10n.animationSettings),
      ..._animations(),
      ..._group(Icons.auto_mode, l10n.automationSettings),
      ..._automation(),
    ];
  }

  List<Widget> _group(IconData icon, String label) => [
    Divider(color: AonwColorTokens.brand.withAlpha(66)),
    _section(icon, label),
  ];

  Widget _overlays() {
    final map = settings.mapDisplay;
    return SegmentedButton<String>(
      multiSelectionEnabled: true,
      emptySelectionAllowed: true,
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: 'grid',
          label: Text(
            l10n.mapGrid,
            key: const ValueKey('quick-map-grid'),
            textAlign: TextAlign.center,
          ),
        ),
        ButtonSegment(
          value: 'walls',
          label: Text(
            l10n.mapElevationWalls,
            key: const ValueKey('quick-map-walls'),
            textAlign: TextAlign.center,
          ),
        ),
      ],
      selected: {
        if (map.showMapGrid) 'grid',
        if (map.showMapElevationWalls) 'walls',
      },
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        minimumSize: const Size(0, 30),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        selectedBackgroundColor: AonwColorTokens.textPrimary,
        selectedForegroundColor: AonwColorTokens.background,
        foregroundColor: AonwColorTokens.textSecondary,
        backgroundColor: AonwColorTokens.background.withAlpha(205),
        textStyle: AonwTextStyles.labelSmall,
      ),
      onSelectionChanged: controller.isLoaded
          ? (selection) {
              final next = settings.mapDisplay.copyWith(
                showMapGrid: selection.contains('grid'),
                showMapElevationWalls: selection.contains('walls'),
              );
              unawaited(controller.update(settings.copyWith(mapDisplay: next)));
            }
          : null,
    );
  }

  List<Widget> _visibility(bool roomy) {
    Widget row(
      String id,
      String label,
      bool enabled,
      ClientMapDisplaySettings Function(ClientMapDisplaySettings) toggle,
    ) => _toggle(
      id,
      label,
      enabled,
      (s) => s.copyWith(mapDisplay: toggle(s.mapDisplay)),
      compact: true,
      roomy: roomy,
    );
    return [
      row(
        'terrain',
        l10n.mapTerrainIcons,
        settings.showMapTerrainIcons,
        (m) => m.copyWith(showMapTerrainIcons: !m.showMapTerrainIcons),
      ),
      row(
        'resources',
        l10n.mapResourceIcons,
        settings.showMapResourceIcons,
        (m) => m.copyWith(showMapResourceIcons: !m.showMapResourceIcons),
      ),
      row(
        'height',
        l10n.mapHeightBadges,
        settings.showMapHeightBadges,
        (m) => m.copyWith(showMapHeightBadges: !m.showMapHeightBadges),
      ),
      row(
        'sites',
        l10n.mapCitySites,
        settings.showMapCitySites,
        (m) => m.copyWith(
          cityPlanning: m.cityPlanning.copyWith(
            showSites: !m.cityPlanning.showSites,
          ),
        ),
      ),
      row(
        'growth',
        l10n.mapCityGrowth,
        settings.showMapCityGrowth,
        (m) => m.copyWith(
          cityPlanning: m.cityPlanning.copyWith(
            showGrowth: !m.cityPlanning.showGrowth,
          ),
        ),
      ),
    ];
  }

  List<Widget> _camera() => [
    _toggle(
      'focus-own',
      l10n.focusOwnUnitMovement,
      settings.focusOwnUnitMovement,
      (s) => s.copyWith(focusOwnUnitMovement: !s.focusOwnUnitMovement),
    ),
    _toggle(
      'follow-own',
      l10n.followOwnUnitMovement,
      settings.followOwnUnitMovement,
      (s) => s.copyWith(followOwnUnitMovement: !s.followOwnUnitMovement),
    ),
    _toggle(
      'focus-foreign',
      l10n.focusForeignUnitMovement,
      settings.focusForeignUnitMovement,
      (s) => s.copyWith(focusForeignUnitMovement: !s.focusForeignUnitMovement),
    ),
    _toggle(
      'follow-foreign',
      l10n.followForeignUnitMovement,
      settings.followForeignUnitMovement,
      (s) =>
          s.copyWith(followForeignUnitMovement: !s.followForeignUnitMovement),
    ),
    _toggle(
      'cinematic',
      l10n.cinematicCamera,
      settings.cinematicCamera,
      (s) => s.copyWith(cinematicCamera: !s.cinematicCamera),
    ),
  ];

  List<Widget> _animations() => [
    _toggle(
      'movement',
      l10n.showUnitMovementAnimations,
      settings.showUnitMovementAnimations,
      (s) =>
          s.copyWith(showUnitMovementAnimations: !s.showUnitMovementAnimations),
    ),
    _toggle(
      'combat',
      l10n.showCombatAnimations,
      settings.showCombatAnimations,
      (s) => s.copyWith(showCombatAnimations: !s.showCombatAnimations),
    ),
    _toggle(
      'idle',
      l10n.showUnitIdleAnimations,
      settings.showUnitIdleAnimations,
      (s) => s.copyWith(showUnitIdleAnimations: !s.showUnitIdleAnimations),
    ),
    _toggle(
      'route',
      l10n.showRouteAnimations,
      settings.showRouteAnimations,
      (s) => s.copyWith(showRouteAnimations: !s.showRouteAnimations),
    ),
    _toggle(
      'smooth',
      l10n.smoothCameraMovement,
      settings.smoothCameraMovement,
      (s) => s.copyWith(smoothCameraMovement: !s.smoothCameraMovement),
    ),
  ];

  List<Widget> _automation() => [
    _toggle(
      'advance',
      l10n.advanceActions,
      settings.automation.advanceActions,
      (s) => s.copyWith(
        automation: s.automation.copyWith(
          advanceActions: !s.automation.advanceActions,
        ),
      ),
    ),
    _toggle(
      'end-turn',
      l10n.automaticEndTurn,
      settings.automation.endTurn,
      (s) => s.copyWith(
        automation: s.automation.copyWith(endTurn: !s.automation.endTurn),
      ),
    ),
  ];

  Widget _toggle(
    String id,
    String label,
    bool enabled,
    _Change change, {
    bool compact = false,
    bool roomy = false,
  }) {
    final color = enabled ? AonwColorTokens.success : AonwColorTokens.danger;
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 0 : 4),
      child: Semantics(
        toggled: enabled,
        child: TextButton(
          key: ValueKey('quick-map-$id'),
          onPressed: _apply(change),
          style: _style(
            color,
            enabled: enabled,
            roomy: roomy,
            compact: compact,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: AonwTextStyles.labelSmall.copyWith(
                    color: !compact && enabled
                        ? AonwColorTokens.brandLight
                        : AonwColorTokens.brand,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(_icon(compact, enabled), size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }

  IconData _icon(bool compact, bool enabled) {
    if (compact) return enabled ? Icons.check_rounded : Icons.close_rounded;
    return enabled ? Icons.check_circle_outline : Icons.error_outline;
  }

  ButtonStyle _style(
    Color color, {
    required bool compact,
    required bool enabled,
    required bool roomy,
  }) => TextButton.styleFrom(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: compact
        ? EdgeInsets.zero
        : const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
    minimumSize: Size(0, roomy ? 48 : (compact ? 20 : 32)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    side: compact
        ? BorderSide.none
        : BorderSide(color: color.withAlpha(enabled ? 135 : 80)),
    backgroundColor: compact
        ? Colors.transparent
        : color.withAlpha(enabled ? 26 : 20),
  );
}
