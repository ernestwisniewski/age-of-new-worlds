import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  const deposit = {'col': 1, 'row': 2, 'resource': 'wheat'};
  const fog = {
    'enabled': true,
    'discoveredHexes': [
      {'col': 1, 'row': 2},
    ],
    'visibleHexes': <Object?>[],
  };

  test('legacy fog and discovered deposits decode separately', () {
    expect(AonwPlayerFogView.fromJson(fog).discoveredResources, isEmpty);
    final view = AonwPlayerFogView.fromJson({
      ...fog,
      'discoveredResources': [deposit],
    });
    final field = view.discoveredResources.single;
    expect((field.coordinate.col, field.coordinate.row), (1, 2));
    expect(field.resource, AonwMapResource.wheat);
  });

  test('rejects malformed or undisclosed resource data', () {
    for (final invalid in [
      null,
      [
        {...deposit, 'row': -1},
      ],
      [
        {...deposit, 'resource': 'invalid'},
      ],
      [
        {...deposit, 'seed': 123},
      ],
    ]) {
      expect(
        () => AonwPlayerFogView.fromJson({
          ...fog,
          'discoveredResources': invalid,
        }),
        throwsFormatException,
      );
    }
  });
}
