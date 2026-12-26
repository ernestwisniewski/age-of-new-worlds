import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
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

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(9)),
  );
  static const _padding = EdgeInsets.symmetric(horizontal: 8);
  static const _size = Size(48, 48);

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final locked = !enabled || state.commandPending;
    final lockReason = copy.text(CityText.foundingLocked);
    final cancel = copy.text(CityText.foundingCancel);
    final options = state.foundingOptions;
    final current =
        options != null && options.founderUnitId == state.founderUnitId;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            key: const ValueKey('cancel-city-founding'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AonwColorTokens.textBright,
              disabledForegroundColor: AonwMapStyle.muted,
              backgroundColor: AonwMapStyle.surface,
              side: const BorderSide(color: AonwMapStyle.line),
              shape: _shape,
              padding: _padding,
              minimumSize: _size,
            ),
            onPressed: locked ? null : onCancel,
            child: _caption(cancel, locked ? '$cancel: $lockReason' : cancel),
          ),
        ),
        if (current) ...[
          const SizedBox(width: AonwSpacing.sm),
          Expanded(
            flex: 3,
            child: _confirm(
              copy.text(CityText.foundingConfirm),
              options.requiredControlledHexes,
              locked || state.loading
                  ? lockReason
                  : options.canConfirm
                  ? null
                  : copy.text(CityText.foundingIncomplete),
            ),
          ),
        ],
      ],
    );
  }

  Widget _confirm(String label, int requiredHexes, String? reason) {
    final progress = '${state.foundingSelection.length}/$requiredHexes';
    final description = '$label ($progress)';
    return FilledButton(
      key: const ValueKey('confirm-city-founding'),
      style: FilledButton.styleFrom(
        backgroundColor: AonwMapStyle.gold,
        foregroundColor: AonwMapStyle.surface,
        disabledBackgroundColor: AonwMapStyle.subtle,
        disabledForegroundColor: AonwMapStyle.muted,
        side: reason == null
            ? BorderSide.none
            : const BorderSide(color: AonwMapStyle.line),
        shape: _shape,
        padding: _padding,
        minimumSize: _size,
      ),
      onPressed: reason == null ? onConfirm : null,
      child: _caption(
        label,
        reason == null ? description : '$description: $reason',
      ),
    );
  }

  Widget _caption(String label, String description) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      label,
      semanticsLabel: description,
      maxLines: 1,
      style: const TextStyle(
        fontFamily: AonwTypography.bodyFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.2,
      ),
    ),
  );
}
