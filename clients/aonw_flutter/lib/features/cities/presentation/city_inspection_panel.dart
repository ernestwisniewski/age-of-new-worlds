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
      child: LayoutBuilder(builder: _layout),
    ),
  );

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    // Let long city names scroll with the figures when there is too little
    // room for a pinned title and at least one readable row.
    final scaler = MediaQuery.textScalerOf(context);
    final scrollTitle =
        bounds.maxHeight < scaler.scale(140) ||
        bounds.maxWidth < scaler.scale(160) ||
        widget.title.length > 48;
    final header = Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _header(context, scrollTitle),
    );
    return Column(
      children: [
        if (!scrollTitle) header,
        Expanded(
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                if (scrollTitle) SliverToBoxAdapter(child: header),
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
    );
  }

  Widget _header(BuildContext context, bool scrolls) => Row(
    crossAxisAlignment: scrolls
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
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
