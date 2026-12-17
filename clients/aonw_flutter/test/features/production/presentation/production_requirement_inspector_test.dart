import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_inspection_state.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_detail_requirements.dart';
import 'package:aonw_flutter/features/production/presentation/production_overlay.dart';
import 'package:aonw_flutter/features/production/presentation/production_requirement_inspector.dart';
import 'package:aonw_flutter/features/production/read_model/production_details_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../resources/presentation/strategic_resource_fixture.dart';
import 'production_catalog_fixture.dart';
import 'production_details_effects_fixture.dart';

const _technologyLink = ValueKey(('inspect-required-technology', 'navigation'));
const _technologyDetails = ValueKey('production-technology-requirement');

void main() {
  testWidgets('nested requirement returns through product details to search', (
    tester,
  ) async {
    final options = catalogOptions();
    ProductionTargetView? target;
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(
      _app(
        body: StatefulBuilder(
          builder: (context, setState) {
            final selected = target;
            return ProductionOverlay(
              inventory: PlayerStrategicResourceInventoryView.empty(),
              state: ProductionState(
                cityId: options.cityId,
                catalogOpen: true,
                options: options,
                inspection: selected == null
                    ? null
                    : ProductionInspectionState(
                        target: selected,
                        correlationId: 1,
                        loading: false,
                        details: detailFixture(options, selected),
                      ),
              ),
              cityName: 'Rome',
              treasury: 0,
              enabled: true,
              onAction: actions.add,
              onInspect: (value) => setState(() => target = value),
              onClose: () {},
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('production-search')),
      'Port',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Details: Port'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(_technologyLink));
    await tester.tap(find.byKey(_technologyLink));
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsNothing);
    expect(
      find.byKey(const ValueKey('production-target-details')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('close-production-details')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('production-search')))
          .controller!
          .text,
      'Port',
    );
    expect(find.byTooltip('Details: Port'), findsOneWidget);
    expect(actions, isEmpty);
  });

  testWidgets('requirement returns keyboard and gamepad focus to its source', (
    tester,
  ) async {
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
    addTearDown(navigation.dispose);
    await tester.pumpWidget(_app(navigation: navigation));
    await tester.pumpAndSettle();
    final link = find.byKey(_technologyLink);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsOneWidget);
    expect(find.text('Estimated turns: 3'), findsOneWidget);
    expect(
      find.byKey(const ValueKey(('select-technology', 'navigation'))),
      findsNothing,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsNothing);
    final control = tester.widget<TextButton>(
      find.descendant(of: link, matching: find.byType(TextButton)),
    );
    expect(control.focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsOneWidget);
    navigation.handleCommand(MapInputCommand.cancel);
    await tester.pumpAndSettle();
    expect(find.byKey(_technologyDetails), findsNothing);
    expect(control.focusNode!.hasFocus, isTrue);
  });

  testWidgets(
    'inventory uses current disclosed data and returns to requirements',
    (tester) async {
      await tester.pumpWidget(_app(player: strategicResourcePlayer()));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('inspect-required-resources')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('resource-details-resources')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('strategic-resource-oil')),
        findsOneWidget,
      );
      expect(find.text('Unmet player'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('close-resource-details')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('resource-details-resources')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('requirement-source')), findsOneWidget);
    },
  );

  testWidgets(
    'stale research cannot open and a loading refresh closes old facts',
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_technologyLink));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(research: const ResearchState.loading(1)));
      await tester.pumpAndSettle();
      expect(find.byKey(_technologyDetails), findsNothing);
      expect(find.byKey(_technologyLink), findsNothing);
      await tester.pumpWidget(
        _app(
          research: ResearchState(
            options: testResearchOptionsView(revision: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_technologyLink), findsNothing);
    },
  );

  for (final reset in ['recipient', 'city', 'map', 'ruleset']) {
    testWidgets('$reset change clears requirement navigation', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('inspect-required-resources')),
      );
      await tester.pumpAndSettle();
      final stamp = testSessionStamp();
      await tester.pumpWidget(
        _app(
          contextKey: reset == 'city' ? 'second-city' : 'first-city',
          player: PlayerMapView.preview(
            actorPlayerId: reset == 'recipient'
                ? 'other-player'
                : 'preview-player',
            turn: 1,
            pendingAction: null,
            units: const [],
            stamp: SessionStampView(
              revision: stamp.revision,
              stateDigest: stamp.stateDigest,
              mapHash: reset == 'map' ? 'd' * 64 : stamp.mapHash,
              rulesetHash: reset == 'ruleset' ? 'e' * 64 : stamp.rulesetHash,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('resource-details-resources')),
        findsNothing,
      );
    });
  }

  testWidgets(
    'phone with large text keeps details and return control reachable',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(scale: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_technologyLink));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byKey(const ValueKey('close-production-requirement')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_technologyDetails), findsNothing);
    },
  );
}

Widget _app({
  PlayerMapView? player,
  ResearchState? research,
  Object contextKey = 'first-city',
  double scale = 1,
  MapGamepadNavigation? navigation,
  Widget? body,
}) {
  final home = Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: ProductionRequirementInspector(
          player: player ?? testMapScene().player,
          research:
              research ??
              ResearchState(
                options: testResearchOptionsView(
                  turnsRemaining: const {TechnologyIdView.navigation: 3},
                ),
              ),
          contextKey: contextKey,
          child:
              body ??
              MapGamepadRegion(
                section: MapHudSection.selectionActions,
                priority: MapGamepadPriority.modal,
                child: Center(
                  child: SingleChildScrollView(
                    key: const ValueKey('requirement-source'),
                    child: ProductionDetailRequirements(
                      option: catalogOptions().buildings[1],
                      requirements: [
                        ProductionRequirementStatusView(
                          requirement: ProductionRequirementView(
                            kind: ProductionRequirementKindView.resourceAny,
                            resources: const [MapResource.oil],
                          ),
                          met: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    ),
  );
  final app = LocalizedTestApp(theme: AonwTheme.dark, home: home);
  return navigation == null
      ? app
      : MapGamepadNavigationScope(navigation: navigation, child: app);
}
