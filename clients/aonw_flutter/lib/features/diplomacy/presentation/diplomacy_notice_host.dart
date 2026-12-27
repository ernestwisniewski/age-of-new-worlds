import 'package:flutter/material.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_hints.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../settings/presentation/client_settings_scope.dart';
import '../application/diplomacy_notice_inbox.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_notice_view.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_copy.dart';
import 'diplomacy_notice_dialog.dart';

final class DiplomacyNoticeHost extends StatefulWidget {
  const DiplomacyNoticeHost({
    required this.player,
    required this.session,
    required this.state,
    required this.enabled,
    required this.blocked,
    required this.onAction,
    required this.child,
    super.key,
  });
  final PlayerMapView player;
  final Object session;
  final DiplomacyState state;
  final bool enabled;
  final bool blocked;
  final ValueChanged<DiplomacyActionView> onAction;
  final Widget child;
  @override
  State<DiplomacyNoticeHost> createState() => _DiplomacyNoticeHostState();
}

final class _DiplomacyNoticeHostState extends State<DiplomacyNoticeHost> {
  final _inbox = DiplomacyNoticeInbox();

  @override
  Widget build(BuildContext context) {
    _inbox.observe(
      widget.player,
      session: widget.session,
      enabled: widget.enabled,
      quietEvents: AonwHudFrame.of(context)?.hasHintMenu == true,
    );
    final notice = widget.blocked ? null : _inbox.current;
    final popup = notice != null && !_inbox.minimized;
    return Stack(
      children: [
        ExcludeFocus(
          excluding: popup,
          child: ExcludeSemantics(
            excluding: popup,
            child: TooltipVisibility(
              visible: !popup,
              child: AonwHudHints(
                modalOpen: popup,
                entries: notice != null && _inbox.minimized
                    ? [
                        (
                          id: 'diplomacy',
                          title: context.aonwL10n.diplomacyNoticeCount(
                            _inbox.count,
                          ),
                          subtitle: _deadline(context, notice),
                          icon: AonwToolbarIconData.diplomacy,
                          restore: () => _restore(notice),
                        ),
                      ]
                    : const [],
                child: widget.child,
              ),
            ),
          ),
        ),
        if (popup)
          _popup(notice)
        else if (notice != null &&
            AonwHudFrame.of(context)?.hasHintMenu != true)
          _restoreButton(context, notice),
      ],
    );
  }

  String _deadline(BuildContext context, DiplomacyNoticeView notice) {
    final expiry = switch (notice) {
      DiplomaticProposalNoticeView(:final proposal) => proposal.expiresOnTurn,
      DiplomaticMessageNoticeView(:final message) => message.expiresOnTurn,
      DiplomaticEventNoticeView() => null,
    };
    return expiry == null
        ? ''
        : DiplomacyCopy.of(
            context,
          ).expires(expiry, currentTurn: widget.player.turn);
  }

  void _restore(DiplomacyNoticeView notice) {
    if (!mounted ||
        widget.blocked ||
        !_inbox.minimized ||
        _inbox.current != notice) {
      return;
    }
    setState(() => _inbox.minimized = false);
  }

  Widget _restoreButton(BuildContext context, DiplomacyNoticeView notice) =>
      Positioned(
        right: 16,
        bottom: 156,
        child: MapGamepadRegion(
          section: MapHudSection.globalActions,
          child: FilledButton.icon(
            key: const ValueKey('restore-diplomacy-notice'),
            onPressed: () => _restore(notice),
            icon: const Icon(Icons.mark_email_unread_outlined),
            label: Text(context.aonwL10n.diplomacyNoticeCount(_inbox.count)),
          ),
        ),
      );

  Widget _popup(DiplomacyNoticeView notice) => Positioned.fill(
    child: DiplomacyNoticeDialog(
      key: ValueKey((
        ObjectKey(widget.session),
        widget.player.actorPlayerId,
        widget.player.stamp.mapHash,
        widget.player.stamp.rulesetHash,
        notice.identity,
      )),
      notice: notice,
      currentTurn: widget.player.turn,
      relation: widget.player.diplomacy.relationWith(
        notice.counterpartPlayerId,
      ),
      counterpart: widget.player.participants
          .where((participant) => participant.id == notice.counterpartPlayerId)
          .firstOrNull,
      state: widget.state,
      onAction: widget.onAction,
      reducedMotion:
          ClientSettingsScope.settingsOf(context).reducedMotion ||
          MediaQuery.disableAnimationsOf(context),
      onDismiss: (hideEncounters) =>
          setState(() => _inbox.dismiss(hideEncounters: hideEncounters)),
      onMinimize: () => setState(() => _inbox.minimized = true),
    ),
  );
}
