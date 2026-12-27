import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_modal_surface.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_entry_card.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_overlay.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_panel_header.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_timeline_chart.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import 'activity_panel_fixture.dart';

void main() {
  final scope = SpriteFrames.createScope();
  tearDownAll(scope.dispose);
  setUpAll(() async {
    await scope.preload([const SpriteFrameId('unit.warrior.idle.0')]);
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  Widget app({
    String locale = 'en',
    double scale = 1,
    ValueChanged<ActivityCategoryView?>? onCategory,
    ValueChanged<MapHexCoordinate>? onFocus,
    VoidCallback? onEarlier,
  }) => LocalizedTestApp(
    locale: Locale(locale),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(
            key: const ValueKey('activity-golden'),
            child: ActivityOverlay(
              open: true,
              state: populatedActivity(),
              playerNames: const {'player-1': 'Poland', 'player-2': 'Germany'},
              onOpenChanged: (_) {},
              onRetry: () {},
              onCategory: onCategory ?? (_) {},
              onFocus: onFocus ?? (_) {},
              onEarlier: onEarlier ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  for (final size in [
    const Size(390, 844),
    const Size(1024, 768),
    const Size(1440, 900),
    const Size(844, 390),
  ]) {
    for (final locale in ['en', 'pl', 'fr', 'de', 'es', 'nl']) {
      testWidgets(
        'activity $locale ${size.width} supports 200% text without idle frames',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(app(locale: locale, scale: 2));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final list = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          for (var i = 0; i < 12; i++) {
            list.position.jumpTo(
              (list.position.pixels + size.height / 2).clamp(
                0,
                list.position.maxScrollExtent,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          expect(
            find.byKey(const ValueKey('close-activity')).hitTestable(),
            findsOneWidget,
          );
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    }
  }
  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('tablet', const Size(1024, 768)),
    ('desktop', const Size(1440, 900)),
  ]) {
    testWidgets('activity golden $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('activity-golden')),
        matchesGoldenFile('goldens/activity_$name.png'),
      );
    });
  }
  for (final language in ['pl', 'de']) {
    testWidgets('expanded $language event details remain readable at 200%', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final entry = populatedActivity().history!.entries[2];
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          theme: AonwTheme.dark,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: ActivityEntryCard(
                  entry: entry,
                  playerNames: const {
                    'player-1': 'Polska',
                    'player-2': 'Niemcy',
                  },
                  onFocus: (_) =>
                      fail('Expanding facts must not navigate the map'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = tester.element(find.byType(ActivityEntryCard)).aonwL10n;
      final accepted = find.text(l10n.activityText('accepted'));
      expect(accepted, findsNothing);
      final expand = find.byKey(
        ValueKey(('activity-entry-details', entry.sequence)),
      );
      await tester.ensureVisible(expand);
      await tester.pumpAndSettle();
      await tester.tap(expand);
      await tester.pumpAndSettle();
      await tester.ensureVisible(accepted);
      await tester.pumpAndSettle();
      expect(accepted.hitTestable(), findsOneWidget);
      expect(
        find.text(l10n.diplomaticProposalName('friendship')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'filters, historical focus and earlier button forward only user intent',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final filters = <ActivityCategoryView?>[];
      final coordinates = <MapHexCoordinate>[];
      var earlier = 0;
      await tester.pumpWidget(
        app(
          onCategory: filters.add,
          onFocus: coordinates.add,
          onEarlier: () => earlier++,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AonwModalSurface)).width, 520);
      expect(find.byTooltip('Combat: 4'), findsOneWidget);
      expect(find.byTooltip('Cities: 6'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('activity-filter-combat')));
      expect(filters, [ActivityCategoryView.combat]);
      await tester.tap(find.byKey(const ValueKey(('activity-focus', 4))));
      expect(coordinates, [(col: 1, row: 0)]);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('activity-earlier')),
        300,
      );
      await tester.tap(find.byKey(const ValueKey('activity-earlier')));
      expect(earlier, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('wrapped filters include the last category and return to all', (
    tester,
  ) async {
    final selections = <ActivityCategoryView?>[];
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> pump(ActivityCategoryView? category) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: ActivityFilters(
              category: category,
              onCategory: selections.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final all = find.byKey(const ValueKey('activity-filter-all'));
    final other = find.byKey(const ValueKey('activity-filter-other'));
    await pump(null);
    expect(tester.getSemantics(all), isSemantics(isSelected: true));
    expect(tester.getSemantics(other), isSemantics(isSelected: false));
    await tester.tap(all);
    expect(selections, isEmpty);
    await tester.tap(other);
    await pump(ActivityCategoryView.other);
    expect(tester.getSemantics(other), isSemantics(isSelected: true));
    expect(tester.getSemantics(all), isSemantics(isSelected: false));
    await tester.tap(all);
    expect(selections, [ActivityCategoryView.other, null]);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'timeline filter exposes only the selected authoritative series',
    (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: ActivityTimelineChart(
              view: populatedActivity().timeline!,
              category: ActivityCategoryView.combat,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Combat: 4'), findsOneWidget);
      expect(find.byTooltip('Cities: 6'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('activity-timeline-details')));
      await tester.pumpAndSettle();
      expect(find.text('Combat: 1'), findsOneWidget);
      expect(find.text('Combat: 3'), findsOneWidget);
      expect(find.textContaining('Cities:'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('timeline has accessible numerical counts independent of color', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-timeline-details')));
    await tester.pumpAndSettle();
    expect(find.text('Combat: 1 · Cities: 2 · Diplomacy: 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
