import 'dart:async';

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_menu_backdrop.dart';
import 'package:aonw_flutter/features/multiplayer/application/match_history_port.dart';
import 'package:aonw_flutter/features/replay/application/replay_state.dart';
import 'package:aonw_flutter/features/replay/presentation/replay_presentation_controller.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_state.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_summary.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_transfer.dart';
import 'package:aonw_flutter/features/save_game/presentation/load_game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../multiplayer/presentation/match_history_fixture.dart';

part 'online_archive_screen_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });

  testWidgets(
    'active and completed online saves export through the shared action',
    (tester) async {
      final harness = _ArchiveScreenHarness();
      addTearDown(harness.account.dispose);
      await harness.pump(tester);
      await _tap(tester, 'export-online-active');
      expect(harness.exported, ['active']);
      expect(
        find.byKey(const ValueKey('save-transfer-success')),
        findsOneWidget,
      );
      await _tap(tester, 'match-history-section');
      await _tap(tester, ('history-export', 'match-first'));
      expect(harness.exported, ['active', 'match-first']);
      expect(tester.takeException(), isNull);
    },
  );

  for (final changeAccount in [false, true]) {
    testWidgets(
      'active replay guards pending metadata account=$changeAccount',
      (tester) async {
        final harness = _ArchiveScreenHarness()
          ..pending = Completer<MatchHistoryEntryView>();
        addTearDown(harness.account.dispose);
        await harness.pump(tester);
        await tester.ensureVisible(
          find.byKey(const ValueKey('replay-online-active')),
        );
        await tester.tap(find.byKey(const ValueKey('replay-online-active')));
        await tester.pump();
        expect(harness.read, ['active']);
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const ValueKey('replay-online-active')),
              )
              .onPressed,
          isNull,
        );
        if (changeAccount) harness.account.value = 'other';
        harness.pending!.complete(
          historyPage(replayAvailable: true, matchId: 'active').entries.first,
        );
        await tester.pumpAndSettle();
        expect(harness.opened, changeAccount ? 0 : 1);
        expect(harness.navigated, changeAccount ? 0 : 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'imported archive exposes replay and disappears on account change',
    (tester) async {
      final harness = _ArchiveScreenHarness();
      addTearDown(harness.account.dispose);
      await harness.pump(tester);
      await _tap(tester, 'import-save');
      expect(
        find.byKey(const ValueKey('imported-online-reference')),
        findsOneWidget,
      );
      final resume = find.descendant(
        of: find.byKey(const ValueKey('imported-online-reference')),
        matching: find.byType(FilledButton),
      );
      expect(tester.widget<FilledButton>(resume).onPressed, isNull);
      await _tap(tester, 'replay-online-match-first');
      expect(harness.opened, 1);
      harness.account.value = 'other';
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('imported-online-reference')),
        findsNothing,
      );
    },
  );

  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(844, 390),
      const Size(1024, 768),
    ]) {
      testWidgets('online archive at 200% $locale $size', (tester) async {
        final harness = _ArchiveScreenHarness();
        addTearDown(harness.account.dispose);
        await harness.pump(tester, size: size, locale: locale, scale: 2);
        await _tap(tester, 'import-save');
        await _tap(tester, 'export-online-match-first');
        await _tap(tester, 'export-online-active');
        expect(harness.exported, ['match-first', 'active']);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final sample in [
    (name: 'phone', size: const Size(390, 844), locale: 'pl'),
    (name: 'tablet', size: const Size(1024, 768), locale: 'de'),
    (name: 'desktop', size: const Size(1440, 900), locale: 'en'),
  ]) {
    testWidgets('online archive golden ${sample.name}', (tester) async {
      final harness = _ArchiveScreenHarness();
      addTearDown(harness.account.dispose);
      await harness.pump(tester, size: sample.size, locale: sample.locale);
      await _tap(tester, 'match-history-section');
      final scroll = tester.widget<ListView>(find.byType(ListView).first);
      scroll.controller?.jumpTo(0);
      await tester.drag(find.byType(ListView).first, const Offset(0, 1500));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('archive-golden')),
        matchesGoldenFile('goldens/online_archive_${sample.name}.png'),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
