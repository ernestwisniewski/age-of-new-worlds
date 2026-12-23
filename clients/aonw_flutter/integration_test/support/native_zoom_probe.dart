import 'dart:ui' as ui;

import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/foundation.dart' show ValueKey, listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/cinematic_viewport_probe.dart';
import 'native_turn_automation_probe.dart';
import 'packaged_opening.dart';

const _boundary = ValueKey('flame-viewport-repaint-boundary');
const _levels = [0.75, 1.0, 1.25, 1.5, 2.0];

/// Use the same shipped map, native engine and input route on device and in CI.
void registerNativeZoomTests() {
  for (final (scenario, mode) in const [
    (LocalGameScenarioView.starterDuel, MapViewMode.tile),
    (LocalGameScenarioView.dravonia, MapViewMode.graphic),
  ]) {
    final entry = LocalGameCatalog.entries.singleWhere((e) => e.id == scenario);
    testWidgets(
      'native zoom and picking on ${entry.mapId} in ${mode.name} mode',
      (tester) async {
        final probe = NativeTurnAutomationProbe(
          tester,
          initialSettings: ClientSettings.defaults.copyWith(
            reducedMotion: true,
          ),
        );
        try {
          await openPackagedMap(probe, entry);
          probe.controller.setMapViewMode(mode);
          await probe.idle();
          final game = tester
              .widget<FlameMapViewport>(find.byType(FlameMapViewport))
              .game;
          expect(game.world.debugScene?.effectiveViewMode, mode);
          await _zoomSequence(probe, game);
        } finally {
          await probe.close();
        }
      },
    );
  }

  testWidgets(
    'native cinematic projection keeps markers aligned with picking',
    (tester) async {
      await tester.runAsync(() async {
        await expectCinematicViewport(1);
        await expectCinematicViewport(2);
      });
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _zoomSequence(
  NativeTurnAutomationProbe probe,
  AonwFlameGame game,
) async {
  final before = probe.ready;
  final selected = before.interaction.selectedUnitId!;
  final hex = before.recipient.controlledUnitById(selected)!.coordinate;
  final requests = probe.requests.length;
  final tester = probe.tester;
  final viewport = find.byKey(_boundary);
  final center = tester.getCenter(viewport);
  game.mapCamera.centerOnHex(hex);
  final focal = game.mapCamera.viewportCenter!;
  final world = game.mapCamera.worldAtScreen(focal)!;
  final captures = <List<int>>[];
  for (final zoom in _levels) {
    final gesture = await tester.createGesture(
      kind: ui.PointerDeviceKind.trackpad,
    );
    await gesture.panZoomStart(center);
    await gesture.panZoomUpdate(center, scale: zoom / game.mapCamera.zoom);
    await gesture.panZoomEnd();
    await probe.until(
      () => (game.mapCamera.zoom - zoom).abs() < 1e-6,
      'apply trackpad zoom $zoom',
    );
    await probe.pumpFrame();
    expect(game.camera.viewfinder.zoom, closeTo(zoom, 1e-6));
    final actual = game.mapCamera.worldAtScreen(focal)!;
    expect(actual.x, closeTo(world.x, 0.001));
    expect(actual.y, closeTo(world.y, 0.001));
    _checkPicking(game, hex);
    final samples = await _capture(tester, viewport);
    for (final prior in captures) {
      expect(
        listEquals(samples, prior),
        isFalse,
        reason: 'stale frame at $zoom',
      );
    }
    captures.add(samples);
    expect(probe.ready.interaction.selectedUnitId, selected);
    expect(
      probe.ready.recipient.stamp.revision,
      before.recipient.stamp.revision,
    );
    expect(
      probe.ready.recipient.stamp.stateDigest,
      before.recipient.stamp.stateDigest,
    );
    expect(probe.ready.recipient.turn, before.recipient.turn);
    expect(tester.takeException(), isNull);
  }
  expect(probe.requests, hasLength(requests));
  expect(probe.count('endTurn'), 0);
  expect(probe.count('advanceAiTurn'), 0);
}

void _checkPicking(AonwFlameGame game, MapHexCoordinate hex) {
  final camera = game.mapCamera;
  expect(camera.hexAtScreen(camera.viewportCenter!), hex);
  final neighbor = (col: hex.col, row: hex.row == 0 ? 1 : hex.row - 1);
  final screen = camera.screenForHex(neighbor)!;
  expect(camera.hexAtScreen(screen), neighbor);
}

// Read the map layer before the HUD so badge or clock changes cannot mask a
// stale Flame frame. Keep the readback bounded even on Retina displays.
Future<List<int>> _capture(WidgetTester tester, Finder viewport) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(viewport);
  final layer = boundary.debugLayer;
  final crop = Rect.fromCenter(
    center: boundary.size.center(Offset.zero),
    width: 200,
    height: 160,
  );
  final ratio = tester.view.devicePixelRatio;
  final samples = await tester.runAsync(() async {
    // Profile builds omit the debug layer. Use a single logical-pixel
    // readback of the map boundary there, still excluding the HUD.
    final image = layer is OffsetLayer
        ? await layer.toImage(crop, pixelRatio: ratio)
        : await boundary.toImage();
    try {
      final data = (await image.toByteData())!;
      return [
        for (var i = 0; i < data.lengthInBytes; i += 68) data.getUint32(i),
      ];
    } finally {
      image.dispose();
    }
  });
  expect(
    samples!.toSet().length,
    greaterThan(16),
    reason: 'empty map readback',
  );
  return samples;
}
