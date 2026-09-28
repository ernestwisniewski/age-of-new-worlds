part of 'research_tree.dart';

const _treeContentPadding = EdgeInsets.all(AonwSpacing.md);
const _treeActionPadding = EdgeInsets.fromLTRB(
  AonwSpacing.md,
  0,
  AonwSpacing.md,
  AonwSpacing.md,
);

double _nodeHeight(
  BuildContext context,
  List<ResearchOptionView> options,
  double width,
  Map<TechnologyIdView, int> estimates,
) {
  final actionHeight = _actionHeight(
    context,
    width - _treeActionPadding.horizontal,
  );
  return options.fold<double>(
    0,
    (height, option) => math.max(
      height,
      technologyCardContentHeight(
            context,
            option,
            width - _treeContentPadding.horizontal,
            turnsRemaining: estimates[option.technology],
          ).ceilToDouble() +
          _treeContentPadding.vertical +
          actionHeight +
          _treeActionPadding.vertical,
    ),
  );
}

/// Resolve the same label style and native Material sizing used by AonwButton.
/// The tap target can exceed the painted button when visual density changes.
double _actionHeight(BuildContext context, double width) {
  final theme = Theme.of(context);
  final style = AonwButtonStyles.action(theme.colorScheme);
  final density =
      theme.filledButtonTheme.style?.visualDensity ?? theme.visualDensity;
  final adjustment = density.baseSizeAdjustment;
  final padding = style.padding!
      .resolve({})!
      .add(
        EdgeInsets.symmetric(
          horizontal: math.max(0, adjustment.dx),
          vertical: adjustment.dy,
        ),
      )
      .clamp(EdgeInsets.zero, EdgeInsetsGeometry.infinity)
      .resolve(Directionality.of(context));
  final painter = TextPainter(
    text: TextSpan(
      text: ResearchCopy.of(context).text(ResearchText.choose),
      style: style.textStyle!.resolve({}),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: math.max(1, width - padding.horizontal));
  final minimum = style.minimumSize!.resolve({})!;
  final constraints = density.effectiveConstraints(
    BoxConstraints(minWidth: minimum.width, minHeight: minimum.height),
  );
  final tapTarget =
      theme.filledButtonTheme.style?.tapTargetSize ??
      theme.materialTapTargetSize;
  final tapHeight = tapTarget == MaterialTapTargetSize.padded
      ? kMinInteractiveDimension + adjustment.dy
      : 0.0;
  final height = math.max(
    math.max(constraints.minHeight, tapHeight),
    painter.height + padding.vertical,
  );
  painter.dispose();
  return height;
}
