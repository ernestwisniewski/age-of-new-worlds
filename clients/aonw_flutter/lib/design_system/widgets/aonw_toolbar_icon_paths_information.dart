part of 'aonw_toolbar_icon.dart';

List<Path> _infoPaths() => [
  Path()
    ..moveTo(21, 12)
    ..arcToPoint(
      const Offset(3, 12),
      radius: const Radius.elliptical(9, 9),
      largeArc: true,
      clockwise: true,
    )
    ..arcToPoint(
      const Offset(21, 12),
      radius: const Radius.elliptical(9, 9),
      largeArc: true,
      clockwise: true,
    )
    ..close(),
  Path()
    ..moveTo(12, 11)
    ..lineTo(12, 17),
  Path()
    ..moveTo(12, 7)
    ..lineTo(12, 7.2),
];

List<Path> _terrainPaths() => [
  Path()
    ..moveTo(3, 20)
    ..lineTo(21, 20),
  Path()
    ..moveTo(5, 18)
    ..lineTo(10, 9)
    ..lineTo(14, 14)
    ..lineTo(16, 11)
    ..lineTo(19, 18),
  Path()
    ..moveTo(10, 9)
    ..lineTo(12, 18),
];

List<Path> _resourcesPaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(19, 8)
    ..lineTo(19, 16)
    ..lineTo(12, 21)
    ..lineTo(5, 16)
    ..lineTo(5, 8)
    ..lineTo(12, 3)
    ..close(),
  Path()
    ..moveTo(12, 3)
    ..lineTo(12, 21),
  Path()
    ..moveTo(5, 8)
    ..lineTo(12, 13)
    ..lineTo(19, 8),
];

List<Path> _improvementPaths() => [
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
    ..moveTo(15, 12)
    ..lineTo(20, 17),
  Path()
    ..moveTo(18, 14)
    ..lineTo(20, 16)
    ..lineTo(17, 19)
    ..lineTo(15, 17),
];

List<Path> _shovelPaths() => [
  Path()
    ..moveTo(4, 20)
    ..lineTo(11, 13),
  Path()
    ..moveTo(9, 15)
    ..lineTo(14, 20),
  Path()
    ..moveTo(13, 4)
    ..lineTo(20, 11)
    ..lineTo(17, 14)
    ..lineTo(10, 7)
    ..lineTo(13, 4)
    ..close(),
  Path()
    ..moveTo(10, 7)
    ..lineTo(17, 14),
];

List<Path> _artifactPaths() => [
  Path()
    ..moveTo(12, 3)
    ..lineTo(19, 7)
    ..lineTo(19, 13)
    ..cubicTo(19, 17, 16.2, 20, 12, 21)
    ..cubicTo(7.8, 20, 5, 17, 5, 13)
    ..lineTo(5, 7)
    ..lineTo(12, 3)
    ..close(),
  Path()
    ..moveTo(12, 7)
    ..lineTo(14, 11)
    ..lineTo(18, 12)
    ..lineTo(15, 15)
    ..lineTo(16, 19)
    ..lineTo(12, 17)
    ..lineTo(8, 19)
    ..lineTo(9, 15)
    ..lineTo(6, 12)
    ..lineTo(10, 11)
    ..lineTo(12, 7)
    ..close(),
];

List<Path> _statsPaths() => [
  Path()
    ..moveTo(4, 19)
    ..lineTo(20, 19),
  Path()
    ..moveTo(6, 19)
    ..lineTo(6, 6),
  Path()
    ..moveTo(9, 19)
    ..lineTo(9, 15),
  Path()
    ..moveTo(13, 19)
    ..lineTo(13, 12),
  Path()
    ..moveTo(17, 19)
    ..lineTo(17, 9),
  Path()
    ..moveTo(7.5, 13.5)
    ..lineTo(11, 10.5)
    ..lineTo(14, 12.5)
    ..lineTo(18, 6.5),
  Path()
    ..moveTo(7.5, 13.5)
    ..lineTo(7.51, 13.5),
  Path()
    ..moveTo(11, 10.5)
    ..lineTo(11.01, 10.5),
  Path()
    ..moveTo(14, 12.5)
    ..lineTo(14.01, 12.5),
  Path()
    ..moveTo(18, 6.5)
    ..lineTo(18.01, 6.5),
];

List<Path> _flagPaths() => [
  Path()
    ..moveTo(5, 3)
    ..lineTo(5, 21)
    ..lineTo(7, 21)
    ..lineTo(7, 13)
    ..lineTo(17, 13)
    ..lineTo(15, 9)
    ..lineTo(17, 5)
    ..lineTo(7, 5)
    ..lineTo(7, 3)
    ..lineTo(5, 3)
    ..close(),
];

List<Path> _workedHexesPaths() => [
  Path()
    ..moveTo(8, 2.75)
    ..lineTo(12, 5)
    ..lineTo(12, 9.5)
    ..lineTo(8, 11.75)
    ..lineTo(4, 9.5)
    ..lineTo(4, 5)
    ..lineTo(8, 2.75)
    ..close(),
  Path()
    ..moveTo(16, 2.75)
    ..lineTo(20, 5)
    ..lineTo(20, 9.5)
    ..lineTo(16, 11.75)
    ..lineTo(12, 9.5)
    ..lineTo(12, 5)
    ..lineTo(16, 2.75)
    ..close(),
  Path()
    ..moveTo(12, 10.25)
    ..lineTo(16, 12.5)
    ..lineTo(16, 17)
    ..lineTo(12, 19.25)
    ..lineTo(8, 17)
    ..lineTo(8, 12.5)
    ..lineTo(12, 10.25)
    ..close(),
];

List<Path> _chevronUpPaths() => [
  Path()
    ..moveTo(6, 15)
    ..lineTo(12, 9)
    ..lineTo(18, 15),
];

List<Path> _chevronDownPaths() => [
  Path()
    ..moveTo(6, 9)
    ..lineTo(12, 15)
    ..lineTo(18, 9),
];

List<Path> _diplomacyPaths() => [
  Path()
    ..moveTo(7, 12)
    ..lineTo(10, 9)
    ..lineTo(13, 12),
  Path()
    ..moveTo(11, 10)
    ..lineTo(13, 8)
    ..lineTo(17, 12),
  Path()
    ..moveTo(3, 12)
    ..lineTo(7, 8)
    ..lineTo(11, 12)
    ..lineTo(7, 16)
    ..close(),
  Path()
    ..moveTo(21, 12)
    ..lineTo(17, 8)
    ..lineTo(13, 12)
    ..lineTo(17, 16)
    ..close(),
  Path()
    ..moveTo(8, 16)
    ..lineTo(10, 18)
    ..cubicTo(11, 19, 13, 19, 14, 18)
    ..lineTo(16, 16),
];
