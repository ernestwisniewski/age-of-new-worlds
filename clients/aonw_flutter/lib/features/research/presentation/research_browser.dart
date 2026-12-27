import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_tree.dart';
import 'technology_details.dart';

part 'research_mode_bar.dart';

typedef ResearchCatalogBuilder =
    Widget Function(ValueChanged<TechnologyIdView>);

/// Selecting a graph node or a catalog card opens details. Only explicit
/// research actions send a command for the current recipient.
final class ResearchBrowser extends StatefulWidget {
  const ResearchBrowser({
    required this.options,
    required this.activeTechnology,
    required this.enabled,
    required this.onSelect,
    required this.navigation,
    required this.catalog,
    this.embedded = false,
    this.recommendations,
    this.headerBuilder,
    this.returnButton,
    super.key,
  });

  final List<ResearchOptionView> options;
  final TechnologyIdView? activeTechnology;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final ResearchNavigation navigation;
  final ResearchCatalogBuilder catalog;
  final bool embedded;
  final ResearchCatalogBuilder? recommendations;
  final Widget Function(Widget? leading)? headerBuilder;
  final Widget? returnButton;

  @override
  State<ResearchBrowser> createState() => _ResearchBrowserState();
}

final class _ResearchBrowserState extends State<ResearchBrowser> {
  int _locateRequest = 0;

  void _locate(TechnologyIdView technology) => setState(() {
    _navigation.pathTarget = technology;
    _locateRequest++;
  });

  ResearchNavigation get _navigation => widget.navigation;

  void _inspect(TechnologyIdView id) => setState(() {
    _navigation.selected = id;
    if (_navigation.tree) _navigation.pathTarget = id;
  });

  void _back() => setState(() {
    if (_navigation.selected != null) {
      _navigation.selected = null;
    } else {
      _navigation.tree = false;
    }
  });

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final selected = widget.options
        .where((option) => option.technology == _navigation.selected)
        .firstOrNull;
    final content = LayoutBuilder(
      builder: (context, constraints) => _layout(context, constraints, copy),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: selected != null,
          child: ExcludeSemantics(excluding: selected != null, child: content),
        ),
        if (selected != null)
          TechnologyDetails(
            returnButton: widget.returnButton,
            option: selected,
            enabled: widget.enabled,
            onSelect: widget.onSelect,
            onClose: _back,
            fromTree: _navigation.tree,
          ),
      ],
    );
  }

  Widget _treeRegion(Widget content) => MapGamepadRegion(
    section: MapHudSection.globalActions,
    priority: MapGamepadPriority.popup,
    onCancel: _back,
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _back},
      child: Focus(autofocus: true, skipTraversal: true, child: content),
    ),
  );

  Widget _layout(
    BuildContext context,
    BoxConstraints constraints,
    ResearchCopy copy,
  ) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    // Keep the browser mounted, but give only the topmost header the action.
    final header = widget.headerBuilder?.call(
      _navigation.selected == null || widget.returnButton == null
          ? widget.returnButton
          : const SizedBox.square(dimension: AonwSizes.minimumInteractive),
    );
    // Register the toolbar before the board so the first gamepad step
    // reaches inspection, ahead of the explicit research command.
    final toolbar = _ResearchModeBar(
      embedded: widget.embedded,
      compact: constraints.maxWidth < 560 * scale,
      tree: _navigation.tree,
      catalog: _navigation.catalog || widget.recommendations == null,
      count: widget.options.length,
      onToggle: _navigation.tree
          ? _back
          : () => setState(() => _navigation.tree = true),
      onCatalog: widget.recommendations == null
          ? null
          : () => setState(() => _navigation.catalog = !_navigation.catalog),
      onActive: _locateAction(widget.activeTechnology),
      onSelection: _locateAction(_navigation.pathTarget),
    );
    if (constraints.maxHeight >= 320 * scale) {
      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toolbar,
          Expanded(child: _body(copy)),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?header,
          Expanded(child: _navigation.tree ? _treeRegion(content) : content),
        ],
      );
    }
    final scroll = NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverToBoxAdapter(child: toolbar),
      ],
      body: _body(copy),
    );
    return _navigation.tree ? _treeRegion(scroll) : scroll;
  }

  VoidCallback? _locateAction(TechnologyIdView? id) =>
      id == null ? null : () => _locate(id);

  Widget _body(ResearchCopy copy) {
    if (!_navigation.tree) {
      return !_navigation.catalog
          ? widget.recommendations?.call(_inspect) ?? widget.catalog(_inspect)
          : widget.catalog(_inspect);
    }
    return ResearchTree(
      options: widget.options,
      pathTarget: _navigation.pathTarget,
      enabled: widget.enabled,
      onSelect: widget.onSelect,
      locateRequest: _locateRequest,
      fallback: Column(
        children: [
          Text(copy.text(ResearchText.treeUnavailable)),
          Expanded(child: widget.catalog(_inspect)),
        ],
      ),
      onInspect: _inspect,
    );
  }
}
