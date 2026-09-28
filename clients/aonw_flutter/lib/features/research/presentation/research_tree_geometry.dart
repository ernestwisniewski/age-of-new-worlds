part of 'research_tree.dart';

double _nodeHeight(
  BuildContext context,
  List<ResearchOptionView> options,
  double width,
) => options.fold<double>(
  120,
  (height, option) => math.max(
    height,
    technologyCardContentHeight(context, option, width - 28).ceilToDouble() +
        32,
  ),
);
