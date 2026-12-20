import 'package:flutter/material.dart';

import '../read_model/research_view.dart';
import 'research_navigation.dart';
import 'research_unlock_details.dart';

/// Keeps the browser mounted during an inspection so its scroll and focus
/// targets survive. Only the unlock identity is retained across query refreshes.
final class ResearchUnlockInspector extends StatefulWidget {
  const ResearchUnlockInspector({
    required this.options,
    required this.navigation,
    required this.child,
    super.key,
  });

  final List<ResearchOptionView> options;
  final ResearchNavigation navigation;
  final Widget child;

  @override
  State<ResearchUnlockInspector> createState() =>
      _ResearchUnlockInspectorState();
}

final class _ResearchUnlockInspectorState
    extends State<ResearchUnlockInspector> {
  final _focusNodes = <ResearchUnlockLocation, FocusNode>{};

  FocusNode _focusNode(ResearchUnlockLocation location) =>
      _focusNodes.putIfAbsent(location, () => FocusNode());

  void _inspect(ResearchUnlockLocation location) {
    if (!widget.options.any((option) => hasUnlock(option, location))) return;
    setState(() => widget.navigation.inspectedUnlock = location);
  }

  void _close() {
    final location = widget.navigation.inspectedUnlock;
    setState(() => widget.navigation.inspectedUnlock = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final node = _focusNodes[location];
      if (node == null || node.context == null || !node.canRequestFocus) return;
      node.requestFocus();
      // Resolve the return target before gamepad regions repair their focus
      // after the modal unregisters in this frame.
      FocusManager.instance.applyFocusChangesIfNeeded();
    });
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.navigation.inspectedUnlock;
    final source = widget.options
        .where((option) => hasUnlock(option, location))
        .firstOrNull;
    return ResearchUnlockScope(
      inspectingDetails: source != null && location!.fromDetails,
      focusNodeFor: _focusNode,
      onInspect: _inspect,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: source != null,
            child: ExcludeSemantics(
              excluding: source != null,
              child: widget.child,
            ),
          ),
          if (source != null)
            ResearchUnlockDetails(
              source: source,
              unlock: source.unlocks.firstWhere(
                (unlock) =>
                    unlock.kind == location!.kind &&
                    unlock.target == location.target,
              ),
              onClose: _close,
            ),
        ],
      ),
    );
  }
}

final class ResearchUnlockScope extends InheritedWidget {
  const ResearchUnlockScope({
    required this.inspectingDetails,
    required this.focusNodeFor,
    required this.onInspect,
    required super.child,
    super.key,
  });

  final bool inspectingDetails;
  final FocusNode Function(ResearchUnlockLocation) focusNodeFor;
  final ValueChanged<ResearchUnlockLocation> onInspect;

  static ResearchUnlockScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ResearchUnlockScope>()!;

  @override
  bool updateShouldNotify(ResearchUnlockScope oldWidget) =>
      oldWidget.inspectingDetails != inspectingDetails ||
      oldWidget.focusNodeFor != focusNodeFor ||
      oldWidget.onInspect != onInspect;
}
