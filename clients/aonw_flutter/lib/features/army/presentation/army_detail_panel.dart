import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../l10n/l10n.dart';
import '../../logistics/application/unit_logistics_options_freshness.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../logistics/presentation/unit_logistics_failure_messages.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'army_troop_row.dart';

/// Army composition is read from the current recipient projection only.
final class ArmyDetailPanel extends StatelessWidget {
  const ArmyDetailPanel({
    required this.unit,
    required this.player,
    this.logistics,
    this.enabled = false,
    this.onDetach,
    this.onClose,
    this.showHeader = true,
    this.compactRows = false,
    super.key,
  });

  final VisibleUnitView unit;
  final PlayerMapView player;
  final UnitLogisticsState? logistics;
  final bool enabled;
  final ValueChanged<UnitLogisticsActionView>? onDetach;
  final VoidCallback? onClose;
  final bool showHeader;
  final bool compactRows;

  /// Keeps imported disclosed compositions inspectable without inferring actions.
  static bool supportsInspection(VisibleUnitView? unit) =>
      unit != null &&
      (unit.kind == VisibleUnitKind.commander || unit.army.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final current = player.controlledUnitById(unit.id);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          key: const ValueKey('army-detail'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) ...[
              _header(context, current?.army ?? const []),
              const SizedBox(height: AonwSpacing.xs),
            ],
            if (current != null &&
                onDetach != null &&
                logistics?.unitId == current.id)
              _feedback(context),
            _composition(context, current),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, List<VisibleArmyTroopView> troops) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
              child: Wrap(
                spacing: AonwSpacing.md,
                runSpacing: AonwSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.aonwL10n.armyTitle,
                    style: AonwTextStyles.cardTitle,
                  ),
                  if (troops.isNotEmpty) _total(context.aonwL10n, troops),
                ],
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              key: const ValueKey('close-army-detail'),
              tooltip: context.aonwL10n.armyClose,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: onClose,
              icon: const Icon(Icons.close, color: AonwColorTokens.textMuted),
            ),
        ],
      );

  Widget _total(AonwLocalizations l10n, List<VisibleArmyTroopView> troops) {
    final total = troops.fold<int>(0, (sum, troop) => sum + troop.count);
    final count = NumberFormat.decimalPattern(l10n.localeName).format(total);
    return Text(
      l10n.armyTroopCount(l10n.productionText('units'), count),
      key: const ValueKey('army-total'),
      style: AonwTextStyles.bodySmall,
    );
  }

  Widget _composition(BuildContext context, VisibleUnitView? currentUnit) {
    if (currentUnit == null) {
      return Text(
        context.aonwL10n.armyUndisclosed,
        key: const ValueKey('army-undisclosed'),
        style: AonwTextStyles.body,
      );
    }
    if (currentUnit.army.isEmpty) {
      return Text(
        context.aonwL10n.armyEmpty,
        key: const ValueKey('army-empty'),
        style: AonwTextStyles.body,
      );
    }
    final detachments = _currentDetachments;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final troop in currentUnit.army)
          _troopRow(troop, currentUnit.coordinate, detachments),
      ],
    );
  }

  List<DetachmentOptionView> get _currentDetachments =>
      enabled &&
          onDetach != null &&
          unitLogisticsOptionsAreCurrent(logistics, player, unit.id)
      ? logistics!.options!.detachments
      : const [];

  Widget _troopRow(
    VisibleArmyTroopView troop,
    MapHexCoordinate origin,
    List<DetachmentOptionView> detachments,
  ) {
    final option = detachments
        .where((option) => option.troopKind.name == troop.kind)
        .firstOrNull;
    return ArmyTroopRow(
      key: ValueKey(('army-troop', troop.kind)),
      troop: troop,
      origin: origin,
      compact: compactRows,
      detachment: option,
      onDetach: option == null
          ? null
          : () => onDetach!(
              DetachTroopActionView(
                unitId: unit.id,
                troopKind: option.troopKind,
              ),
            ),
    );
  }

  Widget _feedback(BuildContext context) {
    final state = logistics;
    final l10n = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state?.loading == true || state?.commandPending == true)
          _pending(
            l10n.unitActionLabel(
              state!.commandPending ? 'executing' : 'logisticsLoading',
            ),
          ),
        if (state?.failure case final failure?)
          Semantics(
            liveRegion: true,
            child: Text(
              unitLogisticsFailureMessage(l10n, failure),
              key: const ValueKey('army-logistics-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }

  Widget _pending(String label) => Row(
    children: [
      AonwProgressIndicator(
        key: const ValueKey('army-logistics-pending'),
        semanticLabel: label,
        compact: true,
      ),
      const SizedBox(width: AonwSpacing.sm),
      Expanded(
        child: ExcludeSemantics(child: Text(label, style: AonwTextStyles.body)),
      ),
    ],
  );
}
