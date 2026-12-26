part of 'map_quick_options.dart';

const _divider = Divider(height: 1, thickness: 1, color: AonwMapStyle.line);

Widget _menuHeading(BuildContext context, VoidCallback onClose) =>
    ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                context.aonwL10n.gameMenuTitle,
                style: AonwMapStyle.title,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('close-map-options'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            style: IconButton.styleFrom(
              foregroundColor: AonwMapStyle.muted,
              padding: EdgeInsets.zero,
              alignment: AlignmentDirectional.centerEnd,
              side: BorderSide.none,
              backgroundColor: Colors.transparent,
              minimumSize: const Size.square(48),
            ),
            icon: const Icon(Icons.close_rounded, size: 22),
            onPressed: onClose,
          ),
        ],
      ),
    );

Widget mapMenuRow({
  required Key key,
  required IconData icon,
  required String label,
  required VoidCallback? onPressed,
  bool expanded = false,
}) => OutlinedButton(
  key: key,
  onPressed: onPressed,
  style: OutlinedButton.styleFrom(
    backgroundColor: Colors.transparent,
    foregroundColor: AonwColorTokens.textPrimary,
    minimumSize: const Size(0, 54),
    padding: const EdgeInsets.symmetric(vertical: 10),
    side: BorderSide.none,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    textStyle: AonwTextStyles.bodyStrong.copyWith(fontSize: 16),
  ),
  child: Row(
    children: [
      Icon(icon, size: 22, color: onPressed == null ? null : AonwMapStyle.gold),
      const SizedBox(width: 12),
      Expanded(child: Text(label, textAlign: TextAlign.start)),
      const SizedBox(width: 6),
      Icon(
        expanded ? Icons.expand_more : Icons.chevron_right,
        size: 20,
        color: onPressed == null ? null : AonwMapStyle.muted,
      ),
    ],
  ),
);
