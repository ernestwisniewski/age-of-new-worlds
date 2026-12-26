part of 'aonw_toolbar_icon.dart';

List<Path> _movePaths() => [
  Path()
    ..moveTo(4, 20)
    ..lineTo(20, 4),
  Path()
    ..moveTo(12, 4)
    ..lineTo(20, 4)
    ..lineTo(20, 12),
];

List<Path> _defensePaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(20, 6)
    ..lineTo(20, 12)
    ..cubicTo(20, 16, 17, 19, 12, 21)
    ..cubicTo(7, 19, 4, 16, 4, 12)
    ..lineTo(4, 6)
    ..lineTo(12, 3)
    ..close(),
];

List<Path> _skipPaths() => [
  Path()
    ..moveTo(5, 5)
    ..lineTo(12, 12)
    ..lineTo(5, 19),
  Path()
    ..moveTo(12, 5)
    ..lineTo(19, 12)
    ..lineTo(12, 19),
  Path()
    ..moveTo(20, 5)
    ..lineTo(20, 19),
];

List<Path> _closePaths() => [
  Path()
    ..moveTo(6, 6)
    ..lineTo(18, 18),
  Path()
    ..moveTo(18, 6)
    ..lineTo(6, 18),
];

List<Path> _productionPaths() => [
  Path()
    ..moveTo(3, 17)
    ..lineTo(10, 10),
  Path()
    ..moveTo(11, 4)
    ..lineTo(8, 7)
    ..lineTo(12, 11)
    ..lineTo(15, 8)
    ..arcToPoint(
      const Offset(11, 4),
      radius: const Radius.elliptical(2.8, 2.8),
      largeArc: false,
      clockwise: false,
    )
    ..close(),
  Path()
    ..moveTo(21, 7)
    ..lineTo(17, 11)
    ..lineTo(19, 13)
    ..lineTo(23, 9),
  Path()
    ..moveTo(13, 11)
    ..lineTo(21, 19)
    ..lineTo(19, 21)
    ..lineTo(11, 13),
];

List<Path> _roadPaths() => [
  Path()
    ..moveTo(4, 21)
    ..cubicTo(7, 16, 8, 10, 9, 3),
  Path()
    ..moveTo(20, 21)
    ..cubicTo(17, 16, 16, 10, 15, 3),
  Path()
    ..moveTo(12, 20)
    ..lineTo(12, 17),
  Path()
    ..moveTo(12, 14)
    ..lineTo(12, 11),
  Path()
    ..moveTo(12, 8)
    ..lineTo(12, 5),
];

List<Path> _autoWorkPaths() => [
  Path()
    ..moveTo(4, 18)
    ..lineTo(10, 12),
  Path()
    ..moveTo(11, 6)
    ..lineTo(8, 9)
    ..lineTo(12, 13)
    ..lineTo(15, 10)
    ..arcToPoint(
      const Offset(11, 6),
      radius: const Radius.elliptical(2.6, 2.6),
      largeArc: false,
      clockwise: false,
    )
    ..close(),
  Path()
    ..moveTo(15, 5)
    ..arcToPoint(
      const Offset(20, 11),
      radius: const Radius.elliptical(6, 6),
      largeArc: false,
      clockwise: true,
    ),
  Path()
    ..moveTo(20, 7)
    ..lineTo(20, 11)
    ..lineTo(16, 11),
  Path()
    ..moveTo(9, 19)
    ..arcToPoint(
      const Offset(4, 13),
      radius: const Radius.elliptical(6, 6),
      largeArc: false,
      clockwise: true,
    ),
  Path()
    ..moveTo(4, 17)
    ..lineTo(4, 13)
    ..lineTo(8, 13),
];

List<Path> _attackPaths() => [
  Path()
    ..moveTo(5, 19)
    ..lineTo(19, 5),
  Path()
    ..moveTo(14, 5)
    ..lineTo(19, 10),
  Path()
    ..moveTo(7, 17)
    ..lineTo(5, 21)
    ..lineTo(9, 19),
];

