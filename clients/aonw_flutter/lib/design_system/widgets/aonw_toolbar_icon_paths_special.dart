part of 'aonw_toolbar_icon.dart';

List<Path> _sciencePaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(12, 9),
  Path()
    ..moveTo(9, 21)
    ..lineTo(15, 21),
  Path()
    ..moveTo(10, 9)
    ..lineTo(14, 9)
    ..lineTo(18, 18)
    // Radius-two arcs from the original flask path. Using arcTo keeps
    // both shoulders on the same ellipse as the archived SVG renderer.
    ..arcTo(
      const Rect.fromLTWH(14.2686297632, 17.0011778579, 4, 4),
      -0.5242789458,
      2.1293968921,
      false,
    )
    ..lineTo(7.8, 21)
    ..arcTo(
      const Rect.fromLTWH(5.7313702368, 17.0011778579, 4, 4),
      1.5364747073,
      2.1293968921,
      false,
    )
    ..lineTo(10, 9),
  Path()
    ..moveTo(8.5, 16)
    ..lineTo(15.5, 16),
];

List<Path> _visibilityPaths() => [
  Path()
    ..moveTo(3, 12)
    ..cubicTo(5, 8, 8, 6, 12, 6)
    ..cubicTo(16, 6, 19, 8, 21, 12)
    ..cubicTo(19, 16, 16, 18, 12, 18)
    ..cubicTo(8, 18, 5, 16, 3, 12),
  Path()
    ..moveTo(12, 9)
    ..arcToPoint(
      const Offset(12, 15),
      radius: const Radius.elliptical(3, 3),
      largeArc: true,
      clockwise: false,
    )
    ..arcToPoint(
      const Offset(12, 9),
      radius: const Radius.elliptical(3, 3),
      largeArc: false,
      clockwise: false,
    ),
];

List<Path> _commercePaths() => [
  Path()
    ..moveTo(20, 12)
    ..arcToPoint(
      const Offset(4, 12),
      radius: const Radius.elliptical(8, 8),
      largeArc: true,
      clockwise: true,
    )
    ..arcToPoint(
      const Offset(20, 12),
      radius: const Radius.elliptical(8, 8),
      largeArc: true,
      clockwise: true,
    )
    ..close(),
  Path()
    ..moveTo(9, 9)
    ..lineTo(14, 9)
    ..arcToPoint(
      const Offset(14, 13),
      radius: const Radius.elliptical(2, 2),
      largeArc: false,
      clockwise: true,
    )
    ..lineTo(10, 13),
  Path()
    ..moveTo(10, 13)
    ..lineTo(15, 13),
  Path()
    ..moveTo(12, 6)
    ..lineTo(12, 18),
];

List<Path> _cityPaths() => [
  Path()
    ..moveTo(4, 21)
    ..lineTo(4, 10)
    ..lineTo(12, 4)
    ..lineTo(20, 10)
    ..lineTo(20, 21),
  Path()
    ..moveTo(4, 21)
    ..lineTo(20, 21),
  Path()
    ..moveTo(10, 21)
    ..lineTo(10, 15)
    ..lineTo(14, 15)
    ..lineTo(14, 21),
];

List<Path> _splitPaths() => [
  Path()
    ..moveTo(5, 6)
    ..lineTo(9, 6)
    ..cubicTo(13, 6, 15, 8, 15, 12)
    ..lineTo(15, 18),
  Path()
    ..moveTo(15, 12)
    ..lineTo(19, 8),
  Path()
    ..moveTo(15, 12)
    ..lineTo(19, 16),
  Path()
    ..moveTo(5, 18)
    ..lineTo(9, 18),
];

List<Path> _checkCirclePaths() => [
  Path()
    ..moveTo(21, 12)
    ..arcTo(const Rect.fromLTWH(3, 3, 18, 18), 0, math.pi, false)
    ..arcTo(const Rect.fromLTWH(3, 3, 18, 18), math.pi, math.pi, false)
    ..close(),
  Path()
    ..moveTo(8, 12)
    ..lineTo(11, 15)
    ..lineTo(16, 9),
];

