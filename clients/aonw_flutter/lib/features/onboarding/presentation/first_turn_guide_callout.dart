import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../application/first_turn_guide_progress.dart';
import 'first_turn_guide_panel.dart';
import 'first_turn_guide_targets.dart';

final class FirstTurnGuideCallout extends StatefulWidget {
  const FirstTurnGuideCallout({
    required this.progress,
    required this.onChanged,
    super.key,
  });
  final FirstTurnGuideProgress progress;
  final ValueChanged<FirstTurnGuideProgress> onChanged;

  @override
  State<FirstTurnGuideCallout> createState() => _FirstTurnGuideCalloutState();
}

final class _FirstTurnGuideCalloutState extends State<FirstTurnGuideCallout> {
  final _canvas = GlobalKey();
  Rect? _target;
  bool _measurementPending = false;

  void _measure(FirstTurnGuideTargets? targets) {
    if (_measurementPending) return;
    _measurementPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurementPending = false;
      if (!mounted) return;
      final box = _canvas.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      final next = targets?.rectFor(_anchor(widget.progress.step), box);
      if (_target != next) setState(() => _target = next);
    });
  }

  @override
  Widget build(BuildContext context) {
    _measure(FirstTurnGuideTargetScope.of(context));
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final width = math.min(420.0, math.max(0.0, size.width - 32));
          final height = math.min(360.0, math.max(0.0, size.height - 32));
          final target = _target?.intersect(Offset.zero & size);
          final left = ((target?.center.dx ?? size.width / 2) - width / 2)
              .clamp(16.0, math.max(16.0, size.width - width - 16))
              .toDouble();
          final top = _top(target, size.height, height);
          return Stack(
            key: _canvas,
            children: [
              if (target != null && !target.isEmpty)
                Positioned.fromRect(
                  rect: target.inflate(3),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: const ValueKey('first-turn-guide-highlight'),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AonwColorTokens.brandLight,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: left,
                top: top,
                width: width,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height),
                  child: FirstTurnGuidePanel(
                    progress: widget.progress,
                    onChanged: widget.onChanged,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

double _top(Rect? target, double screenHeight, double height) {
  final below = (target?.bottom ?? 4) + 12;
  if (below + height <= screenHeight - 16) return below;
  return ((target?.top ?? screenHeight) - height - 12).clamp(
    16.0,
    math.max(16.0, screenHeight - height - 16),
  );
}

FirstTurnGuideAnchor _anchor(FirstTurnGuideStep step) => switch (step) {
  FirstTurnGuideStep.selection ||
  FirstTurnGuideStep.orders ||
  FirstTurnGuideStep.city => FirstTurnGuideAnchor.selection,
  FirstTurnGuideStep.resources => FirstTurnGuideAnchor.resources,
  FirstTurnGuideStep.menu => FirstTurnGuideAnchor.menu,
  FirstTurnGuideStep.research => FirstTurnGuideAnchor.research,
  FirstTurnGuideStep.nextAction ||
  FirstTurnGuideStep.endTurn => FirstTurnGuideAnchor.turn,
};
