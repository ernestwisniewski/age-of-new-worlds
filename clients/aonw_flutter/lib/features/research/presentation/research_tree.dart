import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_info_badge.dart';
import 'research_tree_layout.dart';
import 'research_tree_path.dart';
import 'research_unlock_inspector.dart';

part 'research_tree_edges.dart';
part 'research_tree_geometry.dart';
part 'research_tree_node.dart';
part 'research_tree_scrollbar.dart';
part 'research_tree_viewport.dart';

final class ResearchTree extends StatefulWidget {
  const ResearchTree({
    required this.options,
    required this.onInspect,
    required this.fallback,
    required this.pathTarget,
    required this.enabled,
    required this.onSelect,
    required this.locateRequest,
    super.key,
  });

  final List<ResearchOptionView> options;
  final ValueChanged<TechnologyIdView> onInspect;
  final Widget fallback;
  final TechnologyIdView? pathTarget;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final int locateRequest;

  @override
  State<ResearchTree> createState() => _ResearchTreeState();
}

final class _ResearchTreeState extends State<ResearchTree>
    with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  final _viewport = _ResearchTreeViewport();

  @override
  void didUpdateWidget(ResearchTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pathTarget != oldWidget.pathTarget &&
        _pathTarget != null &&
        !MediaQuery.disableAnimationsOf(context)) {
      // Trace a newly inspected path once, then return to an idle HUD.
      _phase.forward(from: 0);
    }
    if (widget.locateRequest != oldWidget.locateRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _viewport.center(context, widget.pathTarget);
      });
    }
  }

  @override
  void dispose() {
    _phase.dispose();
    _viewport.dispose();
    super.dispose();
  }

  TechnologyIdView? get _pathTarget {
    final target = widget.pathTarget;
    if (target == null) return null;
    final state = widget.options
        .where((o) => o.technology == target)
        .firstOrNull
        ?.availability;
    return switch (state) {
      TechnologyAvailabilityView.lockedByTechnology ||
      TechnologyAvailabilityView.lockedByPrerequisites => target,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    final layout = ResearchTreeLayout.fromOptions(options);
    if (layout == null || layout.positions.isEmpty) return widget.fallback;
    final geometry = _TreeGeometry(
      layout,
      compact: MediaQuery.sizeOf(context).width < 620,
      scale: math.max(1, MediaQuery.textScalerOf(context).scale(12) / 12),
    );
    _viewport.bounds = geometry.bounds;
    final path = ResearchTreePath(options, _pathTarget);
    return _scrollCanvas(
      geometry,
      SizedBox.fromSize(
        size: geometry.size,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ResearchTreeEdges(
                    options: options,
                    bounds: geometry.bounds,
                    path: path,
                    phase: _phase,
                  ),
                ),
              ),
            ),
            for (final option in options)
              Positioned.fromRect(
                rect: geometry.bounds[option.technology]!,
                child: _ResearchTreeNode(
                  option: option,
                  selected: widget.pathTarget == option.technology,
                  related: path.contains(option.technology),
                  onInspect: widget.onInspect,
                  onSelect: widget.onSelect,
                  enabled: widget.enabled,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _scrollCanvas(_TreeGeometry geometry, Widget board) {
    final compact = geometry.compact;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scrollbar(
            controller: _viewport.vertical,
            thumbVisibility: !compact,
            child: SingleChildScrollView(
              controller: _viewport.vertical,
              key: const PageStorageKey('research-tree-vertical'),
              padding: EdgeInsets.only(bottom: compact ? 24 : 28),
              child: SingleChildScrollView(
                controller: _viewport.horizontal,
                key: const PageStorageKey('research-tree-horizontal'),
                scrollDirection: Axis.horizontal,
                child: RepaintBoundary(child: board),
              ),
            ),
          ),
          Positioned(
            left: compact ? 14 : 20,
            right: compact ? 14 : 20,
            bottom: compact ? 8 : 10,
            child: _TreeScrollbar(
              controller: _viewport.horizontal,
              compact: compact,
              contentWidth: geometry.size.width,
            ),
          ),
        ],
      ),
    );
  }
}
