import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  const city = {
    'id': 'city-1',
    'ownerPlayerId': 'player-2',
    'name': 'Port',
    'center': {'col': 2, 'row': 1},
    'visibleControlledHexes': <Object>[],
    'hitPoints': 7,
    'ownedDetails': null,
  };
  const origin = {'foundingOwnerPlayerId': 'player-1', 'knownOrder': 0};

  test('reads a captured city without its private details', () {
    final view = AonwPlayerCityView.fromJson({...city, 'origin': origin});
    expect(view.origin!.foundingOwnerPlayerId, 'player-1');
    expect(view.origin!.knownOrder, 0);
    expect(view.ownerPlayerId, 'player-2');
    expect(view.ownedDetails, isNull);
  });

  test('older projections have no founding evidence', () {
    expect(AonwPlayerCityView.fromJson(city).origin, isNull);
  });

  test('rejects invalid or extended city origin records', () {
    for (final invalid in [
      null,
      {'knownOrder': 0},
      {...origin, 'knownOrder': -1},
      {...origin, 'isCapital': true},
      {...origin, 'foundingOwnerPlayerId': 5},
    ]) {
      expect(
        () => AonwPlayerCityView.fromJson({...city, 'origin': invalid}),
        throwsFormatException,
      );
    }
  });
}
