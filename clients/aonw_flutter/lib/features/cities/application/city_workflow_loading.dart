part of 'city_workflow.dart';

extension CityWorkflowLoading on CityWorkflow {
  Future<void> _inspect({
    required String cityId,
    required CityStateReader readState,
    required CityStatePublisher publish,
    required CityDisposed isDisposed,
    _WorkedToggle? toggle,
  }) async {
    final selected = _selectedCity(readState(), cityId);
    if (selected == null || selected.interaction.city!.commandPending) return;
    final current = _startInspection(selected);
    publish(current);
    try {
      final inspection = await _session.inspectCity(
        expectedRevision: current.recipient.stamp.revision,
        cityId: cityId,
      );
      if (isDisposed()) return;
      final ready = _currentRequest(readState(), current);
      if (ready == null) return;
      publish(
        ready.withInteraction(
          ready.interaction.copyWith(
            city: ready.interaction.city!.copyWith(
              loading: false,
              inspection: inspection,
              workedChange: _workedChange(toggle, ready, inspection),
            ),
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      if (isDisposed()) return;
      final ready = _currentRequest(readState(), current);
      if (ready == null) return;
      if (error is CitySessionException) {
        _report(error, stackTrace);
      } else {
        _diagnosticReporter('unexpected_city_failure', error, stackTrace);
      }
      publish(
        ready.withInteraction(
          ready.interaction.copyWith(
            city: ready.interaction.city!.copyWith(
              loading: false,
              clearInspection: true,
              failure: CityFailureView(
                error is CitySessionException
                    ? _failureCode(error.code)
                    : CityFailureCode.requestFailed,
              ),
            ),
          ),
        ),
      );
    }
  }

  GameSessionReady _startInspection(GameSessionReady selected) {
    final current = selected.withInteraction(
      selected.interaction.copyWith(
        city: selected.interaction.city!.copyWith(
          loading: true,
          clearInspection: true,
          clearFailure: true,
          correlationId: ++_correlationId,
        ),
      ),
    );
    return current;
  }

  GameSessionReady _startFounding(GameSessionReady ready, CityState draft) {
    return ready.withInteraction(
      ready.interaction.copyWith(
        moveTargeting: false,
        city: draft.copyWith(
          loading: true,
          correlationId: ++_correlationId,
          clearFailure: true,
        ),
        clearRoute: true,
        clearCombat: true,
      ),
    );
  }

  Future<void> _founding({
    required GameSessionReady ready,
    required CityState draft,
    MapHexCoordinate? toggle,
    required CityStateReader readState,
    required CityStatePublisher publish,
    required CityDisposed isDisposed,
  }) async {
    final founder = draft.founderUnitId!;
    final request = _startFounding(ready, draft);
    GameSessionReady? current() =>
        isDisposed() ? null : _currentRequest(readState(), request);

    publish(request);
    if (current() == null) return;
    try {
      final options = await _session.cityFoundingOptions(
        expectedRevision: request.recipient.stamp.revision,
        founderUnitId: founder,
        selectedControlledHexes: draft.foundingOptions?.selectedControlledHexes,
        toggle: toggle,
      );
      final next = current();
      if (next == null) return;
      if (!_currentFounding(next, options)) {
        throw const CitySessionException(
          code: 'invalid_session_protocol',
          message: 'The founding preview belongs to a different unit or state.',
        );
      }
      publish(
        next.withInteraction(
          next.interaction.copyWith(
            city: next.interaction.city!.copyWith(
              loading: false,
              foundingOptions: options,
            ),
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      final next = current();
      if (next == null) return;
      final failure = _previewFailure(error, stackTrace);
      // A failed toggle must not replace the last authoritative preview.
      publish(
        next.withInteraction(
          next.interaction.copyWith(
            city: next.interaction.city!.copyWith(
              loading: false,
              failure: failure,
            ),
          ),
        ),
      );
    }
  }

  CityFailureView _previewFailure(Object error, StackTrace stackTrace) {
    if (error is CitySessionException) {
      _report(error, stackTrace);
      return CityFailureView(_failureCode(error.code));
    }
    _diagnosticReporter('unexpected_city_failure', error, stackTrace);
    return const CityFailureView(CityFailureCode.requestFailed);
  }
}
