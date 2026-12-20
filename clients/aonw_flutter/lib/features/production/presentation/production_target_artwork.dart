import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../read_model/production_view.dart';

final class ProductionTargetArtwork extends StatelessWidget {
  const ProductionTargetArtwork({
    required this.target,
    this.size = 48,
    super.key,
  });

  final ProductionTargetView target;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (target) {
      BuildingProductionTargetView(:final building) => _sprite(
        'building.$building',
      ),
      UnitProductionTargetView(:final unit) => AonwUnitPortrait(
        sequence: SpriteSequenceId('unit.${unit.name}.idle'),
        size: size,
      ),
      WonderProductionTargetView(:final wonder) => _sprite('wonder.$wonder'),
      ProjectProductionTargetView(:final project) => AonwToolbarIcon(
        project == 'wealth'
            ? AonwToolbarIconData.commerce
            : AonwToolbarIconData.science,
        size: size * .6,
        color: AonwColorTokens.brandLight,
      ),
    },
  );

  Widget _sprite(String name) => AonwSpriteThumbnail(
    key: ValueKey(SpriteFrameId(name)),
    frame: SpriteFrameId(name),
    size: size,
    raised: true,
    fit: BoxFit.contain,
  );
}
