import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../l10n/l10n.dart';

/// Displays an already formatted resource change. The caller owns the modal
/// route and dispatches a production command only after confirmation.
final class ProductionChangeDialog extends StatelessWidget {
  const ProductionChangeDialog({
    required this.released,
    required this.allocated,
    required this.freeAfter,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final String released;
  final String allocated;
  final String freeAfter;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screen.width,
          maxHeight: screen.height * 0.86,
        ),
        child: AonwHudSurface(
          key: const ValueKey('production-change-dialog'),
          elevation: AonwHudElevation.modal,
          background: AonwColorTokens.surface,
          opaque: true,
          padding: const EdgeInsets.all(2),
          child: LayoutBuilder(builder: _layout),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    final l10n = context.aonwL10n;
    final header = _header(context, bounds.maxWidth >= 360);
    final body = _details(context, l10n);
    final actions = _actions(l10n);
    // Keep the footer fixed when possible. A short landscape window or large
    // text must still allow the player to reach both actions.
    final scrollAll =
        bounds.maxHeight < MediaQuery.textScalerOf(context).scale(280);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const AonwGoldDivider(),
        if (scrollAll)
          body
        else
          Flexible(child: SingleChildScrollView(child: body)),
        const AonwGoldDivider(),
        actions,
      ],
    );
    return scrollAll ? SingleChildScrollView(child: content) : content;
  }

  Widget _header(BuildContext context, bool diamonds) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: MediaQuery.highContrastOf(context)
        ? null
        : const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
            ),
          ),
    child: Row(
      children: [
        if (diamonds) ...[_diamond(), const SizedBox(width: 10)],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              context.aonwL10n.cityProductionChangeTitle,
              style: AonwTextStyles.screenTitle,
            ),
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close, color: AonwColorTokens.brandLight),
          onPressed: onCancel,
        ),
        if (diamonds) ...[const SizedBox(width: 6), _diamond()],
      ],
    ),
  );

  Widget _diamond() => Transform.rotate(
    angle: 0.785398,
    child: const ColoredBox(
      color: AonwColorTokens.brand,
      child: SizedBox.square(dimension: 5),
    ),
  );

  Widget _details(BuildContext context, AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(16),
    child: DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cityProductionChangeWarning),
          if (released.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.cityProductionChangeRelease(released)),
          ],
          if (allocated.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l10n.cityProductionChangeAllocate(allocated)),
          ],
          if (freeAfter.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l10n.cityProductionChangeFreeAfter(freeAfter)),
          ],
        ],
      ),
    ),
  );

  Widget _actions(AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
    child: Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        AonwButton(
          key: const ValueKey('production-change-cancel'),
          label: l10n.cancelDialog,
          variant: AonwButtonVariant.quiet,
          onPressed: onCancel,
        ),
        AonwButton(
          key: const ValueKey('production-change-confirm'),
          label: l10n.cityProductionChangeAction,
          onPressed: onConfirm,
        ),
      ],
    ),
  );
}
