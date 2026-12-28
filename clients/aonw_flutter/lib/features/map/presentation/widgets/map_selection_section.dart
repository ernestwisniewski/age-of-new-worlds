import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_toolbar_icon.dart';
import 'map_bottom_dock.dart';
import 'map_selection_context_tokens.dart';

export 'map_selection_context_tokens.dart' show MapSelectionContextAction;

part 'map_selection_context.dart';
part 'map_selection_compact_toggle.dart';

final class MapSelectionSection extends StatefulWidget {
  const MapSelectionSection({
    required this.title,
    required this.identity,
    required this.child,
    this.decisionOpen = false,
    this.decisionOnly = false,
    this.hint,
    this.onOpenTile,
    this.actions,
    this.headerAction,
    this.toolbar,
    this.leading,
    this.subtitle = '',
    this.orderStatus,
    this.overview,
    this.detailRequest,
    this.contextActions = const [],
    super.key,
  });

  final String title;
  final Object identity;
  final bool decisionOpen;
  final bool decisionOnly;
  final Widget? hint;
  final VoidCallback? onOpenTile;
  final Widget child;
  final Widget? actions;
  final Widget? headerAction;
  final Widget? toolbar;
  final Widget? leading;
  final String subtitle;
  final String? orderStatus;
  final Widget? overview;
  final Object? detailRequest;
  final List<MapSelectionContextAction> contextActions;

  @override
  State<MapSelectionSection> createState() => _MapSelectionSectionState();
}

final class _MapSelectionSectionState extends State<MapSelectionSection> {
  bool? _expanded;
  bool _compactCollapsed = false;

