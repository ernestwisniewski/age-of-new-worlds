/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;
import '../../game/models/game_public_lobby_view.dart' as _i2;
import 'package:aonw_server/src/generated/protocol.dart' as _i3;

abstract class GamePublicLobbyPage
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GamePublicLobbyPage._({
    required this.matches,
    this.beforeListingId,
  });

  factory GamePublicLobbyPage({
    required List<_i2.GamePublicLobbyView> matches,
    int? beforeListingId,
  }) = _GamePublicLobbyPageImpl;

  factory GamePublicLobbyPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return GamePublicLobbyPage(
      matches: _i3.Protocol().deserialize<List<_i2.GamePublicLobbyView>>(
        jsonSerialization['matches'],
      ),
      beforeListingId: jsonSerialization['beforeListingId'] as int?,
    );
  }

  List<_i2.GamePublicLobbyView> matches;

  int? beforeListingId;

  /// Returns a shallow copy of this [GamePublicLobbyPage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GamePublicLobbyPage copyWith({
    List<_i2.GamePublicLobbyView>? matches,
    int? beforeListingId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GamePublicLobbyPage',
      'matches': matches.toJson(valueToJson: (v) => v.toJson()),
      if (beforeListingId != null) 'beforeListingId': beforeListingId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GamePublicLobbyPage',
      'matches': matches.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (beforeListingId != null) 'beforeListingId': beforeListingId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GamePublicLobbyPageImpl extends GamePublicLobbyPage {
  _GamePublicLobbyPageImpl({
    required List<_i2.GamePublicLobbyView> matches,
    int? beforeListingId,
  }) : super._(
         matches: matches,
         beforeListingId: beforeListingId,
       );

  /// Returns a shallow copy of this [GamePublicLobbyPage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GamePublicLobbyPage copyWith({
    List<_i2.GamePublicLobbyView>? matches,
    Object? beforeListingId = _Undefined,
  }) {
    return GamePublicLobbyPage(
      matches: matches ?? this.matches.map((e0) => e0.copyWith()).toList(),
      beforeListingId: beforeListingId is int?
          ? beforeListingId
          : this.beforeListingId,
    );
  }
}
