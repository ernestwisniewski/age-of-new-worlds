import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Small decorative crops; no text, controls or full atlas pages are decoded.
final class AonwPanelOrnaments extends StatelessWidget {
  const AonwPanelOrnaments({super.key});

  static const corner = AssetImage('assets/ui_ornaments/corner.png');
  static const divider = AssetImage('assets/ui_ornaments/divider.png');

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.highContrastOf(context)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          children: [
            for (final placement in [
              (alignment: Alignment.topLeft, angle: 0.0),
              (alignment: Alignment.topRight, angle: math.pi / 2),
              (alignment: Alignment.bottomRight, angle: math.pi),
              (alignment: Alignment.bottomLeft, angle: -math.pi / 2),
            ])
              Align(
                alignment: placement.alignment,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Transform.rotate(
                    angle: placement.angle,
                    child: Image(
                      image: corner,
                      width: 26,
                      height: 26,
                      opacity: const AlwaysStoppedAnimation(0.38),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: Image(
                image: divider,
                width: 116,
                height: 10,
                opacity: AlwaysStoppedAnimation(0.5),
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
