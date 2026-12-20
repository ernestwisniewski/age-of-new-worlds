part of 'map_selection_overlay.dart';

extension _MapSelectionFeedback on _MapSelectionPanel {
  bool get _feedbackOpen =>
      interaction.selectionCommandPending ||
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
