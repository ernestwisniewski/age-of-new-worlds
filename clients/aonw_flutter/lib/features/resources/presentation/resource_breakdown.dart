import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../../objectives/presentation/victory_guidance_card.dart';
import 'resource_breakdown_card.dart';
import 'resource_details.dart';
import 'resource_icon.dart';
import 'resource_popup.dart';
import 'victory_status_copy.dart';

/// The HUD leaves landscape maps visible behind a compact top-right popup.
final class ResourceBreakdown extends StatelessWidget {
  const ResourceBreakdown({
    required this.player,
    required this.kind,
    required this.onClose,
    required this.onCity,
    this.onOpenEconomy,
    this.onOpen,
    this.turnTimeline,
    super.key,
  });

  final PlayerMapView player;
  final ResourcePopup kind;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final VoidCallback? onOpenEconomy;
  final ValueChanged<ResourcePopup>? onOpen;
  final Widget? turnTimeline;

  Color get _accent => switch (kind) {
    ResourcePopup.resources => AonwColorTokens.resourcesAccent,
    ResourcePopup.science => AonwColorTokens.scienceAccent,
    ResourcePopup.stability => _stabilityAccent,
    ResourcePopup.victory =>
      player.victory.status.critical
          ? AonwColorTokens.warning
          : AonwColorTokens.info,
    _ => AonwColorTokens.brand,
  };

  Color get _stabilityAccent =>
      switch (player.economy.forecast.stability.band) {
        PlayerStabilityBandView.content => AonwColorTokens.success,
        PlayerStabilityBandView.stable => AonwColorTokens.brand,
        PlayerStabilityBandView.strained => AonwColorTokens.warning,
        PlayerStabilityBandView.unrest => AonwColorTokens.danger,
      };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final sheet =
          bounds.maxWidth < 520 && bounds.maxHeight >= bounds.maxWidth;
      final panel = _panel(context, sheet);
      final strategic = kind == ResourcePopup.resources;
      return SafeArea(
        child: Align(
          alignment: sheet ? Alignment.bottomCenter : _popoverAlignment,
          child: Padding(
            padding: sheet
                ? const EdgeInsets.fromLTRB(10, 0, 10, 10)
                : EdgeInsets.fromLTRB(12, onOpen == null ? 50 : 70, 12, 0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: sheet
                    ? bounds.maxWidth - 20
                    : (strategic ? 430 : 330),
                maxHeight: sheet
                    ? bounds.maxHeight * 0.72
                    : (strategic ? 560 : 380),
              ),
              child: sheet
                  ? _BreakdownSheet(onClose: onClose, child: panel)
                  : panel,
            ),
          ),
        ),
      );
    },
  );

  Alignment get _popoverAlignment =>
      onOpen == null ? Alignment.topRight : Alignment.topLeft;

  Widget _panel(BuildContext context, bool sheet) {
    final l10n = context.aonwL10n;
    final title = switch (kind) {
      ResourcePopup.science => l10n.resourceText('scienceTitle'),
      ResourcePopup.turn => l10n.turnSummary(
        'label',
        player.turnView.number,
        0,
        0,
      ),
      _ => l10n.resourceText(kind.name),
    };
    final accent = MediaQuery.highContrastOf(context)
        ? Theme.of(context).colorScheme.onSurface
        : _accent;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Semantics(
        label: title,
        container: true,
        child: AonwModalSurface(
          key: ValueKey('resource-details-${kind.name}'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    if (sheet) _handle(),
                    _header(context, title, accent),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  physics: sheet
                      ? const AlwaysScrollableScrollPhysics(
                          parent: ClampingScrollPhysics(),
                        )
                      : null,
                  padding: const EdgeInsets.fromLTRB(12, 8, 10, 12),
                  child: _content(context, accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _handle() => Center(
    child: Container(
      key: const ValueKey('resource-sheet-handle'),
      width: 42,
      height: 4,
      decoration: ShapeDecoration(
        color: AonwColorTokens.copper.withAlpha(120),
        shape: const StadiumBorder(),
      ),
    ),
  );

  Widget _content(BuildContext context, Color accent) {
    final l10n = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kind == ResourcePopup.turn && onOpen != null) ...[
          _turnLink(context, ResourcePopup.resources),
          _turnLink(context, ResourcePopup.victory),
          const SizedBox(height: 8),
        ],
        if (onOpenEconomy != null) ...[
          _economyButton(context),
          const SizedBox(height: 10),
        ],
        if (kind == ResourcePopup.victory) ...[
          VictoryGuidanceCard(
            guidance: player.victory.guidance,
            playerNames: {
              for (final value in player.participants) value.id: value.name,
            },
          ),
          const SizedBox(height: 10),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final section in resourceSections(player, kind, l10n))
              ResourceBreakdownCard(
                section: section,
                accent: accent,
                onCity: onCity,
              ),
          ],
        ),
        if (kind == ResourcePopup.turn && turnTimeline != null) ...[
          const SizedBox(height: 12),
          turnTimeline!,
        ],
      ],
    );
  }

  Widget _turnLink(BuildContext context, ResourcePopup destination) {
    final text = context.aonwL10n;
    final victory = destination == ResourcePopup.victory;
    final inventory = player.economy.strategicResourceInventory;
    final warning = victory
        ? player.victory.status.critical
        : player.economy.strategicResourceShortages.isNotEmpty;
    final value = victory
        ? victoryPillLabel(
            player,
            text,
            landscape:
                MediaQuery.orientationOf(context) == Orientation.landscape,
            compact: MediaQuery.sizeOf(context).width < 520,
          )
        : '${inventory.availableTypeCount}/${inventory.balances.length}';
    return TextButton(
      key: ValueKey('resource-${destination.name}'),
      onPressed: () => onOpen!(destination),
      style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
      child: Row(
        children: [
          ResourceIcon(kind: destination, size: 20, color: AonwMapStyle.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  text.resourceText(destination.name),
                  style: AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
                ),
                Text(
                  value,
                  style: AonwTextStyles.body.copyWith(
                    color: AonwMapStyle.muted,
                  ),
                ),
              ],
            ),
          ),
          if (warning)
            Icon(
              Icons.warning_amber_rounded,
              color: AonwColorTokens.warning,
              size: 18,
              semanticLabel: text.resourceText('warning'),
            ),
          const Icon(Icons.chevron_right, color: AonwMapStyle.muted, size: 20),
        ],
      ),
    );
  }

  Widget _economyButton(BuildContext context) => AonwButton(
    key: const ValueKey('open-strategic-economy'),
    label: context.aonwL10n.resourceInventoryText('title'),
    icon: ResourceIcon(
      kind: ResourcePopup.resources,
      color: Theme.of(context).colorScheme.onPrimary,
      size: 16,
    ),
    onPressed: onOpenEconomy,
  );

  Widget _header(BuildContext context, String title, Color accent) => Row(
    spacing: 7,
    children: [
      ResourceIcon(kind: kind, color: accent, size: 18),
      Expanded(
        child: AonwModalHeading(
          label: title,
          accent: accent,
          compact: true,
          wrap: true,
        ),
      ),
      IconButton(
        key: const ValueKey('close-resource-details'),
        tooltip: context.aonwL10n.resourceText('close'),
        autofocus: true,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(30),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: Colors.transparent,
          side: BorderSide.none,
        ),
        onPressed: onClose,
        icon: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AonwRadii.panel),
            color: AonwColorTokens.chipSurface.withAlpha(190),
          ),
          child: const AonwToolbarIcon(
            AonwToolbarIconData.close,
            size: 16,
            color: AonwColorTokens.brandLight,
          ),
        ),
      ),
    ],
  );
}

