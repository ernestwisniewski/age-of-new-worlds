import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_details_header.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'technology_details_layer.dart';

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
  Widget build(BuildContext context) => ResearchDetailsLayer(
    surfaceKey: const ValueKey('research-unlock-details'),
    priority: MapGamepadPriority.modal,
    scrollBeforeFocus: true,
    onClose: onClose,
    builder: _panel,
  );

  Widget _panel(BuildContext context, BoxConstraints bounds) {
    final copy = ResearchCopy.of(context);
    final unit = unlock.kind == TechnologyUnlockKindView.unit;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final header = AonwDetailsHeader(
      title: copy.unlockName(unlock),
      subtitle: copy.unlockCategory(unlock),
      onClose: onClose,
      closeKey: const ValueKey('close-research-unlock'),
      stacked: bounds.maxWidth < 261 || scale > 1.5,
      artworkSize: unit ? 34 : 56,
      artwork: ResearchUnlockPortrait(unlock: unlock, size: unit ? 30 : 50),
    );
    // A docked turn command can leave less room than a scaled header needs.
    final scrollAll =
        bounds.maxHeight < 110 * scale ||
        (bounds.maxWidth < 260 * scale && bounds.maxHeight < 170 * scale);
    final scroll = SingleChildScrollView(
      primary: false,
      key: PageStorageKey((
        'research-unlock-details',
        source.technology,
        unlock.kind,
        unlock.target,
      )),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scrollAll) header,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: _content(copy),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: copy.unlock(unlock),
      child: scrollAll
          ? scroll
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                Flexible(child: scroll),
              ],
            ),
    );
  }

  Widget _content(ResearchCopy copy) {
    final description = copy.unlockDescription(unlock);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (description.isNotEmpty) ...[
          Text(
            description,
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textPrimary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
        ],
        _researchStatus(copy),
        const SizedBox(height: 16),
        Text(
          copy.requirements.toUpperCase(),
          style: AonwTextStyles.toolbarLabel.copyWith(
            color: AonwColorTokens.brand,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          copy.unlockSource(source.technology),
          style: AonwTextStyles.bodySmall.copyWith(
            color: AonwColorTokens.textPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  // The research query projects the state of the prerequisite technology.
  Widget _researchStatus(ResearchCopy copy) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(120),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            copy.technology(source.technology).toUpperCase(),
            style: AonwTextStyles.toolbarLabel.copyWith(
              color: AonwColorTokens.textMuted,
              fontSize: 8.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            copy.availability(source.availability),
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

final class ResearchUnlockPortrait extends StatelessWidget {
  const ResearchUnlockPortrait({
    required this.unlock,
    required this.size,
    super.key,
  });

  final TechnologyUnlockView unlock;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: unlock.kind == TechnologyUnlockKindView.unit
        ? AonwUnitPortrait(sequence: _unitIdle(unlock), size: size)
        : AonwSpriteThumbnail(
            frame: researchUnlockArtwork(unlock),
            size: size,
            fit: BoxFit.contain,
            raised: true,
          ),
  );
}

SpriteSequenceId _unitIdle(TechnologyUnlockView unlock) =>
    SpriteSequenceId('unit.${unlock.target}.idle');

SpriteFrameId researchUnlockArtwork(TechnologyUnlockView unlock) =>
    switch (unlock.kind) {
      TechnologyUnlockKindView.building => SpriteFrameId(
        'building.${unlock.target}',
      ),
      TechnologyUnlockKindView.unit => _unitIdle(unlock).frame(0),
      TechnologyUnlockKindView.wonder => SpriteFrameId(
        'wonder.${unlock.target}',
      ),
      TechnologyUnlockKindView.improvement => SpriteFrameId(
        'improvement.${unlock.target}.0',
      ),
      TechnologyUnlockKindView.resourceVisibility => SpriteFrameId(
        'map.resource.${unlock.target}',
      ),
    };