  @override
  void didUpdateWidget(MapSelectionSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.identity != oldWidget.identity) {
      _expanded = null;
      _compactCollapsed = false;
    }
    if (widget.decisionOpen && !oldWidget.decisionOpen) {
      // A pending command only needs the details until it resolves. Retain
      // an explicit expansion, but let a new decision reveal a closed panel.
      if (_expanded == false) _expanded = null;
      _compactCollapsed = false;
    }
    if (widget.detailRequest != null &&
        widget.detailRequest != oldWidget.detailRequest) {
      _expanded = true;
      _compactCollapsed = false;
    }
  }

  bool get _showHint =>
      widget.hint != null &&
      !widget.decisionOpen &&
      !MapBottomDockLayout.isShortLandscape(context);

  bool get _showDetails =>
      widget.onOpenTile == null &&
      (_expanded ??
          (widget.decisionOpen ||
              widget.toolbar == null &&
                  !MapBottomDockLayout.isShortLandscape(context)));

  @override
  Widget build(BuildContext context) {
    final layout = MapBottomDockLayout.of(context);
    if (layout != null && layout.card) return _selectionCard(layout.hasFooter);
    return _compactDock();
  }

  Widget _compactDock() {
    if (widget.decisionOnly) return _decisionPanel();
    final expanded = _showDetails;
    final command = MapBottomDockLayout.commandOf(context);
    if (command != null && _compactCollapsed) {
      return _collapsed(command);
    }
    final short = MapBottomDockLayout.isShortLandscape(context);
    final gap = short ? 4.0 : 8.0;
    final scrollHeader = _scrollHeader(expanded, short, command);
    final header = _context(expanded, command);
    return Column(
      key: const ValueKey('map-selection-panel'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!expanded && _showHint) widget.hint!,
        if (expanded) ...[
          Flexible(child: _details(footer: scrollHeader ? header : null)),
          SizedBox(height: gap),
        ],
        ..._pinnedControls(gap),
        if (!scrollHeader) header,
      ],
    );
  }

  List<Widget> _pinnedControls(double gap) => [
    if (widget.toolbar case final toolbar?) ...[toolbar, SizedBox(height: gap)],
    if (widget.actions case final actions?) ...[
      _decisionActions(actions),
      SizedBox(height: gap),
    ],
  ];

  // Large text moves the turn command onto its own row. In short landscape
  // leave the toolbar or confirmation pinned and let the header scroll with
  // the details so the first control in the details remains reachable.
  bool _scrollHeader(bool expanded, bool short, Widget? command) {
    if (!expanded || !short || command != null || widget.headerAction != null) {
      return false;
    }
    if (widget.actions != null) return widget.toolbar == null;
    return widget.toolbar != null &&
        MediaQuery.textScalerOf(context).scale(13) > 19.5;
  }

  Widget _selectionCard(bool joined) {
    final expanded = widget.decisionOnly || _showDetails;
    return Column(
      key: const ValueKey('map-selection-panel'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!expanded && _showHint) widget.hint!,
        Flexible(
          child: DecoratedBox(
            key: const ValueKey('map-order-card'),
            decoration: MapBottomDockLayout.cardDecoration(
              context,
              joined: joined,
            ),
            child: Padding(
              padding: widget.decisionOnly
                  ? MapBottomDockLayout.cardPadding.copyWith(top: 10)
                  : MapBottomDockLayout.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  if (!widget.decisionOnly) _cardHeader(expanded),
                  ?_cardBody(expanded),
                  if (!widget.decisionOnly) ?widget.toolbar,
                  if (widget.actions case final actions?)
                    _decisionActions(actions),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardHeader(bool expanded) {
    final header = _context(expanded, null);
    if (!expanded ||
        AonwHudFrame.hidesSideActions(context) ||
        MediaQuery.textScalerOf(context).scale(13) <= 19.5) {
      return header;
    }
    // With enlarged text the top of an expanded card can reach the side
    // rail. Credit the space already left by the centered card.
    final width =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal;
    final margin = (width - MapBottomDockLayout.cardMaxWidth) / 2;
    final inset = AonwHudSideMenuLayout.railExtent + AonwMapStyle.inset;
    if (margin >= inset) return header;
    return Padding(
      padding: EdgeInsets.only(
        left: (inset - margin).clamp(0.0, AonwHudSideMenuLayout.railExtent),
      ),
      child: header,
    );
  }

  Widget? _cardBody(bool expanded) {
    final content = expanded
        ? Material(type: MaterialType.transparency, child: _scroll())
        : widget.overview;
    return content == null ? null : Flexible(child: content);
  }

  Widget _decisionPanel() => Column(
    key: const ValueKey('map-selection-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: _details()),
      if (widget.actions case final actions?) ...[
        const SizedBox(height: AonwSpacing.sm),
        _decisionActions(actions),
      ],
    ],
  );

  Widget _details({Widget? footer}) => AonwHudSurface(
    elevation: AonwHudElevation.flat,
    padding: const EdgeInsets.all(10),
    child: _scroll(footer: footer),
  );

  Widget _scroll({Widget? footer}) => KeyedSubtree(
    key: ValueKey(widget.identity),
    child: SingleChildScrollView(
      key: const ValueKey('map-selection-scroll'),
      child: footer == null
          ? widget.child
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AonwSpacing.sm,
              children: [widget.child, footer],
            ),
    ),
  );

  Widget _decisionActions(Widget actions) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: KeyedSubtree(
      key: ValueKey(('selection-actions', widget.identity)),
      child: actions,
    ),
  );

  Widget _collapsed(Widget command) => Column(
    key: const ValueKey('map-selection-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      if (widget.decisionOpen && widget.toolbar != null) ...[
        widget.toolbar!,
        const SizedBox(height: 4),
      ],
      if (widget.actions != null || widget.headerAction != null) ...[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Row(
            children: [
              if (widget.actions case final actions?) Expanded(child: actions),
              if (widget.headerAction case final cancel?) ...[
                const SizedBox(width: 8),
                cancel,
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
      ],
      _SelectionCompactCollapsed(command: command, onToggle: _toggleCompact),
    ],
  );

  Widget _context(bool expanded, Widget? command) => _SelectionContextSurface(
    compactCommand: command,
    compactToggle: command == null
        ? null
        : _SelectionCompactToggle(collapsed: false, onToggle: _toggleCompact),
    trailing: widget.headerAction == null
        ? null
        : KeyedSubtree(
            key: ValueKey(('selection-header-action', widget.identity)),
            child: widget.headerAction!,
          ),
    child: _SelectionContextLine(
      title: widget.title,
      subtitle: widget.subtitle,
      orderStatus: widget.orderStatus,
      leading: widget.leading,
      expanded: widget.onOpenTile == null ? expanded : null,
      compact: command != null,
      contextActions: widget.contextActions,
      onToggle:
          widget.onOpenTile ?? () => setState(() => _expanded = !expanded),
    ),
  );

  void _toggleCompact() =>
      setState(() => _compactCollapsed = !_compactCollapsed);
}
