import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../application/production_state.dart';
import '../read_model/production_view.dart';
import 'production_active_banner.dart';
import 'production_catalog.dart';
import 'production_catalog_preferences.dart';
import 'production_copy.dart';

final class ProductionPanel extends StatefulWidget {
  const ProductionPanel({
    required this.state,
    required this.onAction,
    required this.onInspect,
    this.enabled = true,
    this.treasury,
    this.cityName,
    this.onClose,
    super.key,
  });

  final ProductionState state;
  final ValueChanged<ProductionActionView> onAction;
  final ValueChanged<ProductionTargetView> onInspect;
  final bool enabled;
  final int? treasury;
  final String? cityName;
  final VoidCallback? onClose;

  @override
  State<ProductionPanel> createState() => _ProductionPanelState();
}

final class _ProductionPanelState extends State<ProductionPanel> {
  late ProductionCatalogPreferences _preferences = ProductionCatalogPreferences(
    widget.state.cityId,
  );

  @override
  void didUpdateWidget(ProductionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.cityId != widget.state.cityId) {
      _preferences = ProductionCatalogPreferences(widget.state.cityId);
    }
  }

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
            _header(context, copy),
            const SizedBox(height: AonwSpacing.sm),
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

  Widget _header(BuildContext context, ProductionCopy copy) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.text(ProductionText.title),
              style: AonwTextStyles.screenTitle,
            ),
            if (widget.cityName case final name?)
              Text(name, style: AonwTextStyles.cardTitle),
          ],
        ),
      ),
      if (widget.onClose != null)
        IconButton(
          key: const ValueKey('close-production'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: widget.state.commandPending ? null : widget.onClose,
          icon: const Icon(Icons.close),
        ),
    ],
  );

  List<Widget> _content(ProductionOptionsView options, bool compact) {
    final acceptsInput = widget.enabled && !widget.state.commandPending;
    final overview = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductionActiveBanner(
          options: options,
          enabled: acceptsInput,
          onAction: widget.onAction,
          treasury: widget.treasury,
        ),
        if (widget.state.resources case final resources?)
          Padding(
            padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
            child: _ResourceSummary(resources: resources),
          ),
      ],
    );
    return [
      if (!compact) overview,
      Expanded(
        child: _catalog(options, compact ? overview : null, acceptsInput),
      ),
    ];
  }

  Widget _catalog(
    ProductionOptionsView options,
    Widget? header,
    bool acceptsInput,
  ) => ProductionCatalog(
    key: ValueKey(options.cityId),
    preferences: _preferences,
    header: header,
    options: options,
    enabled: acceptsInput,
    onAction: widget.onAction,
    onDetails: widget.onInspect,
  );
}

final class _ResourceSummary extends StatelessWidget {
  const _ResourceSummary({required this.resources});

  final StrategicResourceProjectionView resources;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final value = resources.output.isEmpty
        ? '—'
        : resources.output
              .map((item) => '${copy.resource(item.resource)} ${item.amount}')
              .join(', ');
    return Semantics(
      label: copy.text(ProductionText.resources),
      value: value,
      child: Text('${copy.text(ProductionText.resources)}: $value'),
    );
  }
}
