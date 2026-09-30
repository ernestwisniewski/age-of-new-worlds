import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_panel.dart';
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
    insetPadding: const EdgeInsets.all(12),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: AonwPanel(
        key: const ValueKey('combat-preview-modal'),
        ornamented: true,
        opaque: true,
        semanticLabel: context.aonwL10n.turnText('combatConfirm'),
        liveRegion: true,
        padding: const EdgeInsets.all(14),
        child: _dialogContent(context),
      ),
    ),
  );

  Widget _dialogContent(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(context),
      const SizedBox(height: 12),
      Flexible(child: SingleChildScrollView(child: _body(context))),
      const SizedBox(height: 12),
      _actions(context),
    ],
  );

  Widget _body(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(context.aonwL10n.combatPreviewBody, style: AonwTextStyles.bodySmall),
      if (state.preview case final preview?)
        CombatForecastCard(preview: preview, player: player),
      CombatPanel(
        state: state,
        showConfirmation: false,
        showTargetIdentity: false,
        onConfirm: onConfirm,
        onCityConquestAction: onCityConquestAction,
      ),
    ],
  );

  Widget _header(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          context.aonwL10n.turnText('combatConfirm'),
          style: AonwTextStyles.sectionHeader,
        ),
      ),
      AonwIconButton(
        key: const ValueKey('close-combat-preview'),
        tooltip: context.aonwL10n.combatCancelAttack,
        icon: Icons.close,
        onPressed: canCancel ? onCancel : null,
      ),
    ],
  );

  Widget _actions(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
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
