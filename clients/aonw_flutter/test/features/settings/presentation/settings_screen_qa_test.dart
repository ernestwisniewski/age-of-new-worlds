import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/application/client_settings_store.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

const _sizes = [
  (name: 'phone', size: Size(390, 844)),
  (name: 'tablet', size: Size(1024, 768)),
  (name: 'desktop', size: Size(1440, 900)),
  (name: 'landscape', size: Size(844, 390)),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final sample in _sizes) {
    for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
      testWidgets('settings $language ${sample.name} 200% remains reachable', (
        tester,
      ) async {
        await _mount(
          tester,
          sample.size,
          language: language,
          scale: 2,
          highContrast: true,
        );
        final semantics = tester.ensureSemantics();
        try {
          await _reveal(tester, 'gamepad-settings-expansion');
          await tester.tap(
            find.byKey(const PageStorageKey('gamepad-settings')),
          );
          await tester.pumpAndSettle();
          for (final key in [
            'gamepad-invert-camera-y-setting',
            'reset-settings',
            'reduced-motion-setting',
          ]) {
            await _reveal(tester, key);
            expect(find.byKey(ValueKey(key)).hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
          expect(
            tester
                .getSemantics(
                  find.byKey(const ValueKey('reduced-motion-setting')),
                )
                .getSemanticsData()
                .label,
            isNotEmpty,
          );
        } finally {
          semantics.dispose();
        }
      });
    }
  }
  for (final sample in _sizes.take(3)) {
    for (final section in ['accessibility', 'camera', 'gamepad']) {
      testWidgets('settings ${sample.name} $section golden', (tester) async {
        await _mount(
          tester,
          sample.size,
          language: sample.name == 'phone'
              ? 'pl'
              : sample.name == 'tablet'
              ? 'de'
              : 'en',
        );
        if (section == 'camera') {
          await _reveal(tester, 'camera-sensitivity-setting');
        } else if (section == 'gamepad') {
          await _reveal(tester, 'gamepad-settings-expansion');
          await tester.tap(
            find.byKey(const PageStorageKey('gamepad-settings')),
          );
          await tester.pumpAndSettle();
          await _reveal(tester, 'gamepad-enabled-setting');
        }
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const ValueKey('settings-capture')),
          matchesGoldenFile('goldens/settings_${sample.name}_$section.png'),
        );
      });
    }
  }
}

Future<void> _mount(
  WidgetTester tester,
  Size size, {
  String language = 'en',
  double scale = 1,
  bool highContrast = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final controller = ClientSettingsController(store: _Store());
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      theme: AonwTheme.darkFor(highContrast: highContrast),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            highContrast: highContrast,
            disableAnimations: true,
          ),
          child: RepaintBoundary(
            key: const ValueKey('settings-capture'),
            child: SettingsScreen(controller: controller),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(MediaQuery.sizeOf(tester.element(find.byType(SettingsScreen))), size);
}

Future<void> _reveal(WidgetTester tester, String key) async {
  await Scrollable.ensureVisible(
    tester.element(
      find.byKey(
        key == 'gamepad-settings-expansion'
            ? const PageStorageKey('gamepad-settings')
            : ValueKey(key),
      ),
    ),
    alignment: 0.15,
  );
  await tester.pumpAndSettle();
}

final class _Store implements ClientSettingsStore {
  @override
  Future<ClientSettings> load() async => ClientSettings.defaults;
  @override
  Future<void> save(ClientSettings settings) async {}
}
