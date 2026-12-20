import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';

final class ResearchInfoBadge extends StatelessWidget {
  const ResearchInfoBadge({this.size = 22, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(14),
      shape: BoxShape.circle,
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
    ),
    alignment: Alignment.center,
    child: AonwToolbarIcon(
      AonwToolbarIconData.info,
      color: AonwColorTokens.textSecondary,
      size: size - 6,
    ),
  );
}
