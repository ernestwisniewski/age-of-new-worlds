import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_map_decision.dart';
import '../../../design_system/widgets/aonw_modal_action.dart';
import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';

final class CombatConfirmation extends StatelessWidget {
  const CombatConfirmation({
    required this.state,
    required this.onConfirm,
    this.enabled = true,
    this.dialogLabel,
    this.mapCancel,
    super.key,
  });

  final CombatState state;
  final VoidCallback onConfirm;
  final bool enabled;
  final String? dialogLabel;
  final Widget? mapCancel;

  bool get _city => state.preview?.target.kind == CombatTargetKindView.city;
  bool get _destroy =>
      _city && state.cityConquestAction == CityConquestActionView.destroy;

  String get _mapAction {
    if (!_city) return 'combatConfirm';
    return _destroy ? 'combatDestroy' : 'combatCapture';
  }

  @override
  Widget build(BuildContext context) {
    if (state.loading || state.preview == null || state.lastExecution != null) {
      return mapCancel ?? const SizedBox.shrink();
    }
    final action = enabled && !state.commandPending && state.failure == null
        ? onConfirm
        : null;
    if (dialogLabel case final label?) {
      if (_destroy) {
        return AonwButton(
          key: const ValueKey('confirm-combat-preview'),
          label: label,
          variant: AonwButtonVariant.destructive,
          icon: const Icon(Icons.warning_amber_rounded, size: 18),
          onPressed: action,
        );
      }
      return AonwModalAction(
        buttonKey: const ValueKey('confirm-combat-preview'),
        label: label,
        primary: true,
        onPressed: action,
      );
    }
    if (mapCancel case final cancel?) {
      return AonwMapDecision(
        cancel: cancel,
        confirm: AonwMapDecision.confirmButton(
          key: const ValueKey('confirm-combat'),
          label: context.aonwL10n.turnText(_mapAction),
          destructive: _destroy,
          onPressed: action,
        ),
      );
    }
    return AonwButton(
      key: const ValueKey('confirm-combat'),
      onPressed: action,
      icon: const Icon(Icons.flash_on_outlined),
      label: context.aonwL10n.turnText('combatConfirm'),
    );
  }
}
