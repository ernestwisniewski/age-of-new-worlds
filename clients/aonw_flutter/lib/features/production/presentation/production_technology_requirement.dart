import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_details_header.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../research/presentation/research_copy.dart';
import '../../research/read_model/research_view.dart';

/// Read-only inspection over the production catalog. The caller retains the
/// selected product, draft and focus while this requirement is visible.
final class ProductionTechnologyRequirement extends StatelessWidget {
  const ProductionTechnologyRequirement({
    required this.option,
    required this.onClose,
    super.key,
  });

  final ResearchOptionView option;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Semantics(
      label: copy.technology(option.technology),
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: AonwModalSurface(
          key: const ValueKey('production-technology-requirement'),
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context, copy),
                Padding(
                  padding: const EdgeInsets.all(AonwSpacing.lg),
                  child: _facts(copy),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, ResearchCopy copy) => AonwDetailsHeader(
    title: copy.technology(option.technology),
    subtitle: copy.era(option.era),
    closeKey: const ValueKey('close-production-requirement'),
    onClose: onClose,
    accent: AonwColorTokens.scienceAccent,
    artworkAlpha: 38,
    stacked:
        MediaQuery.sizeOf(context).width < 380 ||
        MediaQuery.textScalerOf(context).scale(10) > 15,
    artwork: AonwSpriteThumbnail(
      frame: SpriteFrameId('technology.${option.technology.name}'),
      size: 50,
      fit: BoxFit.contain,
      raised: true,
    ),
  );

  Widget _facts(ResearchCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AonwSpacing.sm,
    children: [
      Text(
        copy.description(option.technology),
        style: AonwTextStyles.bodyStrong,
      ),
      Text(copy.availability(option.availability)),
      Text('${copy.progress}: ${option.progress} / ${option.effectiveCost}'),
      LinearProgressIndicator(
        value: option.effectiveCost <= 0
            ? 0
            : (option.progress / option.effectiveCost).clamp(0, 1),
        color: AonwColorTokens.scienceAccent,
        semanticsLabel: copy.progress,
      ),
      if (option.turnsRemaining case final turns?)
        Text(copy.recommendationTurns(turns)),
      if (option.prerequisites.isNotEmpty)
        Text('${copy.requirements}: ${copy.requirementsLabel(option)}'),
      if (copy.blockedLabel(option) case final blocked?) Text(blocked),
      if (option.unlocks.isNotEmpty)
        Text('${copy.unlocks}: ${option.unlocks.map(copy.unlock).join(', ')}'),
    ],
  );
}
