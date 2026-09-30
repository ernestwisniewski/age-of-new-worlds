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
    child: AonwPanel(
      key: const ValueKey('research-panel'),
      ornamented: true,
      semanticLabel: copy.text(ResearchText.title),
      liveRegion: selectionRequired,
      maxWidth: 980,
      padding: const EdgeInsets.all(AonwSpacing.md),
      child: SizedBox(
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _panelBody(context, constraints, copy),
        ),
      ),
    ),
  );

  Widget _panelBody(
    BuildContext context,
    BoxConstraints constraints,
    ResearchCopy copy,
  ) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (_scrollPanelHeading && constraints.maxHeight < 300 * scale) {
      return _researchPanel(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _panelHeading(context, copy),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._panelHeading(context, copy),
        Expanded(child: _researchPanel()),
      ],
    );
  }

  bool get _scrollPanelHeading =>
      turnCommand != null && state.options != null && !state.loading;

  List<Widget> _panelHeading(BuildContext context, ResearchCopy copy) => [
    _header(context, copy),
    if (selectionRequired)
      Text(
        copy.text(ResearchText.selectionRequired),
        key: const ValueKey('research-selection-required'),
      ),
  ];

  Widget _researchPanel({Widget? header}) => ResearchPanel(
    readOnly: readOnly,
    state: state,
    onSelect: onSelect,
    onRetry: onRetry,
    header: header,
  );
}
