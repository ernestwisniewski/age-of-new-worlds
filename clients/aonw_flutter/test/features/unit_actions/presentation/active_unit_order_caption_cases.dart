part of 'active_unit_order_toolbar_test.dart';

void _localizedCaptionCases() {
  for (final locale in AonwLocalizations.supportedLocales) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('active captions fit at ${locale.languageCode} ${scale}x', (
        tester,
      ) async {
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: locale,
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: Column(
                    children: [
                      for (final order in _captionOrders())
                        Center(
                          child: routineUnitToolbarButtons(
                            context.aonwL10n,
                            _options(order: order),
                            true,
                            (_) {},
                            onCancelActiveOrder: () {},
                          ).single,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final buttons = find.byType(AonwToolbarButton);
        expect(buttons, findsNWidgets(12));
        for (var i = 0; i < 12; i++) {
          _expectTextInsideButton(tester, buttons.at(i));
        }
      });
    }
  }
}

Iterable<ActiveUnitOrderView> _captionOrders() sync* {
  for (final kind in ActiveUnitOrderKindView.values) {
    if (kind != ActiveUnitOrderKindView.other) yield _order(kind);
  }
  // The pending worker selection shares the active construction caption.
  for (final action in const [
    PendingAttackTargetingView(unitId: 'native-unit', defender: null),
    PendingMerchantTradeRouteSelectionView(unitId: 'native-unit'),
    PendingMerchantMoveToCitySelectionView(unitId: 'native-unit'),
    PendingCommanderMergeSelectionView(unitId: 'native-unit'),
  ]) {
    yield _candidates(
      testVisibleUnit(id: 'native-unit'),
      pending: action,
    ).single;
  }
}

void _expectTextInsideButton(WidgetTester tester, Finder button) {
  final label = tester.widget<AonwToolbarButton>(button).label!;
  final text = find.descendant(of: button, matching: find.byType(RichText));
  final paragraph = tester.renderObject<RenderParagraph>(text);
  expect(paragraph.didExceedMaxLines, isFalse, reason: label);
  // A single unwrapped line may extend beyond the text box into the padding.
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
  )..layout();
  final right = tester.getTopLeft(text).dx + painter.width;
  painter.dispose();
  expect(right, lessThan(tester.getRect(button).right), reason: label);
}
