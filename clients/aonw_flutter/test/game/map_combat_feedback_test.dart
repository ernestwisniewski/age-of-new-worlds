import 'dart:ui' as ui;

import 'package:aonw_flutter/game/map/map_combat_feedback.dart';
import 'package:aonw_flutter/game/map/map_floating_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_image_golden.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Lato')
      ..addFont(rootBundle.load('assets/fonts/Lato-Bold.ttf'));
    await loader.load();
  });

  test('damage text follows the archived rise and fade', () {
    // Recorded from FloatingTextLayer in the archived client at c6473641.
    for (final (elapsed, expectedRise, expectedOpacity) in const [
      (0.1, -8.93759, 1.0),
      (0.23, -18.50175, 1.0),
      (0.45, -27.93686, 1.0),
      (0.525, -29.75396, 0.863636),
      (0.8, -33.27121, 0.363636),
      (1.0, -33.97446, 0.0),
      (1.05, -34.0, 0.0),
    ]) {
      final (rise, opacity) = MapFloatingText.motionAt(
        elapsed,
        reducedMotion: false,
      );
      expect(rise, closeTo(expectedRise, 0.001));
      expect(opacity, closeTo(expectedOpacity, 0.00001));
      expect(MapFloatingText.motionAt(elapsed, reducedMotion: true), (
        0.0,
        1.0,
      ));
    }
  });

  test(
    'renders accepted damage and city embers with readable damage labels',
    () async {
      final feedback = MapCombatFeedback();
      addTearDown(feedback.dispose);
      _start(feedback);
      expect(feedback.labelCount, 2);
      expect(feedback.particleCount, 34);
      final image = await _render(feedback, 0.23);
      await expectMapGolden(image, 'goldens/map_combat_feedback.png');
      image.dispose();
    },
  );

  test(
    'reduced motion preserves readable static damage without particles',
    () async {
      final feedback = MapCombatFeedback();
      addTearDown(feedback.dispose);
      _start(feedback);
      feedback.clearParticles();
      expect(feedback.labelCount, 2);
      expect(feedback.particleCount, 0);
      final early = await _render(feedback, 0.1, reducedMotion: true);
      final late = await _render(feedback, 0.9, reducedMotion: true);
      expect(
        (await early.toByteData())!.buffer.asUint8List(),
        (await late.toByteData())!.buffer.asUint8List(),
      );
      await expectMapGolden(early, 'goldens/map_combat_feedback_reduced.png');
      early.dispose();
      late.dispose();
    },
  );

  test('pooled labels share rasters and survive independent reuse', () async {
    final pool = MapCombatFeedback.pool(4);
    addTearDown(() {
      for (final feedback in pool) {
        feedback.dispose();
      }
    });
    for (final feedback in pool) {
      _start(feedback);
      expect(feedback.labelCount, 2);
    }
    expect(pool.map((slot) => slot.debugLabelRasterCount), [2, 0, 0, 0]);

    _start(pool.first, damage: 11, retaliation: 11);
    expect(pool.first.debugLabelRasterCount, 3);
    for (final feedback in pool.take(3)) {
      feedback.dispose();
    }
    final image = await _render(pool.last, 0.23);
    addTearDown(image.dispose);
    await expectMapGolden(image, 'goldens/map_combat_feedback.png');

    pool.last.dispose();
    _start(pool.last);
    expect(pool.last.debugLabelRasterCount, 2);
  });

  test('expires damage and particles and clears state before reuse', () async {
    final feedback = MapCombatFeedback();
    addTearDown(feedback.dispose);
    _start(feedback);
    final expired = await _render(feedback, 1.08);
    feedback.clear();
    final empty = await _render(feedback, 0);
    expect(
      (await expired.toByteData())!.buffer.asUint8List(),
      (await empty.toByteData())!.buffer.asUint8List(),
    );
    expired.dispose();
    empty.dispose();
    _start(feedback, damage: 0, retaliation: 0);
    expect(feedback.labelCount, 0);
    expect(feedback.particleCount, 0);
    _start(feedback, killed: true);
    expect(feedback.particleCount, 62);
    _start(feedback);
    expect(feedback.particleCount, 34);
  });
}

void _start(
  MapCombatFeedback feedback, {
  int damage = 7,
  int retaliation = 2,
  bool killed = false,
}) => feedback.start(
  attacker: const ui.Offset(65, 120),
  defender: const ui.Offset(210, 150),
  outgoingDamage: damage,
  retaliationDamage: retaliation,
  attackerKilled: killed,
  defenderKilled: false,
  defenderIsCity: true,
  seed: 7,
);

Future<ui.Image> _render(
  MapCombatFeedback feedback,
  double elapsed, {
  bool reducedMotion = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xff202024), ui.BlendMode.src);
  feedback.render(canvas, elapsed, reducedMotion: reducedMotion);
  final picture = recorder.endRecording();
  final image = await picture.toImage(320, 220);
  picture.dispose();
  return image;
}
