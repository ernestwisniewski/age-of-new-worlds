import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_button_styles.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_tree_layout.dart';
import 'research_tree_path.dart';
import 'technology_card_content.dart';

part 'research_tree_edges.dart';
part 'research_tree_geometry.dart';
part 'research_tree_node.dart';
part 'research_tree_viewport.dart';

final class ResearchTree extends StatefulWidget {
  const ResearchTree({
    required this.options,
    required this.onInspect,
    required this.fallback,
    required this.pathTarget,
    required this.estimates,
    required this.enabled,
    required this.onSelect,
    required this.locateRequest,
    super.key,
  });

  final List<ResearchOptionView> options;
  final ValueChanged<TechnologyIdView> onInspect;
  final Widget fallback;
  final TechnologyIdView? pathTarget;
  final Map<TechnologyIdView, int> estimates;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final int locateRequest;

  @override
  State<ResearchTree> createState() => _ResearchTreeState();
}

final class _ResearchTreeState extends State<ResearchTree> {
  final _viewport = _ResearchTreeViewport();

  @override
  void didUpdateWidget(ResearchTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.locateRequest != oldWidget.locateRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _viewport.center(context, widget.pathTarget);
      });
    }
  }

  @override
  void dispose() {
    _viewport.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _canvas(context, constraints.maxWidth),
  );

  Widget _canvas(BuildContext context, double width) {
    final options = widget.options;
    final layout = ResearchTreeLayout.fromOptions(options);
    if (layout == null || layout.columns.isEmpty) return widget.fallback;
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    final nodeWidth = math
        .min(260 * scale, math.max(160, width - 8))
        .toDouble();
    final nodeSize = Size(
      nodeWidth,
      _nodeHeight(context, options, nodeWidth, widget.estimates),
    );
    final bounds = _nodeBounds(layout, nodeSize);
    _viewport.bounds = bounds;
    final path = ResearchTreePath(options, widget.pathTarget);
    final size = Size(
      layout.columns.length * (nodeSize.width + 48),
      layout.columns.map((column) => column.length).reduce(math.max) *
          (nodeSize.height + 20),
    );
    return _scrollCanvas(
      size,
      CustomPaint(
        painter: _ResearchTreeEdges(
          options: options,
          bounds: bounds,
          colors: Theme.of(context).colorScheme,
          path: path,
        ),
        child: _nodes(bounds, path),
      ),
    );
  }

  Widget _nodes(Map<TechnologyIdView, Rect> bounds, ResearchTreePath path) =>
      Stack(
        children: [
          for (final option in widget.options)
            Positioned.fromRect(
              rect: bounds[option.technology]!,
              child: _ResearchTreeNode(
                option: option,
                onInspect: widget.onInspect,
                onSelect: widget.onSelect,
                enabled: widget.enabled,
                turnsRemaining: widget.estimates[option.technology],
                path: path,
              ),
            ),
        ],
      );

  Widget _scrollCanvas(Size size, Widget child) => Scrollbar(
    controller: _viewport.horizontal,
    thumbVisibility: true,
    child: ClipRect(
      child: SingleChildScrollView(
        controller: _viewport.horizontal,
        key: const PageStorageKey('research-tree-horizontal'),
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          controller: _viewport.vertical,
          key: const PageStorageKey('research-tree-vertical'),
          child: RepaintBoundary(
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
    ),
  );
}

Map<TechnologyIdView, Rect> _nodeBounds(
  ResearchTreeLayout layout,
  Size nodeSize,
) => {
  for (var column = 0; column < layout.columns.length; column++)
    for (var row = 0; row < layout.columns[column].length; row++)
      layout.columns[column][row].technology: Rect.fromLTWH(
        column * (nodeSize.width + 48) + 4,
        row * (nodeSize.height + 20) + 4,
        nodeSize.width,
        nodeSize.height,
      ),
};
