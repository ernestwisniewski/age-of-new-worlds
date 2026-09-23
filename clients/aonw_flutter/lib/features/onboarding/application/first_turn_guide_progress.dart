enum FirstTurnGuideStep {
  selection,
  resources,
  menu,
  orders,
  research,
  city,
  nextAction,
  endTurn,
}

enum FirstTurnGuideStatus { active, minimized, completed, disabled }

final class FirstTurnGuideProgress {
  const FirstTurnGuideProgress({
    this.step = FirstTurnGuideStep.selection,
    this.status = FirstTurnGuideStatus.active,
  });
  final FirstTurnGuideStep step;
  final FirstTurnGuideStatus status;

  FirstTurnGuideProgress next() => step == FirstTurnGuideStep.endTurn
      ? withStatus(FirstTurnGuideStatus.completed)
      : FirstTurnGuideProgress(step: FirstTurnGuideStep.values[step.index + 1]);

  FirstTurnGuideProgress previous() => step == FirstTurnGuideStep.selection
      ? this
      : FirstTurnGuideProgress(step: FirstTurnGuideStep.values[step.index - 1]);

  FirstTurnGuideProgress withStatus(FirstTurnGuideStatus value) =>
      FirstTurnGuideProgress(step: step, status: value);

  FirstTurnGuideProgress restore() => status == FirstTurnGuideStatus.minimized
      ? withStatus(FirstTurnGuideStatus.active)
      : const FirstTurnGuideProgress();
}

abstract interface class FirstTurnGuideStore {
  Future<Map<String, FirstTurnGuideProgress>> load(String sessionKey);
  Future<void> save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  );
}
