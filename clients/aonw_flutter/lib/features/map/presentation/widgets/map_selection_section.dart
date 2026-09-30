import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import 'map_bottom_dock.dart';

final class MapSelectionSection extends StatefulWidget {
  const MapSelectionSection({
    required this.title,
    required this.identity,
    required this.child,
    this.decisionOpen = false,
    this.actions,
    this.headerAction,
    this.toolbar,
    this.leading,
    this.subtitle = '',
    this.detailRequest,
    super.key,
  });

  final String title;
  final Object identity;
  final bool decisionOpen;
  final Widget child;
  final Widget? actions;
  final Widget? headerAction;
  final Widget? toolbar;
  final Widget? leading;
  final String subtitle;
  final Object? detailRequest;

  @override
  State<MapSelectionSection> createState() => _MapSelectionSectionState();
}

final class _MapSelectionSectionState extends State<MapSelectionSection> {
  bool? _expanded;

  @override
  void didUpdateWidget(MapSelectionSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.identity != oldWidget.identity) _expanded = null;
    if (widget.decisionOpen && !oldWidget.decisionOpen) _expanded = true;
    if (widget.detailRequest != null &&
        widget.detailRequest != oldWidget.detailRequest) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final expanded =
        _expanded ??
        (widget.decisionOpen ||
            widget.toolbar == null &&
                !MapBottomDockLayout.isShortLandscape(context));
    return AonwHudSurface(
      key: const ValueKey('map-selection-panel'),
      elevation: AonwHudElevation.flat,
      padding: const EdgeInsets.fromLTRB(10, 0, 6, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.toolbar case final toolbar?)
            Padding(
              padding: const EdgeInsets.only(top: AonwSpacing.sm),
              child: toolbar,
            ),
          _header(context, expanded),
          if (expanded)
            Flexible(
              child: KeyedSubtree(
                key: ValueKey(widget.identity),
                child: SingleChildScrollView(
                  key: const ValueKey('map-selection-scroll'),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AonwSpacing.xs),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          if (widget.actions case final actions?)
            Padding(
              padding: const EdgeInsets.only(top: AonwSpacing.sm),
              child: KeyedSubtree(
                key: ValueKey(('selection-actions', widget.identity)),
                child: actions,
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, bool expanded) => Row(
    children: [
      if (widget.leading case final leading?) ...[
        leading,
        const SizedBox(width: AonwSpacing.sm),
      ],
      Expanded(
        child: Tooltip(
          message: [
            widget.title,
            if (widget.subtitle.isNotEmpty) widget.subtitle,
          ].join('\n'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                key: const ValueKey('map-selection-summary'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
              ),
              if (widget.subtitle.isNotEmpty &&
                  !MapBottomDockLayout.isShortLandscape(context))
                Text(
                  widget.subtitle,
                  key: const ValueKey('map-selection-subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AonwTextStyles.bodySmall.copyWith(fontSize: 12),
                ),
            ],
          ),
        ),
      ),
      IconButton(
        key: const ValueKey('toggle-selection-details'),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        tooltip: expanded
            ? MaterialLocalizations.of(context).expandedIconTapHint
            : MaterialLocalizations.of(context).collapsedIconTapHint,
        onPressed: () => setState(() => _expanded = !expanded),
        icon: Icon(expanded ? Icons.expand_more : Icons.expand_less),
      ),
      if (widget.headerAction case final action?)
        KeyedSubtree(
          key: ValueKey(('selection-header-action', widget.identity)),
          child: action,
        ),
    ],
  );
}
