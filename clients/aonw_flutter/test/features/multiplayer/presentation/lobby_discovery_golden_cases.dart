part of 'multiplayer_screen_test.dart';

void lobbyDiscoveryGoldenCases() {
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), language: 'pl'),
    (name: 'tablet', size: const Size(1024, 768), language: 'de'),
    (name: 'desktop', size: const Size(1440, 900), language: 'en'),
  ]) {
    for (final mode in ['publicBrowse', 'privateWaiting', 'quickplayWaiting']) {
      testWidgets('discovery golden $mode ${sample.name}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = sample.size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.binding.setSurfaceSize(sample.size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final controller = MultiplayerController(
          MultiplayerCoordinator(
            session: _DiscoverySession(),
            documents: _Documents(),
          ),
        );
        addTearDown(controller.dispose);
        await controller.initialize();
        if (mode == 'privateWaiting') {
          await controller.createMatch(
            const MultiplayerMatchSetupView(
              mapId: 'map-1',
              creatorCountry: 'poland',
              fogEnabled: true,
              name: 'Council of cities',
            ),
          );
        } else if (mode == 'quickplayWaiting') {
          await controller.quickplay(MultiplayerMatchSetupView.defaults);
        }
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(sample.language),
            theme: AonwTheme.dark,
            home: RepaintBoundary(
              key: const ValueKey('discovery-golden'),
              child: MultiplayerScreen(controller: controller),
            ),
          ),
        );
        await tester.runAsync(
          () async => precacheImage(
            const AssetImage(aonwMenuBackgroundAsset),
            tester.element(find.byType(MultiplayerScreen)),
          ),
        );
        await tester.pumpAndSettle();
        if (mode == 'publicBrowse') await _selectLobbyEntry(tester, mode);
        expect(
          MediaQuery.sizeOf(tester.element(find.byType(MultiplayerScreen))),
          sample.size,
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const ValueKey('discovery-golden')),
          matchesGoldenFile('goldens/discovery_${mode}_${sample.name}.png'),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      });
    }
  }
}
