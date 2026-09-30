part of 'unit_logistics_workflow.dart';

GameSessionReady _pending(
  GameSessionReady current,
  UnitLogisticsActionView action,
  int correlationId,
) => current.withInteraction(
  current.interaction.copyWith(
    clearReachable: true,
    clearRoute: true,
    unitLogistics: current.interaction.unitLogistics!.copyWith(
      correlationId: correlationId,
      inFlightAction: action,
      clearFailure: true,
    ),
  ),
);

GameSessionReady _rejected(
  GameSessionReady current,
  UnitLogisticsRejectionCodeView code,
) => current.withInteraction(
  current.interaction.copyWith(
    unitLogistics: current.interaction.unitLogistics!.copyWith(
      clearInFlightAction: true,
      failure: UnitLogisticsFailureView.rejected(code),
    ),
  ),
);

GameSessionReady _accepted(
  GameSessionReady current,
  PlayerMapView player,
  String unitId,
) {
  final synchronized = current.withRecipient(player);
  final unit = synchronized.recipient.controlledUnitById(unitId);
  if (unit == null) {
    return synchronized.withInteraction(_clearUnitSelection(synchronized));
  }
  return synchronized.withInteraction(
    synchronized.interaction.copyWith(
      selected: unit.coordinate,
      unitLogistics: UnitLogisticsState.loading(unitId),
      actionDeck: synchronized.interaction.actionDeck?.copyWith(
        clearFailure: true,
      ),
    ),
  );
}

GameSessionReady _commandFailure(
  GameSessionReady current,
  UnitLogisticsSessionException error,
) {
  final player = error.resyncedPlayer;
  final synchronized = player == null ? current : current.withRecipient(player);
  final logistics = synchronized.interaction.unitLogistics!;
  if (player != null &&
      synchronized.recipient.controlledUnitById(logistics.unitId) == null) {
    return synchronized.withInteraction(_clearUnitSelection(synchronized));
  }
  return synchronized.withInteraction(
    synchronized.interaction.copyWith(
      unitLogistics: logistics.copyWith(
        clearInFlightAction: true,
        failure: UnitLogisticsFailureView(_failureCode(error.code)),
      ),
    ),
  );
}

GameSessionReady _unexpectedCommandFailure(GameSessionReady current) =>
    current.withInteraction(
      current.interaction.copyWith(
        unitLogistics: current.interaction.unitLogistics!.copyWith(
          clearInFlightAction: true,
          failure: const UnitLogisticsFailureView(
            UnitLogisticsFailureCode.requestFailed,
          ),
        ),
      ),
    );

MapInteractionState _clearUnitSelection(GameSessionReady current) =>
    current.interaction.copyWith(
      clearSelected: true,
      clearSelectedUnit: true,
      clearReachable: true,
      clearRoute: true,
      clearActionDeck: true,
      clearUnitLogistics: true,
      clearProduction: true,
    );

UnitLogisticsFailureCode _failureCode(String code) => switch (code) {
  'invalid_session_protocol' => UnitLogisticsFailureCode.responseIncompatible,
  'session_not_open' => UnitLogisticsFailureCode.sessionUnavailable,
  _ => UnitLogisticsFailureCode.requestFailed,
};
