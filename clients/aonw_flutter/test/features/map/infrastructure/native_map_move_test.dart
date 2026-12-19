import 'dart:ui' show PointerDeviceKind;

import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import '../../../../integration_test/support/native_turn_automation_probe.dart';
import '../../../../integration_test/support/packaged_opening.dart';

void main() {
  // A cached map document can hold a Future from the previous test zone.
  tearDown(rootBundle.clear);
  for (final entry in LocalGameCatalog.entries) {
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      testWidgets(
        'preview and confirm one ${kind.name} move on ${entry.mapId}',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(1280, 900);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          final probe = NativeTurnAutomationProbe(
            tester,
            initialSettings: ClientSettings.defaults.copyWith(
              reducedMotion: true,
            ),
          );
          try {
            await openPackagedMap(probe, entry);
            await probe.idle();
            await _move(probe, kind);
          } finally {
            await probe.close();
          }
        },
      );
    }
  }
}

Future<void> _move(
  NativeTurnAutomationProbe probe,
  PointerDeviceKind kind,
) async {
  final tester = probe.tester;
  final viewport = find.byType(FlameMapViewport);
  final game = tester.widget<FlameMapViewport>(viewport).game;
  final start = probe.ready;
  final selected = start.interaction.selectedUnitId!;
  final origin = start.recipient.controlledUnitById(selected)!.coordinate;
  final revision = start.recipient.stamp.revision;
  expect(start.interaction.moveTargeting, isTrue);
  final candidates = start.interaction.reachable!.tiles
      .map((tile) => tile.coordinate)
      .where(
        (hex) => hex != origin && start.recipient.controlledUnitAt(hex) == null,
      );
  final target = candidates.firstWhere(
    (hex) =>
        (hex.col - origin.col).abs() <= 1 && (hex.row - origin.row).abs() <= 1,
  );
  // Keep the second tap on the hex below the confirmation button.
  final point = game.debugScreenForHex(target)!;
  final tap = tester.getTopLeft(viewport) + Offset(point.x, point.y + 8);
  await tester.tapAt(tap, kind: kind);
  await probe.until(
    () => probe.ready.interaction.route?.target == target,
    'preview $target',
  );
  await probe.pumpFrame();

  final route = probe.ready.interaction.route!;
  expect(route.steps.first.coordinate, origin);
  expect(route.steps.last.coordinate, target);
  expect(game.world.routeLayer.debugSegmentCount, route.steps.length - 1);
  expect(probe.ready.recipient.stamp.revision, revision);
  expect(probe.count('routePlan'), 1);
  expect(probe.count('moveUnit'), 0);

  await tester.tapAt(tap, kind: kind);
  await probe.until(
    () => probe.ready.recipient.stamp.revision > revision,
    'commit $target',
  );
  await probe.idle();
  expect(probe.count('routePlan'), 1);
  expect(probe.count('moveUnit'), 1);
  expect(probe.count('endTurn'), 0);
  expect(probe.ready.recipient.stamp.revision, revision + 1);
  expect(
    probe.ready.recipient.controlledUnitById(selected)!.coordinate,
    target,
  );
  expect(game.world.routeLayer.debugSegmentCount, 0);
}
