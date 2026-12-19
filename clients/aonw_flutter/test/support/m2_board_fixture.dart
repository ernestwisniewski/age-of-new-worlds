import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Copied verbatim into the archived client by check_m2_board.sh. Both games
/// paint a GameWidget with or without a discovery, at the same physical density.
abstract final class BoardFixture {
  static const output = String.fromEnvironment('AONW_BOARD_OUTPUT');
  static const dpr = int.fromEnvironment('AONW_BOARD_DPR', defaultValue: 1);
  static const pixelRatio = dpr * 1.0;
  static const viewport = Size(720, 540);
  static const desktop = Size(1280, 720);
  static const desktopZoom = 2.0;
  static const center = (x: 330.0, y: 242.0);
  static const player = 'player_1';
  static const color = 0xff3d5fa8;
  static const city = (col: 2, row: 2);
  static const controlled = [city, (col: 2, row: 3), (col: 3, row: 2)];
  static const population = 4;
  static const cityHp = 9;
  static const warrior = (col: 4, row: 3);
  static const turn = 1;
  static const _key = ValueKey('board');

  // Keep the 1x and discovery file names stable for the visual report.
  static Iterable<({String name, double zoom, bool fog, bool discovery})>
  get scenes sync* {
    for (final zoom in [1.0, 0.2, 0.5, 0.75, 1.25, 1.5, 2.0, 3.0, 5.0]) {
      final suffix = zoom == 1 ? '' : '_${(zoom * 100).round()}pct';
      for (final fog in [false, true]) {
        yield (
          name: '${fog ? 'fog' : 'visible'}$suffix',
          zoom: zoom,
          fog: fog,
          discovery: false,
        );
      }
    }
    yield (name: 'discovery', zoom: desktopZoom, fog: false, discovery: true);
  }

  static List<({int col, int row})> region(int margin) => [
    for (var row = margin; row < 7 - margin; row++)
      for (var col = margin; col < 7 - margin; col++) (col: col, row: row),
  ];

  static Future<void> fonts() async {
    for (final (family, path) in const [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  }

  // Widget tests lack the platform fallback for the menu’s ✕. Register the
  // same installed family in both clients without bundling a system font.
  static Future<void> hudSymbols() async {
    for (final (family, path) in const [
      ('Zapf Dingbats', '/System/Library/Fonts/ZapfDingbats.ttf'),
      ('DejaVu Sans', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'),
    ]) {
      final file = File(path);
      if (!file.existsSync()) continue;
      final data = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(family)..addFont(Future.value(data))).load();
      break;
    }
  }

  static Future<void> mount(
    WidgetTester tester,
    FlameGame game, {
    Widget Function(Widget)? shell,
    required Size size,
  }) async {
    tester.view.devicePixelRatio = pixelRatio;
    tester.view.physicalSize = size * pixelRatio;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final board = GameWidget(game: game, autofocus: false);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(key: _key, child: shell?.call(board) ?? board),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await game.loaded.timeout(const Duration(seconds: 30));
    });
    await tester.pump();
    await tester.pump();
    game.pauseEngine();
  }

  // Allow the asynchronous atlas decoders to run, but keep the game clock
  // frozen and drain component lifecycle changes before reading the frame.
  static Future<void> settle(WidgetTester tester, FlameGame game) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      game.stepEngine(stepTime: 0);
      await tester.pump();
    }
    await tester.runAsync(
      () => game.ready().timeout(const Duration(seconds: 5)),
    );
  }

  static Future<void> capture(
    WidgetTester tester,
    FlameGame game,
    String name, {
    required bool fog,
    required double zoom,
    required bool discovery,
    Future<void> Function(ui.Image)? compare,
  }) async {
    if (discovery) {
      // Both real overlay transitions have finished at this instant.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Technology discovered'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    }
    game.stepEngine(stepTime: 0);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final size = discovery ? desktop : viewport;
    expect(game.camera.viewfinder.zoom, closeTo(zoom, 0.000001));
    final midpoint = game.camera.localToGlobal(Vector2(center.x, center.y));
    expect(midpoint.x, closeTo(size.width / 2, 0.001));
    expect(midpoint.y, closeTo(size.height / 2, 0.001));
    final layer = tester.firstRenderObject<RenderRepaintBoundary>(
      find.byKey(_key),
    );
    expect(layer.size, size);
    await tester.runAsync(() async {
      final image = await layer.toImage(pixelRatio: pixelRatio);
      try {
        expect(image.width, size.width * dpr);
        expect(image.height, size.height * dpr);
        if (zoom == 1 && !discovery) {
          // Sample the central ocean pixel of (0,0), beyond the fog boundary.
          // A stalled repaint must not yield two copies of the visible frame.
          final data = (await image.toByteData())!;
          final index = 4 * dpr * (60 * image.width + 90);
          final blue = data.getUint8(index + 2);
          expect(blue, fog ? lessThan(20) : greaterThan(80));
        }
        if (output.isNotEmpty) {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$output/$name.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        }
        await compare?.call(image);
      } finally {
        // At DPR 3 a single board takes 13 MiB. Release it before the next scene.
        image.dispose();
      }
    });
  }
}
