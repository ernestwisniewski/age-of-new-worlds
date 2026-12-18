import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_tree.dart';
import 'technology_details.dart';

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
    this.recommendations,
    this.header,
    super.key,
  });

  final List<ResearchOptionView> options;
  final TechnologyIdView? activeTechnology;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final ResearchNavigation navigation;
  final ResearchCatalogBuilder catalog;
  final ResearchCatalogBuilder? recommendations;
  final Widget? header;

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
          child: ExcludeSemantics(
            excluding: selected != null,
            child: _navigation.tree ? _treeRegion(content) : content,
          ),
        ),
        if (selected != null)
          TechnologyDetails(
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
    final toolbar = _toolbar(copy);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (constraints.maxHeight >= 300 * scale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.header,
          toolbar,
          Expanded(child: _body(copy)),
        ],
      );
    }
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        if (widget.header case final header?) SliverToBoxAdapter(child: header),
        SliverToBoxAdapter(child: toolbar),
      ],
      body: _body(copy),
    );
  }

  Widget _toolbar(ResearchCopy copy) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Wrap(
      alignment: WrapAlignment.end,
      children: [
        if (!_navigation.tree && widget.recommendations != null)
          AonwButton(
            variant: AonwButtonVariant.quiet,
            key: const ValueKey("research-recommendations-mode"),
            onPressed: () =>
                setState(() => _navigation.catalog = !_navigation.catalog),
            label: copy.text(
              _navigation.catalog
                  ? ResearchText.recommendations
                  : ResearchText.catalog,
            ),
          ),
        if (_navigation.tree) ...[
          if (widget.activeTechnology case final active?)
            AonwButton(
              key: const ValueKey('research-locate-active'),
              variant: AonwButtonVariant.quiet,
              label: copy.locateActive,
              icon: const Icon(Icons.my_location),
              onPressed: () => _locate(active),
            ),
          if (_navigation.pathTarget case final target?)
            AonwButton(
              key: const ValueKey('research-locate-selection'),
              variant: AonwButtonVariant.quiet,
              label: copy.locateSelection,
              icon: const Icon(Icons.center_focus_strong),
              onPressed: () => _locate(target),
            ),
        ],
        AonwButton(
          variant: AonwButtonVariant.quiet,
          key: const ValueKey('research-view-mode'),
          onPressed: _navigation.tree
              ? _back
              : () => setState(() => _navigation.tree = true),
          icon: Icon(
            _navigation.tree ? Icons.arrow_back : Icons.account_tree_outlined,
          ),
          label: copy.text(_modeLabel()),
        ),
      ],
    ),
  );

  ResearchText _modeLabel() {
    return _navigation.tree
        ? (!_navigation.catalog && widget.recommendations != null
              ? ResearchText.recommendations
              : ResearchText.catalog)
        : ResearchText.tree;
  }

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
