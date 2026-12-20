import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/empire_overview_state.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_entity_groups.dart';
import 'empire_statistics.dart';

final class EmpireOverviewPanel extends StatelessWidget {
  const EmpireOverviewPanel({
    required this.state,
    required this.player,
    required this.onClose,
    required this.onRetry,
    required this.onUnit,
    required this.onCity,
    super.key,
  });
  final EmpireOverviewState? state;
  final PlayerMapView player;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.commonEmpire,
      child: AonwModalSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            Divider(
              height: 1,
              thickness: 1,
              color: AonwColorTokens.copper.withAlpha(90),
            ),
            Expanded(child: _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.aonwL10n;
    return Container(
      color: AonwColorTokens.background.withAlpha(232),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          _emblem(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AonwToolbarIcon(
                      AonwToolbarIconData.army,
                      size: 16,
                      color: AonwColorTokens.brand,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AonwModalHeading(
                        label: l10n.commonEmpire.toUpperCase(),
                        wrap: true,
                        accent: AonwColorTokens.brand,
                      ),
                    ),
                  ],
                ),
                if (state case EmpireOverviewReady(:final view)) ...[
                  const SizedBox(height: 2),
                  _summary(l10n, view.statistics),
                ],
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('close-empire'),
            tooltip: l10n.globalHudCloseEmpire,
            onPressed: onClose,
            style: IconButton.styleFrom(
              side: BorderSide.none,
              backgroundColor: Colors.transparent,
              minimumSize: const Size.square(44),
            ),
            icon: const AonwToolbarIcon(
              AonwToolbarIconData.close,
              size: 20,
              color: AonwColorTokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(AonwLocalizations l10n, EmpireStatisticsView stats) => Text(
    '${l10n.commonCities.toUpperCase()} ${stats.cities} · '
    '${l10n.unitsSection.toUpperCase()} ${stats.units}',
    style: AonwTextStyles.toolbarLabel.copyWith(
      color: AonwColorTokens.textMuted,
    ),
  );

  Widget _emblem() => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AonwColorTokens.brand.withAlpha(24),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
    ),
    child: const AonwToolbarIcon(
      AonwToolbarIconData.cityFilled,
      size: 20,
      color: AonwColorTokens.brand,
    ),
  );

  Widget _body(BuildContext context) {
    final l10n = context.aonwL10n;
    final horizontal = MediaQuery.sizeOf(context).width < 620 ? 10.0 : 14.0;
    final padding = EdgeInsets.symmetric(horizontal: horizontal, vertical: 14);
    return switch (state) {
      EmpireOverviewReady(:final view) => _content(view, padding),
      EmpireOverviewFailure() => SingleChildScrollView(
        padding: padding,
        child: Column(
          spacing: AonwSpacing.sm,
          children: [
            Text(l10n.empireText('failed')),
            TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
      _ => Center(
        child: Semantics(
          liveRegion: true,
          child: Text(l10n.empireText('loading')),
        ),
      ),
    };
  }

  Widget _content(EmpireOverviewView view, EdgeInsets padding) => ListView(
    key: const ValueKey('empire-overview-scroll'),
    padding: padding,
    children: [
      EmpireStatistics(view: view),
      const SizedBox(height: AonwSpacing.lg),
      EmpireCityComparison(view: view, player: player, onCity: onCity),
      const SizedBox(height: AonwSpacing.lg),
      EmpireEntityGroups(
        view: view,
        player: player,
        onUnit: onUnit,
        onCity: onCity,
      ),
    ],
  );
}
