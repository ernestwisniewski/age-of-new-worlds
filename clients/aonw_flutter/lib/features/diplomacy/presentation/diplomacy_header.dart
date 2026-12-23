part of 'diplomacy_overlay.dart';

final class _DiplomacyHeader extends StatelessWidget {
  const _DiplomacyHeader({required this.subtitle, required this.onClose});

  final String? subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title(copy),
                if (subtitle case final text?) ...[
                  const SizedBox(height: 2),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AonwTextStyles.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('close-diplomacy'),
            tooltip: copy.close,
            autofocus: true,
            onPressed: onClose,
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: AonwColorTokens.brandLight,
              side: BorderSide.none,
            ),
            icon: const AonwToolbarIcon(
              AonwToolbarIconData.close,
              size: 20,
              color: AonwColorTokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(DiplomacyCopy copy) => Row(
    children: [
      const AonwToolbarIcon(
        AonwToolbarIconData.diplomacy,
        size: 18,
        color: AonwColorTokens.brandLight,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: AonwModalHeading(
          label: copy.title,
          accent: AonwColorTokens.brand,
        ),
      ),
    ],
  );
}
