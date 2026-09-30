part of 'map_selection_overlay.dart';

extension _MapSelectionFeedback on _MapSelectionPanel {
  bool get _commandPending => [
    interaction.movementPending,
    interaction.actionDeck?.commandPending,
    interaction.unitLogistics?.commandPending,
    interaction.worker?.commandPending,
    interaction.city?.commandPending,
    interaction.production?.commandPending,
    interaction.artifact?.commandPending,
  ].contains(true);

  bool get _feedbackOpen =>
      _commandPending ||
      [
        interaction.movementError,
        interaction.actionDeck?.failure,
        interaction.actionDeck?.queryFailure,
        interaction.unitLogistics?.failure,
        interaction.worker?.failure,
        interaction.city?.failure,
        interaction.artifact?.failure,
      ].any((failure) => failure != null);
}
