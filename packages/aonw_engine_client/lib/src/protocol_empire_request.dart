part of 'protocol.dart';

/// Recipient-owned empire query requests.
abstract final class AonwEmpireRequest {
  static AonwClientRequest overview({required int expectedRevision}) =>
      AonwClientRequest._({
        'type': 'query',
        'query': {
          'type': 'empireOverview',
          'expectedRevision': expectedRevision,
        },
      });
}
