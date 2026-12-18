import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';
import 'combat_confirmation.dart';
import 'combat_forecast_card.dart';
import 'combat_panel.dart';

final class CombatPreviewDialog extends StatelessWidget {
  const CombatPreviewDialog({
    required this.state,
    required this.player,
    required this.onConfirm,
    required this.onCancel,
    required this.onCityConquestAction,
    this.enabled = true,
    this.canCancel = true,
    super.key,
  });

  final CombatState state;
  final PlayerMapView player;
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
        child: AonwModalSurface(child: _dialogContent(context)),
      ),
    ),
  );

  Widget _dialogContent(BuildContext context) {
    final preview = state.preview;
    final card = preview == null
        ? null
        : CombatForecastCard(preview: preview, player: player);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, card?.subtitle(context)),
        const AonwGoldDivider(),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: _body(context, card),
          ),
        ),
        const AonwGoldDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: _actions(context),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, CombatForecastCard? card) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(context.aonwL10n.combatPreviewBody, style: AonwTextStyles.bodySmall),
      ?card,
      CombatPanel(
        state: state,
        showConfirmation: false,
        inDialog: true,
        onConfirm: onConfirm,
        onCityConquestAction: onCityConquestAction,
      ),
    ],
  );

  Widget _header(BuildContext context, String? subtitle) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
      ),
      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                context.aonwL10n.turnText('combatConfirm'),
                style: AonwTextStyles.screenTitle,
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AonwTextStyles.bodySmall,
                ),
            ],
          ),
        ),
        AonwIconButton(
          key: const ValueKey('close-combat-preview'),
          tooltip: context.aonwL10n.combatCancelAttack,
          icon: Icons.close,
          onPressed: canCancel ? onCancel : null,
        ),
      ],
    ),
  );

  Widget _actions(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      AonwButton(
        key: const ValueKey('cancel-combat-preview'),
        variant: AonwButtonVariant.quiet,
        label: context.aonwL10n.combatCancelAttack,
        onPressed: canCancel ? onCancel : null,
      ),
      CombatConfirmation(
        buttonKey: const ValueKey('confirm-combat-preview'),
        icon: null,
        state: state,
        label: state.preview?.target.kind == CombatTargetKindView.city
            ? context.aonwL10n.turnText(
                state.cityConquestAction == CityConquestActionView.capture
                    ? 'combatCapture'
                    : 'combatDestroy',
              )
            : context.aonwL10n.turnText('combatConfirm'),
        enabled: enabled,
        onConfirm: onConfirm,
      ),
    ],
  );
}
