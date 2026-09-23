import 'dart:convert';
import 'dart:io';
import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('shared offer response uses the current protocol envelope', () {
    expect(
      AonwClientResponse.parse(_document()).require<AonwQueryResponse>().result,
      isA<AonwResourceTradeOffersResult>(),
    );
  });
  test(
    'trade offer request has a revision and counterpart without an actor override',
    () {
      final value =
          jsonDecode(
                AonwDiplomacyRequest.tradeOffers(
                  expectedRevision: 11,
                  counterpartPlayerId: 'player-2',
                ).toJson(),
              )
              as Map;
      final fixture = jsonDecode(
        File(
          '../../tests/fixtures/client_protocol/resource_trade_offers_request.json',
        ).readAsStringSync(),
      );
      expect(value, fixture);
      expect(value['request'], {
        'type': 'query',
        'query': {
          'type': 'resourceTradeOffers',
          'expectedRevision': 11,
          'counterpartPlayerId': 'player-2',
        },
      });
    },
  );
  test(
    'trade offers preserve immutable engine order and authoritative payment cap',
    () {
      final value =
          AonwQueryResult.fromJson(_value()) as AonwResourceTradeOffersResult;
      expect(value.maximumGoldPerTurn, 19);
      expect(value.purchases, [AonwResourceType.oil, AonwResourceType.marble]);
      expect(value.exchanges.first.offeredResource, AonwResourceType.iron);
      expect(value.exchanges.last.requestedResource, AonwResourceType.marble);
      expect(() => value.purchases.clear(), throwsUnsupportedError);
      expect(() => value.exchanges.clear(), throwsUnsupportedError);
    },
  );
  test(
    'trade offers reject omitted fields and private metadata recursively',
    () {
      for (final object
          in <Map<String, Object?> Function(Map<String, Object?>)>[
            (v) => v,
            (v) => _exchanges(v)[0],
          ]) {
        for (final key in object(_value()).keys) {
          final value = _value();
          object(value).remove(key);
          expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
        }
        final value = _value();
        object(value)['foreignStockpile'] = 'hidden';
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
    },
  );
  test(
    'trade offers reject contradictory restrictions, resources, duplicates and order',
    () {
      for (final mutate in <void Function(Map<String, Object?>)>[
        (v) => v['counterpartPlayerId'] = '',
        (v) => v['maximumGoldPerTurn'] = -1,
        (v) => v['maximumGoldPerTurn'] = null,
        (v) => v['blockedByWar'] = true,
        (v) => v['purchases'] = ['wheat'],
        (v) => v['purchases'] = ['oil', 'oil'],
        (v) => v['purchases'] = ['marble', 'oil'],
        (v) => v['purchases'] = <String>[],
        (v) => _exchanges(v)[0]['offeredResource'] = 'oil',
        (v) => _exchanges(v)[0]['requestedResource'] = 'coal',
        (v) => v['exchanges'] = [_exchanges(v)[1], _exchanges(v)[0]],
        (v) => v['exchanges'] = [_exchanges(v)[0], _exchanges(v)[0]],
      ]) {
        final value = _value();
        mutate(value);
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
      final blocked = _value()
        ..['blockedByWar'] = true
        ..['maximumGoldPerTurn'] = null
        ..['purchases'] = <String>[]
        ..['exchanges'] = <Object>[];
      expect(
        (AonwQueryResult.fromJson(blocked) as AonwResourceTradeOffersResult)
            .blockedByWar,
        isTrue,
      );
      final free = _value()..['maximumGoldPerTurn'] = 0;
      expect(
        (AonwQueryResult.fromJson(free) as AonwResourceTradeOffersResult)
            .maximumGoldPerTurn,
        0,
      );
    },
  );
}

String _document() => File(
  '../../tests/fixtures/client_protocol/resource_trade_offers_response.json',
).readAsStringSync();
Map<String, Object?> _value() {
  final document = jsonDecode(_document()) as Map<String, Object?>;
  final outcome = document['outcome']! as Map<String, Object?>;
  final response = outcome['response']! as Map<String, Object?>;
  return response['result']! as Map<String, Object?>;
}

List<Map<String, Object?>> _exchanges(Map<String, Object?> value) =>
    (value['exchanges']! as List<Object?>).cast<Map<String, Object?>>();
