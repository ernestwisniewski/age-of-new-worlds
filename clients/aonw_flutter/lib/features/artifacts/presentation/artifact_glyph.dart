import 'dart:math' as math;
import 'dart:ui';

import '../read_model/artifact_view.dart';

/// The authored 24-unit outlines are shared by HUD and map renderers.
void paintArtifactGlyph(
  Canvas canvas,
  Rect bounds,
  WorldArtifactKindView kind,
  Paint paint,
) {
  canvas.save();
  canvas.translate(bounds.left, bounds.top);
  canvas.scale(bounds.width / 24, bounds.height / 24);
  // Keep the original stroke groups so overlapping ends blend independently.
  for (final outline in _outlines[kind]!) {
    canvas.drawPath(outline, paint);
  }
  canvas.restore();
}

Path _line(double x1, double y1, double x2, double y2) => Path()
  ..moveTo(x1, y1)
  ..lineTo(x2, y2);

Path _oval(Rect rect) => Path()
  ..moveTo(rect.right, rect.center.dy)
  ..arcTo(rect, 0, math.pi, false)
  ..arcTo(rect, math.pi, math.pi, false)
  ..close();

final _outlines = {
  WorldArtifactKindView.ancientImperialCrown: [
    Path()
      ..moveTo(6, 15.5)
      ..lineTo(7.3, 8.6)
      ..lineTo(10.7, 12.8)
      ..lineTo(14, 6.8)
      ..lineTo(17.4, 12.8)
      ..lineTo(18, 15.5)
      ..lineTo(6, 15.5),
  ],
  WorldArtifactKindView.astronomersTablets: [
    Path()
      ..moveTo(12, 5.6)
      ..lineTo(13.7, 10.3)
      ..lineTo(18.4, 12)
      ..lineTo(13.7, 13.7)
      ..lineTo(12, 18.4)
      ..lineTo(10.3, 13.7)
      ..lineTo(5.6, 12)
      ..lineTo(10.3, 10.3)
      ..close(),
  ],
  WorldArtifactKindView.prophetMask: [
    _oval(const Rect.fromLTRB(6, 7.1, 18, 16.9)),
    _line(8.4, 11.3, 10.6, 11.3),
    _line(13.4, 11.3, 15.6, 11.3),
    Path()
      ..moveTo(9.2, 15.3)
      ..quadraticBezierTo(12, 17.2, 14.8, 15.3),
  ],
  WorldArtifactKindView.heroSword: [
    _line(12, 18.3, 12, 6.3),
    Path()
      ..moveTo(9.2, 9.2)
      ..lineTo(12, 5.6)
      ..lineTo(14.8, 9.2),
    _line(7, 14.1, 17, 14.1),
    _line(9.9, 18.3, 14.1, 18.3),
  ],
  WorldArtifactKindView.merchantsSeal: [
    _oval(const Rect.fromLTRB(6, 6, 18, 18)),
    _line(8.4, 12, 15.6, 12),
    _line(12, 8.4, 12, 15.6),
  ],
  WorldArtifactKindView.firstPeoplesChronicle: [
    Path()
      ..moveTo(5.8, 6.4)
      ..lineTo(11.2, 8.5)
      ..lineTo(11.2, 17.6)
      ..lineTo(5.8, 15.5)
      ..close()
      ..moveTo(18.2, 6.4)
      ..lineTo(12.8, 8.5)
      ..lineTo(12.8, 17.6)
      ..lineTo(18.2, 15.5)
      ..close(),
  ],
  WorldArtifactKindView.templeReliquary: [
    _line(12, 5.7, 12, 18.3),
    _line(7, 10.6, 17, 10.6),
    _line(8.5, 17.6, 15.5, 17.6),
  ],
  WorldArtifactKindView.queensMirror: [
    _oval(const Rect.fromLTRB(7.1, 5, 16.9, 16.2)),
    _line(12, 16.2, 12, 19),
    _line(9.2, 19, 14.8, 19),
  ],
};
