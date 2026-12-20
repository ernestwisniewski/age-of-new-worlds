import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';

/// Selection-owned inspection with a bounded viewport and explicit input owner.
final class CityInspectionPanel extends StatefulWidget {
  const CityInspectionPanel({
    required this.title,
    required this.onClose,
    required this.closeKey,
    required this.slivers,
    this.scrollBeforeFocus = true,
    super.key,
  });

  final String title;
  final VoidCallback onClose;
  final Key closeKey;
  final List<Widget> slivers;
  final bool scrollBeforeFocus;

  @override
  State<CityInspectionPanel> createState() => _CityInspectionPanelState();
}

final class _CityInspectionPanelState extends State<CityInspectionPanel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    section: MapHudSection.selectionActions,
    priority: MapGamepadPriority.panel,
    scrollBeforeFocus: widget.scrollBeforeFocus,
    onCancel: widget.onClose,
    child: SizedBox(
      height: (MediaQuery.sizeOf(context).height * .4).clamp(0, 420),
      child: Column(
        children: [
          _header(context),
          const SizedBox(height: 10),
          Expanded(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(
                      right: AonwSpacing.md,
                      bottom: AonwSpacing.md,
                    ),
                    sliver: SliverMainAxisGroup(slivers: widget.slivers),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    children: [
      Expanded(
        child: AonwModalHeading(
          label: widget.title,
          accent: AonwColorTokens.brand,
          wrap: true,
        ),
      ),
      IconButton(
        key: widget.closeKey,
        onPressed: widget.onClose,
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          side: BorderSide.none,
        ),
        icon: const AonwToolbarIcon(
          AonwToolbarIconData.close,
          color: AonwColorTokens.textMuted,
          size: 20,
        ),
      ),
    ],
  );
}
