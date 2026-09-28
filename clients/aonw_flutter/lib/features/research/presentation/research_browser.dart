import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_tree.dart';

/// Navigation inside a recipient's research projection. Selecting a graph node
/// only opens details; the supplied detail widget owns the command callback.
final class ResearchBrowser extends StatefulWidget {
  const ResearchBrowser({
    required this.options,
    required this.navigation,
    required this.catalog,
    required this.details,
    this.recommendations,
    this.header,
    super.key,
  });

  final List<ResearchOptionView> options;
  final ResearchNavigation navigation;
  final Widget catalog;
  final Widget? recommendations;
  final Widget? header;
  final Widget Function(ResearchOptionView) details;

  @override
  State<ResearchBrowser> createState() => _ResearchBrowserState();
}

final class _ResearchBrowserState extends State<ResearchBrowser> {
  ResearchNavigation get _navigation => widget.navigation;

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
      builder: (context, constraints) =>
          _layout(context, constraints, copy, selected),
    );
    if (!_navigation.tree) return content;
    return MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: MapGamepadPriority.popup,
      onCancel: _back,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _back},
        child: Focus(autofocus: true, skipTraversal: true, child: content),
      ),
    );
  }

  Widget _layout(
    BuildContext context,
    BoxConstraints constraints,
    ResearchCopy copy,
    ResearchOptionView? selected,
  ) {
    final toolbar = _toolbar(copy, selected);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (constraints.maxHeight >= 300 * scale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.header,
          toolbar,
          Expanded(child: _body(copy, selected)),
        ],
      );
    }
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        if (widget.header case final header?) SliverToBoxAdapter(child: header),
        SliverToBoxAdapter(child: toolbar),
      ],
      body: _body(copy, selected),
    );
  }

  Widget _toolbar(ResearchCopy copy, ResearchOptionView? selected) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Wrap(
      alignment: WrapAlignment.end,
      children: [
        if (!_navigation.tree && widget.recommendations != null)
          TextButton(
            key: const ValueKey("research-recommendations-mode"),
            onPressed: () =>
                setState(() => _navigation.catalog = !_navigation.catalog),
            child: Text(
              copy.text(
                _navigation.catalog
                    ? ResearchText.recommendations
                    : ResearchText.catalog,
              ),
            ),
          ),
        TextButton.icon(
          key: const ValueKey('research-view-mode'),
          onPressed: _navigation.tree
              ? _back
              : () => setState(() => _navigation.tree = true),
          icon: Icon(
            _navigation.tree ? Icons.arrow_back : Icons.account_tree_outlined,
          ),
          label: Text(copy.text(_modeLabel(selected))),
        ),
      ],
    ),
  );

  ResearchText _modeLabel(ResearchOptionView? selected) {
    if (selected != null) return ResearchText.backToTree;
    return _navigation.tree
        ? (!_navigation.catalog && widget.recommendations != null
              ? ResearchText.recommendations
              : ResearchText.catalog)
        : ResearchText.tree;
  }

  Widget _body(ResearchCopy copy, ResearchOptionView? selected) {
    if (!_navigation.tree) {
      return !_navigation.catalog
          ? widget.recommendations ?? widget.catalog
          : widget.catalog;
    }
    final tree = ResearchTree(
      options: widget.options,
      fallback: Column(
        children: [
          Text(copy.text(ResearchText.treeUnavailable)),
          Expanded(child: widget.catalog),
        ],
      ),
      onInspect: (technology) =>
          setState(() => _navigation.selected = technology),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Visibility(visible: selected == null, maintainState: true, child: tree),
        if (selected != null)
          SingleChildScrollView(
            key: PageStorageKey(('research-tree-details', selected.technology)),
            child: widget.details(selected),
          ),
      ],
    );
  }
}
