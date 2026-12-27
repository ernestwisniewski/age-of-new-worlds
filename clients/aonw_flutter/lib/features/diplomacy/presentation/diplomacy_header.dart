part of 'diplomacy_overlay.dart';

final class _DiplomacyHeader extends StatelessWidget {
  const _DiplomacyHeader({
    required this.subtitle,
    required this.onClose,
    required this.returnButton,
  });

  final String? subtitle;
  final VoidCallback onClose;
  final Widget? returnButton;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return AonwDialogHeader(
      title: copy.title,
      leading:
          returnButton ??
          const AonwToolbarIcon(
            AonwToolbarIconData.diplomacy,
            size: 18,
            color: AonwColorTokens.brandLight,
          ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
      closeKey: const ValueKey('close-diplomacy'),
      closeTooltip: copy.close,
      autofocus: true,
      onClose: onClose,
      framed: true,
      compact: returnButton != null && MediaQuery.sizeOf(context).width < 620,
    );
  }
}
