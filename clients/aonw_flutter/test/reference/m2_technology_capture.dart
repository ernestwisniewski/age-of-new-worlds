import 'dart:convert';
import 'dart:io';

import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/research/presentation/research_copy.dart';
import 'package:aonw_flutter/features/research/presentation/research_tree_layout.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/localized_test_app.dart';

void main() {
  const output = String.fromEnvironment('AONW_TECHNOLOGY_LABELS');
  late ResearchOptionsView catalog;

  setUpAll(() async {
    final gateway = EngineGameSessionGateway(assets: rootBundle);
    addTearDown(gateway.close);
    final scene = await gateway.load(MapAssetPaths.starter);
    catalog = await gateway.researchOptions(
      expectedRevision: scene.player.stamp.revision,
    );
  });

  testWidgets('capture localized technology details from a native session', (
    tester,
  ) async {
    expect(output, isNotEmpty);
    expect(catalog.options, hasLength(TechnologyIdView.values.length));
    final positions = ResearchTreeLayout.fromOptions(
      catalog.options,
    )!.positions;
    final labels = <String, Object>{};
    for (final locale in AonwLocalizations.supportedLocales) {
      const key = ValueKey('research-context');
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: locale,
          home: const SizedBox(key: key),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(key));
      expect(Localizations.localeOf(context), locale);
      final copy = ResearchCopy.of(context);
      labels[locale.languageCode] = {
        for (final option in catalog.options)
          option.technology.name: {
            'name': copy.technology(option.technology),
            'column': positions[option.technology]!.$1,
            'row': positions[option.technology]!.$2,
            'description': copy.description(option.technology),
            'era': copy.era(option.era),
            'effects': copy.effectLines(option),
            'boosts': copy.boostLines(option),
            'boostActive': option.boostDiscountBasisPoints > 0,
          },
      };
    }
    await tester.runAsync(() => File(output).writeAsString(jsonEncode(labels)));
  });
}
