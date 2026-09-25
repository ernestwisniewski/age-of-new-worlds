import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_menu_backdrop.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/replay/presentation/replay_presentation_controller.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_state.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_store.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_summary.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_transfer.dart';
import 'package:aonw_flutter/features/save_game/presentation/load_game_screen.dart';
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
      testWidgets('local archives $language ${sample.name} 200%', (
        tester,
      ) async {
        final actions = <String>[];
        await _mount(tester, sample.size, language, actions, scale: 2);
        for (final key in ['export-save-hotseat', 'continue-game-single']) {
          final target = find.byKey(ValueKey(key));
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(actions, ['export:hotseat', 'resume:single']);
      });
    }
  }
  for (final sample in _sizes.take(3)) {
    testWidgets('local archives ${sample.name} golden', (tester) async {
      await _mount(
        tester,
        sample.size,
        sample.name == 'phone'
            ? 'pl'
            : sample.name == 'tablet'
            ? 'de'
            : 'en',
        [],
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('local-archive-capture')),
        matchesGoldenFile('goldens/local_archive_${sample.name}.png'),
      );
    });
  }
}

Future<void> _mount(
  WidgetTester tester,
  Size size,
  String language,
  List<String> actions, {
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
      locale: Locale(language),
      theme: AonwTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(
          key: const ValueKey('local-archive-capture'),
          child: LoadGameScreen(
            listLocalSaves: () async => _saves,
            resumeLocalGame: (slot) async {
              actions.add('resume:${slot.id}');
              return const LocalResumeResultView.started();
            },
            onResumed: () {},
            hasLocalReplay: (scenario) async =>
                _saves.any((save) => save.scenario == scenario),
            openReplay: (_) async => const ReplayOpenResultView.started(),
            onReplayOpened: () {},
            onStartSinglePlayer: () {},
            onExportSave: (slot) async {
              actions.add('export:${slot.id}');
              return LocalSaveTransferResultView.completed(
                scenario: slot.scenario,
              );
            },
            onImportSave: () async =>
                const LocalSaveTransferResultView.cancelled(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => precacheImage(
      const AssetImage(aonwMenuBackgroundAsset),
      tester.element(find.byType(LoadGameScreen)),
    ),
  );
  await tester.pumpAndSettle();
  expect(MediaQuery.sizeOf(tester.element(find.byType(LoadGameScreen))), size);
}

final _saves = [
  for (final (id, name, mode, scenario) in [
    (
      'single',
      'Northern expedition',
      LocalSaveGameModeView.singlePlayer,
      LocalGameScenarioView.starterDuel,
    ),
    (
      'hotseat',
      'The long road to Dravonia',
      LocalSaveGameModeView.hotseat,
      LocalGameScenarioView.dravonia,
    ),
  ])
    LocalSaveSummaryView.ready(
      slot: LocalSaveSlotView(
        id: id,
        scenario: scenario,
        name: name,
        savedAt: DateTime(2026, 9, 1, 12, 30),
      ),
      gameMode: mode,
      turnMode: mode == LocalSaveGameModeView.hotseat
          ? MatchTurnModeView.sequential
          : MatchTurnModeView.simultaneous,
      turn: 12,
      recoveredFromBackup: mode == LocalSaveGameModeView.hotseat,
    ),
];