final class _BreakdownSheet extends StatefulWidget {
  const _BreakdownSheet({required this.onClose, required this.child});

  final VoidCallback onClose;
  final Widget child;

  @override
  State<_BreakdownSheet> createState() => _BreakdownSheetState();
}

final class _BreakdownSheetState extends State<_BreakdownSheet> {
  double _offset = 0;

  void _reset() {
    if (_offset != 0) setState(() => _offset = 0);
  }

  void _pull(double delta) {
    setState(() => _offset = (_offset + delta).clamp(0, 72).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (event) {
        if (event.depth != 0 || event.metrics.axis != Axis.vertical) {
          return false;
        }
        if (event is ScrollUpdateNotification &&
            event.dragDetails != null &&
            (event.scrollDelta ?? 0) > 0) {
          _reset();
        }
        if (event is OverscrollNotification &&
            event.dragDetails != null &&
            event.overscroll < 0) {
          _pull(-event.overscroll);
        }
        return false;
      },
      child: Listener(
        onPointerCancel: (_) => _reset(),
        onPointerUp: (_) {
          if (_offset > 48) widget.onClose();
          _reset();
        },
        child: GestureDetector(
          // The scroll view handles drags in the body. The fixed header and
          // handle can always be pulled down, even with the body scrolled.
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onVerticalDragUpdate: (details) => _pull(details.delta.dy),
          child: AnimatedSlide(
            duration: reduced ? Duration.zero : AonwMotion.snap,
            curve: AonwMotion.enter,
            offset: reduced ? Offset.zero : Offset(0, _offset / 420),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
