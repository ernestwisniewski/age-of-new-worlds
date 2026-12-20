import 'dart:math' as math;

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

/// The HUD leaves landscape maps visible behind a compact top-right popup.
final class ResourceBreakdown extends StatelessWidget {
  const ResourceBreakdown({
    required this.player,
    required this.kind,
    required this.onClose,
    required this.onCity,
    this.onOpenEconomy,
    super.key,
  });

  final PlayerMapView player;
  final ResourcePopup kind;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final VoidCallback? onOpenEconomy;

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
          alignment: sheet ? Alignment.bottomCenter : Alignment.topRight,
          child: Padding(
            padding: sheet
                ? const EdgeInsets.fromLTRB(10, 0, 10, 10)
                : const EdgeInsets.fromLTRB(12, 50, 12, 0),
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

  Widget _panel(BuildContext context, bool sheet) {
    final l10n = context.aonwL10n;
    final title = l10n.resourceText(
      kind == ResourcePopup.science ? 'scienceTitle' : kind.name,
    );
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
          child: SingleChildScrollView(
            primary: false,
            physics: sheet
                ? const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  )
                : null,
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
            child: _content(context, sheet, title, accent),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    bool sheet,
    String title,
    Color accent,
  ) {
    final l10n = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sheet) ...[
          Center(
            child: Container(
              key: const ValueKey('resource-sheet-handle'),
              width: 42,
              height: 4,
              decoration: ShapeDecoration(
                color: AonwColorTokens.copper.withAlpha(120),
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        _header(context, title, accent),
        const SizedBox(height: 8),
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
      ],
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
          setState(() => _offset = math.min(72, _offset - event.overscroll));
        }
        return false;
      },
      child: Listener(
        onPointerCancel: (_) => _reset(),
        onPointerUp: (_) {
          if (_offset > 48) widget.onClose();
          _reset();
        },
        child: AnimatedSlide(
          duration: reduced ? Duration.zero : AonwMotion.snap,
          curve: AonwMotion.enter,
          offset: reduced ? Offset.zero : Offset(0, _offset / 420),
          child: widget.child,
        ),
      ),
    );
  }
}
