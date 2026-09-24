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
import '../../game/models/game_match_view.dart' as _i2;
import '../../game/models/game_lobby_seat_view.dart' as _i3;
import 'package:aonw_server/src/generated/protocol.dart' as _i4;

abstract class GamePublicLobbyView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GamePublicLobbyView._({
    required this.match,
    required this.name,
    required this.availableSeats,
    required this.occupiedSeats,
    required this.totalSeats,
  });

  factory GamePublicLobbyView({
    required _i2.GameMatchView match,
    required String name,
    required List<_i3.GameLobbySeatView> availableSeats,
    required int occupiedSeats,
    required int totalSeats,
  }) = _GamePublicLobbyViewImpl;

  factory GamePublicLobbyView.fromJson(Map<String, dynamic> jsonSerialization) {
    return GamePublicLobbyView(
      match: _i4.Protocol().deserialize<_i2.GameMatchView>(
        jsonSerialization['match'],
      ),
      name: jsonSerialization['name'] as String,
      availableSeats: _i4.Protocol().deserialize<List<_i3.GameLobbySeatView>>(
        jsonSerialization['availableSeats'],
      ),
      occupiedSeats: jsonSerialization['occupiedSeats'] as int,
      totalSeats: jsonSerialization['totalSeats'] as int,
    );
  }

  _i2.GameMatchView match;

  String name;

  List<_i3.GameLobbySeatView> availableSeats;

  int occupiedSeats;

  int totalSeats;

  /// Returns a shallow copy of this [GamePublicLobbyView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GamePublicLobbyView copyWith({
    _i2.GameMatchView? match,
    String? name,
    List<_i3.GameLobbySeatView>? availableSeats,
    int? occupiedSeats,
    int? totalSeats,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GamePublicLobbyView',
      'match': match.toJson(),
      'name': name,
      'availableSeats': availableSeats.toJson(valueToJson: (v) => v.toJson()),
      'occupiedSeats': occupiedSeats,
      'totalSeats': totalSeats,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GamePublicLobbyView',
      'match': match.toJsonForProtocol(),
      'name': name,
      'availableSeats': availableSeats.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'occupiedSeats': occupiedSeats,
      'totalSeats': totalSeats,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GamePublicLobbyViewImpl extends GamePublicLobbyView {
  _GamePublicLobbyViewImpl({
    required _i2.GameMatchView match,
    required String name,
    required List<_i3.GameLobbySeatView> availableSeats,
    required int occupiedSeats,
    required int totalSeats,
  }) : super._(
         match: match,
         name: name,
         availableSeats: availableSeats,
         occupiedSeats: occupiedSeats,
         totalSeats: totalSeats,
       );

  /// Returns a shallow copy of this [GamePublicLobbyView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GamePublicLobbyView copyWith({
    _i2.GameMatchView? match,
    String? name,
    List<_i3.GameLobbySeatView>? availableSeats,
    int? occupiedSeats,
    int? totalSeats,
  }) {
    return GamePublicLobbyView(
      match: match ?? this.match.copyWith(),
      name: name ?? this.name,
      availableSeats:
          availableSeats ??
          this.availableSeats.map((e0) => e0.copyWith()).toList(),
      occupiedSeats: occupiedSeats ?? this.occupiedSeats,
      totalSeats: totalSeats ?? this.totalSeats,
    );
  }
}
