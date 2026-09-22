import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/diplomacy_notice_inbox.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_notice_view.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_notice_panel.dart';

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
    );
    final notice = widget.blocked ? null : _inbox.current;
    final popup = notice != null && !_inbox.minimized;
    return Stack(
      children: [
        ExcludeFocus(
          excluding: popup,
          child: ExcludeSemantics(
            excluding: popup,
            child: TooltipVisibility(visible: !popup, child: widget.child),
          ),
        ),
        if (notice != null)
          if (_inbox.minimized) _restoreButton(context) else _popup(notice),
      ],
    );
  }

  Widget _restoreButton(BuildContext context) => Positioned(
    right: 16,
    bottom: 156,
    child: MapGamepadRegion(
      section: MapHudSection.globalActions,
      child: FilledButton.icon(
        key: const ValueKey('restore-diplomacy-notice'),
        onPressed: () => setState(() => _inbox.minimized = false),
        icon: const Icon(Icons.mark_email_unread_outlined),
        label: Text(context.aonwL10n.diplomacyNoticeCount(_inbox.count)),
      ),
    ),
  );

  Widget _popup(DiplomacyNoticeView notice) => Positioned.fill(
    child: Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0x99000000)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: MapGamepadRegion(
                section: MapHudSection.globalActions,
                priority: MapGamepadPriority.popup,
                onCancel: _dismiss,
                child: Focus(
                  autofocus: true,
                  onKeyEvent: (_, event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.escape) {
                      _dismiss();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: DiplomacyNoticePanel(
                    key: ValueKey(notice.key),
                    notice: notice,
                    actorPlayerId: widget.player.actorPlayerId,
                    names: {
                      for (final participant in widget.player.participants)
                        participant.id: participant.name,
                    },
                    state: widget.state,
                    onAction: widget.onAction,
                    onDismiss: _dismiss,
                    onMinimize: () => setState(() => _inbox.minimized = true),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  void _dismiss() {
    if (!widget.state.commandPending) setState(_inbox.dismiss);
  }
}
