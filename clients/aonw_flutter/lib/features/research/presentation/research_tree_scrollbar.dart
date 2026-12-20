part of 'research_tree.dart';

/// The horizontal track stays within reach while the board scrolls vertically.
final class _TreeScrollbar extends StatelessWidget {
  const _TreeScrollbar({
    required this.controller,
    required this.compact,
    required this.contentWidth,
  });

  final ScrollController controller;
  final bool compact;
  final double contentWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final track = constraints.maxWidth;
      final visible = track + (compact ? 28 : 40);
      final minimum = compact ? 36.0 : 48.0;
      if (contentWidth <= visible || track <= minimum) {
        return const SizedBox.shrink();
      }
      final width = math.max(minimum, track * visible / contentWidth);
      final travel = track - width;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (event) => _seek(event.localPosition.dx - width / 2, travel),
        onHorizontalDragUpdate: (event) =>
            _seek(_position(travel) + event.delta.dx, travel),
        child: SizedBox(
          key: const ValueKey('research-tree-track'),
          height: compact ? 12 : 14,
          child: DecoratedBox(
            decoration: _track(),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 4,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(82),
                        borderRadius: BorderRadius.circular(AonwRadii.pill),
                      ),
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, child) => Positioned(
                    left: _position(travel),
                    top: 3,
                    bottom: 3,
                    width: width,
                    child: child!,
                  ),
                  child: DecoratedBox(decoration: _thumb()),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  double _position(double travel) {
    if (!controller.hasClients || !controller.position.hasContentDimensions) {
      return 0;
    }
    final max = controller.position.maxScrollExtent;
    return max <= 0 ? 0 : travel * (controller.offset / max).clamp(0, 1);
  }

  void _seek(double left, double travel) {
    if (!controller.hasClients) return;
    controller.jumpTo(
      (left / travel).clamp(0, 1) * controller.position.maxScrollExtent,
    );
  }

  ShapeDecoration _track() => ShapeDecoration(
    color: AonwColorTokens.surfaceDeep.withAlpha(156),
    shape: StadiumBorder(
      side: BorderSide(color: AonwColorTokens.scienceAccent.withAlpha(72)),
    ),
    shadows: [
      BoxShadow(
        color: Colors.black.withAlpha(92),
        blurRadius: 7,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: AonwColorTokens.scienceAccent.withAlpha(18),
        blurRadius: 9,
      ),
    ],
  );

  ShapeDecoration _thumb() => ShapeDecoration(
    shape: StadiumBorder(
      side: BorderSide(color: AonwColorTokens.brandLight.withAlpha(118)),
    ),
    gradient: LinearGradient(
      colors: [
        AonwColorTokens.scienceAccent.withAlpha(235),
        AonwColorTokens.brandLight.withAlpha(200),
      ],
    ),
  );
}
