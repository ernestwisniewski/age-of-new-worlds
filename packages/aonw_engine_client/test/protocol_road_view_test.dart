import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  const segment = {
    'coordinate': {'col': 1, 'row': 2},
    'condition': 'operational',
  };

  test('road connection and condition decode independently', () {
    expect(AonwRoadView.fromJson(segment).network, isNull);
    expect(
      AonwRoadView.fromJson({...segment, 'network': null}).network,
      isNull,
    );
    for (final status in AonwRoadNetworkStatus.values) {
      final road = AonwRoadView.fromJson({...segment, 'network': status.name});
      expect(road.network, status);
      expect(road.condition, AonwTransportCondition.operational);
      expect((road.coordinate.col, road.coordinate.row), (1, 2));
    }
  });

  test('rejects invalid network labels, contradictions and extra fields', () {
    for (final invalid in [
      {...segment, 'network': 'foreign'},
      {...segment, 'network': 2},
      {...segment, 'condition': 'pillaged', 'network': 'connected'},
      {...segment, 'network': 'isolated', 'ownerPlayerId': 'other'},
    ]) {
      expect(() => AonwRoadView.fromJson(invalid), throwsFormatException);
    }
  });

  test('damage is private and can only be marked on a pillaged road', () {
    final broken = {...segment, 'condition': 'pillaged'};
    expect(AonwRoadView.fromJson(broken).ownedDamage, isFalse);
    final own = AonwRoadView.fromJson({...broken, 'ownedDamage': true});
    expect(own.ownedDamage, isTrue);
    expect(own.network, isNull);
    for (final invalid in [
      {...segment, 'ownedDamage': true},
      {...broken, 'ownedDamage': true, 'network': 'blocked'},
      for (final flag in [null, false, 1, 'true'])
        {...broken, 'ownedDamage': flag},
    ]) {
      expect(() => AonwRoadView.fromJson(invalid), throwsFormatException);
    }
  });
}
