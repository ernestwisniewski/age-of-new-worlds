import 'package:flutter/material.dart';

import '../application/city_state.dart';
import 'city_copy.dart';

/// Shares founding validation between the territory editor and the fixed dock.
final class CityFoundingConfirmation extends StatelessWidget {
  const CityFoundingConfirmation({
    required this.state,
    required this.onConfirm,
    this.enabled = true,
    this.compact = false,
    super.key,
  });

  final CityState state;
  final VoidCallback onConfirm;
  final bool enabled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final options = state.foundingOptions;
    if (options == null || options.founderUnitId != state.founderUnitId) {
      return const SizedBox.shrink();
    }
    final copy = CityCopy.of(context);
    final label = copy.text(CityText.foundingConfirm);
    final button = FilledButton.icon(
      key: const ValueKey('confirm-city-founding'),
      onPressed:
          enabled &&
              !state.loading &&
              !state.commandPending &&
              state.foundingSelection.length == options.requiredControlledHexes
          ? onConfirm
          : null,
      icon: const Icon(Icons.location_city),
      label: Text(
        compact ? copy.text(CityText.foundingTitle) : label,
        semanticsLabel: label,
      ),
    );
    return compact
        ? Tooltip(message: label, excludeFromSemantics: true, child: button)
        : button;
  }
}
