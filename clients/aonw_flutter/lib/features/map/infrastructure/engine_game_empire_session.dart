part of 'engine_game_session_gateway.dart';

final class _EngineGameEmpireSession implements EmpireOverviewSessionPort {
  const _EngineGameEmpireSession(this._owner);
  final EngineGameSessionGateway _owner;

  @override
  Future<EmpireOverviewView> empireOverview({required int expectedRevision}) =>
      _owner._serialize(
        () => const EngineEmpireOverviewGateway().inspect(
          readContext: _owner._context,
          expectedRevision: expectedRevision,
          send: _owner._send,
        ),
      );
}
