import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// Double frame shared by the game's dialogs and HUD popovers.
final class AonwModalSurface extends StatelessWidget {
  const AonwModalSurface({
    required this.child,
    this.footerHeight = 0,
    super.key,
  }) : assert(footerHeight >= 0);

  /// A pinned action extends the last surface color below the content.
  final double footerHeight;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    final colors = Theme.of(context).colorScheme;
    final inner = BorderRadius.circular(AonwRadii.panel - 2);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: contrast ? colors.surface : null,
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        gradient: contrast ? null : _BodyGradient(footerHeight),
        border: Border.all(
          color: contrast
              ? colors.outline
              : AonwColorTokens.brand.withAlpha(170),
          width: contrast ? 2 : 1,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0xB4000000),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
          BoxShadow(
            color: AonwColorTokens.copper.withAlpha(30),
            blurRadius: 40,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: inner,
            border: Border.all(
              color: AonwColorTokens.copperDeep.withAlpha(110),
            ),
          ),
          child: ClipRRect(
            borderRadius: inner,
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

final class _BodyGradient extends LinearGradient {
  const _BodyGradient(this.footerHeight)
    : super(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [AonwColorTokens.surface, Color(0xFF1A1A1F)],
      );

  final double footerHeight;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final body = rect.height > footerHeight
        ? Rect.fromLTWH(
            rect.left,
            rect.top,
            rect.width,
            rect.height - footerHeight,
          )
        : rect;
    return super.createShader(body, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is _BodyGradient && other.footerHeight == footerHeight;

  @override
  int get hashCode => Object.hash(_BodyGradient, footerHeight);
}
