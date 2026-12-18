import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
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
    super.key,
  });

  final PlayerMapView player;
  final ResourcePopup kind;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;

  Color get _accent => switch (kind) {
    ResourcePopup.science => AonwColorTokens.scienceAccent,
    ResourcePopup.stability => switch (player.economy.forecast.stability.band) {
      PlayerStabilityBandView.content => AonwColorTokens.success,
      PlayerStabilityBandView.stable => AonwColorTokens.brand,
      PlayerStabilityBandView.strained => AonwColorTokens.warning,
      PlayerStabilityBandView.unrest => AonwColorTokens.danger,
    },
    ResourcePopup.victory =>
      player.victory.status.critical
          ? AonwColorTokens.warning
          : AonwColorTokens.info,
    _ => AonwColorTokens.brand,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final sheet =
          bounds.maxWidth < 520 && bounds.maxHeight >= bounds.maxWidth;
      final panel = _panel(context, sheet);
      return SafeArea(
        child: Align(
          alignment: sheet ? Alignment.bottomCenter : Alignment.topRight,
          child: Padding(
            padding: sheet
                ? const EdgeInsets.fromLTRB(10, 0, 10, 10)
                : const EdgeInsets.fromLTRB(12, 50, 12, 0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: sheet ? bounds.maxWidth - 20 : 330,
                maxHeight: sheet ? bounds.maxHeight * 0.72 : 380,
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
    final title = l10n.resourceText(kind.name);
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

  Widget _header(BuildContext context, String title, Color accent) => Row(
    spacing: 7,
    children: [
      ResourceIcon(kind: kind, color: accent, size: 18),
      Expanded(
        child: Row(
          spacing: 7,
          children: [
            Flexible(
              flex: 4,
              child: Semantics(
                header: true,
                child: Text(title, style: _titleStyle(accent)),
              ),
            ),
            Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 4,
                height: 4,
                color: AonwColorTokens.brandLight.withAlpha(190),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                height: 1.2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent.withAlpha(150), accent.withAlpha(0)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      IconButton(
        key: const ValueKey('close-resource-details'),
        tooltip: context.aonwL10n.resourceText('close'),
        autofocus: true,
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
  TextStyle _titleStyle(Color accent) => TextStyle(
    color: Color.lerp(accent, AonwColorTokens.brandLight, 0.35),
    fontFamily: AonwTypography.headingFamily,
    fontSize: 11,
    height: 1.05,
    shadows: [
      Shadow(
        color: AonwColorTokens.background.withAlpha(235),
        offset: const Offset(0, 1),
      ),
      Shadow(
        color: AonwColorTokens.background.withAlpha(210),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
      Shadow(color: accent.withAlpha(120), blurRadius: 12),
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
