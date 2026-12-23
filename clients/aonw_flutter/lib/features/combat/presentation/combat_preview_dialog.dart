import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_modal_action.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';
import 'combat_confirmation.dart';
import 'combat_failure_messages.dart';
import 'combat_forecast_card.dart';
import 'combat_panel.dart';

final class CombatPreviewDialog extends StatelessWidget {
  const CombatPreviewDialog({
    required this.state,
    required this.player,
    required this.onConfirm,
    required this.onCancel,
    required this.onCityConquestAction,
    this.map,
    this.enabled = true,
    this.canCancel = true,
    super.key,
  });

  final CombatState state;
  final PlayerMapView player;
  final MapView? map;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final bool enabled;
  final bool canCancel;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && canCancel) {
        onCancel();
      }
    },
    child: Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              if (canCancel) {
                onCancel();
              }
              return null;
            },
          ),
        },
        child: _modalRegion(context),
      ),
    ),
  );

  Widget _modalRegion(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.selectionActions,
    priority: MapGamepadPriority.modal,
    scrollBeforeFocus: true,
    onCancel: canCancel ? onCancel : null,
    child: _dialogSurface(context),
  );

  Widget _dialogSurface(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 680,
        maxHeight: MediaQuery.sizeOf(context).height * .86,
      ),
      child: Semantics(
        key: const ValueKey('combat-preview-modal'),
        container: true,
        explicitChildNodes: true,
        label: context.aonwL10n.turnText('combatConfirm'),
        liveRegion: true,
        child: AonwModalSurface(child: LayoutBuilder(builder: _dialogContent)),
      ),
    ),
  );

  Widget _dialogContent(BuildContext context, BoxConstraints bounds) {
    final preview = state.preview;
    final card = preview == null
        ? null
        : CombatForecastCard(preview: preview, player: player, map: map);
    // Keep the actions pinned in landscape when they fit on a single row.
    // On narrow screens the wrapped footer can crowd out the entire forecast.
    final scaler = MediaQuery.textScalerOf(context);
    final short =
        bounds.maxHeight < 120 + scaler.scale(96) ||
        (bounds.maxWidth < scaler.scale(300) &&
            bounds.maxHeight < scaler.scale(280));
    final body = Padding(
      padding: const EdgeInsets.all(14),
      child: _body(context, card),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The archive uses corner diamonds from 360 px including the frame.
        _header(
          context,
          card?.subtitle(context),
          !short && bounds.maxWidth >= 356,
          short,
        ),
        const AonwGoldDivider(),
        if (short)
          body
        else
          Flexible(child: SingleChildScrollView(child: body)),
        const AonwGoldDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: Center(child: _actions(context)),
        ),
      ],
    );
    return short ? SingleChildScrollView(child: content) : content;
  }

  Widget _body(BuildContext context, CombatForecastCard? card) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      if (state.failure case final failure?)
        CombatFailureNotice(failure: failure)
      else
        Text(
          context.aonwL10n.combatPreviewBody,
          style: AonwTextStyles.bodySmall,
        ),
      ?card,
      CombatPanel(
        state: state,
        showConfirmation: false,
        inDialog: true,
        onConfirm: onConfirm,
        onCityConquestAction: enabled ? onCityConquestAction : null,
      ),
    ],
  );

  Widget _header(
    BuildContext context,
    String? subtitle,
    bool diamonds,
    bool scrolls,
  ) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    padding: EdgeInsets.symmetric(horizontal: 14, vertical: scrolls ? 6 : 0),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
      ),
    ),
    child: Row(
      // Focusing the close button scrolls to its top edge on a small screen.
      crossAxisAlignment: scrolls
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (diamonds) ...[_diamond(), const SizedBox(width: 10)],
        Expanded(child: _caption(context, subtitle)),
        IconButton(
          key: const ValueKey('close-combat-preview'),
          tooltip: context.aonwL10n.combatCancelAttack,
          icon: const Icon(Icons.close),
          style: IconButton.styleFrom(
            foregroundColor: AonwColorTokens.brandLight,
            hoverColor: AonwColorTokens.copper.withAlpha(60),
            backgroundColor: Colors.transparent,
            side: BorderSide.none,
          ),
          onPressed: canCancel ? onCancel : null,
        ),
        if (diamonds) ...[const SizedBox(width: 6), _diamond()],
      ],
    ),
  );

  Widget _diamond() => Transform.rotate(
    angle: math.pi / 4,
    child: const ColoredBox(
      color: AonwColorTokens.brand,
      child: SizedBox.square(dimension: 4),
    ),
  );

  Widget _caption(BuildContext context, String? subtitle) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      AonwModalHeading(
        label: context.aonwL10n.turnText('combatConfirm'),
        accent: AonwColorTokens.brand,
      ),
      if (subtitle != null)
        Tooltip(
          message: subtitle,
          child: Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AonwTextStyles.bodySmall,
          ),
        ),
    ],
  );

  Widget _actions(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      AonwModalAction(
        buttonKey: const ValueKey('cancel-combat-preview'),
        label: context.aonwL10n.cancelDialog.toUpperCase(),
        onPressed: canCancel ? onCancel : null,
      ),
      CombatConfirmation(
        state: state,
        dialogLabel: state.preview?.target.kind == CombatTargetKindView.city
            ? context.aonwL10n
                  .turnText(
                    state.cityConquestAction == CityConquestActionView.capture
                        ? 'combatCapture'
                        : 'combatDestroy',
                  )
                  .toUpperCase()
            : context.aonwL10n.turnText('combatConfirm').toUpperCase(),
        enabled: enabled,
        onConfirm: onConfirm,
      ),
    ],
  );
}
