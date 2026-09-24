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

abstract class GameLobbySeatView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GameLobbySeatView._({
    required this.playerId,
    required this.name,
    required this.country,
    required this.colorValue,
  });

  factory GameLobbySeatView({
    required String playerId,
    required String name,
    required String country,
    required int colorValue,
  }) = _GameLobbySeatViewImpl;

  factory GameLobbySeatView.fromJson(Map<String, dynamic> jsonSerialization) {
    return GameLobbySeatView(
      playerId: jsonSerialization['playerId'] as String,
      name: jsonSerialization['name'] as String,
      country: jsonSerialization['country'] as String,
      colorValue: jsonSerialization['colorValue'] as int,
    );
  }

  String playerId;

  String name;

  String country;

  int colorValue;

  /// Returns a shallow copy of this [GameLobbySeatView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GameLobbySeatView copyWith({
    String? playerId,
    String? name,
    String? country,
    int? colorValue,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GameLobbySeatView',
      'playerId': playerId,
      'name': name,
      'country': country,
      'colorValue': colorValue,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GameLobbySeatView',
      'playerId': playerId,
      'name': name,
      'country': country,
      'colorValue': colorValue,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GameLobbySeatViewImpl extends GameLobbySeatView {
  _GameLobbySeatViewImpl({
    required String playerId,
    required String name,
    required String country,
    required int colorValue,
  }) : super._(
         playerId: playerId,
         name: name,
         country: country,
         colorValue: colorValue,
       );

  /// Returns a shallow copy of this [GameLobbySeatView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GameLobbySeatView copyWith({
    String? playerId,
    String? name,
    String? country,
    int? colorValue,
  }) {
    return GameLobbySeatView(
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      country: country ?? this.country,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
