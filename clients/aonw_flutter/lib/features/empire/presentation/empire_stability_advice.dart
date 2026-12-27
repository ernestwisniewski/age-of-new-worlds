import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'empire_statistics.dart';

final class EmpireStabilityAdvice extends StatelessWidget {
  const EmpireStabilityAdvice({
    required this.player,
    required this.pressure,
    required this.onIdleCities,
    super.key,
  });

  final PlayerMapView player;
  final String? pressure;
  final VoidCallback? onIdleCities;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return EmpireChart(
      title: l10n.empireStabilityAdvice,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          for (final (key, icon) in _hints())
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AonwSpacing.sm,
              children: [
                AonwToolbarIcon(icon, size: 17, color: AonwColorTokens.brand),
                Expanded(
                  child: Text(
                    l10n.empireStabilityHint(key),
                    key: ValueKey(('empire-stability-hint', key)),
                    style: AonwTextStyles.body,
                  ),
                ),
              ],
            ),
          if (onIdleCities != null)
            AonwButton(
              key: const ValueKey('empire-stability-idle'),
              variant: AonwButtonVariant.secondary,
              label: l10n.empireText('idleCities'),
              icon: const AonwToolbarIcon(
                AonwToolbarIconData.production,
                color: AonwColorTokens.brand,
                size: 16,
              ),
              onPressed: onIdleCities,
            ),
        ],
      ),
    );
  }

  Iterable<(String, AonwToolbarIconData)> _hints() sync* {
    final value = player.economy.forecast.stability;
    if (value.warWearinessCost > 0) {
      final atWar = player.diplomacy.relations.any(
        (r) => r.status == DiplomaticRelationStatusView.war,
      );
      yield (atWar ? 'war' : 'peace', AonwToolbarIconData.diplomacy);
    }
    if (pressure case final reason?) {
      yield (reason, AonwToolbarIconData.workedHexes);
    }
    if (onIdleCities != null ||
        (player.cities.any((c) => c.ownedDetails != null) &&
            value.buildingSources == 0)) {
      yield ('buildings', AonwToolbarIconData.city);
    } else if (value.luxurySources == 0 || value.technologySources > 0) {
      yield ('luxuries', AonwToolbarIconData.resources);
    } else {
      yield ('research', AonwToolbarIconData.science);
    }
  }
}
