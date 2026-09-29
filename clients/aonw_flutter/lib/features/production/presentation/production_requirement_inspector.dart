import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../research/application/research_state.dart';
import '../../research/read_model/research_view.dart';
import '../../resources/presentation/strategic_resource_panel.dart';
import 'production_requirement_link.dart';
import 'production_technology_requirement.dart';

/// Read-only recipient projections over the mounted production browser. Closing
/// a requirement returns to the same product, search, scroll and control.
final class ProductionRequirementInspector extends StatefulWidget {
  const ProductionRequirementInspector({
    required this.player,
    required this.research,
    required this.contextKey,
    required this.child,
    super.key,
  });

  final PlayerMapView player;
  final ResearchState research;
  final Object contextKey;
  final Widget child;

  @override
  State<ProductionRequirementInspector> createState() =>
      _ProductionRequirementInspectorState();
}

final class _ProductionRequirementInspectorState
    extends State<ProductionRequirementInspector> {
  TechnologyIdView? _technology;
  bool _resources = false;
  FocusNode? _returnFocus;

  ResearchOptionView? _option(TechnologyIdView? technology) {
    final options = widget.research.options;
    final stamp = widget.player.stamp;
    if (options == null ||
        widget.research.loading ||
        options.playerId != widget.player.actorPlayerId ||
        options.stamp.revision != stamp.revision ||
        options.stamp.stateDigest != stamp.stateDigest ||
        options.stamp.mapHash != stamp.mapHash ||
        options.stamp.rulesetHash != stamp.rulesetHash) {
      return null;
    }
    return options.options
        .where((option) => option.technology == technology)
        .firstOrNull;
  }

  @override
  void didUpdateWidget(ProductionRequirementInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contextKey != widget.contextKey ||
        oldWidget.player.actorPlayerId != widget.player.actorPlayerId ||
        oldWidget.player.stamp.mapHash != widget.player.stamp.mapHash ||
        oldWidget.player.stamp.rulesetHash != widget.player.stamp.rulesetHash) {
      _technology = null;
      _resources = false;
      _returnFocus = null;
    } else if (_technology != null && _option(_technology) == null) {
      _technology = null;
    }
  }

  void _close() {
    setState(() {
      _technology = null;
      _resources = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final node = _returnFocus;
      _returnFocus = null;
      if (node == null || node.context == null || !node.canRequestFocus) return;
      node.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final option = _option(_technology);
    final open = option != null || _resources;
    return ProductionRequirementScope(
      canInspectTechnology: (technology) => _option(technology) != null,
      onTechnology: (technology, focus) {
        if (_option(technology) == null) return;
        setState(() {
          _technology = technology;
          _resources = false;
          _returnFocus = focus;
        });
      },
      onResources: (focus) => setState(() {
        _technology = null;
        _resources = true;
        _returnFocus = focus;
      }),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: open,
            child: ExcludeSemantics(
              excluding: open,
              child: IgnorePointer(ignoring: open, child: widget.child),
            ),
          ),
          if (open) _inspection(option),
        ],
      ),
    );
  }

  Widget _inspection(ResearchOptionView? option) => MapGamepadRegion(
    section: MapHudSection.selectionActions,
    priority: MapGamepadPriority.modal,
    onCancel: _close,
    scrollBeforeFocus: true,
    child: FocusScope(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
        child: Stack(
          fit: StackFit.expand,
          children: [
            ModalBarrier(color: Colors.black54, onDismiss: _close),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AonwSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: option == null
                        ? StrategicResourcePanel(
                            player: widget.player,
                            onClose: _close,
                            opaque: true,
                          )
                        : ProductionTechnologyRequirement(
                            option: option,
                            onClose: _close,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
