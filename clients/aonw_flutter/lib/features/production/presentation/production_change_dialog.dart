import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../l10n/l10n.dart';

part 'production_change_heading.dart';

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
        child: _frame(context),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    final colors = Theme.of(context).colorScheme;
    final inner = BorderRadius.circular(AonwRadii.panel - 2);
    return Semantics(
      key: const ValueKey('production-change-dialog'),
      container: true,
      scopesRoute: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: contrast ? colors.surface : null,
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          gradient: contrast
              ? null
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AonwColorTokens.surface, Color(0xFF1A1A1F)],
                ),
          border: Border.all(
            color: contrast
                ? colors.outline
                : AonwColorTokens.brand.withAlpha(170),
            width: contrast ? 2 : 1,
          ),
          boxShadow: [
            const BoxShadow(
              color: Color(0xB4000000),
              blurRadius: 32,
              offset: Offset(0, 16),
            ),
            BoxShadow(
              color: AonwColorTokens.copper.withAlpha(30),
              blurRadius: 40,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: inner,
              border: Border.all(
                color: AonwColorTokens.copperDeep.withAlpha(110),
              ),
            ),
            child: ClipRRect(
              borderRadius: inner,
              child: Material(
                type: MaterialType.transparency,
                child: LayoutBuilder(builder: _layout),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    final l10n = context.aonwL10n;
    final header = _header(context, bounds.maxWidth + 4 >= 360);
    final body = _details(context, l10n);
    final actions = _actions(l10n);
    // Keep the footer fixed when possible. A short landscape window or large
    // text must still allow the player to reach both actions.
    final scrollAll =
        bounds.maxHeight < MediaQuery.textScalerOf(context).scale(280);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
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
          child: _ProductionChangeHeading(
            context.aonwL10n.cityProductionChangeTitle,
          ),
        ),
        IconButtonTheme(
          data: const IconButtonThemeData(),
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close, color: AonwColorTokens.brandLight),
            hoverColor: AonwColorTokens.copper.withAlpha(60),
            onPressed: onCancel,
          ),
        ),
        if (diamonds) ...[const SizedBox(width: 6), _diamond()],
      ],
    ),
  );

  Widget _diamond() => Transform.rotate(
    angle: 0.785398,
    child: const ColoredBox(
      color: AonwColorTokens.brand,
      child: SizedBox.square(dimension: 4),
    ),
  );

  Widget _details(BuildContext context, AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(16),
    child: DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: .25,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
        _action(l10n.cancelDialog.toUpperCase(), onCancel, primary: false),
        _action(l10n.cityProductionChangeAction, onConfirm, primary: true),
      ],
    ),
  );

  Widget _action(
    String label,
    VoidCallback onPressed, {
    required bool primary,
  }) {
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: primary
          ? AonwColorTokens.background
          : AonwColorTokens.textSecondary,
      textStyle: AonwTextStyles.menuButton.copyWith(height: 17 / 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    final child = TextButtonTheme(
      data: const TextButtonThemeData(),
      child: TextButton(
        key: ValueKey(
          primary ? 'production-change-confirm' : 'production-change-cancel',
        ),
        style: style,
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
    if (!primary) return child;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AonwColorTokens.brand, Color(0xFFB68838)],
        ),
      ),
      child: child,
    );
  }
}
