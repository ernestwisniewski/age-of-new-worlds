import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/assets/sprite_frame_repository.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/game/map/city_sprite_mip_cache.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'split city pages sample the archived rows and columns at low zoom',
    () async {
      final cache = CitySpriteMipCache();
      addTearDown(cache.clear);
      final tile = await _render(516, 324, (canvas) {
        // Leave the gutter transparent to isolate sampling phase from the
        // colours of neighbouring cells on the reference page.
        final paint = ui.Paint();
        for (var y = 18; y < 298; y += 7) {
          for (var x = 18; x < 485; x += 11) {
            canvas.drawRect(
              ui.Rect.fromLTWH(x.toDouble(), y.toDouble(), 11, 7),
              paint
                ..color = ui.Color.fromARGB(
                  255,
                  x % 256,
                  y % 256,
                  (x * y) % 256,
                ),
            );
          }
        }
      });
      addTearDown(tile.dispose);
      final atlas = await _render(1548, 1296, (canvas) {
        for (var row = 0; row < 4; row++) {
          for (var col = 0; col < 3; col++) {
            canvas.drawImage(
              tile,
              ui.Offset(516.0 * col, 324.0 * row),
              ui.Paint(),
            );
          }
        }
      });
      addTearDown(atlas.dispose);
      const levels = [1, 4, 6, 8, 10, 14];
      const styles = [
        CityArchitectureView.growthCivic,
        CityArchitectureView.tradeKnowledgeMaritime,
        CityArchitectureView.militaryFortified,
        CityArchitectureView.industryModern,
      ];
      for (final scale in [0.55, 0.75]) {
        Future<ui.Image> sheet(bool reference) => _render(600, 240, (canvas) {
          for (final (row, style) in styles.indexed) {
            for (final (level, population) in levels.indexed) {
              final destination = ui.Rect.fromLTWH(
                level * 100.0 + 1.25,
                row * 60.0 + 1.75,
                120 * scale,
                64.43 * scale,
              );
              if (reference) {
                canvas.drawImageRect(
                  atlas,
                  ui.Rect.fromLTWH(
                    516.0 * (level % 3) + 2,
                    324.0 * row + 2,
                    512,
                    320,
                  ),
                  destination,
                  ui.Paint()..filterQuality = ui.FilterQuality.medium,
                );
              } else {
                final city = _city(style, population);
                final frame = _frame(city, tile);
                expect(
                  cache.paint(
                    canvas,
                    frame,
                    city,
                    destination: destination,
                    physicalScale: scale,
                  ),
                  isTrue,
                );
              }
            }
          }
        });
        final expected = await sheet(true);
        final actual = await sheet(false);
        final a = (await expected.toByteData())!.buffer.asUint8List();
        final b = (await actual.toByteData())!.buffer.asUint8List();
        expected.dispose();
        actual.dispose();
        // Different texture sizes can round a bilinear sample differently.
        var peak = 0;
        for (var i = 0; i < a.length; i++) {
          final diff = (a[i] - b[i]).abs();
          if (diff > peak) peak = diff;
        }
        expect(peak, lessThanOrEqualTo(2), reason: 'projected scale $scale');
        expect(cache.debugImageCount, 8);
      }
      cache.clear();
      expect(cache.debugImageCount, 0);
    },
  );

  test(
    'full density and nonstandard pages keep their original frames',
    () async {
      final cache = CitySpriteMipCache();
      addTearDown(cache.clear);
      final city = _city(CityArchitectureView.growthCivic, 1);
      for (final (width, scale) in [(516, 1.0), (516, 0.55 * 2), (520, 0.75)]) {
        final tile = await _render(width, 324, (_) {});
        final recorder = ui.PictureRecorder();
        expect(
          cache.paint(
            ui.Canvas(recorder),
            _frame(city, tile),
            city,
            destination: const ui.Rect.fromLTWH(0, 0, 120, 64),
            physicalScale: scale,
          ),
          isFalse,
        );
        recorder.endRecording().dispose();
        tile.dispose();
      }
      expect(cache.debugImageCount, 0);
    },
  );
}

Future<ui.Image> _render(
  int width,
  int height,
  void Function(ui.Canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  return image;
}

CityView _city(CityArchitectureView style, int population) => CityView(
  id: 'city',
  name: 'Warsaw',
  ownerPlayerId: 'player',
  center: (col: 2, row: 3),
  visibleControlledHexes: const [],
  hitPoints: 16,
  ownedDetails: OwnedCityDetailsView(
    architecture: style,
    population: population,
    storedFood: 0,
    maxHexes: 4,
    territoryRadius: 2,
    workedHexes: const [],
    preferredExpansionHex: null,
  ),
);

SpriteFrame _frame(CityView city, ui.Image tile) => SpriteFrame(
  id: MapSpriteCatalog.city(city),
  image: tile,
  source: const ui.Rect.fromLTWH(2, 2, 512, 320),
  originalSize: const ui.Size(512, 320),
  trimOffset: ui.Offset.zero,
  pivot: ui.Offset.zero,
  contentBounds: const ui.Rect.fromLTWH(0, 0, 512, 320),
  statusTop: 0,
);
