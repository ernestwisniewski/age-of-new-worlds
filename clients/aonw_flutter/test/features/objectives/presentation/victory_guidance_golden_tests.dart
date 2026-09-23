part of 'victory_guidance_test.dart';

void victoryGuidanceGoldenTests() {
  for (final sample in [
    ('phone', const Size(390, 844), 'pl', true),
    ('tablet', const Size(1024, 768), 'de', false),
    ('desktop', const Size(1440, 900), 'en', false),
  ]) {
    testWidgets('victory guidance ${sample.$1} golden', (tester) async {
      _size(tester, sample.$2);
      await tester.pumpWidget(
        _app(
          language: sample.$3,
          child: _overlay(objectives: sample.$4, onClose: () {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('guidance-golden')),
        matchesGoldenFile('goldens/victory_guidance_${sample.$1}.png'),
      );
    });
  }
}
