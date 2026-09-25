part of 'online_archive_screen_test.dart';

final class _ArchiveScreenHarness {
  final account = ValueNotifier('account');
  final exported = <String>[];
  final read = <String>[];
  var opened = 0;
  var navigated = 0;
  Completer<MatchHistoryEntryView>? pending;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(800, 1000),
    String locale = 'en',
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: Locale(locale),
        theme: AonwTheme.dark,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: RepaintBoundary(
            key: const ValueKey('archive-golden'),
            child: _screen(),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        const AssetImage(aonwMenuBackgroundAsset),
        tester.element(find.byType(LoadGameScreen)),
      ),
    );
    await tester.pumpAndSettle();
  }

  LoadGameScreen _screen() => LoadGameScreen(
    listLocalSaves: () async => [],
    resumeLocalGame: (_) async =>
        const LocalResumeResultView.failed(LocalResumeFailureViewCode.missing),
    onResumed: () {},
    hasLocalReplay: (_) async => false,
    openReplay: (_) async =>
        const ReplayOpenResultView.failed(ReplayFailureViewCode.missing),
    onReplayOpened: () => navigated++,
    onStartSinglePlayer: () {},
    onlineChanges: account,
    onlineIndex: () => OnlineSaveIndexView(
      phase: OnlineSaveIndexPhaseView.ready,
      userId: account.value,
      saves: const [
        OnlineSaveSummaryView(
          matchId: 'active',
          mapId: 'Dravonia',
          phase: OnlineSavePhaseView.running,
        ),
      ],
    ),
    matchHistory: HistoryPort()..replayAvailable = true,
    readOnlineArchive: (id) async {
      read.add(id);
      return pending?.future ??
          historyPage(replayAvailable: true, matchId: 'active').entries.first;
    },
    openOnlineReplay: (entry, account) async {
      opened++;
      return const ReplayOpenResultView.started();
    },
    onExportOnlineSave: (id) async {
      exported.add(id);
      return const LocalSaveTransferResultView.completed(scenario: null);
    },
    onImportSave: () async => LocalSaveTransferResultView.online(
      accountId: account.value,
      entry: historyPage(replayAvailable: true).entries.first,
    ),
  );
}

Future<void> _tap(WidgetTester tester, Object key) async {
  final finder = find.byKey(switch (key) {
    final String value => ValueKey(value),
    final (String, String) value => ValueKey(value),
    _ => throw ArgumentError.value(key),
  });
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
