import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_hints.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../cities/application/city_state.dart';
import '../../combat/application/combat_state.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../map/application/game_session_state.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../settings/presentation/client_settings_controller.dart';
import '../../workers/application/worker_workflow.dart';

part 'map_hint_banner.dart';
part 'map_hint_mode.dart';
part 'map_hint_panel.dart';

enum _Page { hints, automation, mode }

typedef _ModeHint = ({String title, String body, AonwToolbarIconData icon});

final class MapHintMenu extends StatefulWidget {
  const MapHintMenu({
    required this.settings,
    required this.onTutorial,
    required this.tutorialMinimized,
    required this.mode,
    this.buttonSlot,
    super.key,
  });

  final ClientSettingsController settings;
  final VoidCallback onTutorial;
  final bool tutorialMinimized;
  final MapHintMode? mode;
  final AonwHudSideAction? buttonSlot;

  @override
  State<MapHintMenu> createState() => _MapHintMenuState();
}

final class _MapHintMenuState extends State<MapHintMenu> {
  _Page? _page;

  void _close() => setState(() => _page = null);

  List<AonwHudHint> _items(
    BuildContext context,
    _ModeHint? mode,
    List<AonwHudHint> minimized,
  ) {
    final text = context.aonwL10n;
    return [
      (
        id: 'tutorial',
        title: text.firstTurnTutorialPopupTitle,
        subtitle: text.firstTurnTutorialPopupSubtitle,
        icon: AonwToolbarIconData.help,
        restore: widget.onTutorial,
      ),
      (
        id: 'automation',
        title: text.autoTurnHintTitle,
        subtitle: text.autoTurnHintMinimizedSubtitle,
        icon: AonwToolbarIconData.skip,
        restore: () => setState(() => _page = _Page.automation),
      ),
      if (mode != null)
        (
          id: 'mode',
          title: mode.title,
          subtitle: mode.body,
          icon: AonwToolbarIconData.flag,
          restore: () => setState(() => _page = _Page.mode),
        ),
      ...minimized,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final minimized = AonwHudHints.of(context);
    final mode = widget.mode?._hint(context.aonwL10n);
    // Count the current instruction and minimized prompts. Permanent
    // shortcuts stay available even when the badge is empty.
    final count =
        minimized.length +
        (widget.tutorialMinimized ? 1 : 0) +
        (mode == null ? 0 : 1);
    final button = MapGamepadRegion(
      section: MapHudSection.globalActions,
      child: AonwHudIconButton(
        key: const ValueKey('open-map-hints'),
        tooltip: context.aonwL10n.helpPopupsTitle,
        icon: const Icon(Icons.help_outline),
        mapIcon: AonwToolbarIconData.help,
        active: _page != null,
        badgeLabel: count == 0 ? null : count.toString(),
        onPressed: () => setState(() => _page = _Page.hints),
      ),
    );
    return Positioned.fill(
      child: Stack(
        children: [
          positionMapHintButton(context, button, widget.buttonSlot),
          if (_page != null) ...[
            ModalBarrier(
              dismissible: true,
              onDismiss: _close,
              semanticsLabel: MaterialLocalizations.of(
                context,
              ).modalBarrierDismissLabel,
            ),
            _panel(context, _items(context, mode, minimized), mode),
          ],
        ],
      ),
    );
  }

  double _preferredWidth(bool banner, bool compact, double height) {
    if (banner) return compact ? 460 : 380;
    if (compact) return 286;
    return height < 520 ? 280 : 292;
  }

  double _bannerTop(double width, double height) =>
      width < 900 && height >= width ? 140 : 100;

  Widget _panel(
    BuildContext context,
    List<AonwHudHint> entries,
    _ModeHint? mode,
  ) {
    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final width = size.width - safe.horizontal;
    final height = size.height - safe.vertical;
    final automation = _page == _Page.automation;
    final instruction = _page == _Page.mode ? mode : null;
    final banner = automation || instruction != null;
    final compact = width < 520 && height >= width;
    final margin = width < 700 ? 8.0 : 10.0;
    final left = banner
        ? safe.left + 66
        : AonwHudSideMenuLayout.left(context) + 44 + margin;
    final preferred = _preferredWidth(banner, compact, height);
    final top = math.min(
      banner
          ? safe.top + _bannerTop(width, height)
          : AonwHudSideMenuLayout.top(context),
      safe.top + height * 0.25,
    );
    final right = safe.right + (banner ? 12 : margin);
    return Positioned(
      left: left,
      top: top,
      width: math.max(0, math.min(preferred, size.width - left - right)),
      child: MapGamepadRegion(
        section: MapHudSection.globalActions,
        priority: MapGamepadPriority.popup,
        onCancel: _close,
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(0, size.height - top - safe.bottom - 12),
            ),
            child: banner
                ? _HintBanner(
                    key: ValueKey(_page),
                    mode: instruction,
                    settings: widget.settings,
                    compact: compact,
                    close: _close,
                  )
                : _HintPanel(entries: entries, close: _close),
          ),
        ),
      ),
    );
  }
}

Widget positionMapHintButton(
  BuildContext context,
  Widget button,
  AonwHudSideAction? slot,
) {
  if (AonwHudFrame.verticalRail(context)) {
    return Positioned(
      top: AonwHudSideMenuLayout.top(context) + 62,
      left: AonwHudSideMenuLayout.left(context),
      child: button,
    );
  }
  if (slot != null) {
    return Positioned(
      top: AonwHudSideMenuLayout.actionTop(context, slot),
      left: AonwHudSideMenuLayout.actionLeft(context, slot),
      child: button,
    );
  }
  return Positioned.fill(
    child: SafeArea(
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(padding: const EdgeInsets.all(12), child: button),
      ),
    ),
  );
}
