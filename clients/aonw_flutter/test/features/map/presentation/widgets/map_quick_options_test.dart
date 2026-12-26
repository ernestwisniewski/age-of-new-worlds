import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

Finder _control(String name) => find.byKey(ValueKey(name));

Future<ClientSettingsController> _mount(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  String language = 'en',
  VoidCallback? onOpenSettings,
}) async {
  final session = FakeGameSession.success(testMapScene(cols: 7, rows: 7));
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session),
  );
  final settings = ClientSettingsController.ephemeral();
  addTearDown(settings.dispose);
  addTearDown(controller.dispose);
  await settings.load();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      home: ClientSettingsScope(
        controller: settings,
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
            padding: size.width > size.height
                ? const EdgeInsets.fromLTRB(24, 0, 24, 20)
                : EdgeInsets.zero,
          ),
          child: MapScreen(
            controller: controller,
            onReturnToMenu: () {},
            onOpenSettings: onOpenSettings ?? () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, 'open-settings');
  return settings;
}

Future<void> _tap(WidgetTester tester, String name) async {
  final finder = _control(name);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget, reason: name);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('map and camera changes survive closing quick options', (
    tester,
  ) async {
    final settings = await _mount(tester);
    final defaults = settings.settings;
    final panel = _control('map-options-panel');
    final bounds = tester.getRect(panel);
    expect(bounds.topLeft, const Offset(12, 76));
    expect(bounds.width, 366);
    expect(find.text('Game menu'), findsOneWidget);
    expect(_control('quick-map-grid'), findsNothing);
    final rows = [
      for (final name in [
        'save-game',
        'open-diplomacy',
        'map-layers',
        'open-all-settings',
        'map-menu',
      ])
        tester.getRect(_control(name)),
    ];
    for (final (index, row) in rows.indexed) {
      expect(row.height, greaterThanOrEqualTo(48));
      if (index > 0) {
        expect(row.top, greaterThanOrEqualTo(rows[index - 1].bottom));
      }
    }
    await _tap(tester, 'map-layers');
    await _tap(tester, 'quick-map-grid');
    await _tap(tester, 'quick-map-resources');
    await _tap(tester, 'quick-map-cinematic');
    await tester.tapAt(const Offset(384, 500));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(settings.settings.mapDisplay.showMapGrid, isTrue);
    expect(settings.settings.mapDisplay.showMapResourceIcons, isFalse);
    expect(settings.settings.cinematicCamera, isTrue);
    expect(
      settings.settings.preferredMapViewMode,
      defaults.preferredMapViewMode,
    );
    await _tap(tester, 'open-settings');
    await _tap(tester, 'map-layers');
    await _tap(tester, 'quick-map-grid');
    expect(settings.settings.mapDisplay.showMapGrid, isFalse);
    expect(settings.settings.mapDisplay.showMapResourceIcons, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(_control('map-viewport'), findsOneWidget);
  });

  testWidgets('quick options hand over to diplomacy or full settings', (
    tester,
  ) async {
    var opened = 0;
    await _mount(tester, onOpenSettings: () => opened++);
    await _tap(tester, 'open-diplomacy');
    expect(_control('map-options-panel'), findsNothing);
    await _tap(tester, 'close-diplomacy');
    await _tap(tester, 'open-settings');
    await _tap(tester, 'open-all-settings');
    expect(opened, 1);
    expect(_control('map-options-panel'), findsNothing);
    await _tap(tester, 'open-settings');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_control('map-options-panel'), findsNothing);
  });

  for (final size in [const Size(320, 568), const Size(667, 375)]) {
    for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
      testWidgets('map options in $language fit $size at 200%', (tester) async {
        await _mount(tester, size: size, language: language, scale: 2);
        await _tap(tester, 'map-layers');
        final rect = tester.getRect(_control('map-options-panel'));
        expect(rect.right, lessThanOrEqualTo(size.width - 8));
        expect(rect.bottom, lessThanOrEqualTo(size.height - 92));
        for (final key in [
          'quick-map-resources',
          'quick-map-cinematic',
          'map-menu',
          'open-all-settings',
          'open-diplomacy',
          'save-game',
        ]) {
          final finder = _control(key);
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          expect(finder.hitTestable(), findsOneWidget, reason: key);
          expect(rect.contains(tester.getCenter(finder)), isTrue, reason: key);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
