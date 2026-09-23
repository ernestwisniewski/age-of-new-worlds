part of 'protocol_event.dart';

final class AonwPlayerResignedEvent extends AonwClientEvent {
  const AonwPlayerResignedEvent({required this.turn, required this.playerId})
    : super(AonwClientEventKind.playerResigned);

  factory AonwPlayerResignedEvent.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {'type', 'turn', 'playerId'}, 'resignation event');
    final playerId = readString(value['playerId'], 'resigning player id');
    if (playerId.isEmpty) {
      throw const FormatException('Resignation requires a participant.');
    }
    return AonwPlayerResignedEvent(
      turn: readUnsigned(value['turn'], 'resignation turn'),
      playerId: playerId,
    );
  }

  final int turn;
  final String playerId;
}
