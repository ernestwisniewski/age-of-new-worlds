import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_panel.dart';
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
    return AonwPanel(
      opaque: true,
      semanticLabel: l10n.commonEmpire,
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.commonEmpire, style: AonwTextStyles.cardTitle),
              ),
              IconButton(
                key: const ValueKey('close-empire'),
                tooltip: l10n.globalHudCloseEmpire,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: switch (state) {
              EmpireOverviewReady(:final view) => _content(view),
              EmpireOverviewFailure() => SingleChildScrollView(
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
            },
          ),
        ],
      ),
    );
  }

  Widget _content(EmpireOverviewView view) => ListView(
    key: const ValueKey('empire-overview-scroll'),
    padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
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
