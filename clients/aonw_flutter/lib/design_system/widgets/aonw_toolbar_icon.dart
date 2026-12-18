import 'dart:math' as math;

import 'package:flutter/material.dart';

part 'aonw_toolbar_icon_paths_actions.dart';
part 'aonw_toolbar_icon_paths_information.dart';
part 'aonw_toolbar_icon_paths_special.dart';

/// The 24-pixel vector catalog used by the historical selection toolbar.
/// Geometry is retained from flame_4x; no sprite atlas or font glyph is needed.
enum AonwToolbarIconData {
  activityLog(_activityLogPaths),
  help(_helpPaths),
  menu(_menuPaths),
  back(_backPaths),
  archer(_archerPaths),
  settler(_settlerPaths),
  ship(_shipPaths),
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
  diplomacy(_diplomacyPaths),
  skipTurn(_skipPaths),
  foundCity(_flagPaths, filled: true),
  population(_populationPaths),
  growth(_growthPaths),
  route(_routePaths),
  storeArtifact(_storeArtifactPaths),
  hourglass(_hourglassPaths),
  arrowRight(_arrowRightPaths),
  chevronUp(_chevronUpPaths),
  chevronDown(_chevronDownPaths),
  warning(_warningPaths);

  const AonwToolbarIconData(
    this._buildPaths, {
    this.filled = false,
    this.strokeWidth = 2,
  });

  final List<Path> Function() _buildPaths;
  final bool filled;
  final double strokeWidth;

  // Map markers and toolbar buttons share the same 24 px vector paths.
  void paint(
    Canvas canvas, {
    required Color color,
    required double size,
    Offset topLeft = Offset.zero,
  }) {
    final paint = _iconPaint
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final paths = _toolbarIconPaths.putIfAbsent(this, _buildPaths);
    canvas
      ..save()
      ..translate(topLeft.dx, topLeft.dy)
      ..scale(size / 24);
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }
}

final _iconPaint = Paint();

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
    icon.paint(canvas, color: color, size: size.shortestSide);
  }

  @override
  bool shouldRepaint(_ToolbarIconPainter oldDelegate) =>
      icon != oldDelegate.icon || color != oldDelegate.color;
}
