import 'package:flutter/material.dart';

part 'aonw_toolbar_icon_paths_actions.dart';
part 'aonw_toolbar_icon_paths_information.dart';
part 'aonw_toolbar_icon_paths_special.dart';

/// The 24-pixel vector catalog used by the historical selection toolbar.
/// Geometry is retained from flame_4x; no sprite atlas or font glyph is needed.
enum AonwToolbarIconData {
  info(_infoPaths),
  terrain(_terrainPaths),
  resources(_resourcesPaths),
  improvement(_improvementPaths),
  science(_sciencePaths),
  move(_movePaths),
  defense(_defensePaths),
  skip(_skipPaths),
  close(_closePaths),
  production(_productionPaths),
  road(_roadPaths, strokeWidth: 1.8),
  autoWork(_autoWorkPaths),
  visibility(_visibilityPaths),
  commerce(_commercePaths),
  city(_cityPaths),
  split(_splitPaths),
  shovel(_shovelPaths),
  artifact(_artifactPaths),
  stats(_statsPaths),
  flag(_flagPaths, filled: true),
  workedHexes(_workedHexesPaths),
  attack(_attackPaths),
  army(_armyPaths, filled: true),
  heartPlus(_heartPlusPaths),
  checkCircle(_checkCirclePaths),
  cityFilled(_cityFilledPaths, filled: true),
  economy(_statsPaths),
  skipTurn(_skipPaths),
  foundCity(_flagPaths, filled: true),
  population(_populationPaths),
  growth(_growthPaths),
  route(_routePaths),
  storeArtifact(_storeArtifactPaths),
  hourglass(_hourglassPaths),
  arrowRight(_arrowRightPaths),
  chevronUp(_chevronUpPaths),
  chevronDown(_chevronDownPaths);

  const AonwToolbarIconData(
    this._buildPaths, {
    this.filled = false,
    this.strokeWidth = 2,
  });

  final List<Path> Function() _buildPaths;
  final bool filled;
  final double strokeWidth;
}

final _toolbarIconPaths = <AonwToolbarIconData, List<Path>>{};

final class AonwToolbarIcon extends StatelessWidget {
  const AonwToolbarIcon(
    this.icon, {
    required this.color,
    this.size = 28,
    super.key,
  });

  final AonwToolbarIconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _ToolbarIconPainter(icon: icon, color: color),
    ),
  );
}

final class _ToolbarIconPainter extends CustomPainter {
  const _ToolbarIconPainter({required this.icon, required this.color});

  final AonwToolbarIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = icon.filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = icon.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final paths = _toolbarIconPaths.putIfAbsent(icon, icon._buildPaths);
    canvas.save();
    canvas.scale(size.shortestSide / 24);
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ToolbarIconPainter oldDelegate) =>
      icon != oldDelegate.icon || color != oldDelegate.color;
}
