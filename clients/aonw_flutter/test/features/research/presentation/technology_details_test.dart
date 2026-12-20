import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/research/presentation/research_overlay.dart';
import 'package:aonw_flutter/features/research/presentation/research_unlock_details.dart';
import 'package:aonw_flutter/features/research/presentation/technology_details.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/archived_golden.dart';
import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

final _inspect = find.byKey(
  const ValueKey(('inspect-technology', 'agriculture')),
);
final _select = find.byKey(const ValueKey(('select-detail', 'agriculture')));
final _panel = find.byType(TechnologyDetails);

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      const SpriteFrameId('technology.agriculture'),
      const SpriteFrameId('improvement.riverFarm.0'),
      const SpriteFrameId('improvement.farm.0'),
    ]);
    for (final (name, asset) in const [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(name)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final (language, size) in const [
    ('en', Size(980, 740)),
    ('pl', Size(390, 844)),
  ]) {
    testWidgets('catalog technology details in $language', (tester) async {
      final commands = <TechnologyIdView>[];
      await _open(tester, size, language, commands);
      expect(commands, isEmpty);
      final frame = find.byKey(
        const ValueKey(('research-detail', 'agriculture')),
      );
      expect(
        tester.getSize(frame).width,
        size.width < 620 ? size.width - 16 : 560,
      );
      expect(
        tester.getSize(frame).height,
        lessThanOrEqualTo(size.width < 620 ? 625 : 640),
      );
      expect(
        find.descendant(
          of: _panel,
          matching: find.text(
            language == 'pl' ? '3/12 • 3 tury' : '3/12 • 3 turns',
          ),
        ),
        findsOneWidget,
      );
      for (final name
          in language == 'pl'
              ? ['Farma', 'Farma rzeczna']
              : ['Farm', 'River Farm']) {
        expect(
          find.descendant(of: _panel, matching: find.text(name)),
          findsOneWidget,
        );
      }
      for (final line
          in language == 'pl'
              ? ['PODSTAWY', '• Brak efektów pasywnych', '• Brak boostów']
              : ['FOUNDATION', '• No passive effects', '• No boosts']) {
        expect(
          find.descendant(of: _panel, matching: find.text(line)),
          findsOneWidget,
        );
      }
      await expectLater(
        find.byKey(const ValueKey('details-scene')),
        matchesGoldenFile(archivedGolden('technology_details_$language.png')),
      );
      await tester.tap(_select);
      expect(commands, [TechnologyIdView.agriculture]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('only the projected discount is shown with localized decimals', (
    tester,
  ) async {
    for (final lang in ['en', 'pl']) {
      await _open(tester, const Size(390, 844), lang, [], discount: 1250);
      expect(
        find.descendant(
          of: _panel,
          matching: find.textContaining(lang == 'pl' ? '12,5%' : '12.5%'),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'passive effects and possible boosts stay distinct from the applied discount',
    (tester) async {
      final commands = <TechnologyIdView>[];
      for (final lang in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
        await _open(
          tester,
          const Size(390, 844),
          lang,
          commands,
          withRules: true,
          scale: lang == 'en' ? 1 : 2,
        );
        if (lang == 'en') {
          for (final text in [
            'STRATEGY',
            '• +3 production for each controlled resource: iron',
            '• +12.5% gold in city economy',
            '• +2 city defense',
            '• +8% unit production in cities',
            '• +6% army strength',
            '• +2 attack, -1 defense, +3 HP for armies',
            '• +4 max city territory',
            '• +1 science per city',
            '• Have 2x Farm (-25% cost)',
            '• Control: rice or wheat (-12.5% cost)',
          ]) {
            expect(
              find.descendant(of: _panel, matching: find.text(text)),
              findsOneWidget,
              reason: text,
            );
          }
          expect(find.textContaining('best available boost'), findsNothing);
        }
        expect(tester.takeException(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      await _open(
        tester,
        const Size(390, 844),
        'en',
        commands,
        withRules: true,
        discount: 2500,
      );
      expect(
        find.text('• The best available boost is active.'),
        findsOneWidget,
      );
      expect(find.textContaining('Have 2x Farm'), findsOneWidget);
      expect(commands, isEmpty);
    },
  );

  testWidgets('nested details close in order and restore the correct unlock', (
    tester,
  ) async {
    final commands = <TechnologyIdView>[];
    await _open(tester, const Size(800, 640), 'en', commands);
    final unlock = find.descendant(
      of: _panel,
      matching: find.byKey(
        const ValueKey((
          'research-unlock',
          TechnologyIdView.agriculture,
          TechnologyUnlockKindView.improvement,
          'riverFarm',
        )),
      ),
    );
    await tester.ensureVisible(unlock);
    await tester.pumpAndSettle();
    final focus = tester.widget<InkWell>(unlock).focusNode!;
    final technology = find.byKey(
      const ValueKey(('research-detail', 'agriculture')),
    );
    final origin = tester.getTopLeft(technology);
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(find.byType(ResearchUnlockDetails), findsOneWidget);
    expect(technology, findsNothing);
    final frame = find.byKey(const ValueKey('research-unlock-details'));
    expect(tester.getTopLeft(frame), origin);
    expect(tester.getSize(frame).width, 560);
    expect(find.text('FIELD IMPROVEMENT'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
    expect(focus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(_inspect.hitTestable(), findsOneWidget);
    expect(commands, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short unlock panels scroll from the title to the requirements', (
    tester,
  ) async {
    var closed = false;
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('en'),
        theme: AonwTheme.dark,
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(
              size: Size(667, 320),
              textScaler: TextScaler.linear(2),
            ),
            child: SizedBox(
              width: 560,
              height: 150,
              child: ResearchUnlockDetails(
                source: _options(0, false).options.first,
                unlock: const TechnologyUnlockView(
                  kind: TechnologyUnlockKindView.improvement,
                  target: 'riverFarm',
                ),
                onClose: () => closed = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final close = find.byKey(const ValueKey('close-research-unlock'));
    expect(close.hitTestable(), findsOneWidget);
    final requirement = find.text('Unlocked by: Agriculture');
    await tester.ensureVisible(requirement);
    await tester.pumpAndSettle();
    expect(requirement.hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'doubled text scrolls in landscape and outside tap consumes input',
    (tester) async {
      final commands = <TechnologyIdView>[];
      await _open(tester, const Size(844, 390), 'de', commands, scale: 2);
      await tester.ensureVisible(_select);
      await tester.pumpAndSettle();
      expect(_select.hitTestable(), findsOneWidget);
      await tester.tapAt(const Offset(6, 40));
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      expect(commands, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _open(
  WidgetTester tester,
  Size size,
  String language,
  List<TechnologyIdView> commands, {
  double scale = 1,
  int discount = 0,
  bool withRules = false,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      theme: AonwTheme.dark,
      home: RepaintBoundary(
        key: const ValueKey('details-scene'),
        child: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
            ),
            child: ResearchPanel(
              state: ResearchState(
                requestedRevision: 0,
                options: _options(discount, withRules),
              ),
              onSelect: commands.add,
              onRetry: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(_inspect);
  await tester.pumpAndSettle();
  await tester.tap(_inspect);
  await tester.pumpAndSettle();
  expect(_panel, findsOneWidget);
}

ResearchOptionsView _options(int discount, bool withRules) {
  final base = testResearchOptionsView();
  return ResearchOptionsView(
    stamp: base.stamp,
    playerId: base.playerId,
    activeTechnology: null,
    scienceOverflow: 0,
    scienceYield: base.scienceYield,
    options: [
      ResearchOptionView(
        era: withRules
            ? PlayerTechnologyEraView.strategy
            : PlayerTechnologyEraView.foundation,
        effects: withRules
            ? const [
                ResourceProductionEffectView(MapResource.iron, 3),
                TechnologyMultiplierView(
                  TechnologyMultiplierKind.globalGoldMultiplier,
                  1250,
                ),
                TechnologyBonusView(TechnologyBonusKind.cityDefenseBonus, 2),
                TechnologyMultiplierView(
                  TechnologyMultiplierKind.armyProductionMultiplier,
                  800,
                ),
                TechnologyMultiplierView(
                  TechnologyMultiplierKind.armyStrengthMultiplier,
                  600,
                ),
                ArmyCombatStatsBonusView(attack: 2, defense: -1, hitPoints: 3),
                TechnologyBonusView(
                  TechnologyBonusKind.maxControlledHexesBonus,
                  4,
                ),
                TechnologyBonusView(TechnologyBonusKind.cityScienceBonus, 1),
              ]
            : const [],
        boosts: withRules
            ? [
                const ImprovementCountBoostView(
                  2500,
                  FieldImprovementKind.farm,
                  2,
                ),
                ResourceControlBoostView(1250, [
                  MapResource.wheat,
                  MapResource.rice,
                ]),
              ]
            : const [],
        technology: TechnologyIdView.agriculture,
        availability: TechnologyAvailabilityView.available,
        effectiveCost: 12,
        progress: 3,
        turnsRemaining: 3,
        boostDiscountBasisPoints: discount,
        prerequisites: [],
        blockedBy: [],
        unlocks: const [
          TechnologyUnlockView(
            kind: TechnologyUnlockKindView.improvement,
            target: 'farm',
          ),
          TechnologyUnlockView(
            kind: TechnologyUnlockKindView.improvement,
            target: 'riverFarm',
          ),
        ],
      ),
    ],
  );
}
