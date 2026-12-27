part of 'research_overlay.dart';

extension _ResearchOverlayPanel on ResearchOverlay {
  Widget _openPanel(
    BuildContext context,
    BoxConstraints constraints,
    ResearchCopy copy,
  ) => Positioned.fill(
    child: MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: MapGamepadPriority.panel,
      allowsTurnNavigation: turnCommand != null,
      onCancel: onOpenChanged == null ? null : () => onOpenChanged?.call(false),
      child: Stack(
        children: [
          Positioned(
            top: AonwHudSideMenuLayout.top(context),
            left: _panelMargin(constraints.maxWidth - trailingReserve),
            right:
                _panelMargin(constraints.maxWidth - trailingReserve) +
                trailingReserve,
            bottom: AonwSpacing.md + (turnCommand == null ? 0 : 64),
            child: _panelContent(context, copy),
          ),
          if (turnCommand case final command?) Positioned.fill(child: command),
        ],
      ),
    ),
  );

  Widget _panelContent(BuildContext context, ResearchCopy copy) => SafeArea(
    child: Semantics(
      key: const ValueKey('research-panel'),
      container: true,
      label: copy.treeTitle,
      liveRegion: selectionRequired,
      child: AonwModalSurface(child: _panelBody()),
    ),
  );

  Widget _panelBody() {
    Widget header(Widget? leading) => _ResearchHeader(
      returnButton: leading,
      options: state.loading ? null : state.options,
      selectionRequired: selectionRequired,
      onClose: onOpenChanged == null ? null : () => onOpenChanged!(false),
    );
    return ResearchPanel(
      readOnly: readOnly,
      initialTechnology: initialTechnology,
      state: state,
      onSelect: onSelect,
      onRetry: onRetry,
      headerBuilder: header,
      returnButton: returnButton,
    );
  }
}
