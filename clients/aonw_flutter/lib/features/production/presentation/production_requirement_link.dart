import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_button.dart';
import '../../research/read_model/research_view.dart';

final class ProductionRequirementScope extends InheritedWidget {
  const ProductionRequirementScope({
    required this.canInspectTechnology,
    required this.onTechnology,
    required this.onResources,
    required super.child,
    super.key,
  });

  final bool Function(TechnologyIdView) canInspectTechnology;
  final void Function(TechnologyIdView, FocusNode) onTechnology;
  final ValueChanged<FocusNode> onResources;

  static ProductionRequirementScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProductionRequirementScope>();

  @override
  bool updateShouldNotify(ProductionRequirementScope oldWidget) => true;
}

/// The originating control owns its focus node while the inspection covers it.
final class ProductionRequirementLink extends StatefulWidget {
  const ProductionRequirementLink({
    required this.label,
    required this.onInspect,
    this.met,
    super.key,
  });

  final String label;
  final ValueChanged<FocusNode> onInspect;
  final bool? met;

  @override
  State<ProductionRequirementLink> createState() =>
      _ProductionRequirementLinkState();
}

final class _ProductionRequirementLinkState
    extends State<ProductionRequirementLink> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    checked: widget.met,
    child: AonwButton(
      variant: AonwButtonVariant.quiet,
      focusNode: _focus,
      label: widget.label,
      icon: Icon(switch (widget.met) {
        true => Icons.check_circle_outline,
        false => Icons.cancel_outlined,
        null => Icons.info_outline,
      }),
      onPressed: () => widget.onInspect(_focus),
    ),
  );
}
