import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../objectives/presentation/victory_guidance_card.dart';
import 'resource_details.dart';
import 'resource_strip.dart';
import 'strategic_resource_panel.dart';

final class ResourceOverlay extends StatelessWidget {
  const ResourceOverlay({
    required this.player,
    required this.open,
    required this.onOpen,
    required this.onClose,
    this.onCity,
    this.onTradePartner,
    super.key,
  });
  final PlayerMapView player;
  final ResourcePopup? open;
  final ValueChanged<ResourcePopup>? onOpen;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final ValueChanged<String>? onTradePartner;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (open != null)
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('resource-dismiss'),
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            excludeFromSemantics: true,
          ),
        ),
      Positioned(
        key: const ValueKey('resource-strip-position'),
        top: MediaQuery.paddingOf(context).top + 6,
        left: AonwHudFrame.reservesMenu(context) ? 84 : 8,
        right: 8,
        child: Align(
          alignment: Alignment.topRight,
          child: ResourceStrip(player: player, open: open, onOpen: onOpen),
        ),
      ),
      if (open case final kind?)
        Positioned(
          top: MediaQuery.paddingOf(context).top + 62,
          right: 12,
          bottom: MediaQuery.paddingOf(context).bottom + 12,
          width: math.min(
            kind == ResourcePopup.resources ? 920 : 480,
            MediaQuery.sizeOf(context).width - 24,
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: MapGamepadRegion(
              section: MapHudSection.topResources,
              priority: MapGamepadPriority.popup,
              onCancel: onClose,
              scrollBeforeFocus: true,
              child: kind == ResourcePopup.resources
                  ? StrategicResourcePanel(
                      player: player,
                      onClose: onClose,
                      onCity: onCity,
                      onTradePartner: onTradePartner,
                    )
                  : _ResourcePanel(
                      player: player,
                      kind: kind,
                      onClose: onClose,
                    ),
            ),
          ),
        ),
    ],
  );
}

final class _ResourcePanel extends StatelessWidget {
  const _ResourcePanel({
    required this.player,
    required this.kind,
    required this.onClose,
  });
  final PlayerMapView player;
  final ResourcePopup kind;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final details = resourceDetails(player, kind, l10n);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: AonwHudSurface(
        key: ValueKey('resource-details-${kind.name}'),
        elevation: AonwHudElevation.floating,
        semanticLabel: l10n.resourceText(kind.name),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.resourceText(kind.name),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey('close-resource-details'),
                  autofocus: true,
                  tooltip: l10n.resourceText('close'),
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AonwSpacing.xs),
                child: Column(
                  children: [
                    if (kind == ResourcePopup.victory) ...[
                      VictoryGuidanceCard(
                        guidance: player.victory.guidance,
                        playerNames: {
                          for (final value in player.participants)
                            value.id: value.name,
                        },
                      ),
                      const SizedBox(height: AonwSpacing.md),
                    ],
                    if (details.isEmpty) Text(l10n.resourceText('empty')),
                    for (final detail in details) _detailRow(context, detail),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, ResourceDetail detail) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
    child: MergeSemantics(
      child: detail.warning
          ? _warning(detail)
          : LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 320 ||
                    MediaQuery.textScalerOf(context).scale(14) > 20;
                final value = Text(
                  detail.value,
                  textAlign: stacked ? TextAlign.start : TextAlign.end,
                  style: const TextStyle(
                    fontFeatures: AonwTypography.tabularFigures,
                  ),
                );
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AonwSpacing.xs,
                    children: [
                      Text(
                        detail.label,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      value,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: Text(detail.label)),
                    const SizedBox(width: AonwSpacing.md),
                    Expanded(flex: 2, child: value),
                  ],
                );
              },
            ),
    ),
  );

  Widget _warning(ResourceDetail detail) => Semantics(
    container: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          size: 20,
          color: AonwColorTokens.warning,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${detail.label}: ${detail.value}',
            style: const TextStyle(color: AonwColorTokens.warning),
          ),
        ),
      ],
    ),
  );
}
