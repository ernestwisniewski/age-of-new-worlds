import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../empire/presentation/empire_entity_rows.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import 'end_turn_withdrawals.dart';

final class EndTurnWithdrawalDialog extends StatelessWidget {
  const EndTurnWithdrawalDialog({
    required this.turn,
    required this.risks,
    required this.onUnit,
    required this.onCancel,
    required this.onConfirm,
    super.key,
  });

  final int turn;
  final List<EndTurnWithdrawal> risks;
  final ValueChanged<String> onUnit;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.globalActions,
    priority: MapGamepadPriority.modal,
    onCancel: onCancel,
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onCancel},
      child: Stack(
        children: [
          ModalBarrier(
            color: Colors.black54,
            onDismiss: onCancel,
            semanticsLabel: MaterialLocalizations.of(
              context,
            ).modalBarrierDismissLabel,
          ),
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 500,
                  maxHeight: 580,
                ),
                child: AonwModalSurface(
                  key: const ValueKey('end-turn-withdrawal'),
                  child: _panel(context.aonwL10n),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _panel(AonwLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        // Mount the unit targets before the footer so gamepad Up from
        // Cancel reaches the last row, including when it is off screen.
        child: SingleChildScrollView(
          key: const ValueKey('end-turn-risks'),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: AonwSpacing.sm,
                children: [
                  const AonwToolbarIcon(
                    AonwToolbarIconData.warning,
                    size: 22,
                    color: AonwColorTokens.warning,
                  ),
                  Expanded(
                    child: AonwModalHeading(
                      label: l10n.empireWithdrawalRisk,
                      accent: AonwColorTokens.warning,
                      wrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AonwSpacing.sm),
              Text(l10n.endTurnWithdrawalHelp, style: AonwTextStyles.body),
              for (final risk in risks) ...[
                const SizedBox(height: AonwSpacing.md),
                _unit(l10n, risk),
              ],
            ],
          ),
        ),
      ),
      const Divider(height: 1, color: AonwMapStyle.line),
      _buttons(l10n),
    ],
  );

  Widget _unit(AonwLocalizations l10n, EndTurnWithdrawal risk) {
    final unit = risk.unit;
    final deadline = risk.due <= turn
        ? l10n.empirePromiseActive
        : l10n.diplomacyPromiseDue(risk.due);
    return Semantics(
      button: true,
      hint: l10n.empireShowUnitTooltip,
      child: Material(
        color: AonwColorTokens.card,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AonwMapStyle.line),
          borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey(('end-turn-unit', unit.id)),
          onTap: () => onUnit(unit.id),
          child: Padding(
            padding: const EdgeInsets.all(AonwSpacing.md),
            child: Row(
              spacing: AonwSpacing.sm,
              children: [
                AonwUnitPortrait(
                  sequence: MapSpriteCatalog.idleUnitSequence(unit.kind),
                  size: 44,
                ),
                Expanded(child: _summary(l10n, risk, deadline)),
                const Icon(
                  Icons.my_location,
                  size: 20,
                  color: AonwColorTokens.brand,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(
    AonwLocalizations l10n,
    EndTurnWithdrawal risk,
    String deadline,
  ) {
    final unit = risk.unit;
    final name = EmpireUnitRow.displayName(l10n, unit);
    final type = l10n.presentationName(unit.kind.name);
    final status = [
      if (risk.planned) l10n.endTurnPlannedStop,
      risk.cities.join(', '),
      deadline,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.xs,
      children: [
        Text(
          name == type ? name : '$name · $type',
          style: AonwTextStyles.cardTitle,
        ),
        Text(
          status.join(' · '),
          style: AonwTextStyles.bodySmall.copyWith(
            color: AonwColorTokens.warning,
          ),
        ),
      ],
    );
  }

  Widget _buttons(AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(12),
    child: OverflowBar(
      alignment: MainAxisAlignment.end,
      spacing: AonwSpacing.sm,
      overflowSpacing: AonwSpacing.sm,
      children: [
        AonwButton(
          key: const ValueKey('end-turn-cancel'),
          label: l10n.cancelDialog,
          variant: AonwButtonVariant.secondary,
          autofocus: true,
          onPressed: onCancel,
        ),
        AonwButton(
          key: const ValueKey('end-turn-anyway'),
          label: l10n.endTurnAnyway,
          variant: AonwButtonVariant.destructive,
          onPressed: onConfirm,
        ),
      ],
    ),
  );
}
