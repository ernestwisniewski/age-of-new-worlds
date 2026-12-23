part of 'player_rail.dart';

final class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.color, this.active = false});
  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: active ? 13 : 12,
    height: active ? 13 : 12,
    decoration: ShapeDecoration(
      shape: const CircleBorder(
        side: BorderSide(color: AonwColorTokens.surfaceDeep, width: 2),
      ),
      color: color,
      shadows: active
          ? [
              BoxShadow(
                color: AonwColorTokens.copper.withAlpha(90),
                blurRadius: 6,
              ),
            ]
          : null,
    ),
  );
}

Color playerRelationColor(DiplomaticRelationStatusView status) =>
    switch (status) {
      DiplomaticRelationStatusView.friendly => AonwColorTokens.success,
      DiplomaticRelationStatusView.hostile => AonwColorTokens.warning,
      DiplomaticRelationStatusView.truce => AonwColorTokens.info,
      DiplomaticRelationStatusView.war => AonwColorTokens.danger,
      DiplomaticRelationStatusView.neutral => AonwColorTokens.textTertiary,
    };
