import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../application/city_state.dart';
import 'city_copy.dart';

/// The flag confirms the displayed preview directly, as in the original HUD.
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fontSize = AonwTextStyles.commandLabel.fontSize!;
          final captions =
              constraints.maxWidth >= 320 &&
              MediaQuery.textScalerOf(context).scale(fontSize) <= fontSize;
          return Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: captions ? 136 : null,
                child: AonwToolbarButton(
                  key: const ValueKey('cancel-city-founding'),
                  label: cancel,
                  labelStyle: AonwTextStyles.commandLabel,
                  tooltip: locked ? '$cancel: $lockReason' : cancel,
                  icon: AonwToolbarIconData.close,
                  showLabel: captions || !current,
                  onPressed: locked ? null : onCancel,
                ),
              ),
              if (current) ...[
                const SizedBox(width: AonwSpacing.sm),
                Expanded(
                  child: _flag(
                    copy: copy,
                    requiredHexes: options.requiredControlledHexes,
                    reason: locked || state.loading
                        ? lockReason
                        : options.canConfirm
                        ? null
                        : copy.text(CityText.foundingIncomplete),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _flag({
    required CityCopy copy,
    required int requiredHexes,
    required String? reason,
  }) {
    final progress = '${state.foundingSelection.length}/$requiredHexes';
    final label = copy.text(CityText.foundingConfirm);
    final tooltip = '$label ($progress)';
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: AonwTextStyles.commandLabel),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        // Keep room for the flag, gap, padding and active border.
        final fits = painter.width + 56 <= constraints.maxWidth;
        painter.dispose();
        return AonwToolbarButton(
          key: const ValueKey('confirm-city-founding'),
          label: fits ? label : progress,
          tooltip: reason == null ? tooltip : '$tooltip: $reason',
          icon: AonwToolbarIconData.flag,
          labelStyle: AonwTextStyles.commandLabel,
          filled: true,
          disabledOpacity: 1,
          prominent: reason == null,
          showLabel: true,
          onPressed: reason == null ? onConfirm : null,
        );
      },
    );
  }
}
