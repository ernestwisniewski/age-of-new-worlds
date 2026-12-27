import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_notice_view.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_notice_panel.dart';

/// Lives inside one recipient's HUD. A handoff removes even a fading dialog.
final class DiplomacyNoticeDialog extends StatefulWidget {
  const DiplomacyNoticeDialog({
    required this.notice,
    required this.currentTurn,
    required this.relation,
    required this.counterpart,
    required this.state,
    required this.reducedMotion,
    required this.onAction,
    required this.onDismiss,
    required this.onMinimize,
    super.key,
  });

  final DiplomacyNoticeView notice;
  final int currentTurn;
  final DiplomaticRelationView? relation;
  final MatchParticipantView? counterpart;
  final DiplomacyState state;
  final bool reducedMotion;
  final ValueChanged<DiplomacyActionView> onAction;
  final ValueChanged<bool> onDismiss;
  final VoidCallback onMinimize;

  @override
  State<DiplomacyNoticeDialog> createState() => _DiplomacyNoticeDialogState();
}

final class _DiplomacyNoticeDialogState extends State<DiplomacyNoticeDialog>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    duration: const Duration(milliseconds: 150),
    vsync: this,
  );
  late final _fade = _animation.drive(CurveTween(curve: Curves.easeOut));
  var _hideEncounters = false;
  var _closing = false;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      _animation.value = 1;
    } else {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _dismiss() => _close(() => widget.onDismiss(_hideEncounters));

  void _close(VoidCallback done) {
    if (!mounted || _closing || widget.state.commandPending) return;
    if (widget.reducedMotion) {
      _closing = true;
      done();
      return;
    }
    setState(() => _closing = true);
    // Disposing the ticker cancels this callback if the recipient changes.
    unawaited(_animation.reverse().then<void>((_) => done()));
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _dismiss();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final notice = widget.notice;
    final passive = notice is DiplomaticEventNoticeView;
    return AbsorbPointer(
      absorbing: _closing,
      child: Stack(
        children: [
          ModalBarrier(
            color: Colors.transparent,
            dismissible: passive,
            semanticsLabel: passive
                ? MaterialLocalizations.of(context).modalBarrierDismissLabel
                : null,
            onDismiss: passive
                ? () => _close(() => widget.onDismiss(false))
                : null,
          ),
          SafeArea(
            child: Center(
              child: MapGamepadRegion(
                section: MapHudSection.globalActions,
                priority: MapGamepadPriority.popup,
                onCancel: _dismiss,
                child: Focus(
                  autofocus: true,
                  onKeyEvent: _onKey,
                  child: FadeTransition(
                    opacity: _fade,
                    child: DiplomacyNoticePanel(
                      notice: notice,
                      currentTurn: widget.currentTurn,
                      relation: widget.relation,
                      counterpart: widget.counterpart,
                      state: widget.state,
                      onAction: (action) {
                        if (mounted &&
                            !_closing &&
                            widget.notice == notice &&
                            !widget.state.commandPending) {
                          widget.onAction(action);
                        }
                      },
                      onDismiss: _dismiss,
                      onMinimize: () => _close(() => widget.onMinimize()),
                      hideEncounters: _hideEncounters,
                      onHideEncounters: (hide) =>
                          setState(() => _hideEncounters = hide),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