// Leave a gap in the rear blade to keep the crossing legible at 20 px.
List<Path> _crossedSwordsPaths() => [
  Path()
    ..moveTo(2.5, 2.5)
    ..lineTo(7, 3.5)
    ..lineTo(18, 14.5)
    ..lineTo(14.5, 18)
    ..lineTo(3.5, 7)
    ..close(),
  Path()
    ..moveTo(14.5, 6)
    ..lineTo(17, 3.5)
    ..lineTo(21.5, 2.5)
    ..lineTo(20.5, 7)
    ..lineTo(18, 9.5)
    ..moveTo(6, 14.5)
    ..lineTo(9, 11.5)
    ..moveTo(9.5, 18)
    ..lineTo(12, 15.5),
  for (final side in [-1.0, 1.0])
    Path()
      ..moveTo(12 + side * 1.5, 19.5)
      ..lineTo(12 + side * 7.5, 13.5)
      ..moveTo(12 + side * 4.5, 16.5)
      ..lineTo(12 + side * 9, 21)
      ..moveTo(12 + side * 8, 22)
      ..lineTo(12 + side * 10, 20),
];

List<Path> _armyPaths() => [
  Path()
    ..moveTo(12, 2.5)
    ..lineTo(20, 5.5)
    ..lineTo(20, 12)
    ..cubicTo(20, 16, 17, 19.2, 12, 21.5)
    ..cubicTo(7, 19.2, 4, 16, 4, 12)
    ..lineTo(4, 5.5)
    ..lineTo(12, 2.5)
    ..close(),
];

List<Path> _heartPlusPaths() => [
  Path()
    ..moveTo(12, 20)
    ..cubicTo(8, 16, 4, 13.5, 4, 9.5)
    ..cubicTo(4, 7, 6, 5, 8.5, 5)
    ..cubicTo(10, 5, 11.2, 5.8, 12, 7)
    ..cubicTo(12.8, 5.8, 14, 5, 15.5, 5)
    ..cubicTo(18, 5, 20, 7, 20, 9.5)
    ..cubicTo(20, 13.5, 16, 16, 12, 20)
    ..close(),
  Path()
    ..moveTo(17, 8)
    ..lineTo(17, 14),
  Path()
    ..moveTo(14, 11)
    ..lineTo(20, 11),
];

List<Path> _menuPaths() => [
  for (final y in [6.0, 12.0, 18.0])
    Path()
      ..moveTo(3, y)
      ..lineTo(21, y),
];

List<Path> _backPaths() => [
  Path()
    ..moveTo(19, 12)
    ..lineTo(5, 12),
  Path()
    ..moveTo(12, 5)
    ..lineTo(5, 12)
    ..lineTo(12, 19),
];

List<Path> _archerPaths() => [
  Path()
    ..moveTo(6, 4)
    ..cubicTo(14, 7, 14, 17, 6, 20),
  Path()
    ..moveTo(6, 4)
    ..lineTo(6, 20),
  Path()
    ..moveTo(4, 12)
    ..lineTo(18, 12),
  Path()
    ..moveTo(15, 9)
    ..lineTo(18, 12)
    ..lineTo(15, 15),
];

List<Path> _settlerPaths() => [
  Path()
    ..moveTo(5, 20)
    ..lineTo(5, 9)
    ..lineTo(12, 4)
    ..lineTo(19, 9)
    ..lineTo(19, 20),
  Path()
    ..moveTo(9, 20)
    ..lineTo(9, 14)
    ..lineTo(15, 14)
    ..lineTo(15, 20),
];

List<Path> _shipPaths() => [
  Path()
    ..moveTo(4, 16)
    ..lineTo(6, 20)
    ..lineTo(18, 20)
    ..lineTo(20, 16)
    ..close(),
  Path()
    ..moveTo(8, 16)
    ..lineTo(8, 5)
    ..lineTo(16, 9)
    ..lineTo(16, 16),
  Path()
    ..moveTo(8, 9)
    ..lineTo(16, 9),
];

List<Path> _activityLogPaths() => [
  for (final y in [6.0, 12.0, 18.0])
    Path()
      ..moveTo(8, y)
      ..lineTo(20, y)
      ..moveTo(4, y)
      ..lineTo(5, y),
];

List<Path> _helpPaths() => [
  Path()..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9)),
  Path()
    ..moveTo(9.5, 9)
    // The archived question mark uses a radius-2.8 arc from (9.5, 9)
    // to (14.5, 10.7), resolved to its bounding circle before painting.
    ..arcTo(
      const Rect.fromLTWH(8.9001808242, 7.9318211053, 5.6, 5.6),
      -2.4747507149,
      2.4633857898,
      false,
    )
    ..cubicTo(14.5, 12.7, 12, 12.9, 12, 14.7),
  Path()
    ..moveTo(12, 18)
    ..lineTo(12, 18.2),
];
