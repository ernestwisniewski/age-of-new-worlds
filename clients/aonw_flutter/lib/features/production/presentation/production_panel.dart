import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../application/production_state.dart';
import '../read_model/production_view.dart';
import 'production_active_banner.dart';
import 'production_catalog.dart';
import 'production_catalog_preferences.dart';
import 'production_copy.dart';
import 'production_header.dart';

final class ProductionPanel extends StatefulWidget {
  const ProductionPanel({
    required this.state,
    required this.onAction,
    required this.onInspect,
    this.enabled = true,
    this.treasury,
    this.cityName,
    this.onClose,
    this.returnButton,
    this.catalogOverlay,
    super.key,
  });

  final ProductionState state;
  final ValueChanged<ProductionActionView> onAction;
  final ValueChanged<ProductionTargetView> onInspect;
  final bool enabled;
  final int? treasury;
  final String? cityName;
  final VoidCallback? onClose;
  final Widget? returnButton;
  final Widget? catalogOverlay;

  @override
  State<ProductionPanel> createState() => _ProductionPanelState();
}

final class _ProductionPanelState extends State<ProductionPanel> {
  late bool _stabilityOnly = widget.state.stabilityOnly;
  late ProductionCatalogPreferences _preferences = ProductionCatalogPreferences(
    widget.state.cityId,
  );

  @override
  void didUpdateWidget(ProductionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.cityId != widget.state.cityId ||
        oldWidget.state.stabilityOnly != widget.state.stabilityOnly) {
      _stabilityOnly = widget.state.stabilityOnly;
      _preferences = ProductionCatalogPreferences(widget.state.cityId);
    }
  }

  void _showFullCatalog() => setState(() {
    _stabilityOnly = false;
    _preferences.scrollOffset = 0;
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = ProductionCopy.of(context);
      final compact =
          constraints.maxHeight < 600 ||
          MediaQuery.textScalerOf(context).scale(14) > 20;
      return FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _background(
              ProductionHeader(
                returnButton: widget.returnButton,
                state: widget.state,
                cityName: widget.cityName,
                treasury: widget.treasury,
                onClose: widget.onClose,
              ),
            ),
            if (widget.state.loading)
              AonwProgressIndicator(
                semanticLabel: copy.text(ProductionText.loading),
                compact: true,
              )
            else if (widget.state.options case final options?)
              ..._content(options, compact),
            if (widget.state.commandPending)
              AonwProgressIndicator(
                semanticLabel: copy.text(ProductionText.executing),
                compact: true,
              ),
            if (widget.state.failure case final failure?)
              Text(
                copy.failure(failure),
                key: const ValueKey('production-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      );
    },
  );

  Widget _background(Widget child) => ProductionBackground(
    covered: widget.catalogOverlay != null,
    child: child,
  );

  List<Widget> _content(ProductionOptionsView options, bool compact) {
    final acceptsInput = widget.enabled && !widget.state.commandPending;
    final overview = options.currentOption == null
        ? null
        : ProductionActiveBanner(
            options: options,
            enabled: acceptsInput,
            onAction: widget.onAction,
            treasury: widget.treasury,
          );
    return [
      if (!compact && overview != null) _background(overview),
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _background(
              ProductionCatalog(
                key: ValueKey((options.cityId, _stabilityOnly)),
                onShowFullCatalog: _stabilityOnly ? _showFullCatalog : null,
                preferences: _preferences,
                header: compact ? overview : null,
                options: options,
                enabled: acceptsInput,
                onAction: widget.onAction,
                onDetails: widget.onInspect,
              ),
            ),
            ?widget.catalogOverlay,
          ],
        ),
      ),
    ];
  }
}

/// Keep the same catalog elements mounted behind inspections and confirmations.
final class ProductionBackground extends StatelessWidget {
  const ProductionBackground({
    required this.covered,
    required this.child,
    super.key,
  });

  final bool covered;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: covered,
    child: ExcludeSemantics(
      excluding: covered,
      child: TooltipVisibility(
        visible: !covered,
        child: IgnorePointer(ignoring: covered, child: child),
      ),
    ),
  );
}
