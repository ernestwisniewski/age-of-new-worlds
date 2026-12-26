part of 'aonw_router_test.dart';

void _mapExitTests() {
  testWidgets('cancelling exit keeps the same map and never writes a save', (
    tester,
  ) async {
    final store = await _openExitDialog(tester);
    final viewport = tester.element(find.byKey(const ValueKey('map-viewport')));
    await tester.tap(find.byKey(const ValueKey('map-exit-cancel')));
    await tester.pumpAndSettle();
    expect(
      tester.element(find.byKey(const ValueKey('map-viewport'))),
      same(viewport),
    );
    expect(find.byKey(const ValueKey('map-exit')), findsNothing);
    expect(store.createAttempts, 0);
    expect(store.document, isNull);

    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-exit')));
    await tester.pumpAndSettle();
    _expectMainMenu();
    expect(store.createAttempts, 0);
    expect(store.document, isNull);
  });

  testWidgets('save and exit waits for storage and ignores repeated taps', (
    tester,
  ) async {
    final store = await _openExitDialog(tester);
    final write = Completer<void>();
    store.beforeCreate = () => write.future;
    final save = find.byKey(const ValueKey('map-save-exit'));
    await tester.tap(save);
    await tester.pump();
    expect(store.createAttempts, 1);
    expect(store.document, isNull);
    expect(find.byKey(const ValueKey('map-viewport')), findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(save);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(save, findsOneWidget);
    expect(store.createAttempts, 1);
    write.complete();
    await tester.pumpAndSettle();
    expect(store.document, 'engine-save');
    _expectMainMenu();
    final load = find.byKey(const ValueKey('load-game'));
    await tester.ensureVisible(load);
    await tester.tap(load);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('continue-game-test-starter-save')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-viewport')), findsOneWidget);
    expect(store.createAttempts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
    'failed save keeps gameplay and permits a retry from the same dialog',
    (tester) async {
      final diagnostics = <String>[];
      final store = await _openExitDialog(tester, diagnostics: diagnostics);
      final viewport = tester.element(
        find.byKey(const ValueKey('map-viewport')),
      );
      store.beforeCreate = () async => throw const LocalSaveStoreException(
        code: 'storage_full',
        message: 'No free space',
      );
      final save = find.byKey(const ValueKey('map-save-exit'));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-exit-error')), findsOneWidget);
      expect(
        tester.element(find.byKey(const ValueKey('map-viewport'))),
        same(viewport),
      );
      expect(store.document, isNull);
      expect(diagnostics, ['storage_full']);
      expect(store.createAttempts, 1);
      store.beforeCreate = null;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.createAttempts, 2);
      expect(store.document, 'engine-save');
      _expectMainMenu();
    },
  );
}

void _expectMainMenu() {
  expect(find.byKey(const ValueKey('main-menu-panel')), findsOneWidget);
  expect(find.byKey(const ValueKey('map-viewport')), findsNothing);
  expect(find.byKey(const ValueKey('map-exit')), findsNothing);
}

Future<_SingleSaveStore> _openExitDialog(
  WidgetTester tester, {
  List<String>? diagnostics,
}) async {
  final scene = testMapScene();
  final store = _SingleSaveStore();
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(
      FakeGameSession.success(scene),
      save: _ResumeSession(scene),
    ),
    saveStore: store,
    diagnosticReporter: (code, error, stack) {
      if (diagnostics == null) fail('Unexpected diagnostic $code: $error');
      diagnostics.add(code);
    },
  );
  await tester.pumpWidget(AonwApp(mapController: controller));
  await tester.pumpAndSettle();
  for (final key in [
    'single-player',
    'continue-to-summary',
    'start-game',
    'open-settings',
    'map-menu',
  ]) {
    final button = find.byKey(ValueKey(key));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
  expect(find.byKey(const ValueKey('map-save-exit')), findsOneWidget);
  return store;
}
