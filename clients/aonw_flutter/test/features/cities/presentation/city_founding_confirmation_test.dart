import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_founding_confirmation.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

final _confirm = find.byKey(const ValueKey('confirm-city-founding'));
final _cancel = find.byKey(const ValueKey('cancel-city-founding'));

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
  });

  testWidgets('fixed actions are labeled and confirmation sends one command', (
    tester,
  ) async {
    final state = _state();
    var commands = 0;
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        home: Scaffold(
          body: Column(
            children: [
              CityPanel(
                state: state,
                city: null,
                showFoundingActions: false,
                onToggleFoundingHex: (_) {},
                onConfirmFounding: () => fail('Unexpected inline flag'),
                onCancelFounding: () => fail('Unexpected inline cancellation'),
                onStartManagement: (_) {},
                onCancelManagement: () {},
              ),
              SizedBox(
                width: 360,
                child: CityFoundingConfirmation(
                  state: state,
                  onConfirm: () => commands++,
                  onCancel: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('Terytorium miasta'), findsOneWidget);
    expect(find.text('Lista pól'), findsOneWidget);
    expect(find.text('Możesz już założyć miasto.'), findsOneWidget);
    expect(find.text('1 z 1'), findsOneWidget);
    expect(find.text('Załóż miasto'), findsOneWidget);
    expect(find.text('Anuluj'), findsOneWidget);
    final button = tester.widget<FilledButton>(_confirm);
    expect(button.onPressed, isNotNull);
    expect(button.style!.backgroundColor!.resolve({}), AonwMapStyle.gold);
    expect(tester.widget<OutlinedButton>(_cancel).onPressed, isNotNull);
    expect(tester.getSize(_confirm).height, 48);
    expect(tester.getSize(_cancel).height, 48);
    expect(
      tester.getSize(_confirm).width,
      greaterThan(tester.getSize(_cancel).width),
    );
    expect(
      tester.getTopLeft(_confirm) - tester.getTopRight(_cancel),
      const Offset(8, 0),
    );
    await tester.tap(_confirm);
    expect(commands, 1);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a complete count cannot override a rejected preview', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_state(canConfirm: false)));
    final button = tester.widget<FilledButton>(_confirm);
    expect(button.onPressed, isNull);
    expect(
      button.style!.backgroundColor!.resolve({WidgetState.disabled}),
      AonwMapStyle.subtle,
    );
    expect(find.text('Found city'), findsOneWidget);
    expect(
      tester.getSemantics(_confirm).label,
      'Found city (1/1): Choose valid city tiles first.',
    );
    expect(tester.widget<OutlinedButton>(_cancel).onPressed, isNotNull);
    await tester.tap(_confirm);
  });

  testWidgets('no flag is shown without a preview for the current founder', (
    tester,
  ) async {
    for (final state in [
      _state().copyWith(
        foundingOptions: testCityFoundingOptionsView(founderUnitId: 'other'),
      ),
      const CityState.loadingFounding('preview-commander'),
    ]) {
      var cancelled = false;
      await tester.pumpWidget(_app(state, onCancel: () => cancelled = true));
      expect(_confirm, findsNothing);
      await tester.tap(_cancel);
      expect(cancelled, isTrue);
    }
  });

  testWidgets(
    'a preview refresh can be cancelled but a submitted command cannot',
    (tester) async {
      final state = _state();
      for (final value in [
        state.copyWith(loading: true),
        state.copyWith(
          inFlightAction: FoundCityActionView(
            founderUnitId: 'preview-commander',
            controlledHexes: const [(col: 1, row: 0)],
          ),
        ),
      ]) {
        await tester.pumpWidget(_app(value));
        final flag = tester.widget<FilledButton>(_confirm);
        expect(flag.onPressed, isNull);
        expect(
          tester.getSemantics(_confirm).label,
          'Found city (1/1): You cannot issue orders now.',
        );
        expect(
          tester.widget<OutlinedButton>(_cancel).onPressed != null,
          value.loading,
        );
        await tester.tap(_confirm);
      }
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('$locale keeps the action and count accessible at 200%', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_state(canConfirm: false), locale: locale, scale: 2, width: 280),
      );
      expect(tester.getSemantics(_confirm).label, contains('(1/1)'));
      final caption = lookupAonwLocalizations(
        locale,
      ).cityText('foundingConfirm');
      expect(find.text(caption), findsOneWidget);
      expect(_confirm.hitTestable(), findsOneWidget);
      expect(_cancel.hitTestable(), findsOneWidget);
      expect(tester.getSize(_cancel).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }
}

CityState _state({bool canConfirm = true}) => CityState(
  founderUnitId: 'preview-commander',
  foundingOptions: testCityFoundingOptionsView(
    selectedControlledHexes: const [(col: 1, row: 0)],
    canConfirm: canConfirm,
  ),
);

Widget _app(
  CityState state, {
  VoidCallback? onCancel,
  Locale locale = const Locale('en'),
  double scale = 1,
  double width = 360,
}) => LocalizedTestApp(
  locale: locale,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: SizedBox(
        width: width,
        child: CityFoundingConfirmation(
          state: state,
          onConfirm: () => fail('Unexpected confirmation'),
          onCancel: onCancel ?? () {},
        ),
      ),
    ),
  ),
);