List<Path> _cityFilledPaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(21, 10)
    ..lineTo(19, 10)
    ..lineTo(19, 20)
    ..lineTo(5, 20)
    ..lineTo(5, 10)
    ..lineTo(3, 10)
    ..lineTo(12, 3)
    ..close(),
];

List<Path> _populationPaths() => [
  Path()
    ..moveTo(9, 11)
    ..arcToPoint(
      const Offset(9, 5),
      radius: const Radius.circular(3),
      largeArc: true,
      clockwise: false,
    )
    ..arcToPoint(
      const Offset(9, 11),
      radius: const Radius.circular(3),
      largeArc: false,
      clockwise: false,
    ),
  Path()
    ..moveTo(17, 12)
    ..arcToPoint(
      const Offset(17, 7),
      radius: const Radius.circular(2.5),
      largeArc: true,
      clockwise: false,
    )
    ..arcToPoint(
      const Offset(17, 12),
      radius: const Radius.circular(2.5),
      largeArc: false,
      clockwise: false,
    ),
  Path()
    ..moveTo(3, 20)
    ..cubicTo(4, 16, 7, 14, 9, 14)
    ..cubicTo(11, 14, 14, 16, 15, 20),
  Path()
    ..moveTo(13, 20)
    ..cubicTo(13.7, 17.4, 15.5, 16, 17, 16)
    ..cubicTo(18.5, 16, 20.3, 17.4, 21, 20),
];

List<Path> _growthPaths() => [
  Path()
    ..moveTo(5, 18)
    ..cubicTo(11, 18, 16, 13, 16, 7),
  Path()
    ..moveTo(16, 7)
    ..lineTo(11, 7),
  Path()
    ..moveTo(16, 7)
    ..lineTo(16, 12),
  Path()
    ..moveTo(5, 18)
    ..lineTo(19, 18),
];

List<Path> _routePaths() => [
  Path()
    ..moveTo(5, 18)
    ..cubicTo(9, 10, 15, 14, 19, 6),
  Path()
    ..moveTo(6, 18)
    ..lineTo(3, 18)
    ..lineTo(3, 21),
  Path()
    ..moveTo(18, 6)
    ..lineTo(21, 6)
    ..lineTo(21, 3),
];

List<Path> _storeArtifactPaths() => [
  Path()
    ..moveTo(4, 20)
    ..lineTo(4, 10)
    ..lineTo(12, 4)
    ..lineTo(20, 10)
    ..lineTo(20, 20),
  Path()
    ..moveTo(8, 20)
    ..lineTo(8, 15)
    ..lineTo(16, 15)
    ..lineTo(16, 20),
  Path()
    ..moveTo(4, 20)
    ..lineTo(20, 20),
  Path()
    ..moveTo(6, 7)
    ..lineTo(13, 7),
  Path()
    ..moveTo(10, 4)
    ..lineTo(13, 7)
    ..lineTo(10, 10),
];

List<Path> _hourglassPaths() => [
  Path()
    ..moveTo(7, 3)
    ..lineTo(17, 3),
  Path()
    ..moveTo(7, 21)
    ..lineTo(17, 21),
  Path()
    ..moveTo(8, 3)
    ..cubicTo(8, 8, 16, 8, 16, 12)
    ..cubicTo(16, 16, 8, 16, 8, 21),
  Path()
    ..moveTo(16, 3)
    ..cubicTo(16, 8, 8, 8, 8, 12)
    ..cubicTo(8, 16, 16, 16, 16, 21),
];

List<Path> _arrowRightPaths() => [
  Path()
    ..moveTo(5, 12)
    ..lineTo(19, 12),
  Path()
    ..moveTo(12, 5)
    ..lineTo(19, 12)
    ..lineTo(12, 19),
];

List<Path> _warningPaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(21, 20)
    ..lineTo(3, 20)
    ..lineTo(12, 3)
    ..close(),
  Path()
    ..moveTo(12, 9)
    ..lineTo(12, 14),
  Path()
    ..moveTo(12, 17)
    ..lineTo(12, 17.2),
];
