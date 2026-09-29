import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';

/// Catalog inspection uses projected identities and authored descriptions. It
/// deliberately does not present city costs, effects, or terrain forecasts.
final class ResearchUnlockDetails extends StatelessWidget {
  const ResearchUnlockDetails({
    required this.source,
    required this.unlock,
    required this.onClose,
    super.key,
  });

  final ResearchOptionView source;
  final TechnologyUnlockView unlock;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.globalActions,
    priority: MapGamepadPriority.modal,
    onCancel: onClose,
    scrollBeforeFocus: true,
    child: FocusScope(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: Stack(
          fit: StackFit.expand,
          children: [
            ModalBarrier(color: Colors.black54, onDismiss: onClose),
            Center(child: _panel(context)),
          ],
        ),
      ),
    ),
  );

  Widget _panel(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return AonwPanel(
      key: const ValueKey('research-unlock-details'),
      semanticLabel: copy.unlock(unlock),
      maxWidth: 520,
      opaque: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AonwIconButton(
              key: const ValueKey('close-research-unlock'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icons.arrow_back,
              autofocus: true,
              onPressed: onClose,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              key: PageStorageKey((
                'research-unlock-details',
                source.technology,
                unlock.kind,
                unlock.target,
              )),
              child: _content(context, copy),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, ResearchCopy copy) {
    final description = copy.unlockDescription(unlock);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: AonwSpriteThumbnail(frame: researchUnlockArtwork(unlock)),
        ),
        const SizedBox(height: AonwSpacing.sm),
        Text(
          copy.unlock(unlock),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: AonwSpacing.md),
          Text(description),
        ],
        const SizedBox(height: AonwSpacing.md),
        Text(copy.unlockSource(source.technology)),
        const SizedBox(height: AonwSpacing.xs),
        Text(copy.availability(source.availability)),
      ],
    );
  }
}

SpriteFrameId researchUnlockArtwork(TechnologyUnlockView unlock) =>
    SpriteFrameId(switch (unlock.kind) {
      TechnologyUnlockKindView.building => 'building.${unlock.target}',
      TechnologyUnlockKindView.unit => 'unit.${unlock.target}.idle.0',
      TechnologyUnlockKindView.wonder => 'wonder.${unlock.target}',
      TechnologyUnlockKindView.improvement => 'improvement.${unlock.target}.0',
      TechnologyUnlockKindView.resourceVisibility =>
        'map.resource.${unlock.target}',
    });
