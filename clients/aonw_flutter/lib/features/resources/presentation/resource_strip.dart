import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../onboarding/presentation/first_turn_guide_targets.dart';
import 'resource_bar.dart';
import 'resource_pill.dart';
import 'resource_popup.dart';
import 'victory_status_copy.dart';

export 'resource_pill.dart' show signedResourceAmount;
export 'resource_popup.dart';

final class ResourceStrip extends StatelessWidget {
  const ResourceStrip({
    required this.player,
    required this.open,
    required this.onOpen,
    this.menu,
    this.onClose,
    super.key,
  });
  final Widget? menu;
  final VoidCallback? onClose;
  final PlayerMapView player;
  final ResourcePopup? open;
  final ValueChanged<ResourcePopup>? onOpen;

  @override
  Widget build(BuildContext context) {
    final grouped = menu != null || AonwHudFrame.reservesMenu(context);
    final counters = MapGamepadRegion(
      section: MapHudSection.topResources,
      child: FirstTurnGuideTarget(
        anchor: FirstTurnGuideAnchor.resources,
        child: grouped ? _counters(context) : _fullStrip(context),
      ),
    );
    if (!grouped) return counters;
    return ResourceBar(
      menu: menu,
      onDismiss: open == null ? null : onClose,
      counters: counters,
    );
  }

  Widget _counters(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const resources = [
        ResourcePopup.gold,
        ResourcePopup.science,
        ResourcePopup.stability,
      ];
      final minimum = resources.length * AonwSizes.minimumInteractive;
      final width = math.max(
        constraints.maxWidth,
        minimum + AonwSizes.minimumInteractive,
      );
      final row = Row(
        children: [
          for (final kind in resources)
            Expanded(child: _counter(kind, context)),
          const ResourceBarDivider(),
          SizedBox(
            width: math.min(width * 0.35, width - minimum),
            child: _counter(ResourcePopup.turn, context),
          ),
        ],
      );
      if (width <= constraints.maxWidth) return row;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: width, child: row),
      );
    },
  );

  Widget _counter(ResourcePopup kind, BuildContext context) {
    final text = context.aonwL10n;
    final turn = kind == ResourcePopup.turn;
    final warning = turn
        ? [
            ?_warning(ResourcePopup.resources, text),
            ?_warning(ResourcePopup.victory, text),
          ].join(' · ')
        : _warning(kind, text);
    return ResourceBarCounter(
      key: ValueKey('resource-${kind.name}'),
      kind: kind,
      value: _value(kind, context),
      color: _color(kind),
      warning: warning,
      delta: kind == ResourcePopup.gold
          ? player.economy.forecast.netPerTurn
          : null,
      active: open == kind,
      onPressed: onOpen == null ? null : () => onOpen!(kind),
    );
  }

  Widget _fullStrip(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    reverse: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final kind in ResourcePopup.values)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: ResourcePill(
              key: ValueKey('resource-${kind.name}'),
              label: context.aonwL10n.resourceText(kind.name),
              value: _value(kind, context),
              warning: _warning(kind, context.aonwL10n),
              delta: kind == ResourcePopup.gold
                  ? player.economy.forecast.netPerTurn
                  : null,
              icon: kind,
              color: _color(kind),
              active: open == kind,
              onPressed: onOpen == null ? null : () => onOpen!(kind),
            ),
          ),
      ],
    ),
  );

  String _value(ResourcePopup kind, BuildContext context) => switch (kind) {
    ResourcePopup.gold => '${player.economy.gold}',
    ResourcePopup.science => signedResourceAmount(
      player.research.sciencePerTurn,
    ),
    ResourcePopup.stability => signedResourceAmount(
      player.economy.forecast.stability.effectiveNet,
    ),
    ResourcePopup.resources =>
      '${player.economy.strategicResourceInventory.availableTypeCount}/${player.economy.strategicResourceInventory.balances.length}',
    ResourcePopup.turn => '${player.turnView.number}',
    ResourcePopup.victory => victoryPillLabel(
      player,
      context.aonwL10n,
      landscape: false,
      compact: MediaQuery.sizeOf(context).width < 520,
    ),
  };

  String? _warning(
    ResourcePopup kind,
    AonwLocalizations l10n,
  ) => switch (kind) {
    ResourcePopup.gold
        when player.economy.forecast.treasuryWarning !=
            TreasuryWarningView.none =>
      l10n.resourceText(player.economy.forecast.treasuryWarning.name),
    ResourcePopup.resources
        when player.economy.strategicResourceShortages.isNotEmpty =>
      '${l10n.resourceText('shortage')}: ${player.economy.strategicResourceShortages.map((resource) => l10n.presentationName(resource.name)).join(', ')}',
    ResourcePopup.victory when player.victory.status.critical =>
      l10n.resourceText('victoryCritical'),
    _ => null,
  };

  bool _hasWarning(ResourcePopup kind) => switch (kind) {
    ResourcePopup.gold =>
      player.economy.forecast.treasuryWarning != TreasuryWarningView.none,
    ResourcePopup.resources =>
      player.economy.strategicResourceShortages.isNotEmpty,
    ResourcePopup.victory => player.victory.status.critical,
    _ => false,
  };

  Color _color(ResourcePopup kind) {
    if (_hasWarning(kind)) return AonwColorTokens.danger;
    return switch (kind) {
      ResourcePopup.science => AonwColorTokens.scienceAccent,
      ResourcePopup.gold when menu != null => AonwMapStyle.gold,
      ResourcePopup.resources => AonwColorTokens.resourcesAccent,
      ResourcePopup.stability => _stabilityColor(),
      _ => AonwColorTokens.brandLight,
    };
  }

  Color _stabilityColor() => switch (player.economy.forecast.stability.band) {
    PlayerStabilityBandView.content => AonwColorTokens.success,
    PlayerStabilityBandView.stable => AonwColorTokens.brandLight,
    PlayerStabilityBandView.strained => AonwColorTokens.warning,
    PlayerStabilityBandView.unrest => AonwColorTokens.danger,
  };
}
