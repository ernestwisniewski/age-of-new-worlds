part of 'research_tree.dart';

const _boardPadding = 16.0;
const _rowGap = 18.0;

final class _TreeGeometry {
  _TreeGeometry(
    ResearchTreeLayout layout, {
    required this.compact,
    required double scale,
  }) {
    final width = (compact ? 164 : 194) * scale;
    final height = (compact ? 164 : 174) * scale;
    final columnGap = compact ? 34.0 : 52.0;
    var right = 0.0;
    var bottom = 0.0;
    for (final entry in layout.positions.entries) {
      final (column, row) = entry.value;
      final rect = Rect.fromLTWH(
        _boardPadding + column * (width + columnGap),
        _boardPadding + row * (height + _rowGap),
        width,
        height,
      );
      bounds[entry.key] = rect;
      right = math.max(right, rect.right);
      bottom = math.max(bottom, rect.bottom);
    }
    size = Size(right + _boardPadding, bottom + _boardPadding);
  }

  final bool compact;
  final bounds = <TechnologyIdView, Rect>{};
  late final Size size;
}
