import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../application/first_turn_guide_progress.dart';

final class FirstTurnGuidePanel extends StatelessWidget {
  const FirstTurnGuidePanel({
    required this.progress,
    required this.onChanged,
    super.key,
  });
  final FirstTurnGuideProgress progress;
  final ValueChanged<FirstTurnGuideProgress> onChanged;

  void _minimize() =>
      onChanged(progress.withStatus(FirstTurnGuideStatus.minimized));

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.globalActions,
    priority: MapGamepadPriority.popup,
    onCancel: _minimize,
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _minimize},
      child: AonwHudSurface(
        key: const ValueKey('first-turn-guide-panel'),
        elevation: AonwHudElevation.floating,
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          key: ValueKey(progress.step),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 12),
              Text(context.aonwL10n.firstTurnGuideBody(progress.step.name)),
              const SizedBox(height: 12),
              _navigation(context),
              const SizedBox(height: 4),
              _dismissals(context),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Semantics(
          liveRegion: true,
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.aonwL10n.onboardingProgress(
                  progress.step.index + 1,
                  FirstTurnGuideStep.values.length,
                ),
              ),
              Text(
                context.aonwL10n.firstTurnGuideTitle(progress.step.name),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ),
      IconButton(
        key: const ValueKey('minimize-first-turn-guide'),
        tooltip: context.aonwL10n.firstTurnGuideText('minimize'),
        onPressed: _minimize,
        icon: const Icon(Icons.minimize),
      ),
    ],
  );

  Widget _navigation(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      if (progress.step != FirstTurnGuideStep.selection)
        OutlinedButton(
          key: const ValueKey('previous-first-turn-guide'),
          onPressed: () => onChanged(progress.previous()),
          child: Text(context.aonwL10n.firstTurnGuideText('previous')),
        ),
      FilledButton(
        key: const ValueKey('next-first-turn-guide'),
        autofocus: true,
        onPressed: () => onChanged(progress.next()),
        child: Text(
          context.aonwL10n.firstTurnGuideText(
            progress.step == FirstTurnGuideStep.endTurn ? 'done' : 'next',
          ),
        ),
      ),
    ],
  );

  Widget _dismissals(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      TextButton(
        key: const ValueKey('skip-first-turn-guide'),
        onPressed: () =>
            onChanged(progress.withStatus(FirstTurnGuideStatus.completed)),
        child: Text(context.aonwL10n.firstTurnGuideText('skip')),
      ),
      TextButton(
        key: const ValueKey('disable-first-turn-guide'),
        onPressed: () =>
            onChanged(progress.withStatus(FirstTurnGuideStatus.disabled)),
        child: Text(context.aonwL10n.firstTurnGuideText('disable')),
      ),
    ],
  );
}
