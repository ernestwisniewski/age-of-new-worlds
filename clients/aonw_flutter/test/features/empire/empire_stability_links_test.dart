import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_stability.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_stability_links.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';
import 'empire_stability_fixture.dart';

const _preview = ValueKey('empire-stability-links-golden');

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final (name, width) in [('phone', 366.0), ('desktop', 860.0)]) {
    testWidgets('empire golden stability shortcuts $name', (tester) async {
      await _mount(tester, const Locale('pl'), Size(width, 2200));
      await expectLater(
        find.byKey(_preview),
        matchesGoldenFile('goldens/empire_stability_links_$name.png'),
      );
    });
  }

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('stability targets with large text on a small phone $locale', (
      tester,
    ) async {
      final visits = await _mount(
        tester,
        locale,
        const Size(320, 680),
        scale: 2,
      );
      final idle = _target('buildings', 'idle');
      final busy = _target('buildings', 'busy');
      expect(_target('buildings', 'foreign'), findsNothing);
      expect(tester.getTopLeft(idle).dy, lessThan(tester.getTopLeft(busy).dy));
      expect(visits, isEmpty);
      await _tap(tester, busy);
      await _tap(tester, _target('research', 'law'));
      await _tap(tester, _target('truce', 'other'));
      expect(visits, ['busy', TechnologyIdView.law, 'other']);
      expect(tester.takeException(), isNull);
    });
  }
}

Finder _target(String group, String id) =>
    find.byKey(ValueKey(('empire-stability-$group', id)));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<List<Object>> _mount(
  WidgetTester tester,
  Locale locale,
  Size size, {
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final visits = <Object>[];
  final player = _player();
  final research = ResearchState(
    options: testResearchOptionsView(
      activeTechnology: TechnologyIdView.administration,
    ),
  );
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: SingleChildScrollView(
              child: RepaintBoundary(
                key: _preview,
                child: ColoredBox(
                  color: AonwColorTokens.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(AonwSpacing.md),
                    child: EmpireStability(
                      player: player,
                      onIdleCities: () {},
                      actions: EmpireStabilityActions(
                        technologies: research.stabilityOptions(player),
                        onTechnology: visits.add,
                        onBuildings: visits.add,
                        onTruce: visits.add,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, _target('links', 'buildings'));
  await _tap(tester, _target('links', 'research'));
  return visits;
}

PlayerMapView _player() => targetFeedbackPlayer(
  stabilityPlayer(
    cities: [
      testCityView(
        id: 'busy',
        name: 'Kraków',
        productionQueue: CityProductionQueueView(
          targetKind: 'unit',
          target: 'archer',
          investedProduction: 6,
          resourceAllocation: const {},
        ),
      ),
      testCityView(id: 'idle', name: 'Gniezno', center: (col: 3, row: 1)),
      testCityView(
        id: 'foreign',
        ownerPlayerId: 'other',
        owned: false,
        center: (col: 5, row: 1),
      ),
    ],
  ),
  participants: const [
    MatchParticipantView(
      id: 'other',
      name: 'Francja',
      colorValue: 0xff34639b,
      country: MatchParticipantCountryView.france,
      kind: MatchParticipantKindView.ai,
    ),
  ],
);
