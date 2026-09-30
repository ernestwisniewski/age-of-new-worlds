import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../l10n/l10n.dart';
import '../../logistics/application/unit_logistics_options_freshness.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../logistics/presentation/unit_logistics_failure_messages.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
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
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        key: const ValueKey('army-detail'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader) ...[
            _header(context),
            const SizedBox(height: AonwSpacing.xs),
          ],
          _composition(context),
          if (onDetach != null) _feedback(context),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
          child: Text(
            context.aonwL10n.armyTitle,
            style: AonwTextStyles.cardTitle,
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

  Widget _composition(BuildContext context) {
    final currentUnit = player.controlledUnitById(unit.id);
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
        for (final troop in currentUnit.army) _troopRow(troop, detachments),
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
    List<DetachmentOptionView> detachments,
  ) {
    final option = detachments
        .where((option) => option.troopKind.name == troop.kind)
        .firstOrNull;
    return ArmyTroopRow(
      key: ValueKey(('army-troop', troop.kind)),
      troop: troop,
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
          AonwProgressIndicator(
            key: const ValueKey('army-logistics-pending'),
            semanticLabel: l10n.unitActionLabel(
              state!.commandPending ? 'executing' : 'logisticsLoading',
            ),
            compact: true,
          ),
        if (state?.failure case final failure?)
          Text(
            unitLogisticsFailureMessage(l10n, failure),
            key: const ValueKey('army-logistics-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
