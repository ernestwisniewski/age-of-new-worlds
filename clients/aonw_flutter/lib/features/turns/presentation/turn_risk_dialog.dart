import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../empire/presentation/empire_entity_rows.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/visible_unit_view.dart';

/// Start-of-turn warnings and the final review share one modal interaction
/// pattern, with independent actions for each decision.
final class TurnRiskDialog extends StatelessWidget {
  const TurnRiskDialog({
    required this.surfaceKey,
    required this.listKey,
    required this.title,
    required this.help,
    required this.onDismiss,
    required this.rows,
    required this.actions,
    this.icon = AonwToolbarIconData.warning,
    this.scrollBeforeFocus = false,
    this.expanded = false,
    super.key,
  });

  final AonwToolbarIconData icon;
  final Key surfaceKey;
  final Key listKey;
  final String title;
  final String? help;
  final bool scrollBeforeFocus;
  final bool expanded;
  final VoidCallback onDismiss;
  final List<Widget> rows;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.globalActions,
    priority: MapGamepadPriority.modal,
    onCancel: onDismiss,
    scrollBeforeFocus: scrollBeforeFocus,
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onDismiss},
      child: Stack(
        children: [
          ModalBarrier(
            color: Colors.black54,
            onDismiss: onDismiss,
            semanticsLabel: MaterialLocalizations.of(
              context,
            ).modalBarrierDismissLabel,
          ),
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Center(
              child: ConstrainedBox(
                constraints: expanded
                    ? const BoxConstraints(maxWidth: 860, maxHeight: 680)
                    : const BoxConstraints(maxWidth: 500, maxHeight: 580),
                child: AonwModalSurface(
                  key: surfaceKey,
                  child: _panel(
                    context,
                    pinTitle:
                        expanded &&
                        MediaQuery.textScalerOf(context).scale(12) <= 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _heading(BuildContext context) => Row(
    spacing: AonwSpacing.sm,
    children: [
      AonwToolbarIcon(icon, size: 22, color: AonwColorTokens.warning),
      Expanded(
        child: AonwModalHeading(
          label: title,
          accent: AonwColorTokens.warning,
          wrap: true,
          compact:
              expanded &&
              (MediaQuery.sizeOf(context).width < 540 ||
                  MediaQuery.sizeOf(context).height < 480),
        ),
      ),
    ],
  );

  Widget _panel(BuildContext context, {required bool pinTitle}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (pinTitle)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: _heading(context),
        ),
      Flexible(
        // Mount the unit targets before the footer so gamepad Up from
        // the footer reaches the last row, even when it is off screen.
        child: SingleChildScrollView(
          key: listKey,
          padding: EdgeInsets.fromLTRB(16, pinTitle ? 4 : 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!pinTitle) _heading(context),
              if (help case final text?) ...[
                const SizedBox(height: AonwSpacing.sm),
                Text(text, style: AonwTextStyles.body),
              ],
              for (final (index, row) in rows.indexed) ...[
                if (!pinTitle || index > 0)
                  const SizedBox(height: AonwSpacing.md),
                row,
              ],
            ],
          ),
        ),
      ),
      const Divider(height: 1, color: AonwMapStyle.line),
      Padding(
        padding: const EdgeInsets.all(12),
        child: OverflowBar(
          alignment: MainAxisAlignment.end,
          spacing: AonwSpacing.sm,
          overflowSpacing: AonwSpacing.sm,
          children: actions,
        ),
      ),
    ],
  );
}

final class TurnRiskUnit extends StatelessWidget {
  const TurnRiskUnit({
    required this.targetKey,
    required this.unit,
    required this.warnings,
    required this.onTap,
    super.key,
  });

  final Key targetKey;
  final VisibleUnitView unit;
  final List<String> warnings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Semantics(
      button: true,
      hint: l10n.empireShowUnitTooltip,
      child: Material(
        color: AonwColorTokens.card,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AonwMapStyle.line),
          borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: targetKey,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AonwSpacing.md),
            child: Row(
              spacing: AonwSpacing.sm,
              children: [
                AonwUnitPortrait(
                  sequence: MapSpriteCatalog.idleUnitSequence(unit.kind),
                  size: 44,
                ),
                Expanded(child: _summary(l10n)),
                const Icon(
                  Icons.my_location,
                  size: 20,
                  color: AonwColorTokens.brand,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(AonwLocalizations l10n) {
    final name = EmpireUnitRow.displayName(l10n, unit);
    final type = l10n.presentationName(unit.kind.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.xs,
      children: [
        Text(
          name == type ? name : '$name · $type',
          style: AonwTextStyles.cardTitle,
        ),
        for (final warning in warnings)
          Text(
            warning,
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.warning,
            ),
          ),
      ],
    );
  }
}
