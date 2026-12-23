import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_hints.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../settings/presentation/client_settings_scope.dart';
import '../application/research_discovery_inbox.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';

part 'research_discovery_header.dart';
part 'research_discovery_panel.dart';

final class ResearchDiscoveryOverlay extends StatefulWidget {
  const ResearchDiscoveryOverlay({
    required this.player,
    required this.session,
    this.options,
    this.guide,
    this.blocked = false,
    super.key,
  });

  final PlayerMapView player;
  final Object session;
  final ResearchOptionsView? options;
  final bool blocked;
  final Widget? guide;

  @override
  State<ResearchDiscoveryOverlay> createState() =>
      _ResearchDiscoveryOverlayState();
}

final class _ResearchDiscoveryOverlayState
    extends State<ResearchDiscoveryOverlay> {
  final _inbox = ResearchDiscoveryInbox();

  @override
  Widget build(BuildContext context) {
    final settings = ClientSettingsScope.settingsOf(context);
    _inbox.observe(
      widget.player,
      session: widget.session,
      enabled: settings.showResearchDiscoveries,
    );
    final guide = widget.guide;
    final dialog = _dialog(context, settings.reducedMotion);
    if (guide == null) return dialog;
    final hints = AonwHudHints.of(context);
    final minimized =
        !widget.blocked && _inbox.minimized && _inbox.current != null;
    return Positioned.fill(
      child: Stack(
        children: [
          AonwHudHints(
            entries: minimized
                ? [
                    ...hints,
                    (
                      id: 'discovery',
                      title: context.aonwL10n.researchDiscoveryRestore,
                      subtitle: '',
                      icon: AonwToolbarIconData.science,
                      restore: _restore,
                    ),
                  ]
                : hints,
            child: guide,
          ),
          dialog,
        ],
      ),
    );
  }

  void _restore() => setState(() => _inbox.minimized = false);

  Widget _dialog(BuildContext context, bool reducedMotion) {
    final current = _inbox.current;
    if (current == null || widget.blocked) return const SizedBox.shrink();
    if (_inbox.minimized) {
      if (widget.guide != null &&
          AonwHudFrame.of(context)?.hasHintMenu == true) {
        return const SizedBox.shrink();
      }
      return _restoreButton(context);
    }
    final player = widget.player;
    return Positioned.fill(
      child: _DiscoveryDialog(
        key: ValueKey(current.identity),
        technology: current.technology,
        playerName:
            player.participants
                .where((p) => p.id == player.actorPlayerId)
                .firstOrNull
                ?.name ??
            player.actorPlayerId,
        option: _option(current.technology),
        reducedMotion: reducedMotion || MediaQuery.disableAnimationsOf(context),
        onDismiss: _dismiss,
        onMinimize: () => setState(() => _inbox.minimized = true),
      ),
    );
  }

  Widget _restoreButton(BuildContext context) => Positioned(
    left: AonwSpacing.md,
    right: AonwSpacing.md,
    bottom: 100,
    child: Align(
      alignment: Alignment.centerRight,
      child: MapGamepadRegion(
        section: MapHudSection.globalActions,
        child: AonwButton(
          key: const ValueKey('restore-research-discovery'),
          onPressed: _restore,
          icon: const Icon(Icons.science_outlined),
          label: context.aonwL10n.researchDiscoveryRestore,
        ),
      ),
    ),
  );

  ResearchOptionView? _option(TechnologyIdView technology) {
    final options = widget.options;
    if (options == null ||
        options.playerId != widget.player.actorPlayerId ||
        options.stamp.revision != widget.player.stamp.revision ||
        options.stamp.stateDigest != widget.player.stamp.stateDigest ||
        options.stamp.mapHash != widget.player.stamp.mapHash ||
        options.stamp.rulesetHash != widget.player.stamp.rulesetHash) {
      return null;
    }
    return options.options
        .where(
          (option) =>
              option.technology == technology &&
              option.availability == TechnologyAvailabilityView.unlocked,
        )
        .firstOrNull;
  }

  void _dismiss(bool suppress) {
    if (suppress) {
      final controller = context
          .getInheritedWidgetOfExactType<ClientSettingsScope>()
          ?.notifier;
      if (controller != null) {
        unawaited(
          controller.update(
            controller.settings.copyWith(showResearchDiscoveries: false),
          ),
        );
      }
    }
    setState(_inbox.dismiss);
  }
}

/// Keep the fade inside the active recipient's HUD. A handoff or a blocked
/// player removes this widget immediately, even during a queued dismissal.
final class _DiscoveryDialog extends StatefulWidget {
  const _DiscoveryDialog({
    required this.technology,
    required this.playerName,
    required this.option,
    required this.reducedMotion,
    required this.onDismiss,
    required this.onMinimize,
    super.key,
  });

  final TechnologyIdView technology;
  final String playerName;
  final ResearchOptionView? option;
  final bool reducedMotion;
  final ValueChanged<bool> onDismiss;
  final VoidCallback onMinimize;

  @override
  State<_DiscoveryDialog> createState() => _DiscoveryDialogState();
}

final class _DiscoveryDialogState extends State<_DiscoveryDialog>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    duration: const Duration(milliseconds: 150),
    vsync: this,
  );
  late final _fade = _controller.drive(CurveTween(curve: Curves.easeOut));
  var _suppress = false;
  var _closing = false;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() => _close(() => widget.onDismiss(_suppress));

  void _close(VoidCallback done) {
    if (_closing) return;
    if (widget.reducedMotion) {
      _closing = true;
      done();
      return;
    }
    setState(() => _closing = true);
    // Disposing this dialog cancels the ticker future, so an outgoing player
    // can never acknowledge the next player's discovery.
    unawaited(_controller.reverse().then<void>((_) => done()));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _dismiss();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: _closing,
    child: Stack(
      children: [
        ModalBarrier(
          color: Colors.transparent,
          semanticsLabel: MaterialLocalizations.of(
            context,
          ).modalBarrierDismissLabel,
          onDismiss: () => _close(() => widget.onDismiss(false)),
        ),
        // Match the archived route transition. Keeping the fade at viewport
        // origin avoids rounding the heading gradient in panel-local space.
        FadeTransition(
          opacity: _fade,
          child: SafeArea(
            child: Center(
              child: MapGamepadRegion(
                section: MapHudSection.globalActions,
                priority: MapGamepadPriority.popup,
                onCancel: _dismiss,
                child: Focus(
                  autofocus: true,
                  onKeyEvent: _onKey,
                  child: _DiscoveryPanel(
                    technology: widget.technology,
                    playerName: widget.playerName,
                    option: widget.option,
                    suppress: _suppress,
                    onSuppress: (value) => setState(() => _suppress = value),
                    onDismiss: _dismiss,
                    onMinimize: () => _close(widget.onMinimize),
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
