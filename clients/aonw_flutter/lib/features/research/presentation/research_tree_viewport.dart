part of 'research_tree.dart';

final class _ResearchTreeViewport {
  final horizontal = ScrollController();
  final vertical = ScrollController();
  Map<TechnologyIdView, Rect> bounds = {};

  void center(BuildContext context, TechnologyIdView? technology) {
    final rect = bounds[technology];
    if (rect == null || !horizontal.hasClients || !vertical.hasClients) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _centerAxis(horizontal, rect.center.dx, reduceMotion);
    _centerAxis(vertical, rect.center.dy, reduceMotion);
  }

  void _centerAxis(
    ScrollController controller,
    double center,
    bool reduceMotion,
  ) {
    final position = controller.position;
    final offset = (center - position.viewportDimension / 2).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (reduceMotion) {
      controller.jumpTo(offset);
    } else {
      controller.animateTo(
        offset,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  void dispose() {
    horizontal.dispose();
    vertical.dispose();
  }
}
