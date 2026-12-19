import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../../l10n/l10n.dart';
import '../../../diplomacy/presentation/diplomacy_copy.dart';
import '../../../settings/application/client_settings.dart';
import '../../../settings/presentation/client_settings_controller.dart';
import '../../../settings/presentation/client_settings_scope.dart';
import '../input/map_gamepad_navigation.dart';
import 'map_gamepad_region.dart';

/// Live map controls share the settings store with the full settings screen.
/// The view selector only changes the current session.
final class MapQuickOptions extends StatelessWidget {
  const MapQuickOptions({
    required this.viewMode,
    required this.saveAction,
    required this.onClose,
    required this.onDiplomacy,
    required this.onOpenSettings,
    super.key,
  });

  final Widget viewMode;
  final Widget? saveAction;
  final VoidCallback onClose;
  final VoidCallback onDiplomacy;
  final VoidCallback onOpenSettings;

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
        onCancel: onClose,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) onClose();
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
    final phone = width < 520 && height >= width;
    final landscape = height < 520 && width > height;
    final panelWidth = phone ? 286.0 : (landscape ? 280.0 : 292.0);
    final left =
        AonwHudSideMenuLayout.left(context) +
        AonwHudSideMenuLayout.railExtent +
        (width < 700 || landscape ? 8 : 10);
    final top = AonwHudSideMenuLayout.top(context);
    final maxHeight = _availableHeight(
      available: size.height - top - padding.bottom,
      overlapsDeck:
          left + panelWidth > padding.left + math.max(0, (width - 840) / 2),
      phone: phone,
      landscape: landscape,
    );
    return Rect.fromLTWH(
      left,
      top,
      math.min(panelWidth, math.max(0, size.width - left - padding.right - 8)),
      maxHeight,
    );
  }

  // Keep the command deck visible while the options list scrolls.
  double _availableHeight({
    required double available,
    required bool overlapsDeck,
    required bool phone,
    required bool landscape,
  }) {
    final reserve = landscape ? 92 : (overlapsDeck ? 188 : 24);
    final cap = landscape ? 420.0 : (phone ? 560.0 : 720.0);
    return math.min(
      math.max(0.0, available - 8),
      (available - reserve).clamp(112.0, cap).toDouble(),
    );
  }

  Widget _heading(BuildContext context, AonwLocalizations l10n) => Row(
    children: [
      Expanded(
        child: AonwModalHeading(
          label: l10n.settingsTitle.toUpperCase(),
          accent: AonwColorTokens.brand,
          wrap: true,
        ),
      ),
      IconButton(
        key: const ValueKey('close-map-options'),
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        style: IconButton.styleFrom(
          side: BorderSide.none,
          backgroundColor: Colors.transparent,
          minimumSize: const Size.square(44),
        ),
        icon: const Icon(Icons.close, size: 16),
        onPressed: onClose,
      ),
    ],
  );

  Widget _panel(BuildContext context) {
    final l10n = context.aonwL10n;
    final controller = ClientSettingsScope.maybeControllerOf(context);
    final contrast = MediaQuery.highContrastOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(contrast ? 255 : 235),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AonwColorTokens.brand.withAlpha(contrast ? 240 : 110),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, l10n),
            _section(Icons.layers_outlined, l10n.mapAppearanceSettings),
            viewMode,
            if (controller != null)
              ..._QuickSettings(controller, l10n).controls(context),
            Divider(color: AonwColorTokens.brand.withAlpha(66)),
            OutlinedButton.icon(
              key: const ValueKey('open-all-settings'),
              onPressed: onOpenSettings,
              icon: const Icon(Icons.settings_outlined),
              label: Text(l10n.openSettings),
            ),
            OutlinedButton.icon(
              key: const ValueKey('open-diplomacy'),
              onPressed: onDiplomacy,
              icon: const Icon(Icons.handshake),
              label: Text(DiplomacyCopy.of(context).title),
            ),
            ?saveAction,
          ],
        ),
      ),
    );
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
