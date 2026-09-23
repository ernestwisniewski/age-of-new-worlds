import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/onboarding/presentation/first_turn_guide_callout.dart';
import 'package:aonw_flutter/features/onboarding/presentation/first_turn_guide_targets.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  setUpAll(() async {
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });

  for (final (language, size) in [
    ('pl', const Size(390, 844)),
    ('de', const Size(1024, 768)),
    ('en', const Size(1440, 900)),
  ]) {
    testWidgets('$language resource target and guide golden; layout is idle', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final targets = FirstTurnGuideTargets();
      await tester.pumpWidget(_app(targets, language: language, size: size));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('first-turn-guide-highlight')),
        findsOneWidget,
      );
      await expectLater(
        find.byKey(const ValueKey('guide-golden')),
        matchesGoldenFile('goldens/first_turn_guide_$language.png'),
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }

  for (final size in [
    const Size(390, 844),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    for (final language in ['pl', 'en', 'de', 'fr', 'es', 'nl']) {
      testWidgets('$language $size all guide steps at 200% remain reachable', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final semantics = tester.ensureSemantics();
        final targets = FirstTurnGuideTargets();
        for (final step in FirstTurnGuideStep.values) {
          await tester.pumpWidget(
            _app(targets, language: language, size: size, scale: 2, step: step),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final next = find.byKey(const ValueKey('next-first-turn-guide'));
          await tester.ensureVisible(next);
          expect(tester.getRect(next).overlaps(Offset.zero & size), isTrue);
          final disabled = find.byKey(
            const ValueKey('disable-first-turn-guide'),
          );
          await tester.ensureVisible(disabled);
          expect(tester.getRect(disabled).overlaps(Offset.zero & size), isTrue);
          expect(tester.takeException(), isNull);
        }
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }

  testWidgets(
    'target geometry follows resize, respects safe area and disappears on removal',
    (tester) async {
      final targets = FirstTurnGuideTargets();
      for (final size in [const Size(390, 844), const Size(844, 390)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(_app(targets, size: size, inset: 24));
        await tester.pumpAndSettle();
        final target = tester.getRect(find.byType(ResourceStrip));
        final halo = tester.getRect(
          find.byKey(const ValueKey('first-turn-guide-highlight')),
        );
        expect(halo, target.inflate(3));
        final panel = tester.getRect(
          find.byKey(const ValueKey('first-turn-guide-panel')),
        );
        expect(panel.left, greaterThanOrEqualTo(24));
        expect(panel.right, lessThanOrEqualTo(size.width - 24));
      }
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(targets, showTarget: false));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('first-turn-guide-highlight')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _app(
  FirstTurnGuideTargets targets, {
  String language = 'en',
  Size size = const Size(844, 390),
  double scale = 1.3,
  double inset = 0,
  bool showTarget = true,
  FirstTurnGuideStep step = FirstTurnGuideStep.resources,
}) => MaterialApp(
  theme: AonwTheme.dark,
  locale: Locale(language),
  localizationsDelegates: AonwLocalizations.localizationsDelegates,
  supportedLocales: AonwLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: EdgeInsets.all(inset),
      textScaler: TextScaler.linear(scale),
      disableAnimations: true,
    ),
    child: RepaintBoundary(
      key: const ValueKey('guide-golden'),
      child: Scaffold(
        body: FirstTurnGuideTargetScope(
          targets: targets,
          child: Stack(
            children: [
              if (showTarget)
                Positioned(
                  top: inset + 16,
                  left: inset + 12,
                  right: inset + 12,
                  child: ResourceStrip(
                    player: testMapScene().player,
                    open: null,
                    onOpen: (_) {},
                  ),
                ),
              Positioned.fill(
                child: FirstTurnGuideCallout(
                  progress: FirstTurnGuideProgress(step: step),
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
