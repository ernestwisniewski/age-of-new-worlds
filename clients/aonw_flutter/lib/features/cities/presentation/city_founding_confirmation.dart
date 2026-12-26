import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_map_decision.dart';
import '../application/city_state.dart';
import 'city_copy.dart';

/// Confirms only the current founder's accepted preview.
final class CityFoundingConfirmation extends StatelessWidget {
  const CityFoundingConfirmation({
    required this.state,
    required this.onConfirm,
    required this.onCancel,
    this.enabled = true,
    super.key,
  });

  final CityState state;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final locked = !enabled || state.commandPending;
    final lockReason = copy.text(CityText.foundingLocked);
    final cancel = copy.text(CityText.foundingCancel);
    final options = state.foundingOptions;
    final current =
        options != null && options.founderUnitId == state.founderUnitId;
    return AonwMapDecision(
      cancel: AonwMapDecision.cancelButton(
        key: const ValueKey('cancel-city-founding'),
        label: cancel,
        description: locked ? '$cancel: $lockReason' : cancel,
        onPressed: locked ? null : onCancel,
      ),
      confirm: current
          ? _confirm(
              copy.text(CityText.foundingConfirm),
              options.requiredControlledHexes,
              locked || state.loading
                  ? lockReason
                  : options.canConfirm
                  ? null
                  : copy.text(CityText.foundingIncomplete),
            )
          : null,
    );
  }

  Widget _confirm(String label, int requiredHexes, String? reason) {
    final progress = '${state.foundingSelection.length}/$requiredHexes';
    final description = '$label ($progress)';
    return AonwMapDecision.confirmButton(
      key: const ValueKey('confirm-city-founding'),
      label: label,
      description: reason == null ? description : '$description: $reason',
      wrap: false,
      onPressed: reason == null ? onConfirm : null,
    );
  }
}
