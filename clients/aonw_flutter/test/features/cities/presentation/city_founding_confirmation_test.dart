import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_founding_confirmation.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const _confirm = ValueKey('confirm-city-founding');

void main() {
  testWidgets(
    'external founding confirmation leaves territory choices and removes inline actions',
    (tester) async {
      final state = _state();
      var commands = 0;
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              CityPanel(
                state: state,
                city: null,
                showFoundingActions: false,
                onToggleFoundingHex: (_) {},
                onConfirmFounding: () =>
                    fail('Inline confirmation must be absent.'),
                onCancelFounding: () =>
                    fail('Inline cancellation must be absent.'),
                onStartManagement: (_) {},
                onCancelManagement: () {},
              ),
              CityFoundingConfirmation(
                state: state,
                compact: true,
                onConfirm: () => commands++,
              ),
            ],
          ),
        ),
      );
      expect(find.byKey(_confirm), findsOneWidget);
      expect(find.byKey(const ValueKey('cancel-city-founding')), findsNothing);
      expect(find.byType(FilterChip), findsNWidgets(2));
      expect(find.byTooltip('Confirm city founding'), findsOneWidget);
      await tester.tap(find.byKey(_confirm));
      expect(commands, 1);
    },
  );

  testWidgets(
    'founding confirmation requires exact territory count and current founder',
    (tester) async {
      var commands = 0;
      final state = _state();
      for (final selected in [
        <({int col, int row})>[],
        [(col: 1, row: 0), (col: 0, row: 1)],
      ]) {
        await tester.pumpWidget(
          _app(
            CityFoundingConfirmation(
              state: state.copyWith(foundingSelection: selected),
              onConfirm: () => commands++,
            ),
          ),
        );
        expect(
          tester.widget<FilledButton>(find.byKey(_confirm)).onPressed,
          isNull,
        );
      }
      await tester.pumpWidget(
        _app(
          CityFoundingConfirmation(
            state: state.copyWith(
              foundingOptions: testCityFoundingOptionsView(
                founderUnitId: 'another-founder',
              ),
            ),
            onConfirm: () => commands++,
          ),
        ),
      );
      expect(find.byKey(_confirm), findsNothing);
      await tester.pumpWidget(
        _app(
          CityFoundingConfirmation(
            state: const CityState.loadingFounding('preview-commander'),
            onConfirm: () => commands++,
          ),
        ),
      );
      expect(find.byKey(_confirm), findsNothing);
      expect(commands, 0);
    },
  );

  testWidgets(
    'loading and pending founding cannot dispatch from the fixed control',
    (tester) async {
      var commands = 0;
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
        await tester.pumpWidget(
          _app(
            CityFoundingConfirmation(state: value, onConfirm: () => commands++),
          ),
        );
        final button = find.byKey(_confirm);
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
        await tester.tap(button);
      }
      expect(commands, 0);
    },
  );
}

CityState _state() => CityState(
  founderUnitId: 'preview-commander',
  foundingOptions: testCityFoundingOptionsView(),
  foundingSelection: const [(col: 1, row: 0)],
);

Widget _app(Widget child) => LocalizedTestApp(home: Scaffold(body: child));
